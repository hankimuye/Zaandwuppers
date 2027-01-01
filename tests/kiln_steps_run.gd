extends "campaign_run.gd"
## A fresh pistol and normal movement, mouse, fire and barrel input through the scorecard.


func _short_flights() -> void:
	await _go(-11, 30)
	await _duel("Shovel")
	await _go(-23, 26)
	await _vat("Clay")
	await _go(-27, 24)
	await _go(-27, 19, 0.21)
	await _duel("Bellows", 24)
	await _go(-27, 11, 0.16)
	await _duel("Setter")
	await _go(-39, 10)
	await _go(-39, 1, 0.3)
	await _duel("Draught")
	await _go(-39, -7, 0.14)
	await _go(-41, -9)
	await _vat("Copper")
	await _go(-40, -12)
	await _duel("Hearth")
	await _go(-40, -16)
	await _duel("Stoker")
	await _go(-40, -21)
	await _go(-34, -22)
	await _duel("Sagger")
	await _go(-31, -28)
	await _go(-29, -29)
	await _vat("Stove")
	await _go(-24, -28, 0.22)
	await _go(-19, -28, 0.24)
	await _duel("Lintel")
	await _go(-9, -30, 0.21)


func _long_flight() -> void:
	await _go(11, 30)
	await _duel("Painter")
	await _go(26, 28)
	await _vat("Glaze")
	await _go(31, 26)
	await _duel("Left")
	await _duel("Right")
	await _go(31, 15)
	await _duel("Spray")
	await _go(33, 12)
	await _duel("Spout")
	await _go(33, 5)
	await _vat("Cooling")
	await _go(35, 2)
	await _go(35, -15, 0.35)
	await _duel("Watcher")
	await _go(35, -25, 0.18)
	await _duel("Ridge")
	await _go(37, -26)
	await _vat("High")
	await _go(35, -29)
	await _go(30, -30)
	await _duel("Bridge")
	await _go(20, -30)
	await _duel("Balcony")
	await _go(14, -30, 0.2)


func _below() -> void:
	# Drop off the west side of the crown. The arch hides a second, cold firebox.
	await _go(-10, -17, -0.6)
	await _wait(20)
	await _go(-10, -22)
	await _duel("Glazier")
	await _go(-10, -27)
	await _go(-8, -27)
	await _go(-8, -37)
	await _go(-10, -38)
	_check(game.shield == 2 and game.objective.results().treasure == 1
			and game.objective.results().secrets == 1, "cold kiln coral and pearl")
	await _go(-8, -37)
	await _go(-8, -27)
	await _go(-6, -27)
	await _vat("Vault")
	await _go(-20, -27)
	await _go(-20, -40)
	await _go(-26, -40)
	await _duel("Vent")
	await _go(-20, -40)
	await _go(-20, -20)
	await _duel("Ash")
	await _go(-14, -16)
	await _go(-8, -12)
	await _duel("Claypit")
	await _go(-9, 1)
	await _duel("Timber")
	await _go(-9, 12)
	await _vat("Pump")
	await _go(-8, 9)
	await _go(17, 9)
	await _go(17, -12)
	await _duel("Pipe")
	await _go(17, -17)
	await _go(15, -27)
	await _go(17, -27)
	await _go(16, -31)
	await _duel("Lime")
	await _go(16, -43.5)
	await _go(31, -43.5)
	await _go(31, -37)
	await _duel("Vault")
	await _go(31, -43.5)
	await _go(32, -42)
	await _go(40, -42)
	_check(game.objective.results().treasure == 2, "second pearl below the landing")
	await _go(31, -43.5)
	await _go(31, -23)
	await _go(18, -23)
	await _go(17, -15)
	await _go(17, 9)
	await _go(-9, 9)
	await _go(-9, 12)
	await _vat("Pump")
	await _go(-7, 12)
	await _go(-7, 30)
	await _go(-33, 30)
	await _duel("Porter")
	await _go(-37, 34)
	var crate = game.get_node("Courtyard/Charcoal")
	await _aim(crate.splash_center())
	for i in 6:
		_click()
		await _wait(16)
	await _go(-37, 40)
	_check(crate.broken and game.pistol.pack == 6, "open kiln fuel and take reserve")
	await _go(-37, 30)
	await _go(0, 30)


func _crown_lever() -> void:
	await _go(9 if player.position.x > 4 else -1, -30, 0.12)
	await _duel("Crown")
	await _go(4, -30, 0.28)
	_check(player.position.y > 8.95 and not game.objective.exit_ready, "reach the locked crown terrace")
	await _pull("Kiln")
	_check(game.objective.exit_ready and not game.objective.has_key, "release the gate without a key")
	await _go(2, -32)
	await _vat("Tower")
	await _go(4, -26, -0.12)


func _descend() -> void:
	var before: int = game.shield
	await _go(4, -19.25, -0.32)
	_check(absf(player.position.y - 6) < 0.05
			and (before > 0 or not game.supplies.get_node("ReturnShell").visible),
			"reach shell after first drop")
	await _duel("Chute")
	await _go(4, -6, -0.12)
	await _go(4, 2, -0.32)
	_check(absf(player.position.y - 3) < 0.05, "land on second shelf")
	await _duel("Cinders")
	await _go(4, 13, 0.04)
	await _go(4, 25, -0.15)
	_check(player.position.y < 0.05, "drop into the firing court")
	await _go(0, 30)
	await _go(0, 54)


func _run() -> void:
	headshot_reserve = 6
	var args := OS.get_cmdline_user_args()
	var route: String = "west" if args.is_empty() else args[0]
	var difficulty := ["easy", "medium", "hard"].find(args[1] if args.size() > 1 else "medium")
	if difficulty < 0 or route not in ["west", "east", "full"]:
		quit(1)
		return
	game = load("res://kiln_steps_trial.tscn").instantiate()
	game.difficulty = difficulty
	root.add_child(game)
	player = game.player
	eyes = game.eyes
	await _wait(38)
	await _go(0, 42, 0.02)
	_check(game.shield == 1, "entrance shell")
	await _duel("Fireman", 127)
	await _go(0, 30)
	if route != "east":
		await _short_flights()
	if route == "full":
		await _below()
	if route != "west":
		await _long_flight()
	await _crown_lever()
	await _descend()
	_check(game.objective.complete and throws > 0, "finish under attack")
	_check(game.pistol.slot == 1 and not game.pistol.owns(4), "starter only")
	if route == "full":
		_check_sweep()
	else:
		_check(game.objective.results().kills == (12 if route == "west" else 13), "direct route guards")
	print("RESULT ", route, " mode ", difficulty, " %.1f s, %.1f m, " % [ticks / 60.0, distance],
			fired, " shots, ", throws, " attacks, peak ", peak, " water ", game.pistol.available(),
			" score ", game.objective.results(), "/", game.objective.totals())
	await _wait(72)
	quit(1 if failed else 0)
