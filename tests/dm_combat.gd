extends SceneTree
## Drive the authoritative round with staged positions and real Jolt shots.
const Arena := preload("res://deathmatch/arena.gd")
const Battle := preload("res://deathmatch/battle.gd")
const Fighter := preload("res://deathmatch/fighter.gd")
const DT := 1.0 / 60.0
const SIDE := Vector2(PI/2, 0)
var battle := Battle.new()
var a: Fighter
var b: Fighter
var failures := 0
var serial := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	failures += int(not ok)
	print("PASS " if ok else "FAIL ", label)


func _step(count := 1) -> void:
	for i in count:
		await physics_frame
		battle.step(DT)


func _order(who: Fighter, code := Fighter.FIRE, aim := Vector2.ZERO) -> void:
	serial += 1
	battle.action(who.peer, who.life, battle.tick, serial, code, aim)


func _duel() -> void:
	a.position = Vector3(0, 0.01, 8)
	b.position = Vector3(0, 0.01, 4)
	await _step(2)


func _starter() -> void:
	_check(a.life == 1 and b.life == 1 and a.position.distance_to(b.position) > 2, "separate spawns")
	await _duel()
	_order(a)
	_order(a)
	await _step()
	_check(a.gun.water == 23 and a.protection == 0, "one payment and protection ends on fire")
	_check(b.soak == 0 and b.protection > 0, "protected target")
	await _step(110)
	battle.action(a.peer, a.life, battle.tick, serial, Fighter.FIRE, Vector2.ZERO)
	battle.action(a.peer, a.life, battle.tick - 37, serial+1, Fighter.FIRE, Vector2.ZERO)
	battle.action(a.peer, a.life, battle.tick + 1, serial+2, Fighter.FIRE, Vector2.ZERO)
	await _step()
	_check(a.gun.water == 23 and b.soak == 0, "duplicate, expired and future orders rejected")
	_order(a)
	await _step(14)
	_check(a.gun.water == 22 and b.soak == 1, "starter takes one water for one soak")
	a.position = Vector3(6, 0.01, 18)
	b.position = Vector3(6, 0.01, 12)
	await _step(2)
	_order(a)
	await _step(14)
	_check(a.gun.water == 21 and b.soak == 1, "masonry blocks a paid shot")


func _collect(slot: int) -> void:
	a.position = battle.arena.pickups[slot] + Vector3.UP * 0.01
	await _step(2)
	_check(a.gun.slot == slot and battle.unavailable.has(slot), "collect slot %d" % slot)
	await _duel()


func _weapons() -> void:
	await _collect(2)
	_order(a)
	await _step(21)
	_check(a.gun.water == 18 and b.soak == 4, "blaster takes three water for three soak")
	await _collect(3)
	_order(a)
	await _step()
	_check(a.gun.water == 15 and b.soak == 5 and a.score == 1, "two jets on last point award once")
	await _step(122)
	_check(b.life == 2 and b.soak == 0 and b.protection > 0 and b.gun.water == 24, "fresh life")
	await _duel()
	battle.action(b.peer, 1, battle.tick, serial+1, Fighter.FIRE, SIDE)
	await _step()
	_check(b.gun.water == 24 and b.protection > 0, "old life cannot fire")
	_order(b, Fighter.FIRE, SIDE)
	await _step()
	serial += 1
	battle.action(a.peer, a.life, b.born-1, serial, Fighter.FIRE, Vector2.ZERO)
	await _step()
	_check(a.gun.water == 12 and b.protection == 0 and b.soak == 0, "old view misses new life")
	await _step(40)
	_order(a)
	await _step(41)
	_check(a.gun.water == 9 and b.soak == 4, "both close jets land at one three-unit cost")
	await _collect(5)
	battle.move_input(a.peer, a.life, battle.tick, Vector2.ZERO, Vector2.ZERO, Fighter.REPEAT)
	await _step(2)
	_check(a.gun.water == 8 and b.soak == 5 and a.score == 2, "rotary takes one water and scores")
	await _step(36)
	_check(a.gun.water == 6 and a.flags == 0, "lost release expires after three rotary shots")


func _recovery() -> void:
	a.position = Vector3(3, 0.01, 13)
	var dip := Vector2(0, -atan(1.61 - battle.arena.vats[0].water_y))
	battle.move_input(a.peer, a.life, battle.tick, Vector2.ZERO, dip, 0)
	await _step(20)
	_order(a, Fighter.USE, dip)
	await _step()
	_check(a.gun.water == 24, "rotary recharges at renewable barrel")
	await _step(100)
	b.position = battle.arena.pickups[5] + Vector3.UP * 0.01
	await _step(2)
	_check(not b.gun.owns(5), "second player waits for pickup cooldown")
	await _step(ceili(Battle.PICKUP_DELAY/DT))
	_check(b.gun.owns(5), "pickup returns")
	await _duel()
	_order(a)
	battle.finish()
	await _step(4)
	_check(battle.result == "Red wins" and a.score == 2 and a.gun.water == 24 and b.soak == 0,
			"result frozen against pending fire")


func _run() -> void:
	battle.epoch = 7
	battle.arena = Arena.new()
	root.add_child(battle.arena)
	root.add_child(battle)
	battle.join(1, "Red", 0)
	battle.join(2, "Blue", 1)
	a = battle.fighters[1]
	b = battle.fighters[2]
	await _step(2)
	await _starter()
	await _weapons()
	await _recovery()
	print("Deathmatch combat failures: ", failures)
	quit(1 if failures else 0)
