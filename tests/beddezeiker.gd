extends SceneTree
## Staged contact, cover and timing checks. Continuous inputs live in beddezeiker_run.gd.
const Trial := preload("res://beddezeiker_trial.tscn")
const Guard := preload("res://campaign/beddezeiker.gd")
const Phase := Guard.Phase
const Zone := Guard.Zones.Zone
const TICK := 1.0 / 60.0
var checks := 0
var failures := 0
var game
var actor: Guard


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	checks += 1
	failures += int(not ok)
	print("PASS " if ok else "FAIL ", label)


func _start(mode := 1) -> void:
	if game:
		game.free()
	game = Trial.instantiate()
	game.difficulty = mode
	root.add_child(game)
	game.set_physics_process(false)
	actor = game.guards[0]
	await physics_frame


func _step(count := 1) -> void:
	for i in count:
		game._physics_process(TICK)
		await physics_frame


func _until(phase: Guard.Phase, limit: int) -> int:
	for i in limit:
		if actor.phase == phase:
			return i
		await _step()
	return -1


func _trace(start: Vector3, at: Vector3) -> int:
	var ray := PhysicsRayQueryParameters3D.create(start, at, 4)
	ray.collide_with_areas = true
	ray.collide_with_bodies = false
	var contact := root.world_3d.direct_space_state.intersect_ray(ray)
	if contact.get("collider") == actor._zones:
		return actor._zones.zone(contact.shape)
	return -1


func _shoot(at: Vector3) -> void:
	game._aim = Basis.looking_at(at - game.eyes.global_position)
	game._sequence += 1
	game._act(&"fire")


func _contact() -> void:
	await _start()
	var home := actor.position
	var eye: Vector3 = game.eyes.global_position
	_check(_trace(eye, actor.head_center()) == Zone.HEAD, "exposed head at spawn")
	await _step(24)
	_check(actor.position.distance_to(home) > 0.80 and actor.phase == Phase.PROWL,
			"circles a visible player")
	_check(_trace(eye, actor.head_center()) == Zone.HEAD and
			_trace(actor.position + Vector3.UP * 3, actor.splash_center()) == Zone.BODY,
			"face and shell targets follow the walking pose")
	await _until(Phase.CURL, 50)
	var lock := actor.position
	# Launch and the first sweep share one session tick. Measure the held pose
	# up to the tick before release, then check the first movement separately.
	await _step(56)
	_check(lock == actor.position and actor.winding_up and not actor.sand.visible,
			"hold the warning for the first 56 ticks")
	var launch := await _until(Phase.ROLL, 3)
	_check(launch in [1, 2] and is_equal_approx(lock.distance_to(actor.position), actor._roll.travel),
			"launch at 0.95 s without moving early")
	_check(actor.armoured and _trace(eye, actor.splash_center()) == Zone.BODY,
			"ball closes over the face")
	_shoot(actor.splash_center())
	_check(actor._soak == 0 and actor._look._hit_phase == 0.0 and game.pistol.water == 11
			and game.overlay._message == "Deflected!", "paid jet shivers the shell without soaking")
	var initial := actor._roll.travel
	await _step(12)
	var travel := actor._roll.travel
	_check(travel - initial > 1.35 and travel - initial < 1.75, "roll accelerates from launch speed")
	var pose := actor._look._body.transform
	game._pause(true)
	await _step(8)
	_check(actor._roll.travel == travel and actor._look._body.transform == pose,
			"pause freezes rotation and travel")
	game._pause(false)
	await _step(12)
	_check(actor._roll.travel - travel > 2.4, "late roll faster than the start")
	await _until(Phase.RIGHTING, 34)
	_check(game.drowsiness == 32 and actor._roll.struck and actor.phase == Phase.RIGHTING,
			"one direct impact costs 32 and skips the exposed pause")
	await _until(Phase.PROWL, 42)
	_check(game.drowsiness == 32 and actor.phase == Phase.PROWL and not actor.armoured,
			"right way up without a second contact penalty")
	await _start()
	game.shield = 2
	await _step(165)
	_check(game.drowsiness == 0 and game.shield == 1, "one shield charge absorbs the roll")


func _dodge() -> void:
	await _start()
	await _until(Phase.CURL, 65)
	var line := actor.global_basis.z
	var mark: Vector3 = game.player.position
	game.player.position.x = -2.6
	await _step(38)
	game.pistol.collect_weapon(game.pistol.ROCKET)
	_shoot(actor.splash_center())
	await _step(30)
	_check(actor._soak == 0 and game.pistol.water == 6 and game.overlay._message.contains("Deflected"),
			"closed shell also blocks rocket splash")
	_check(line.dot(actor._roll.direction) > 0.999 and actor._roll.visible, "no steering after tuck")
	await _until(Phase.BELLY, 85)
	var end := actor.position
	_check(game.drowsiness == 0 and not actor._roll.struck and absf((end - mark).dot(line) - 2.45) < 0.02,
			"miss runs past the marked position without radial damage")
	_check(not actor.armoured and _trace(game.eyes.global_position, actor.belly_center()) == Zone.BELLY,
			"belly faces the player after the miss")
	actor.soak(2)
	var vulnerable := await _until(Phase.RIGHTING, 90)
	_check(vulnerable in [63, 64] and actor.position == end, "1.05 s on its back even after a hit")
	await _step(40)
	_check(actor.phase == Phase.PROWL and not actor.armoured
			and _trace(end + Vector3.UP * 3.0, actor.splash_center()) == Zone.BODY,
			"belly target closes before resuming the chase")
	var next := await _until(Phase.ROLL, 105)
	_check(next >= 0 and next + 40 <= 136 and actor._roll.direction.dot(line) < 0.0,
			"turn and charge again within 2.27 s of the opening closing")
	var protected := true
	for i in 70:
		if actor.phase != Phase.ROLL:
			break
		protected = protected and actor.armoured
		actor.soak(100, true)
		await _step()
	_check(protected and actor._soak == 2 and not actor.sleeping,
			"invulnerable throughout the second roll without losing earlier soak")
	_check(game.drowsiness == 32, "second roll hits a player who stops dodging")


func _terrain() -> void:
	await _start()
	game.player.position = Vector3(8.7, 0.01, 0)
	await _step(70)
	_check(actor.phase == Phase.PROWL and actor.position.x > 1 and not actor.winding_up,
			"patrol continues while the hopper screens the player")
	# Launch in isolation to check the swept capsule against each material.
	for obstacle in [Vector3(8.7, 0, 0), Vector3(-8.7, 0, 0), Vector3(0, 0, -14)]:
		actor.position = Vector3.ZERO
		game.player.position = obstacle + Vector3.UP * 0.01
		await physics_frame
		actor._roll.launch(actor.position, obstacle, actor.get_rid())
		var damage := 0
		for i in 75:
			damage += actor._roll.advance(TICK, game.player)
			if not actor._roll.visible:
				break
		_check(damage == 0 and not actor._roll.visible and actor._roll.travel < obstacle.length(),
				"solid cover stops a roll towards " + str(obstacle))
	# A small separate platform with a real, unsupported edge.
	var island := StaticBody3D.new()
	var box := CollisionShape3D.new()
	var deck := BoxShape3D.new()
	deck.size = Vector3(6, 1, 6)
	box.shape = deck
	island.add_child(box)
	island.position = Vector3(30, -0.5, 0)
	game.add_child(island)
	actor.position = Vector3(30, 0, 0)
	await physics_frame
	actor._roll.launch(actor.position, Vector3(30, 0, 8), actor.get_rid())
	for i in 45:
		actor._roll.advance(TICK, game.player)
	_check(not actor._roll.visible and actor.position.z > 1.8
			and actor.position.z + Guard.Roll.RADIUS <= 3.0, "brake before an unsupported edge")


func _run() -> void:
	await _contact()
	await _dodge()
	await _terrain()
	for mode in 3:
		await _start(mode)
		await _until(Phase.CURL, 65)
		game.player.position.x = 2.6
		var arrival := await _until(Phase.BELLY, 160)
		var window := await _until(Phase.RIGHTING, 100)
		var target: int = [84, 63, 48][mode]
		_check(arrival > 0 and window in [target, target + 1], "opening on mode %d lasts %d ticks" % [mode, window])
		await _until(Phase.PROWL, 42)
		actor.soak(5 + 2 * mode)
		_check(not actor.sleeping, "survive one below the threshold on mode %d" % mode)
		actor.soak(1)
		var spot := actor.position
		await _step(50)
		_check(actor.sleeping and actor._zones.collision_layer == 0 and actor.collision_layer == 0
				and actor.position == spot and not actor._roll.visible and actor._look._pool.visible,
				"sleep and clear both collision layers on mode %d" % mode)
	game.free()
	print("Beddezeiker %d/%d" % [checks - failures, checks])
	quit(1 if failures else 0)
