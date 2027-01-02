extends "dm_combat.gd"
## Authoritative pickups, weapons and swim controls in an isolated test pool.
const InputState := preload("res://deathmatch/match_input.gd")
const Volume := preload("res://levels/swim_volume.gd")
const Gun := Fighter.Gun
const SURFACE := Vector3(0, 3.64, -8)
var c: Fighter


func _pickups() -> void:
	var shield := Vector3(0, 0, 4)
	var power := Vector3(0, 0, 8)
	battle.arena.bonuses = {Battle.SHIELD_ID: shield, Battle.POWER_ID: power}
	a.spawn(power + Vector3.UP*0.01, 7, battle.tick)
	b.spawn(shield + Vector3.UP*0.01, 7, battle.tick)
	c.spawn(shield + Vector3(0.9, 0.01, 0), 7, battle.tick)
	await _step()
	_check(b.shield == 2 and c.shield == 0 and battle.unavailable[Battle.SHIELD_ID] == 25,
			"only one player wins a contested shield")
	_check(a.double_time == 10 and battle.unavailable[Battle.POWER_ID] == 35,
			"ten seconds of double damage with a separate cooldown")
	b.protection = 0
	_order(a)
	await _step()
	_check(a.gun.water == 23 and b.soak == 0 and b.shield == 0, "shield absorbs a doubled shot")
	await _step(13)
	_order(a)
	await _step()
	_check(b.soak == 2 and a.gun.water == 22, "double damage, ordinary water cost")
	await _step(600)
	_order(a)
	await _step()
	_check(a.double_time == 0 and b.soak == 3, "normal strength after ten seconds")
	await _step(900)
	_check(b.shield == 2 and a.double_time == 0, "shield returns before power")
	b.receive_soak(3)
	_check(b.shield == 0 and b.soak == 4, "excess damage passes through")
	await _step(600)
	_check(a.double_time > 9, "power returns for another player or lap")
	battle.unavailable.clear()
	b.shield = 2
	c.position = Vector3(2, 0.01, 4)
	await _step()
	_check(battle.unavailable.is_empty() and b.shield == 2 and a.double_time < 10,
			"full shield and active power leave new pickups alone")
	b.receive_soak(1)
	await _step()
	_check(b.shield == 2 and battle.unavailable.has(Battle.SHIELD_ID), "partial shield tops up to two")
	battle.arena.bonuses.clear()


func _weapons() -> void:
	for slot in Fighter.SLOTS:
		var launcher: bool = slot in [Gun.LAUNCHER, Gun.ROCKET]
		a.spawn(Vector3(0, 0.01, 9), 7, battle.tick)
		b.spawn(Vector3(0, 0.01, 1.5 if launcher else 5), 7, battle.tick)
		c.spawn(Vector3(1.7, 0.01, 2), 7, battle.tick)
		b.protection = 0
		c.protection = 0
		b.shield = 2
		a.gun.collect_weapon(slot)
		await _step(3)
		a.double_time = 2*DT
		var cost := a.gun.shot_cost()
		var damage := a.gun.strength() * (4 if slot == Gun.TWIN else 2)
		var score := a.score
		# A doubled rocket also soaks the unshielded player in the splash ring.
		var points := int(damage >= 7) + int(slot == Gun.ROCKET)
		_order(a)
		await _step(48)
		_check(b.shield == 0 and b.soak == mini(5, damage-2) and a.gun.water == 24-cost
				and a.score == score + points, "double damage for slot %d" % slot)
		if launcher:
			_check(a.double_time == 0 and c.soak == mini(5, a.gun.strength()),
					"splash keeps the multiplier from launch on slot %d" % slot)


func _swim() -> void:
	var controls := InputState.new()
	controls.Controls.ensure_loaded()
	var presses := []
	controls.pressed.connect(func(code, _aim): presses.append(code))
	var action := InputEventAction.new()
	action.action = &"jump"
	action.pressed = true
	controls.accept(action, {})
	_check(controls.flags() == Fighter.RISE and presses == [Fighter.JUMP],
			"same jump input provides a held rise and one land jump")
	action.pressed = false
	controls.accept(action, {})
	_check(controls.flags() == 0, "release ends the held swim input")
	for automatic in [false, true]:
		battle.arena.auto_recharge = automatic
		a.spawn(SURFACE, 7, battle.tick)
		a.gun.water = 0
		await _step(60)
		_check(a.swimming and not a.underwater and a.gun.water == 12,
				"half tank at the surface after one second, auto %s" % automatic)
		await _step(60)
		_check(a.gun.water == 24, "full tank after two seconds, auto %s" % automatic)
	battle.move_input(a.peer, a.life, battle.tick, Vector2.ZERO, Vector2.ZERO, Fighter.CROUCH)
	await _step(20)
	_check(a.underwater and not a.crawling and a.air < 12, "dive spends air")
	for i in 3:
		battle.move_input(a.peer, a.life, battle.tick, Vector2.ZERO, Vector2.ZERO, Fighter.RISE)
		await _step(20)
	_check(a.swimming and not a.underwater and a.air == 12, "rise to breathe")
	a.spawn(SURFACE - Vector3.UP, 7, battle.tick)
	var before := [a.score, b.score, c.score]
	var life := a.life
	a.shield = 2
	await _step(719)
	_check(a.underwater and a.soak == 0 and a.state().air == 1, "last second of air")
	_order(a)
	await _step()
	_check(a.soak == 5 and a.air == 0 and a.shield == 0 and a.gun.water == 24
			and [a.score, b.score, c.score] == before, "air expiry bypasses shield and cancels fire without score")
	await _step(123)
	_check(a.life == life+1 and a.air == 12 and a.shield == 0 and a.double_time == 0
			and not a.underwater and not a.swimming and a.soak == 0, "respawn dry with full air")


func _run() -> void:
	battle.epoch = 7
	battle.arena = Arena.new()
	root.add_child(battle.arena)
	battle.arena.add_child(Volume.new().setup(Vector3(-2, -1, -10), Vector3(2, 5, -6), false))
	root.add_child(battle)
	for id in [1, 2, 3]:
		battle.join(id, "Player " + str(id), 0)
	a = battle.fighters[1]
	b = battle.fighters[2]
	c = battle.fighters[3]
	await _step(2)
	await _pickups()
	await _weapons()
	await _swim()
	print("Deathmatch bonus failures: ", failures)
	quit(1 if failures else 0)
