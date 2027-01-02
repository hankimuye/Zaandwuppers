extends "dm_arena.gd"
## Verify the playable streets, slopes and quays in both recharge modes.
const Match := preload("res://deathmatch/battle.gd")
const Fighter := preload("res://deathmatch/fighter.gd")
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
			player.bind_water(arena)
			if layout == 3:
				await _rope_store(player, arena, reached)
				_quay(arena, reached)
				player.collision_layer = 0
				await _swim(arena)
			else:
				await _cross_tunnel(player, [
						Vector3(-10, 0, -13), Vector3(-10, -4, 2.7), Vector3(0, -4, 2.7),
						Vector3(0, -4, -2.7), Vector3(9.5, -4, -2.7), Vector3(9.5, 0, 13)])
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
		var ticks := ceili((foot.distance_to(crest)+2.5)*60/Fighter.RUN_SPEED)
		for tick in ticks:
			await physics_frame
			player.seen = tick
			player.walk(1.0/60, tick)
		_check(player.position.y > crest.y - 0.05 and (player.position - crest).dot(aim) > 0,
				"run to landing above " + str(foot))


func _rope_store(player: CharacterBody3D, arena: Urk, reached: Dictionary) -> void:
	var space := arena.get_world_3d().direct_space_state
	for x in [-7, -2, 2, 7]:
		var crossing := Vector3(x, -4, -9)
		var ray := PhysicsRayQueryParameters3D.create(crossing + Gun.EYE + Vector3.FORWARD*5,
				crossing + Gun.EYE + Vector3.BACK*5, STATIC_MASK)
		_check(reached.has(_cell(crossing)) and space.intersect_ray(ray).is_empty(),
				"open aisle in rope store at " + str(crossing))
	for z in [-9, -4, -14]:
		var shot := PhysicsRayQueryParameters3D.create(Vector3(-10, -4, z) + Gun.EYE,
				Vector3(10, -4, z) + Gun.EYE, STATIC_MASK)
		_check(space.intersect_ray(shot).is_empty() == (z != -9), "cover through store at z=%s" % z)
	var green := Vector3(-24, 0, -21)
	var green_bend := Vector3(-24, -4, -4)
	var red_bend := Vector3(25, -4, -14)
	var red := Vector3(25, 0, 3.5)
	await _cross_tunnel(player,
			[green, green_bend, Vector3(-7, -4, -4), Vector3(-7, -4, -14), red_bend, red],
			[red, red_bend, Vector3(7, -4, -14), Vector3(7, -4, -4), green_bend, green])


func _quay(arena: Urk, reached: Dictionary) -> void:
	_check_kotter(arena._quarter.get_node("UK46"))
	var space := arena.get_world_3d().direct_space_state
	for side in [-1, 1]:
		_check(reached.has(_cell(Vector3(34 * side, 0, 15))), "outer pier open")
		var at := Vector3(8 * side, 1.6, 8)
		var ray := PhysicsRayQueryParameters3D.create(at, at + Vector3.BACK * 14, STATIC_MASK)
		_check(space.intersect_ray(ray).is_empty(), "open gap to the water")
		ray.collision_mask = Gun.SOLIDS
		_check(space.intersect_ray(ray).is_empty(), "shots cross the slip")
	_check(reached.has(_cell(arena.bonuses[Match.POWER_ID])), "double damage on the outer pontoon")
	_check(not reached.has(_cell(arena.bonuses[Match.SHIELD_ID])), "under-pier shield requires swimming")
	var hull := PhysicsRayQueryParameters3D.create(Vector3(-17, -0.65, 12), Vector3(-17, -0.65, 18), 1)
	_check(space.intersect_ray(hull).get("collider") == arena.get_node("Botter"), "moored hull is cover")
	hull.from.y = -2.7
	hull.to.y = -2.7
	_check(space.intersect_ray(hull).is_empty(), "space under the keel")


func _move(round_state: Match, axis: Vector2, ticks: int, flags := Fighter.RUN) -> void:
	for i in ticks:
		await physics_frame
		var actor := round_state.fighters[1]
		round_state.move_input(1, actor.life, round_state.tick, axis, Vector2.ZERO, flags)
		round_state.step(1.0/60)


func _swim(arena: Urk) -> void:
	var battle := Match.new()
	battle.epoch = 1
	battle.arena = arena
	root.add_child(battle)
	battle.join(1, "Klaas", 0)
	var actor := battle.fighters[1]
	# Walk off the north quay, dive beneath the central rocket pier,
	# collect the shield and surface on the opposite side in one life.
	actor.spawn(Vector3(-8.4, 0.01, 9.0), 1, 0)
	actor.gun.water = 0
	await _move(battle, Vector2.DOWN, 53)
	await _move(battle, Vector2.ZERO, 73, Fighter.CROUCH)
	_check(actor.underwater and actor.position.y < -5.3, "enter below the mooring at " + str(actor.position))
	await _move(battle, Vector2.RIGHT, 180)
	_check(actor.shield == 2 and actor.gun.water == 24 and actor.position.x > 6,
			"swim through the shield and refill at " + str(actor.position))
	await _move(battle, Vector2.ZERO, 63, Fighter.RISE)
	_check(actor.position.x > 6 and actor.life == 1 and actor.swimming and not actor.underwater and actor.air > 0,
			"surface in the other slip at " + str(actor.position))
	for side in [-1, 1]:
		for north in [true, false]:
			var x: float = side * (25.8 if north else 6.1)
			actor.spawn(Vector3(x, -2.22, 15.4 if north else 14.6), 1, battle.tick)
			await _move(battle, Vector2.UP if north else Vector2.DOWN, 86)
			_check(not actor.swimming and actor.position.y > -0.06 and
					(actor.position.z < 10 if north else actor.position.z > 20),
					"slipway to dry land at " + str(actor.position))
	battle.free()
