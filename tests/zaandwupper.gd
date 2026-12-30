extends SceneTree
## Staged checks of the real guard, its moving water targets and the session hit path.
const Trial := preload("res://pennant_trial.tscn")
const Guard := preload("res://campaign/zaandwupper.gd")
const Zone := Guard.Zones.Zone
var game
var guard: Guard
var checks := 0
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	checks += 1
	failures += int(not ok)
	print("PASS " if ok else "FAIL ", label)


func _wait(ticks: int) -> void:
	for tick in ticks:
		await physics_frame


func _start(mode := 1, z := 7.2) -> void:
	if game:
		game.free()
	game = Trial.instantiate()
	game.difficulty = mode
	game.get_node("Player").position.z = z
	root.add_child(game)
	guard = game.guards[0]
	await physics_frame


func _trace(height: float) -> int:
	var ray := PhysicsRayQueryParameters3D.create(guard.to_global(Vector3(0, height, 1.6)),
			guard.to_global(Vector3(0, height, -1)), 4)
	ray.collide_with_areas = true
	ray.collide_with_bodies = false
	var hit := root.world_3d.direct_space_state.intersect_ray(ray)
	return guard._zones.zone(hit.shape) if hit.get("collider") == guard._zones else -1


func _wall(center: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	var box := BoxShape3D.new()
	box.size = size
	var solid := CollisionShape3D.new()
	solid.shape = box
	body.position = center
	body.add_child(solid)
	game.add_child(body)


func _walk_after_takeoff(delay: int) -> float:
	await _start()
	for tick in 120:
		if guard.phase == Guard.Phase.AIR:
			break
		await physics_frame
	_check(guard.phase == Guard.Phase.AIR, "takeoff before walking")
	await _wait(delay)
	var key := InputEventKey.new()
	key.keycode = KEY_D
	key.physical_keycode = KEY_D
	key.pressed = true
	root.push_input(key)
	await _wait(48)
	key = key.duplicate()
	key.pressed = false
	root.push_input(key)
	return game.drowsiness


func _run() -> void:
	await _start(1, 10.0)
	var spawn := guard.position
	await _wait(65)
	_check(guard.position.distance_to(spawn) > 1.4 and guard.phase == Guard.Phase.TRACK,
			"patrol outside notice range")
	_check(_trace(1.9) == Zone.HEAD and _trace(1.16) == Zone.BODY, "upright head and body")
	await _start()
	await _wait(78)
	_check(guard.winding_up and guard._look.head_height() < 1.4 and not guard.sand.visible,
			"deep fold before takeoff")
	_check(_trace(1.9) == -1 and _trace(1.33) == Zone.HEAD and _trace(0.65) == Zone.BODY,
			"water zones follow the fold")
	await _wait(24)
	var mark := guard.sand.global_position
	var at := guard.global_position
	var wrist := guard._look.hand.global_position
	_check(guard.phase == Guard.Phase.AIR and at.y > 1.0 and game.drowsiness == 0,
			"rising jumper does no contact damage")
	_check(_trace(1.9) == Zone.HEAD and _trace(0.25) == -1 and _trace(-0.5) == -1, "airborne weak spot and clearance")
	game._pause(true)
	await _wait(18)
	_check(at == guard.global_position and wrist == guard._look.hand.global_position
			and mark == guard.sand.global_position, "pause freezes the leap and cue")
	game._pause(false)
	await _wait(28)
	_check(guard.phase == Guard.Phase.LAND and guard.position.distance_to(mark) < 0.01
			and game.drowsiness == 28, "one exposed landing hit at the committed point")
	await _wait(35)
	_check(game.drowsiness == 28 and guard.position.distance_to(mark) < 0.01
			and not guard.sand.visible, "no second hit while the sand disperses")
	for mode in [0, 2]:
		await _start(mode)
		game.shield = 1
		await _wait(132)
		_check(game.shield == 0 and game.drowsiness == 0 and guard.phase == Guard.Phase.LAND,
				"one shell absorbs the hit on mode %d" % mode)
		await _wait(62)
		_check((guard.phase == Guard.Phase.LAND) == (mode == 0),
				"recovery depends on the fixed difficulty on mode %d" % mode)
	await _start()
	await _wait(99)
	guard.soak(1)
	await _wait(3)
	_check(guard.phase == Guard.Phase.AIR and guard._look._hit_phase < 1.0,
			"partial soak shows recoil without interrupting the jump")
	guard.soak(5)
	await _wait(60)
	_check(guard.sleeping and guard.position.y == 0 and not guard.sand.visible
			and game.drowsiness == 0 and game.objective.results().kills == 1,
			"midair sleep cancels the landing and counts once")
	await _start()
	_wall(Vector3(0, 0.35, 3), Vector3(9, 0.7, 0.3))
	await _wait(134)
	_check(guard.position.z < 2 and game.drowsiness == 0 and not guard.sand.visible,
			"visible target beyond a low obstruction does not draw a leap through it")
	await _start()
	await _wait(97)
	# Insert a barrier after commitment, between the landing point and the player.
	_wall(Vector3(0, 0.8, 6.78), Vector3(4, 1.6, 0.08))
	await _wait(42)
	_check(guard.phase == Guard.Phase.LAND and game.drowsiness == 0,
			"solid cover blocks the landing burst")
	await _start()
	_wall(Vector3(0, 1.95, 3), Vector3(9, 0.18, 0.3))
	await _wait(134)
	_check(guard.position.z < 2 and not guard.sand.visible and game.drowsiness == 0,
			"a low lintel blocks takeoff even when the crouched guard sees the player")
	var early := await _walk_after_takeoff(15)
	var late := await _walk_after_takeoff(33)
	_check(early == 0 and late == 28, "walking 0.25 s after takeoff clears the sand, 0.55 s is too late")
	print("Zaandwupper %d/%d" % [checks - failures, checks])
	quit(1 if failures else 0)
