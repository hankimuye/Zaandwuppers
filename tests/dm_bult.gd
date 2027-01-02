extends "dm_arena.gd"
## Check the four main storeys, both roof approaches and the crawl-only shield.
const Hill := preload("res://deathmatch/de_bult.gd")
const Match := preload("res://deathmatch/battle.gd")
const Fighter := preload("res://deathmatch/fighter.gd")
var battle: Match
var actor: Fighter


func _run() -> void:
	var stations: Array[Vector3] = []
	for automatic in [false, true]:
		var arena := Hill.new()
		arena.variant = 5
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
		var area := reached.size() * CELL * CELL
		_check(area > 2150, "%.2f m² connected standing area" % area)
		_check(arena.starts.size() == 12, "twelve starts")
		for start in arena.starts:
			var clear := true
			for other in arena.starts:
				if start != other and start.distance_to(other) < 3.0:
					clear = false
			var ahead := Vector3.FORWARD.rotated(Vector3.UP, arena.spawn_yaw(start))
			var ray := PhysicsRayQueryParameters3D.create(start + Gun.EYE, start + Gun.EYE + ahead * 2.5, STATIC_MASK)
			_check(clear and reached.has(_cell(start)) and _has_screen(arena, start)
					and arena.get_world_3d().direct_space_state.intersect_ray(ray).is_empty(),
					"connected start with a clear view at " + str(start))
		for slot in [2, 3, 4, 5, 6]:
			_check(reached.has(_cell(arena.pickups[slot])), "reachable weapon " + str(slot))
		for point in [Vector3.ZERO, Vector3(1, 4, 0), Vector3(1, 7, 0), Vector3(-13, 4, -5),
				Vector3(-13, 0, -5), Vector3(0, -4, -4), Vector3(0, -4, 4),
				arena.bonuses[Match.POWER_ID]]:
			_check(reached.has(_cell(point)), "crossing at " + str(point))
		_check(not reached.has(_cell(arena.bonuses[Match.SHIELD_ID])), "shield requires crawling")
		if automatic:
			_check(arena.drops == stations and arena.vats.is_empty(), "drops substitute for all barrels")
			for at in arena.drops:
				_check(reached.has(_cell(at)), "walk over drop at " + str(at))
		else:
			_check(arena.vats.size() == 5 and arena.drops.is_empty(), "five refill stations")
			for vat in arena.vats:
				stations.append(vat.position)
				_check(_refill(actor, vat, reached), "dip and fill at " + str(vat.position))
			await _climb(arena)
		_check_cover(arena)
		await _cross_hill()
		await _crawl()
		battle.free()
		arena.free()
	print("De Bult failures: ", failures)
	quit(1 if failures else 0)


func _move(axis: Vector2, ticks: int, flags := Fighter.RUN) -> void:
	for i in ticks:
		await physics_frame
		actor.axis = axis
		actor.flags = flags
		actor.seen = battle.tick
		battle.step(1.0/60)


func _climb(arena: Hill) -> void:
	for i in range(0, arena.stairs.size(), 2):
		var foot := arena.stairs[i]
		var crest := arena.stairs[i+1]
		var path := (crest - foot) * Vector3(1, 0, 1)
		var axis := path.normalized()
		actor.spawn(foot - axis * 0.6 + Vector3.UP * 0.01, 1, battle.tick)
		var ticks := ceili((path.length()+2.65)*60/Fighter.RUN_SPEED)
		await _move(Vector2(axis.x, axis.z), ticks)
		_check(actor.position.y > crest.y - 0.05 and (actor.position - crest).dot(axis) > 0
				and not actor.swimming, "climb from " + str(foot))


func _crawl() -> void:
	for s in [-1, 1]:
		var origin := Vector3(-6.5 + 6*s, 0.01, 2.25)
		actor.spawn(origin, 1, battle.tick)
		await _move(Vector2(-s, 0), 30)
		_check(absf(actor.position.x+6.5) > 4.5, "blocked by lintel before ducking")
		await _move(Vector2(-s, 0), 168, Fighter.CROUCH)
		_check(actor.shield == 2 and actor.crawling, "collect shield in cellar from " + str(origin))
		await _move(Vector2(-s, 0), 150, Fighter.CROUCH)
		await _move(Vector2(-s, 0), 15)
		_check(not actor.crawling and (actor.position.x+6.5)*s < -5.0, "walk out the other side")
		battle.unavailable.clear()


func _check_cover(arena: Hill) -> void:
	var space := arena.get_world_3d().direct_space_state
	var base := Vector3(0, -4, 4) + Gun.EYE
	for point: Vector3 in [base + Vector3.UP*4, base + Vector3.FORWARD*8]:
		var shot := PhysicsRayQueryParameters3D.create(base, point, STATIC_MASK)
		_check(not space.intersect_ray(shot).is_empty(), "street and anchor stop fire to " + str(point))
	var aisle := PhysicsRayQueryParameters3D.create(base - Vector3.RIGHT*17, base + Vector3.RIGHT*8, STATIC_MASK)
	_check(space.intersect_ray(aisle).is_empty(), "clear shot along south aisle")


# No intermediate resets. Run both ways through the open houses, crossing
# the central row of pillars by a different aisle on the return trip.
func _cross_hill() -> void:
	for s: int in [1, -1]:
		actor.spawn(Vector3(-18.5*s, 0.01, 21*s), 1, battle.tick)
		for point: Vector3 in [Vector3(-18.5*s, -4, 4*s), Vector3(-7*s, -4, 4*s),
				Vector3(-7*s, -4, -4*s), Vector3(18.5*s, -4, -4*s), Vector3(18.5*s, 0, -21*s)]:
			for i in 250:
				var to := point - actor.position
				if to.length() < 0.25:
					break
				await _move(Vector2(to.x, to.z).normalized(), 1)
			_check(point.distance_to(actor.position) < 0.25 and not actor.swimming,
					"run between houses via " + str(point))
