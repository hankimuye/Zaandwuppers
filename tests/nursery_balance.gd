extends "guard_trial.gd"
## Verify the Nursery supply through the actual payment, HUD and refill code.
const Pistol := preload("res://player/water_pistol.gd")
const Gear := preload("res://campaign/entry_gear.gd")
const Nursery := preload("res://midnight_nursery_trial.tscn")
# Per slot, cost, strength per stream or direct impact, shots dry, shots packed.
const LOADS := [[1, 1, 24, 30], [3, 3, 8, 10], [3, 2, 8, 10],
		[8, 4, 3, 3], [1, 1, 24, 30], [12, 6, 2, 2], [6, 5, 4, 5]]


func _spend(slot: int, packed: bool) -> void:
	var gun := Pistol.new(game.player, 1, 1, true, true)
	gun.collect_weapon(slot)
	if packed:
		gun.collect_pack()
	var stats: Array = LOADS[slot - 1]
	var shots: int = stats[3 if packed else 2]
	var cost: int = stats[0]
	var start := gun.available()
	var ok: bool = gun.shot_cost() == cost and gun.strength() == stats[1]
	var hud = game.overlay
	hud.show_weapon(gun, gun.strength())
	var sequence := 0
	for tick in 720:
		gun.advance(TICK)
		if not gun.ready_to_fire():
			continue
		hud.set_water(gun.water, gun.pack)
		ok = ok and hud.shots_left() == shots - sequence and hud._strength == stats[1]
		sequence += 1
		var shot := gun.fire(1, 1, sequence, Basis.IDENTITY)
		if sequence > shots:
			ok = ok and shot.status == "empty" and gun.available() == start - shots * cost
			break
		ok = ok and shot.get("strength") == stats[1] and gun.available() == start - sequence * cost
		if packed:
			ok = ok and gun.pack == maxi(0, Pistol.PACK_CAPACITY - sequence * cost)
	_check(ok and sequence == shots + 1, "slot %d fires %d shots from %d" % [slot, shots, start])


func _refill(large: bool) -> void:
	var gun := Pistol.new(game.player, 1, 1, large)
	var full := 24 if large else 12
	gun.water = 0
	gun.pack = 3
	for tick in 119:
		gun.swim_refill(TICK, true)
	_check(gun.water == full - 1, "still filling at 119 ticks for %d units" % full)
	gun.swim_refill(TICK, true)
	_check(gun.water == full and gun.pack == 3, "full in two seconds, reserve intact")
	var aim := Basis.looking_at(game.station.global_position + Vector3.UP * game.station.water_y
			- game.eyes.global_position)
	gun.water = 0
	for tick in 13:
		gun.update_dip(TICK, aim)
	_check(not gun.submerged and gun.refill(1, 1, 1, aim) == 0, "early dip rejected")
	gun.update_dip(TICK, aim)
	_check(gun.submerged and gun.refill(1, 1, 2, aim) == full and gun.pack == 3,
			"same dip fills %d units" % full)


func _run() -> void:
	await _load_trial(Nursery, 1)
	var hud = game.overlay
	_check(game.pistol.capacity == 24 and hud._capacity == 24 and hud._remaining == 24
			and hud.shots_left() == 24 and hud._refill._flash == 0, "spawn full without refill feedback")
	for slot: int in Pistol.WEAPONS:
		_spend(slot, false)
		_spend(slot, true)
	game.player.position = game.station.position + Vector3(0, 0.01, 1.08)
	await physics_frame
	_refill(false)
	_refill(true)
	var gun: Pistol = game.pistol
	gun.collect_weapon(Pistol.ROCKET)
	gun.water = 5
	gun.pack = 6
	_check(gun.fire(1, 1, 1, Basis.IDENTITY).status == "empty" and gun.water == 5 and gun.pack == 6,
			"eleven units cannot pay for a rocket and lose nothing")
	_check(gun.select_weapon(1, 1, 2, Pistol.STARTER) and gun.fire(1, 1, 3, Basis.IDENTITY).status == "shot"
			and gun.water == 5 and gun.pack == 5, "switch to pistol and spend from reserve")
	gun.collect_weapon(Pistol.BLASTER)
	game.double_left = 4.0
	await _step()
	_check(hud._strength == 6 and gun.shot_cost() == 3, "double soak preserves shot price")
	var stable := true
	for amount in range(25):
		gun.water = amount
		var gear := Gear.new(gun, 1, 0)
		stable = stable and gear.water == maxf(6, amount / 2.0) and gear.pack == 5 \
				and gear.water_for(24) == 2 * gear.water and gear.selected == Pistol.BLASTER
	_check(stable, "all 25 amounts retain exact units above the half-full floor")
	print("Nursery balance ", checks, " checks, ", failures, " failures")
	quit(1 if failures else 0)
