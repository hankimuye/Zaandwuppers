extends "dm_arena.gd"
## Sample the floor across all elevations, then cross the submerged route using
## the match motor. Air, bonus collection and the exit all use the same life.
const Basin := preload("res://deathmatch/havenkom.gd")
const Match := preload("res://deathmatch/battle.gd")
const Fighter := preload("res://deathmatch/fighter.gd")
var battle: Match
var actor: Fighter


func _run() -> void:
	var stations: Array[Vector3] = []
	for automatic in [false, true]:
		var arena := Basin.new()
		arena.variant = 4
		arena.auto_recharge = automatic
		root.add_child(arena)
		battle = Match.new()
		battle.arena = arena
		battle.epoch = 1
		root.add_child(battle)
		battle.join(1, "Marit", 1)
		actor = battle.fighters[1]
		actor.spawn(arena.starts[0], 1, 0)
		await _ticks(2)
		var reached := _walking_surface(actor)
		var dry := reached.values().filter(func(at: Vector3): return at.y > -0.01)
		var area := dry.size() * CELL * CELL
		_check(area > 2500, "%.2f m² connected above-water floor" % area)
		for start in arena.starts:
			var ahead := Vector3.FORWARD.rotated(Vector3.UP, arena.spawn_yaw(start))
			var ray := PhysicsRayQueryParameters3D.create(start + Gun.EYE, start + Gun.EYE + ahead * 2.5, STATIC_MASK)
			_check(reached.has(_cell(start)) and _has_screen(arena, start)
					and arena.get_world_3d().direct_space_state.intersect_ray(ray).is_empty(),
					"connected start with a clear view at " + str(start))
		for slot in [2, 3, 4, 5, 6]:
			_check(reached.has(_cell(arena.pickups[slot])), "reachable weapon " + str(slot))
		for point in [Vector3(-6, 0, -12), Vector3(9, 5, -12), arena.bonuses[Match.POWER_ID]]:
			_check(reached.has(_cell(point)), "dry crossing at " + str(point))
		_check(actor.water_at(arena.bonuses[Match.SHIELD_ID] + Gun.EYE) != null, "shield requires diving")
		if automatic:
			_check(arena.drops == stations and arena.vats.is_empty(), "drops substitute for all barrels")
			for at in arena.drops:
				_check(reached.has(_cell(at)), "walk over drop at " + str(at))
		else:
			_check(arena.vats.size() == 6 and arena.drops.is_empty(), "six refill stations")
			for vat in arena.vats:
				stations.append(vat.position)
				_check(_refill(actor, vat, reached), "dip and fill at " + str(vat.position))
			await _climb(arena)
			await _cross_tunnel(actor, [Vector3(-30, 0, 5), Vector3(-30, -4, -11.5),
					Vector3(-18, -4, -11.5), Vector3(-18, -4, -15.5), Vector3(0, -4, -15.5),
					Vector3(0, -4, -9.5), Vector3(18, -4, -9.5), Vector3(18, -4, -11.5),
					Vector3(30, -4, -11.5), Vector3(30, 0, 5)])
		await _dive()
		battle.free()
		arena.free()
	print("Havenkom failures: ", failures)
	quit(1 if failures else 0)


func _move(axis: Vector2, ticks: int, flags := Fighter.RUN) -> void:
	for i in ticks:
		await physics_frame
		actor.axis = axis
		actor.flags = flags
		actor.seen = battle.tick
		battle.step(1.0/60)


func _climb(arena: Basin) -> void:
	for i in range(0, arena.stairs.size(), 2):
		var foot := arena.stairs[i]
		var crest := arena.stairs[i+1]
		var path := (crest - foot) * Vector3(1, 0, 1)
		var axis := path.normalized()
		actor.spawn(foot - axis * 0.6 + Vector3.UP * 0.01, 1, battle.tick)
		var ticks := 170 if foot.y < 0 else ceili((path.length()+3.0)*60/Fighter.RUN_SPEED)
		await _move(Vector2(axis.x, axis.z), ticks)
		_check(actor.position.y > crest.y - 0.05 and (actor.position - crest).dot(axis) > 0
				and not actor.swimming, "exit ramp or climb from " + str(foot))


func _dive() -> void:
	actor.spawn(Vector3(8, 0.01, -2.5), 1, battle.tick)
	actor.gun.water = 0
	await _move(Vector2.DOWN, 52)
	await _move(Vector2.ZERO, 74, Fighter.CROUCH)
	_check(actor.underwater and actor.position.y < -5.8 and actor.gun.water > 0,
			"dive to the bottom and recharge")
	await _move(Vector2.UP, 76)
	await _move(Vector2.LEFT, 174)
	_check(actor.shield == 2 and actor.position.x < -6 and actor.underwater,
			"swim through the hidden passage and collect the shield")
	await _move(Vector2.DOWN, 70)
	await _move(Vector2.ZERO, 76, Fighter.RISE)
	_check(actor.position.z > 0 and not actor.underwater and actor.swimming
			and actor.shield == 2 and actor.air > 2, "surface at opposite opening with air to spare")
