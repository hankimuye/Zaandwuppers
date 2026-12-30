extends "guard_trial.gd"
## Staged Jolt checks for sight, commitment, armour recovery and the paired patrol.
const Trial := preload("res://inkel_trial.tscn")
const Bearer := preload("res://campaign/inkel.gd")
const Phase := Bearer.Phase
const Zone := Bearer.Zones.Zone
var actor: Bearer


func _start(mode := 1) -> void:
	await _load_trial(Trial, mode)
	actor = game.guards[0]


func _wall(at: Vector3, size: Vector3) -> void:
	var wall := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	wall.add_child(shape)
	wall.position = at
	game.add_child(wall)
	await physics_frame


func _opening(mode: int) -> void:
	await _start(mode)
	var initial := actor.position
	var leg := actor._look._feet[0].transform
	await _step(19)
	_check(actor.position.distance_to(initial) > 0.6 and actor.position.x > 0.2
			and leg != actor._look._feet[0].transform, "mode %d scuttles across the approach" % mode)
	_check(await _until(Phase.BRACE, 65) >= 0, "mode %d braces in range" % mode)
	var origin := actor.position
	var target: Vector3 = game.player.position
	var heading := origin.direction_to(target).slide(Vector3.UP).normalized()
	game.player.position.x += 3.8
	var wait := await _until(Phase.BASH, 64)
	var expected := ceili([0.85, 0.65, 0.48][mode] / TICK)
	_check(wait in [expected, expected + 1] and actor._shove.direction.dot(heading) > 0.999,
			"mode %d fixes the line for %d warning ticks" % [mode, wait])
	var ticks := await _until(Phase.REST, 70)
	_check(ticks > 0 and not actor._shove.struck and game.drowsiness == 0
			and actor.position.distance_to(target) < 0.70, "mode %d cannot steer to the dodge" % mode)
	await _step(14)
	var front := actor.to_global(Vector3(0, 1.61, 4))
	_check(actor._opening > 0.99 and _trace(front, actor.head_center()) == Zone.HEAD,
			"mode %d a miss exposes the head even from the front" % mode)
	var down := actor._look.shield_pose()
	game._pause(true)
	await _step(12)
	_check(actor._look.shield_pose() == down and actor._opening > 0.99, "paused shell stays down")
	game._pause(false)
	await _step(ceili([1.32, 1.08, 0.72][mode] / TICK) - 4)
	_check(actor._opening > 0.99, "mode %d keeps the opening until recovery" % mode)
	_check(await _until(Phase.PATROL, 30) >= 0 and actor._opening == 0.0, "mode %d raises again" % mode)
	await _step(1)
	front = actor.to_global(Vector3(0, 1.61, 4))
	_check(_trace(front, actor.head_center()) == Zone.SHELL, "raised shield blocks the new heading")
	actor.soak([9, 12, 15][mode] - 1)
	_check(not actor.sleeping, "mode %d one below the threshold" % mode)
	actor.soak(1)
	await _step(36)
	_check(actor.sleeping and not actor.splashable() and actor.collision_layer == 0
			and actor._look._pool.visible and game.objective.results().kills == 1,
			"mode %d sleep clears both layers and counts once" % mode)


func _contact() -> void:
	await _start()
	await _until(Phase.BRACE, 80)
	await _step(24)
	var pose := actor._look.shield_pose()
	_check(actor._warn > 0.9 and actor.winding_up, "full warning before the rush")
	game._pause(true)
	await _step(20)
	_check(actor.phase == Phase.BRACE and pose == actor._look.shield_pose(), "pause freezes the warning")
	game._pause(false)
	await _until(Phase.BASH, 30)
	var start := actor.position
	game._pause(true)
	await _step(22)
	_check(actor.position == start and actor.sand.visible, "pause freezes the bash")
	game._pause(false)
	await _until(Phase.REST, 66)
	await _step(17)
	_check(actor._shove.struck and game.drowsiness == 26 and actor._opening == 0,
			"holding still takes one hit and leaves the shell up")
	game.shield = 1
	await _until(Phase.BASH, 145)
	await _until(Phase.REST, 66)
	_check(actor._shove.struck and game.shield == 0 and game.drowsiness == 26,
			"next bash consumes one shield charge")


func _interrupt() -> void:
	await _start(2)
	await _until(Phase.BASH, 120)
	var start := actor.position
	await _wall(start.lerp(game.player.position, 0.5), Vector3(12, 4, 0.10))
	await _until(Phase.REST, 62)
	_check(game.drowsiness == 0 and actor.position.z < game.player.position.z - 1,
			"thin cover stops a committed Hard rush")
	await _start()
	await _until(Phase.BASH, 120)
	actor.soak(12)
	start = actor.position
	await _step(42)
	_check(actor.sleeping and not actor.sand.visible and actor.position == start
			and game.drowsiness == 0, "sleep cancels contact during travel")


func _pair() -> void:
	await _start()
	var mate: Bearer = game.guards[1]
	var sentry: Bearer.Watch.Sentry = game.guards[2]
	_shoot(actor.shell_center())
	await _step(10)
	_check(actor.alarm_left > 0 and mate.alarm_left == 0 and sentry.alarm_left == 0,
			"first deflection does not call the outer court")
	actor.soak(12)
	game.player.position = Vector3(0, 0.01, 0)
	await _step(24)
	_check(mate.phase == Phase.PATROL and sentry.alarm_left == 0, "pair patrols outside sight range")
	sentry.soak(1)
	await _step(18)
	_check(mate.alarm_left > 0 and mate.phase == Phase.PRESS,
			"hit on the Korrel brings its partner from outside normal range")
	var start := sentry.position
	mate.deflect()
	await _step(15)
	_check(sentry.alarm_left > 0 and sentry.position.distance_to(start) > 0.75,
			"shell impact calls a moving partner")
	var target: Vector3 = game.player.position
	var angle := rad_to_deg((mate.position - target).angle_to(sentry.position - target))
	print("Pair separation ", angle)
	_check(angle > 18 and mate.position.x > 0 and sentry.position.x < 0,
			"the bearer takes the opposite side to its partner")
	await _start()
	mate = game.guards[1]
	sentry = game.guards[2]
	await _wall(Vector3(-2, 1, -14), Vector3(0.1, 4, 11))
	sentry.soak(1)
	_check(mate.alarm_left == 0, "a wall blocks the call to the bearer")
	mate.deflect()
	_check(sentry.alarm_left == 0, "a wall blocks the call to the Korrel")


func _run() -> void:
	for mode in 3:
		await _opening(mode)
	await _contact()
	await _interrupt()
	await _pair()
	print("Inkel behaviour %d/%d" % [checks - failures, checks])
	quit(1 if failures else 0)
