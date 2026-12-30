extends "guard_trial.gd"
## Test the lip of the burrow, the locked strike and the exposed counter.
const Trial := preload("res://oorwurm_trial.tscn")
const Guard := preload("res://campaign/oorwurm.gd")
const Phase := Guard.Phase
const Zone := Guard.Zones.Zone
var actor: Guard


func _start(mode := 1) -> void:
	await _load_trial(Trial, mode)
	actor = game.guards[0]


func _contact() -> void:
	await _start()
	var eye: Vector3 = game.eyes.global_position
	var home := actor.position
	await _step(20)
	_check(actor.phase == Phase.PROWL and actor.position.distance_to(home) > 0.90,
			"approach across the lane")
	_check(_trace(eye, actor.head_center()) == Zone.HEAD and
			_trace(actor.position + Vector3.UP * 3, actor.splash_center()) == Zone.BODY,
			"separate walking head and body")
	await _until(Phase.TUNNEL, 65)
	await _step(12)
	var trench := actor._strike._furrow
	_check(trench.is_visible_in_tree() and not actor._look._body.visible,
			"the furrow takes over when the body disappears")
	_check(not actor.splashable() and _trace(eye, actor.position + Vector3.UP * 0.5) == -1,
			"no submerged water target")
	_shoot(actor.position + Vector3.UP * 0.55)
	_check(actor._soak == 0 and game.pistol.water == 11, "pistol cannot soak the furrow")
	var point := actor.position
	var grain := trench._chips.get_instance_transform(0)
	game._pause(true)
	await _step(12)
	_check(actor.position == point and grain == trench._chips.get_instance_transform(0),
			"pause freezes travel and displaced sand")
	game._pause(false)
	await _until(Phase.HEAVE, 76)
	_check(is_equal_approx(actor.position.distance_to(game.player.position.slide(Vector3.UP)),
			Guard.STAND_OFF), "surface just short of the marked player")
	game.pistol.collect_weapon(game.pistol.ROCKET)
	_shoot(actor.position)
	await _step(9)
	var rocket = game.projectiles.get_child(0)
	_check(rocket._burst and rocket.point.distance_to(actor.position) < 0.50
			and actor._soak == 0 and not actor.splashable(), "floor blast over the mound misses")
	await _until(Phase.STRIKE, 36)
	await _step(18)
	_check(actor.splashable() and actor._look._body.visible and
			_trace(eye, actor.head_center()) == Zone.HEAD, "exposed head at emergence")
	await _step(17)
	_check(game.drowsiness == 0 and actor.winding_up, "the burst and open pincers are harmless")
	await _step(1)
	_check(game.drowsiness == 26 and not actor.winding_up, "snap lands at closure")
	await _until(Phase.RECOVER, 26)
	var landing := actor.position
	await _step(14)
	_check(game.drowsiness == 26 and actor.position.distance_to(landing) > 0.5
			and not trench.is_visible_in_tree(), "retreat without a second hit")
	game.shield = 1
	await _until(Phase.TUNNEL, 115)
	_check(trench.is_visible_in_tree() and trench.global_position.distance_to(landing) > 1.0,
			"fresh furrow from a new attack angle")
	await _until(Phase.RECOVER, 155)
	_check(game.shield == 0 and game.drowsiness == 26, "one shell absorbs the next snap")


func _cross() -> void:
	await _start()
	await _until(Phase.TUNNEL, 75)
	var line := actor._heading
	var end := actor.position + line * actor._distance
	game.player.position = actor.position + line * 3.0
	await _step(22)
	_check(actor._travel > 3.5 and game.drowsiness == 0, "pass under a player without contact")
	await _until(Phase.HEAVE, 65)
	_check(actor.position.distance_to(end) < 0.01 and actor._heading == line,
			"cannot steer towards the player after diving")
	game.player.position = end - line * 1.15
	await _until(Phase.RECOVER, 90)
	_check(game.drowsiness == 0, "the pincer sweep misses behind the guard")


func _late_dodge() -> void:
	await _start(2)
	await _until(Phase.STRIKE, 154)
	await _step(18)
	_check(actor.splashable() and actor.winding_up and game.player.position.x == 0.0,
			"the player can wait for the full emergence on Hard")
	var step := InputEventKey.new()
	step.physical_keycode = KEY_D
	step.pressed = true
	root.push_input(step)
	await _step(18)
	step.pressed = false
	root.push_input(step)
	_check(not actor.winding_up and game.player.position.x > 0.85 and game.drowsiness == 0,
			"a last 0.30 s step to the right clears the Hard snap")


func _block(at: Vector3, size: Vector3) -> void:
	var wall := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	wall.add_child(shape)
	wall.position = at
	game.add_child(wall)
	await physics_frame


func _terrain() -> void:
	await _start()
	await _block(Vector3(0, 1.5, 4), Vector3(11, 3, 0.3))
	await _step(100)
	_check(actor.phase == Phase.PROWL and not actor.sand.visible and actor.position.x > 1.9,
			"patrol behind opaque cover")
	await _start()
	await _until(Phase.TUNNEL, 75)
	await _block(Vector3(0, 1.5, 4), Vector3(11, 3, 0.3))
	await _until(Phase.HEAVE, 64)
	_check(actor.phase == Phase.HEAVE and actor.position.z < 3.30 and actor.position.z > 3.10,
			"sweep stops at solid cover")
	game.player.position = actor.position + actor._heading * Guard.STAND_OFF
	await _until(Phase.RECOVER, 98)
	_check(game.drowsiness == 0, "cannot pinch through cover within reach")
	# Put both participants on separate flat islands with a gap between.
	await _start()
	await _block(Vector3(30, -0.5, 0), Vector3(10, 1, 6))
	await _block(Vector3(30, -0.5, 8), Vector3(10, 1, 4))
	actor.position = Vector3(30, 0, -1.5)
	game.player.position = Vector3(30, 0.01, 8)
	await _until(Phase.HEAVE, 110)
	_check(actor.phase == Phase.HEAVE and actor.position.z > 2.0
			and actor.position.z + Guard.CLEARANCE < 3.05, "brake on the supported side of a gap")


func _counter(mode: int) -> void:
	await _start(mode)
	await _until(Phase.TUNNEL, 78)
	var ticks := await _until(Phase.HEAVE, 92)
	var expected := ceili(actor._distance / ([7.5, 10.0, 12.5][mode] * TICK))
	_check(ticks == expected, "tunnel speed on mode %d" % mode)
	var hold := await _until(Phase.STRIKE, 35)
	var target: int = [29, 20, 12][mode]
	_check(hold in [target, target + 1], "final warning on mode %d lasts %d ticks" % [mode, hold])
	await _step(20)
	_shoot(actor.head_center())
	_check(actor._soak == 2 and actor._look._hit_phase == 0.0, "moving head x2 and recoil")
	actor.soak(3 + 2 * mode)
	_check(not actor.sleeping, "survives one below threshold on mode %d" % mode)
	actor.soak(1)
	await _step(50)
	_check(actor.sleeping and not actor.splashable() and actor.collision_layer == 0
			and actor._look._pool.visible and not actor.sand.visible and game.drowsiness == 0,
			"soaking during the lash cancels the hit and clears the lane")
	_check(game.objective.results().kills == 1, "score the sleeping Oorwurm once")


func _run() -> void:
	await _contact()
	await _cross()
	await _late_dodge()
	await _terrain()
	for mode in 3:
		await _counter(mode)
	game.free()
	print("Oorwurm %d/%d" % [checks - failures, checks])
	quit(1 if failures else 0)
