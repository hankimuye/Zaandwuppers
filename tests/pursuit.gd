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
				var active: bool = guard.hunt.remaining > 0.0
				_check(active == ((i + 1) * TICK < [1.4, 4.0, 8.0][mode]),
						"search duration at tick %d on difficulty %d" % [i + 1, mode])
		_check(guard.hunt.last_seen == seen and not blind_shot,
				"neither follow through the wall nor throw blind")
	_check(distances[0] > 0.9 and distances[1] > distances[0] + 0.7
			and distances[2] > distances[1] + 0.8, "closing distances in half a second %s" % [distances])
	print("Pursuit ", checks, " checks, ", failures, " failures")
	quit(1 if failures else 0)
