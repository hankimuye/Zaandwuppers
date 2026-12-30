extends "guard_trial.gd"
## Staged Jolt checks for the two wing targets, low pass and brake-time lock.
const Trial := preload("res://mogge_trial.tscn")
const Guard := preload("res://campaign/mogge.gd")
const Phase := Guard.Phase
const Zone := Guard.Zones.Zone
var actor: Guard


func _start(mode := 1) -> void:
	await _load_trial(Trial, mode)
	actor = game.guards[0]


func _wings() -> void:
	await _start()
	var initial := actor.position
	var wing := actor._look.wing_pose(0)
	await _step(24)
	_check(initial.distance_to(actor.position) > 0.4 and actor.position.y < 2.0
			and not wing.is_equal_approx(actor._look.wing_pose(0)), "move low with beating wings")
	await _until(Phase.BRAKE, 110)
	await _step(12)
	var eye: Vector3 = game.eyes.global_position
	_check(actor.winding_up and actor._warn > 0.8, "visible warning before the nip")
	_check(_trace(eye, actor.head_center()) == Zone.HEAD
			and _trace(actor.position + Vector3.UP, actor.splash_center()) == Zone.BODY,
			"distinct head and thorax targets")
	for i in 2:
		var local := Vector3((i * 2 - 1) * 0.64, 0.04, -0.01)
		var spot := actor.to_global(actor._look.wing_pose(i) * local)
		var ray := PhysicsRayQueryParameters3D.create(eye, spot + eye.direction_to(spot) * 0.1, 4)
		ray.collide_with_areas = true
		ray.collide_with_bodies = false
		var hit := root.world_3d.direct_space_state.intersect_ray(ray)
		_check(hit.get("collider") == actor._targets and actor._targets.zone(hit.shape) == Zone.BODY
				and actor._targets.shape_find_owner(hit.shape) == actor._targets._wings[i],
				"wing %d follows its moving hinge and takes body damage" % i)
		if i == 1:
			_shoot(spot)
	_check(actor._soak == 1 and actor.winding_up, "one wing hit leaves the warning active")
	await _step(13)
	_shoot(actor.head_center())
	await _step(3)
	_check(actor._soak == 3 and actor._look._kick != 0.0 and game.pistol.water == 10,
			"a second pistol shot hits the face for double and recoils")
	wing = actor._look.wing_pose(1)
	game._pause(true)
	await _step(24)
	_check(actor.winding_up and wing == actor._look.wing_pose(1), "pause holds pose and warning")
	game._pause(false)
	await _until(Phase.NIP, 30)
	var mark := actor.position
	game._pause(true)
	await _step(12)
	_check(actor.sand.visible and actor.position == mark, "pause holds a committed nip")
	game._pause(false)
	await _until(Phase.RECOVER, 65)
	_check(actor._nip.struck and game.drowsiness == 16, "stationary player takes one nip")
	await _step(20)
	_check(game.drowsiness == 16 and actor._soak == 3, "no repeat contact or loss of soak")
	game.shield = 1
	await _until(Phase.NIP, 340)
	await _until(Phase.RECOVER, 65)
	_check(actor._nip.struck and game.shield == 0 and game.drowsiness == 16,
			"the next pass spends one shield charge")


func _cover() -> void:
	await _start(2)
	await _until(Phase.NIP, 175)
	var wall := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(14, 4, 0.08)
	shape.shape = box
	wall.add_child(shape)
	wall.position = actor.position.lerp(game.player.position, 0.5)
	game.add_child(wall)
	await physics_frame
	await _until(Phase.RECOVER, 55)
	_check(actor.phase == Phase.RECOVER and actor.position.z < wall.position.z
			and not actor._nip.struck and game.drowsiness == 0, "thin cover stops a Hard nip")


func _timing(mode: int) -> void:
	await _start(mode)
	_check(await _until(Phase.BRAKE, 130) >= 0, "mode %d brakes within the first pass" % mode)
	var mark: Vector3 = game.player.position
	var aim := (mark - actor.position).slide(Vector3.UP).normalized()
	game.player.position.x += 2.6
	var wait := await _until(Phase.NIP, 58)
	var ticks := ceili([0.72, 0.54, 0.40][mode] / TICK)
	_check(wait in [ticks, ticks + 1], "mode %d warning lasts %d ticks" % [mode, wait])
	var start := actor.position
	await _step(3)
	var speed := start.distance_to(actor.position) / (3.0 * TICK)
	_check(absf(speed - [11.0, 14.0, 17.0][mode]) < 0.1, "mode %d pass at %.1f m/s" % [mode, speed])
	await _until(Phase.RECOVER, 65)
	_check(actor._nip.direction.slide(Vector3.UP).normalized().dot(aim) > 0.999
			and actor.position.z > mark.z and not actor._nip.struck and game.drowsiness == 0,
			"moving at the start of the brake escapes the locked pass")
	await _start(mode)
	await _until(Phase.NIP, 190)
	actor.soak(4 + mode * 2)
	_check(not actor.sleeping and actor._nip.visible, "mode %d survives one below threshold" % mode)
	actor.soak(1)
	_check(actor.sleeping and not actor.splashable() and not actor.sand.visible
			and actor.collision_layer == 0, "soaking during the nip cancels contact")
	await _step(65)
	_check(game.drowsiness == 0 and actor._look._pool.visible and absf(actor.position.y - 0.25) < 0.01
			and game.objective.results().kills == 1, "settle once on the floor without landing damage")


func _run() -> void:
	await _wings()
	await _cover()
	for mode in 3:
		await _timing(mode)
	game.free()
	print("Mogge %d/%d" % [checks - failures, checks])
	quit(1 if failures else 0)
