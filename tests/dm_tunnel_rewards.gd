extends "dm_combat.gd"
## Walk through each dry hall's pickup in a real round. The existing map
## tests cover both staircases, and dm_kotter covers the two hold pickups.
const Session := preload("res://deathmatch/session.gd")
const Gun := Fighter.Gun


func _run() -> void:
	root.add_child(battle)
	var maps := [Arena, Arena, Session.UrkArena, Session.UrkArena, Session.Havenkom,
			Session.DeBult, Session.Stien]
	var rewards := [Arena.SHIELD_ID, Arena.POWER_ID, Arena.SHIELD_ID, Gun.TWIN,
			Gun.ROTARY, Gun.LAUNCHER, Gun.LAUNCHER]
	for i in maps.size():
		var arena: Arena = maps[i].new()
		arena.variant = i
		arena.auto_recharge = (i % 2 == 0)
		root.add_child(arena)
		var label := String(arena.level_id)
		_check(Session.PROTOCOL.split(" ").has("%s:%s" % [label, arena.revision]),
				label + " advertises its map revision")
		battle.arena = arena
		battle.join(1, "Klaas", 0)
		a = battle.fighters[1]
		var item: int = rewards[i]
		var pad: Vector3 = arena.bonuses[item] if item >= Arena.SHIELD_ID else arena.pickups[item]
		var axis := Vector3.FORWARD if i in [1, 2, 4] else Vector3.RIGHT
		a.spawn(pad - axis * 1.6 + Vector3.UP * 0.01, 1, battle.tick)
		await _step(3)
		_check(is_equal_approx(pad.y, -4) and a.is_on_floor() and not battle.unavailable.has(item),
				label + " dry approach in the lower hall")
		for tick in 17:
			battle.move_input(1, a.life, battle.tick, Vector2(axis.x, axis.z), Vector2.ZERO, Fighter.RUN)
			await _step()
		var collected := false
		match item:
			Arena.SHIELD_ID: collected = a.shield == Battle.SHIELD_POINTS
			Arena.POWER_ID: collected = a.double_time > 9
			_: collected = a.gun.owns(item)
		_check(collected and not a.swimming and battle.unavailable.has(item),
				label + " collect the reward and start its cooldown")
		battle.depart(1)
		battle.unavailable.clear()
		arena.free()
	battle.free()
	print("Underground reward failures ", failures)
	quit(1 if failures else 0)
