extends "dm_combat.gd"
## Staged opponents and actual Jolt trajectories, without client rendering.
const Gun := Fighter.Gun
var c: Fighter
var starts := []
var ends := []
var fills := []


func _fresh(slot: int, from := Vector3(0, 0.01, 9), to := Vector3(0, 0.01, 1.5)) -> void:
	a.spawn(from, battle.epoch, battle.tick)
	b.spawn(to, battle.epoch, battle.tick)
	c.spawn(Vector3(1.7, 0.01, 2), battle.epoch, battle.tick)
	b.protection = 0.0
	c.protection = 0.0
	a.gun.collect_weapon(slot)
	await _step(3)


func _bomb() -> void:
	await _fresh(Gun.LAUNCHER)
	_order(a)
	_order(a)
	await _step()
	var first: Array = starts.back()
	_check(starts.size() == 1 and first[1] == 4 and a.gun.water == 16 and a.protection == 0,
			"one paid bomb on two trigger edges")
	_check(b.soak == 0 and c.soak == 0 and battle.flights().size() == 1, "no instant damage")
	await _step(20)
	var airborne: Array = battle.flights()[0]
	_check(airborne[0] == first[0] and airborne[2].y > first[2].y and airborne[3].y < 0,
			"late join sees the same bomb descending beyond its apex")
	await _step(28)
	_check(b.soak == 4 and c.soak == 2 and a.soak == 0, "direct hit once and nearby splash")
	_check(ends.size() == 1 and ends[0][0] == first[0] and ends[0][2] != Vector3.ZERO
			and ends[0][4] == [2, 3] and battle.flights().is_empty(), "one burst reports both hits")


func _rocket() -> void:
	await _fresh(Gun.ROCKET)
	_order(a)
	await _step(5)
	_check(a.gun.water == 12 and b.soak == 0 and battle.flights()[0][3].is_equal_approx(starts.back()[3]),
			"rocket costs twelve and flies straight")
	await _step(26)
	_check(b.soak == 5 and c.soak == 3 and a.score == 1, "direct soak awards one point")
	await _fresh(Gun.ROCKET, Vector3(6, 0.01, 16.4), Vector3(6, 0.01, 13.5))
	c.position = Vector3(8, 0.01, 16.5)
	await _step(2)
	_order(a)
	await _step()
	_check(battle.flights().is_empty() and ends.back()[2].z > 0.9 and a.gun.water == 12,
			"blocked muzzle bursts against the near face")
	_check(a.soak == 0 and b.soak == 0 and c.soak == 3, "wall screens splash, shooter stays dry")


func _boost(slot: int, minimum: float) -> void:
	await _fresh(slot)
	_order(a, Fighter.JUMP)
	_order(a, Fighter.FIRE, Vector2(0, deg_to_rad(-84.0)))
	var peak := 0.0
	for i in 66:
		await _step()
		peak = maxf(peak, a.position.y)
	_check(peak > minimum and a.soak == 0, "slot %d jump reached %.2f m" % [slot, peak])


func _lifetime() -> void:
	await _fresh(Gun.ROCKET)
	_order(a)
	await _step(4)
	b.spawn(b.position, battle.epoch, battle.tick)
	_order(b, Fighter.FIRE, SIDE)
	await _step(30)
	_check(b.protection == 0 and b.soak == 0, "new target life cannot inherit the earlier shot")
	await _fresh(Gun.ROCKET)
	_order(a)
	await _step(4)
	a.receive_soak(5)
	await _step(25)
	_check(b.soak == 0 and ends.back()[2] == Vector3.ZERO and battle.flights().is_empty(),
			"soaked shooter loses the outstanding rocket")
	await _fresh(Gun.ROCKET)
	_order(a, Fighter.FIRE, Vector2(0, 1.35))
	await _step(151)
	_check(ends.back()[2] == Vector3.ZERO and battle.flights().is_empty(), "open sky expiry")
	await _fresh(Gun.ROCKET)
	_order(a)
	await _step(4)
	battle.depart(1)
	await _step(26)
	_check(b.soak == 0 and ends.back()[2] == Vector3.ZERO and battle.flights().is_empty(),
			"departure cancels the outstanding rocket")
	b.gun.collect_weapon(Gun.ROCKET)
	_order(b, Fighter.FIRE, Vector2(0, 1.35))
	await _step()
	_check(battle.flights().size() == 1, "rocket airborne at deadline")
	battle.finish()
	await _step(20)
	_check(battle.flights().is_empty() and ends.back()[2] == Vector3.ZERO and ends.size() == starts.size(),
			"round end retires every flight once")


func _pickups() -> void:
	await _fresh(Gun.BLASTER)
	a.position = battle.arena.pickups[4] + Vector3.UP * 0.01
	await _step(2)
	_check(a.gun.slot == 4 and a.gun.owns(4), "new launcher equips")
	a.position = battle.arena.pickups[6] + Vector3.UP * 0.01
	await _step(2)
	_check(a.gun.slot == 6 and a.gun.owns(6), "new rocket launcher equips")
	a.gun.water = 3
	a.position = Vector3(0, 0.01, 9)
	await _step(ceili(Battle.PICKUP_DELAY / DT))
	a.position = battle.arena.pickups[4] + Vector3.UP * 0.01
	await _step(2)
	_check(a.gun.slot == 6 and a.gun.water == 24 and battle.unavailable.has(4) and fills == [1],
			"duplicate bomb launcher refills the rocket launcher and disappears")
	b.position = battle.arena.pickups[6] + Vector3.UP * 0.01
	b.gun.collect_weapon(6)
	await _step(2)
	_check(battle.unavailable.has(6) and fills == [1, 2], "full tank still consumes a duplicate")


func _drops() -> void:
	battle.arena.free()
	battle.arena = Arena.new()
	battle.arena.auto_recharge = true
	root.add_child(battle.arena)
	await _fresh(Gun.ROCKET)
	_check(battle.arena.vats.is_empty() and battle.arena.drops.size() == 4, "drops replace barrels")
	var point: Vector3 = battle.arena.drops[0] + Vector3.UP * 0.01
	a.position = point
	await _step(2)
	_check(not battle.unavailable.has(Battle.DROP_ID), "leave water for others when full")
	a.gun.water = 1
	await _step()
	_check(a.gun.water == 24 and a.gun.slot == 6 and battle.unavailable.has(Battle.DROP_ID),
			"crossing a drop refills without use")
	a.position = Vector3(0, 0.01, 9)
	b.position = point
	b.gun.water = 2
	await _step(3)
	_check(b.gun.water == 2, "one drop cannot refill two players")
	await _step(ceili(Battle.DROP_DELAY / DT))
	_check(b.gun.water == 24 and fills == [1, 2, 1, 2], "drop returns for the next player")


func _run() -> void:
	battle.epoch = 7
	battle.arena = Arena.new()
	root.add_child(battle.arena)
	root.add_child(battle)
	battle.launched.connect(func(id, slot, at, velocity): starts.append([id, slot, at, velocity]))
	battle.burst.connect(func(id, at, normal, peer, hits): ends.append([id, at, normal, peer, hits]))
	battle.filled.connect(func(id): fills.append(id))
	for id in [1, 2, 3]:
		battle.join(id, "Player " + str(id), 0)
	a = battle.fighters[1]
	b = battle.fighters[2]
	c = battle.fighters[3]
	await _step(2)
	await _bomb()
	await _rocket()
	await _boost(4, 2.0)
	await _boost(6, 3.5)
	await _pickups()
	await _drops()
	await _lifetime()
	print("Deathmatch launcher failures: ", failures)
	quit(1 if failures else 0)
