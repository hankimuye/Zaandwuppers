extends "dm_arena.gd"
## Verify the playable streets, slopes and quays in both recharge modes.
const Urk := preload("res://deathmatch/urk_arena.gd")


func _run() -> void:
	var player: CharacterBody3D = preload("res://deathmatch/fighter.tscn").instantiate()
	root.add_child(player)
	for layout in [2, 3]:
		var stations: Array[Vector3] = []
		for automatic in [false, true]:
			var arena := Urk.new()
			arena.variant = layout
			arena.auto_recharge = automatic
			root.add_child(arena)
			player.spawn(arena.starts[0], 1, 0)
			await _ticks(2)
			var reached := _walking_surface(player)
			var area := reached.size() * CELL * CELL
			_check(area > 2400 if layout == 3 else area > 670 and area < 1200,
					"%s %.2f m² connected standing area" % [arena.level_id, area])
			_check(arena.starts.size() == 12, "twelve starts")
			for start in arena.starts:
				var clear := reached.has(_cell(start)) and _has_screen(arena, start)
				for other in arena.starts:
					if start != other and start.distance_to(other) < 3.0:
						clear = false
				var ahead := Vector3.FORWARD.rotated(Vector3.UP, arena.spawn_yaw(start))
				var ray := PhysicsRayQueryParameters3D.create(start + Gun.EYE,
						start + Gun.EYE + ahead * 2.5, STATIC_MASK)
				_check(clear and arena.get_world_3d().direct_space_state.intersect_ray(ray).is_empty(),
						"connected, facing out at " + str(start))
			for slot in [2, 3, 4, 5, 6]:
				_check(reached.has(_cell(arena.pickups[slot])), "reachable weapon " + str(slot))
			if automatic:
				_check(arena.vats.is_empty() and arena.drops == stations, "drops replace barrels")
				for at in arena.drops:
					_check(reached.has(_cell(at)), "walk over drop at " + str(at))
			else:
				_check(arena.drops.is_empty() and arena.vats.size() >= 4, "manual charge barrels")
				for vat in arena.vats:
					stations.append(vat.position)
					_check(_refill(player, vat, reached), "dip and fill at " + str(vat.position))
				await _climb(player, arena)
			if layout == 3:
				_quay(arena, reached)
			arena.free()
	print("Urk arena failures: ", failures)
	quit(1 if failures else 0)


func _climb(player: CharacterBody3D, arena: Urk) -> void:
	for i in range(0, arena.stairs.size(), 2):
		var foot := arena.stairs[i]
		var crest := arena.stairs[i+1]
		var aim := ((crest - foot) * Vector3(1, 0, 1)).normalized()
		player.spawn(foot - aim * 0.6 + Vector3.UP * 0.01, 1, 0)
		player.axis = Vector2(aim.x, aim.z)
		player.flags = player.RUN
		for tick in 87:
			await physics_frame
			player.seen = tick
			player.walk(1.0/60, tick)
		_check(player.position.y > crest.y - 0.05 and (player.position - crest).dot(aim) > 0,
				"run to landing above " + str(foot))


func _quay(arena: Urk, reached: Dictionary) -> void:
	var space := arena.get_world_3d().direct_space_state
	for side in [-1, 1]:
		_check(reached.has(_cell(Vector3(34 * side, 0, 15))), "outer pier open")
		var at := Vector3(8 * side, 1.6, 8)
		var ray := PhysicsRayQueryParameters3D.create(at, at + Vector3.BACK * 14, STATIC_MASK)
		_check(not space.intersect_ray(ray).is_empty(), "movement stops at water's edge")
		ray.collision_mask = Gun.SOLIDS
		_check(space.intersect_ray(ray).is_empty(), "shots cross the slip")
