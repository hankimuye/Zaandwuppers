extends "guard_trial.gd"
## Focused Jolt checks for the warning, moving wing targets and contact arc.
const Trial := preload("res://kraolesketer_trial.tscn")
const Guard := preload("res://campaign/kraolesketer.gd")
const Phase := Guard.Phase
const Zone := Guard.Zones.Zone
var actor: Guard


func _start(mode := 1) -> void:
	await _load_trial(Trial, mode)
	actor = game.guards[0]


func _hover() -> void:
	await _start()
	var initial := actor.position
	var wing := actor._look.wing_pose(0)
	await _step(24)
	_check(initial.distance_to(actor.position) > 1.0 and actor.position.y > 3.5
			and not wing.is_equal_approx(actor._look.wing_pose(0)), "bank and beat around the lantern")
	await _until(Phase.HOVER, 62)
	var mark := actor.position
	await _step(16)
	var eye: Vector3 = game.eyes.global_position
	_check(actor.winding_up and actor._warn == 1.0 and mark == actor.position,
			"stop in the air and spread the marked wings")
	_check(_trace(eye, actor.head_center()) == Zone.HEAD and
			_trace(mark + Vector3.UP * 2.0, actor.splash_center()) == Zone.BODY,
			"head and thorax are distinct targets")
	var rear := actor.to_global(actor._look.body_pose() * Vector3(0, -0.11, -1.0))
	_check(_trace(rear + Vector3.UP, rear) == Zone.BODY, "water catches the abdomen")
	for i in 4:
		var side: int = (i % 2) * 2 - 1
		var spot := Vector3(side * 1.1, 0.60 if i < 2 else -0.41, 0.0)
		var point := actor.to_global(actor._look.wing_pose(i) * spot)
		# Trace past the reference plane to cross the curved membrane.
		var ray := PhysicsRayQueryParameters3D.create(eye, point + eye.direction_to(point) * 0.3, 4)
		ray.collide_with_areas = true
		ray.collide_with_bodies = false
		var hit := root.world_3d.direct_space_state.intersect_ray(ray)
		_check(hit.get("collider") == actor._targets and actor._targets.zone(hit.shape) == Zone.BODY
				and actor._targets.shape_find_owner(hit.shape) == actor._targets._wings[i],
				"moving wing %d takes normal damage" % i)
		if i == 3:
			_shoot(point)
	_check(actor._soak == 1 and actor._look._hit_phase == 0.0 and actor.winding_up,
			"wing hit reacts without resetting the hover")
	await _step(14)
	_shoot(actor.head_center())
	_check(actor._soak == 3, "face takes double from the same pistol")
	await _step(3)
	var eye_after := actor.head_center()
	_check(_trace(eye, eye_after) == Zone.HEAD and actor._look._kick != 0.0, "head follows recoil")
	var pose := actor._look.wing_pose(1)
	var age := actor._age
	game._pause(true)
	await _step(18)
	_check(age == actor._age and pose == actor._look.wing_pose(1), "pause holds warning and recoil")
	game._pause(false)
	await _until(Phase.DIVE, 55)
	_check(actor.sand.visible and not actor.winding_up, "resume releases the dive")
	await _step(8)
	mark = actor.position
	game._pause(true)
	await _step(12)
	_check(actor.position == mark, "pause stops a committed dive")
	game._pause(false)
	await _until(Phase.FLARE, 60)
	_check(actor._dive.struck and game.drowsiness == 28, "stationary player takes the impact")
	await _step(32)
	_check(game.drowsiness == 28 and actor._soak == 3 and actor.position.y < 2.0,
			"one hit per pass and prior water persists")
	game.shield = 1
	await _until(Phase.DIVE, 300)
	_check(actor.phase == Phase.DIVE and actor.position.x > 1.0, "return from the opposite flank")
	await _until(Phase.FLARE, 60)
	_check(actor._dive.struck and game.shield == 0 and game.drowsiness == 28,
			"the second impact spends one shell charge")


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


func _cover() -> void:
	await _start()
	await _block(Vector3(0, 3, 5), Vector3(12, 6, 0.2))
	await _step(165)
	_check(actor.phase == Phase.CIRCLE and not actor.sand.visible, "no lock through a wall")
	await _start()
	await _until(Phase.HOVER, 85)
	await _block(Vector3(0, 3, 5), Vector3(12, 6, 0.2))
	await _step(70)
	_check(not actor.sand.visible and not actor.winding_up, "cover breaks the warning")
	await _start(2)
	await _until(Phase.DIVE, 130)
	await _block(Vector3(0, 2, 5), Vector3(12, 4, 0.08))
	await _until(Phase.FLARE, 48)
	_check(actor.position.z > 4.2 and actor.position.z < 4.5 and not actor._dive.struck
			and game.drowsiness == 0, "thin cover stops a fast dive")
	await _step(165)
	_check(actor.phase == Phase.CIRCLE and actor.position.y > 3.3, "leave cover and regain the orbit")
	await _start()
	# The arc can fit below a canopy the vertical climb cannot pass.
	await _block(Vector3(0, 2.84, 10.5), Vector3(10, 0.28, 6))
	await _until(Phase.FLARE, 180)
	_check(actor._dive.struck, "dive can reach a player under the canopy")
	await _step(195)
	_check(actor.position.y > 3.3 and actor.position.z < 4.0, "escape under a low ceiling after a hit")
	await _start()
	await _block(Vector3(0, 0.5, 1), Vector3(4, 1, 3))
	await _until(Phase.HOVER, 95)
	actor.soak(8)
	await _step(65)
	_check(absf(actor.position.y - 1.33) < 0.01 and actor._look._pool.visible,
			"sleep rests on a raised deck below the hover")


func _timing(mode: int) -> void:
	await _start(mode)
	await _until(Phase.HOVER, 85)
	var wait := await _until(Phase.DIVE, 84)
	var ticks: int = [72, 58, 44][mode]
	_check(wait in [ticks, ticks + 1], "mode %d hover lasts %d ticks" % [mode, wait])
	var direction := actor._dive.direction
	var strike: Vector3 = game.player.global_position
	var speed: float = [10.5, 14.0, 18.5][mode]
	var travel := ceili(actor._dive._length / speed / TICK)
	game.player.position.x += 2.3
	await _step(travel - 1)
	_check(actor._dive.direction == direction and actor.position.distance_to(strike + Vector3.UP * Guard.LOW) < 0.48
			and actor.phase == Phase.DIVE, "mode %d reaches the original mark after %d ticks" % [mode, travel])
	await _until(Phase.FLARE, 15)
	_check(actor.position.z > strike.z + 1.2 and not actor._dive.struck and game.drowsiness == 0,
			"a miss flies past the mark without a second aim")
	await _start(mode)
	await _until(Phase.DIVE, 155)
	await _step(5)
	actor.soak(5 + mode * 2)
	_check(not actor.sleeping and actor._dive.visible, "mode %d withstands one below threshold" % mode)
	actor.soak(1)
	await _step(5)
	_check(actor.sleeping and not actor.splashable() and not actor._look._pool.visible
			and not actor.sand.visible and actor.collision_layer == 0, "a soaked moth drops out of the dive")
	await _step(70)
	_check(game.drowsiness == 0 and actor._look._pool.visible and absf(actor.position.y - 0.33) < 0.01
			and game.objective.results().kills == 1, "settle once on the floor without impact damage")


func _run() -> void:
	await _hover()
	await _cover()
	for mode in 3:
		await _timing(mode)
	game.free()
	print("Kraolesketer %d/%d" % [checks - failures, checks])
	quit(1 if failures else 0)
