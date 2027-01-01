extends "guard_trial.gd"
## Same corner, three bridge choices. A hidden player must never steer the chase.
const Trial := preload("res://sun_gate_trial.tscn")


func _run() -> void:
	var distances := PackedFloat32Array()
	for mode in 3:
		await _load_trial(Trial, mode)
		var guard = game.guards[0]
		guard.position = Vector3(0, 0, 39)
		game.player.position = Vector3(0, 0.01, 45)
		await physics_frame
		_check(guard._look.scale.is_equal_approx(Vector3.ONE * 0.80)
				and guard._zones.scale.is_equal_approx(guard._look.scale)
				and is_equal_approx(guard._shape.radius, 0.448)
				and is_equal_approx(guard._shape.height, 1.216), "smaller Korrel and capsule")
		var at: Vector3 = guard.global_position
		_check(_trace(at + Vector3(0, 0.85, 1.5), at + Vector3(0, 0.85, -1.5)) == 1
				and _trace(at + Vector3(0, 1.25, 1.5), at + Vector3(0, 1.25, -1.5)) == -1,
				"eyes can be hit and a shot above the smaller head misses")
		for i in 5:
			guard.advance(TICK, game.player)
		var seen: Vector3 = game.player.position
		_check(guard.hunt.last_seen == seen and guard.hunt.remaining > 0.0, "direct sighting")
		game.player.position = Vector3(17, 0.01, 46)
		await physics_frame
		var start: Vector3 = guard.position
		var blind_shot := false
		for i in 510:
			guard.advance(TICK, game.player)
			blind_shot = blind_shot or guard.sand.visible
			if i == 29:
				distances.append(start.distance_to(seen) - guard.position.distance_to(seen))
			if i == 119 or i == 299 or i == 509:
				var fresh: bool = guard.hunt.remaining > 0.0
				_check(guard.hunt.active() and fresh == ((i + 1) * TICK < [1.4, 4.0, 8.0][mode]),
						"contact persists beyond report timer at tick %d on difficulty %d" % [i + 1, mode])
		_check(guard.hunt.last_seen == seen and not blind_shot,
				"neither follow through the wall nor throw blind")
		var travel := 0.0
		for i in 210:
			var last: Vector3 = guard.position
			guard.advance(TICK, game.player)
			travel += guard.position.distance_to(last)
		_check(travel > 2.0 and guard.hunt.committed and guard.hunt.last_seen == seen
				and not guard.sand.visible, "keeps searching after twelve seconds behind cover")
		game.player.position = Vector3(0, 0.01, 28)
		await physics_frame
		for i in 30:
			guard.advance(TICK, game.player)
		_check(guard.hunt.remaining > 0.0 and guard.hunt.last_seen == game.player.position,
				"reacquires a distant player across open ground")
		guard.soak(100)
		_check(guard.sleeping and not guard.hunt.active(), "sleep ends the hunt")
	_check(distances[0] > 0.9 and distances[1] > distances[0] + 0.7
			and distances[2] > distances[1] + 0.8, "closing distances in half a second %s" % [distances])
	await _calls()
	print("Pursuit ", checks, " checks, ", failures, " failures")
	quit(1 if failures else 0)


func _calls() -> void:
	await _load_trial(Trial, 1)
	var caller = game.guards[0]
	var helper = game.guards[1]
	var outside = game.guards[2]
	var screened = game.guards[3]
	caller.position = Vector3(-3, 0, 39.5)
	helper.position = Vector3(0, 0, 33)
	outside.position = Vector3(0, 0, 25)
	screened.position = Vector3(-11, 0, 39.5)
	game.player.position = Vector3(-2, 0.01, 46)
	await physics_frame
	caller.advance(TICK, game.player)
	_check(caller.hunt.committed and helper.hunt.active() and not helper.hunt.committed
			and helper.hunt.last_seen == game.player.position, "first sight alone recruits a neighbour")
	_check(not outside.hunt.active() and helper.position.distance_to(outside.position) < 10.0,
			"a neighbour does not relay a report")
	_check(not screened.hunt.active(), "a nearby guard behind masonry hears no call")
	helper.hunt.advance(10.0)
	_check(not helper.hunt.active(), "an unconfirmed report can expire")
	await _load_trial(Trial, 1)
	caller = game.guards[0]
	game.player.position = Vector3(0, 0.01, 43)
	await physics_frame
	game.watch.jet(game.eyes.global_position, caller.splash_center() + Vector3.RIGHT)
	_check(caller.alarm_left > 0.0 and not caller.hunt.committed, "a near miss gives a short alarm")
	_shoot(caller.splash_center())
	_check(caller.hunt.committed and caller.hunt.last_seen == game.player.position,
			"a direct pistol hit commits the guard before its next sight check")
