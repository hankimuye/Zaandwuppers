extends "guard_trial.gd"
## Staged at the lock. Separate the alarm from the movement and from the two contacts.
const Trial := preload("res://mogge_trial.tscn")
const Guard := preload("res://campaign/mogge.gd")
var gnat: Guard
var sentry: Guard.Watch.Sentry


func _place() -> void:
	await _load_trial(Trial, 1)
	game.guards[0].soak(7)
	gnat = game.guards[1]
	sentry = game.guards[2]
	game.player.position = Vector3(0, 0.01, -1.7)
	await _step(94)


func _alarm() -> void:
	await _place()
	_check(gnat.phase == Guard.Phase.PATROL and sentry.alarm_left == 0, "outside both patrol ranges")
	sentry.soak(5)
	await _step(18)
	_check(gnat.phase == Guard.Phase.SKIM and gnat.alarm_left > 0 and sentry.sleeping,
			"even a final hit on the Korrel can send its partner")
	await _place()
	var wall := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(0.1, 4, 6)
	shape.shape = box
	wall.add_child(shape)
	wall.position = Vector3(0, 2, -12)
	game.add_child(wall)
	await physics_frame
	sentry.soak(1)
	_check(gnat.alarm_left == 0, "cover blocks the call to the Mogge")
	gnat.soak(1)
	_check(gnat.alarm_left > 0 and sentry.alarm_left == 0, "cover blocks the call to the Korrel")


func _precision() -> void:
	await _place()
	for shot in 4:
		if shot > 0:
			await _step(12)
		_shoot(gnat.head_center())
	_check(gnat.sleeping and game.pistol.water == 8 and sentry.winding_up,
			"four quick headshots stop the first nip while the thrower prepares")
	await _step(135)
	_check(game.drowsiness == 12, "soaking the Mogge leaves the Korrel's throw live")


func _dodge(left_ticks: int, reverse: bool, expected: int) -> void:
	await _place()
	var aim: Vector3 = gnat.head_center() - game.eyes.global_position
	game.player.rotation.y = atan2(-aim.x, -aim.z)
	game.eyes.rotation.x = asin(aim.normalized().y)
	_shoot(gnat.head_center())
	var origin := sentry.position
	var overlap := 0
	var moved := 0.0
	for i in 120:
		await _step()
		moved = maxf(moved, sentry.position.distance_to(origin))
		if gnat.winding_up:
			break
		if sentry.winding_up and gnat.position.distance_to(game.player.position + Vector3.UP) < 4.2:
			overlap += 1
	_check(gnat.winding_up and overlap > 0 and sentry.winding_up
			and moved > 1.0, "Korrel runs and winds up while the Mogge crosses")
	var sight: Vector3 = (sentry.position - game.player.position).slide(Vector3.UP)
	var other: Vector3 = (gnat.position - game.player.position).slide(Vector3.UP)
	var angle := rad_to_deg(sight.angle_to(other))
	print("Move %.2f m, separation %.1f degrees, crossing %d ticks" % [moved, angle, overlap])
	_check(sight.x < 0 and other.x > 0 and angle > 25, "attacks from opposite sides of the lane")
	await _step(10)
	game._held[&"move_left"] = true
	await _step(left_ticks)
	game._held.erase(&"move_left")
	await _step(60 - left_ticks)
	if reverse:
		game._held[&"move_right"] = true
		await _step(20)
		game._held.erase(&"move_right")
	# Compare both initial attacks exactly two seconds after the wings lift.
	await _step(30 if reverse else 50)
	print("Walk left ", left_ticks, " ticks, reverse ", reverse, " drowsy ", game.drowsiness)
	_check(not gnat._nip.struck and game.drowsiness == expected, "avoid the nip, expect %d from sand" % expected)
	if reverse:
		await _step(30)
		_check(gnat._nip.struck and game.drowsiness == 16,
				"stop after the reversal and the next nip can still catch you")


func _run() -> void:
	await _alarm()
	await _precision()
	await _dodge(18, false, 12)
	await _dodge(18, true, 0)
	await _dodge(46, false, 0)
	game.free()
	print("Mogge pair %d/%d" % [checks - failures, checks])
	quit(1 if failures else 0)
