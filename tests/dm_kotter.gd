extends "dm_arena.gd"
## Test the dry decks and both boats with the actual movement capsule.
## A single life must get to the botter and back before the power wears off.
const Ship := preload("res://deathmatch/kotter.gd")
const Match := preload("res://deathmatch/battle.gd")
const Fighter := preload("res://deathmatch/fighter.gd")
var battle: Match
var actor: Fighter


func _run() -> void:
	var stations: Array[Vector3] = []
	for automatic in [false, true]:
		var arena := Ship.new()
		arena.variant = 7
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
		_check(arena.starts.size() == 12, "twelve starts aboard the kotter")
		for start in arena.starts:
			var ahead := Vector3.FORWARD.rotated(Vector3.UP, arena.spawn_yaw(start))
			var ray := PhysicsRayQueryParameters3D.create(start + Gun.EYE, start + Gun.EYE + ahead * 2.5, STATIC_MASK)
			_check(reached.has(_cell(start)) and _has_screen(arena, start)
					and arena.get_world_3d().direct_space_state.intersect_ray(ray).is_empty(),
					"connected start with a clear view at " + str(start))
		for slot in [2, 3, 4, 5, 6]:
			_check(reached.has(_cell(arena.pickups[slot])), "reachable weapon " + str(slot))
		_check(reached.has(_cell(arena.bonuses[Match.SHIELD_ID])), "engine room shield")
		_check(not reached.has(_cell(arena.bonuses[Match.POWER_ID])), "botter across open water")
		if automatic:
			_check(arena.drops == stations and arena.vats.is_empty(), "drops substitute for all barrels")
			for at in arena.drops:
				_check(reached.has(_cell(at)), "walk over drop at " + str(at))
		else:
			_check(arena.vats.size() == 6 and arena.drops.is_empty(), "six refill stations")
			for vat in arena.vats:
				stations.append(vat.position)
				_check(_refill(actor, vat, reached), "dip and fill at " + str(vat.position))
			await _decks()
			await _boarding()
			await _keel()
		await _crossing()
		if not automatic:
			await _engagement()
		battle.free()
		arena.free()
	print("Kotter failures: ", failures)
	quit(1 if failures else 0)


func _decks() -> void:
	await _cross_tunnel(actor, [Vector3(-6,0,6.5), Vector3(-19,4,6.5), Vector3(-19,4,0),
			Vector3(-19,4,-6.5), Vector3(-6,0,-6.5)])
	await _cross_tunnel(actor, [Vector3(-27,0,0), Vector3(-20,0,0), Vector3(-13,0,0)])
	await _cross_tunnel(actor, [Vector3(-20,0,5.8), Vector3(-20,0,-5.8)])
	await _cross_tunnel(actor, [Vector3(19,0,-5.8), Vector3(26.5,2,-5.8),
			Vector3(26.5,2,5.8), Vector3(19,0,5.8)])
	await _cross_tunnel(actor, [Vector3(-30,0,-7), Vector3(-30,-4,4.8),
			Vector3(-16,-4,4.8), Vector3(-16,-4,0), Vector3(-9,-4,0),
			Vector3(-3,-4,0), Vector3(-3,-4,-4), Vector3(4,-4,-4), Vector3(4,-4,0),
			Vector3(10,-4,0), Vector3(10,-4,-3.6), Vector3(16,-4,-3.6), Vector3(16,0,7)])


func _step(axis: Vector2, flags := Fighter.RUN) -> void:
	await physics_frame
	actor.axis = axis
	actor.flags = flags
	actor.seen = battle.tick
	battle.step(1.0/60)


func _to(x: float, z: float, y: float) -> void:
	var goal := Vector3(x,y,z)
	for i in 300:
		var offset := goal - actor.position
		if offset.length() < 0.26:
			break
		await _step(Vector2(offset.x,offset.z).normalized())
	_check(actor.position.distance_to(goal) < 0.26, "reach %s, got %s" % [goal, actor.position])


func _boarding() -> void:
	for side: int in [-1,1]:
		for x in Ship.Hull.brows(side):
			actor.spawn(Vector3(x,0.01,side*9), 1, battle.tick)
			await _to(x,21.5*side,-6.01)
			_check(actor.swimming, "enter sea")
			await _to(x,9*side,0)
			_check(not actor.swimming, "reboard via the same ramp")
	actor.spawn(Vector3(5,-6.01,46), 1, battle.tick)
	await _to(5,34,-2.5)
	_check(not actor.swimming, "board botter from the far side")
	await _to(5,46,-6.01)


func _keel() -> void:
	actor.spawn(Vector3(0,-6.01,-13), 1, battle.tick)
	for i in 68:
		await _step(Vector2.ZERO, Fighter.CROUCH)
	_check(actor.underwater and actor.position.y < -10, "dive below the keel")
	for i in 300:
		await _step(Vector2.DOWN)
		if actor.position.z >= 13:
			break
	for i in 80:
		await _step(Vector2.ZERO, Fighter.RISE)
	_check(actor.position.z >= 13 and actor.swimming and not actor.underwater
			and actor.air > 0 and actor.soak == 0, "surface on the other side")


func _crossing() -> void:
	actor.spawn(Vector3(12,0.01,7), 1, battle.tick)
	var life := actor.life
	actor.gun.water = 8
	await _to(12,21.5,-6.01)
	await _to(-1,21.5,-6.01)
	_check(actor.swimming and actor.gun.water == actor.gun.capacity, "swim and refill")
	await _to(-1,34,-2.5)
	await _to(2,34,-2.5)
	_check(actor.double_time > 9.0 and not actor.swimming, "claim Double Damage on the botter")
	await _to(-1,34,-2.5)
	await _to(-1,21.5,-6.01)
	await _to(-4,21.5,-6.01)
	await _to(-4,7,0)
	_check(actor.life == life and not actor.swimming and actor.double_time > 0,
			"back on deck with %.2f seconds of Double Damage" % actor.double_time)


func _engagement() -> void:
	# Two pistol shots at the same range. Only the side opening should pass a jet.
	battle.join(2, "Bo", 0)
	var other := battle.fighters[2]
	for z in [0,-4]:
		actor.spawn(Vector3(-3,-3.99,z), 1, battle.tick, -PI/2)
		other.spawn(Vector3(4,-3.99,z), 1, battle.tick)
		other.protection = 0
		await _step(Vector2.ZERO)
		battle.action(1, actor.life, battle.tick, actor.last_order+1, Fighter.FIRE, actor.aim)
		await _step(Vector2.ZERO)
		_check(actor.gun.water == actor.gun.capacity-1 and other.soak == (0 if z == 0 else 1),
				"bulkhead blocks centre shots and exposes side lane at z=%d" % z)
	battle.depart(2)
	battle.depart(1)
	for id in range(1,9):
		battle.join(id, "Crew %d" % id, id%2)
	for i in 12:
		await physics_frame
		battle.step(1.0/60)
	var occupied := {}
	for player in battle.fighters.values():
		if player.life == 1 and player.is_on_floor() and not player.swimming:
			occupied[_cell(player.position)] = true
	_check(occupied.size() == 8, "eight distinct dry starts in a full match")
