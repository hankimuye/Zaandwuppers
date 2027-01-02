extends "dm_arena.gd"
## Sample the floor across all elevations, then cross the submerged route using
## the match motor. Air, bonus collection and the exit all use the same life.
const Basin := preload("res://deathmatch/ommelebommelestien.gd")
const Match := preload("res://deathmatch/battle.gd")
const Fighter := preload("res://deathmatch/fighter.gd")
var battle: Match
var actor: Fighter


func _run() -> void:
	var stations: Array[Vector3] = []
	for automatic in [false, true]:
		var arena := Basin.new()
		arena.variant = 6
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
		_check(area > 2150, "%.2f m² connected above-water floor" % area)
		for start in arena.starts:
			var ahead := Vector3.FORWARD.rotated(Vector3.UP, arena.spawn_yaw(start))
			var ray := PhysicsRayQueryParameters3D.create(start + Gun.EYE, start + Gun.EYE + ahead * 2.5, STATIC_MASK)
			_check(reached.has(_cell(start)) and _has_screen(arena, start)
					and arena.get_world_3d().direct_space_state.intersect_ray(ray).is_empty(),
					"connected start with a clear view at " + str(start))
		for slot in [2, 3, 4, 5, 6]:
			_check(reached.has(_cell(arena.pickups[slot])), "reachable weapon " + str(slot))
		for point in [Vector3(-13, 0, 0), Vector3(38, 0, 0), arena.bonuses[Match.POWER_ID]]:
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
			await _cross_tunnel(actor, [Vector3(35.5, 0, -29), Vector3(35.5, -4, -13),
					Vector3(40.5, -4, -13), Vector3(40.5, -4, 0), Vector3(35.5, -4, 0),
					Vector3(35.5, 0, 29)])
			await _leap()
			_hulls(arena)
			await _swim_under_kotters()
		await _dive()
		battle.free()
		arena.free()
	print("Ommelebommelestien failures: ", failures)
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
	actor.spawn(Vector3(-5.8, -2.22, 0), 1, battle.tick)
	actor.gun.water = 0
	await _move(Vector2.ZERO, 69, Fighter.CROUCH)
	_check(actor.underwater and actor.position.y < -5.5, "dive beside the stone")
	await _move(Vector2.RIGHT, 130)
	_check(actor.shield == 2 and actor.position.x > 5 and actor.gun.water == 24,
			"swim under the stone and take the shell " + str(actor.position))
	await _move(Vector2.ZERO, 75, Fighter.RISE)
	_check(actor.swimming and not actor.underwater and actor.shield == 2 and actor.air > 2,
			"come up on the other side " + str(actor.position))
	for side in [-1, 1]:
		for x in Basin.SLIPS:
			actor.spawn(Vector3(x, -2.22, 19.6*side), 1, battle.tick)
			await _move(Vector2.DOWN*side, 86)
			_check(not actor.swimming and actor.position.y > -0.06 and side*actor.position.z > 25,
					"climb out at " + str(actor.position))


func _leap() -> void:
	actor.spawn(Vector3(0, 0.01, 6), 1, battle.tick)
	await _move(Vector2.UP, 17)
	battle.action(1, actor.life, battle.tick, 1, Fighter.JUMP, Vector2.ZERO)
	await _move(Vector2.UP, 48)
	_check(actor.position.y > 0.08 and actor.is_on_floor(), "land on the crown " + str(actor.position))
	battle.action(1, actor.life, battle.tick, 2, Fighter.JUMP, Vector2.ZERO)
	await _move(Vector2.UP, 50)
	_check(actor.gun.slot == 6 and not actor.swimming, "reach the launcher after jumping " + str(actor.position))


func _swim_under_kotters() -> void:
	for s: int in [-1, 1]:
		var x := 22.5 if s > 0 else -27.0
		actor.spawn(Vector3(x, -2.22, -4.5*s), 1, battle.tick)
		await _move(Vector2.ZERO, 64, Fighter.CROUCH)
		await _move(Vector2.UP*s, 90)
		_check(actor.underwater and -actor.position.z*s > 11, "dive under kotter at x=%s" % x)
		await _move(Vector2.ZERO, 68, Fighter.RISE)
		_check(actor.swimming and not actor.underwater and actor.air > 0, "surface beyond the keel")


func _hulls(arena: Basin) -> void:
	_check_kotter(arena._quarter.get_node("UK45"))
	_check_kotter(arena._quarter.get_node("UK46"))
	var space := arena.get_world_3d().direct_space_state
	for x in [-27, 22.5]:
		for z in [-8, 8]:
			var ray := PhysicsRayQueryParameters3D.create(Vector3(x, -0.65, z-3), Vector3(x, -0.65, z+3), 1)
			_check(not space.intersect_ray(ray).is_empty(), "hull is cover at %s %s" % [x, z])
			ray.from.y = -3
			ray.to.y = -3
			_check(space.intersect_ray(ray).is_empty(), "swim under the hull at %s %s" % [x, z])
