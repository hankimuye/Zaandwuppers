extends "dm_combat.gd"
## Staged Tideworks duel using host orders, actual Jolt sight lines and the
## snapshot format that guests receive. All waits below are 60 Hz host ticks.
const Snapshot := preload("res://deathmatch/snapshot.gd")
const Gun := Fighter.Gun
const LANE := Vector3(24, 0.01, 19)
var shots := []


func _guest_state() -> Dictionary:
	return Snapshot.decode(Snapshot.encode(battle.snapshot()))[a.peer]


func _run() -> void:
	battle.epoch = 7
	battle.arena = Arena.new()
	battle.arena.auto_recharge = true
	root.add_child(battle.arena)
	root.add_child(battle)
	for id in range(1, 4):
		battle.join(id, "Crew %d" % id, id % 2)
	a = battle.fighters[1]
	b = battle.fighters[2]
	var behind := battle.fighters[3]
	battle.shot.connect(func(peer, slot, strength, traces, hit):
			shots.append([peer, slot, strength, traces.size(), hit]))
	await _step(2)
	_order(a, 8)
	_check(a.orders.is_empty(), "invalid weapon order rejected")
	_order(a, Gun.RIFLE)
	await _step()
	_check(a.gun.slot == Gun.STARTER and not a.gun.owns(Gun.RIFLE), "unowned rifle unavailable")
	await _collect(Gun.RIFLE)
	a.position = LANE
	b.position = Vector3(24, 0.01, -16)
	behind.position = Vector3(24, 0.01, -20)
	b.shield = 2
	b.protection = 0.0
	behind.protection = 0.0
	await _step(2)
	_order(a)
	_order(a)
	await _step()
	var fired := battle.tick
	_check(shots == [[1, 7, 5, 1, 2]] and a.gun.water == 18 and battle.flights().is_empty(),
			"two trigger edges produce one paid instant shot at 35 m")
	_check(b.soak == 3 and b.shield == 0 and behind.soak == 0 and a.score == 0,
			"shield absorbs two points and the jet stops at the first player")
	var guest := _guest_state()
	_check(guest.slot == 7 and guest.owned & 128 and guest.rifle_reload == Gun.RIFLE_INTERVAL,
			"confirmed shot starts a full cycle on the guest")
	_order(a, Gun.STARTER)
	_order(a)
	await _step(20)
	_check(a.gun.slot == Gun.STARTER and a.gun.water == 18, "switching keeps the recoil delay")
	_order(a)
	await _step()
	guest = _guest_state()
	_check(guest.slot == 1 and guest.water == 17 and guest.rifle_reload > 1.8 and b.soak == 3,
			"pistol can fire while rifle cycles in reserve")
	a.position = battle.arena.drops[0] + Vector3.UP * 0.01
	await _step()
	a.position = LANE
	_order(a, Gun.RIFLE)
	await _step(18)
	_order(a)
	await _step()
	_check(a.gun.slot == 7 and a.gun.water == 24 and shots.size() == 2 and b.soak == 3,
			"refill and reselect cannot skip chamber reload")
	await _step(fired + 130 - battle.tick)
	_order(a)
	await _step()
	_check(_guest_state().rifle_reload == DT and shots.size() == 2, "one tick early is too soon")
	_order(a)
	await _step()
	_check(battle.tick == fired + 132 and shots.size() == 3 and a.gun.water == 18
			and b.soak == Fighter.SOAK and a.score == 1, "ready at 2.2 seconds with one point awarded")
	a.receive_soak(Fighter.SOAK)
	_check(_guest_state().rifle_reload == 0.0, "no reload animation while soaked")
	await _step(122)
	guest = _guest_state()
	_check(guest.slot == 1 and guest.owned == 2 and guest.rifle_reload == 0.0 and guest.water == 24,
			"new life clears ownership and chamber state")
	print("Deathmatch rifle failures: ", failures)
	quit(1 if failures else 0)
