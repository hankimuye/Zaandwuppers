extends "kiln_steps_run.gd"
## Reproduce the exit gear of the west Hard Bazaar run that skipped the upper vat.


func _run() -> void:
	var gun := Gear.Pistol.new(null, 0, 0, true, true)
	gun.collect_weapon(gun.BLASTER)
	gun.water = 0
	carry = true
	game = preload("res://kiln_steps_trial.tscn").instantiate()
	game.difficulty = Difficulty.HARD
	game.entry_gear = Gear.new(gun, 0, 56)
	root.add_child(game)
	player = game.player
	eyes = game.eyes
	await _wait(38)
	_check(game.pistol.water == 12 and game.drowsiness == 50, "checkpoint bounds")
	await _go(-2, 46)
	await _refill(game.station)
	refills += 1
	_check(game.pistol.water == 24, "top up at the entrance")
	await _go(0, 45)
	await _go(0, 42)
	_check(game.shield == 1, "take the shell")
	await _duel("Fireman")
	await _go(3.2, 32)
	_check(game.drowsiness == 30, "step aside for the foyer drink")
	await _go(0, 30)
	await _short_flights()
	await _crown_lever()
	await _descend()
	await _finish_route("recovery")
