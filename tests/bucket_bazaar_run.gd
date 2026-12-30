extends "sun_gate_run.gd"
## Live starter-pistol runs. The bridge setting is supplied once, before play.


func _duel(id: String, delay := 10) -> void:
	var guard = game.get_node("Encounter/Guards/" + id)
	await _aim(guard.splash_center())
	await _wait(delay)
	for i in 6:
		if guard.sleeping:
			break
		var high: bool = i > 0 or game.pistol.available() <= 4
		var target: Vector3 = _eyes_of(guard) if high else guard.splash_center()
		if guard.species == "Drulepuul":
			target = guard.position + Vector3.UP * (0.81 if high else 0.23)
		await _aim(target)
		_click()
		await _wait(20)
	_check(guard.sleeping, "soak " + id + " at " + str(guard.position))
	print("%.1f s  " % (ticks / 60.0), id, "  water ", game.pistol.available(),
			"  drowsy ", game.drowsiness, " attacks ", throws)


func _vat(id: String) -> void:
	await _refill(game.get_node("Encounter/Vats/" + id))


func _cargo() -> void:
	await _go(0, 26)
	await _duel("Reservoir")
	await _go(0, 13)
	await _vat("Cistern")
	await _go(0, 30)
	await _go(39, 30)
	await _duel("Jeweller")
	await _go(39, 34.5)
	var crate = game.get_node("Courtyard/Salt")
	await _aim(crate.splash_center())
	for i in 6:
		_click()
		await _wait(16)
	_check(crate.broken, "open the cargo stack")
	await _go(39, 42)
	await _go(39, 45)
	_check(game.objective.results().treasure == 1 and game.pistol.pack == 6, "pearl and reserve")
	await _go(39, 30)
	await _go(-38, 30)
	await _duel("Alley")
	await _go(-36, 37)
	await _go(-36, 30)


func _vault() -> void:
	# Drop behind the stalls and enter the vault from its unblocked side.
	await _go(-19, -31)
	await _duel("Vault")
	await _go(-19, -41)
	await _go(-32, -41.5)
	await _go(-34, -44)
	var score: Dictionary = game.objective.results()
	_check(score.secrets == 1 and score.treasure == 2, "vault and second pearl")
	await _go(-32, -41.5)
	await _go(6, -41)
	await _duel("Cellar")
	await _go(20, -41)
	await _go(20, -31)
	await _duel("Caravan")
	await _go(5, -26)
	await _go(5, 13)
	await _go(0, 13)
	await _vat("Cistern")
	await _go(0, 30)


func _potters() -> void:
	await _go(-30, 30)
	await _go(-29.05, 22)
	await _vat("Spice")
	await _go(-30, 18)
	await _duel("Left")
	await _duel("Right")
	await _go(-30, 2)
	await _duel("Awning")
	await _go(-32, -7)
	await _duel("Porter")
	await _go(-30, -12)
	await _go(-36, -16)
	await _vat("Kiln")
	await _go(-34, -19)
	await _go(-34, -38, 0.28)
	await _duel("Spice")
	await _go(-18, -39)
	await _duel("HoistWest")


func _quay() -> void:
	await _go(32, 30)
	await _go(34, 21)
	await _duel("Fishmonger")
	await _vat("Quay")
	await _go(34, 17)
	await _go(42, 17)
	await _duel("Rigger")
	await _go(42, 2)
	await _duel("Barge")
	await _go(42, -9)
	await _go(46, -14)
	await _vat("Dock")
	await _go(46, -16)
	await _go(49, -16)
	await _duel("Capstan")
	await _go(49, -27)
	await _go(31, -27, 0.29)
	await _go(31, -31)
	await _duel("Salt")
	await _go(31, -39)
	await _go(22, -39)
	await _duel("HoistEast")


func _return_over_market() -> void:
	await _go(0, -39, 0.02)
	_check(game.objective.has_key and player.position.y > 5.95, "reach key on gallery")
	await _go(4, -40)
	await _vat("Hoist")
	await _go(9, -37)
	await _go(9, -23)
	await _duel("Beam", 72)
	await _go(9, -12)
	await _go(-12, -12)
	await _go(-12, -3)
	await _duel("Walkway")
	await _go(-12, 22)
	await _go(0, 22)
	_check(player.position.y > 5.95, "stay on walkway")
	await _go(0, 34, -0.25)
	_check(player.position.y < 0.05, "drop to entrance")
	await _go(0, 56)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var route: String = "west" if args.is_empty() else args[0]
	var difficulty := ["easy", "medium", "hard"].find(args[1] if args.size() > 1 else "medium")
	if difficulty < 0 or route not in ["west", "east", "full"]:
		quit(1)
		return
	game = load("res://bucket_bazaar_trial.tscn").instantiate()
	game.difficulty = difficulty
	root.add_child(game)
	player = game.player
	eyes = game.eyes
	await _wait(38)
	await _go(0, 43, -0.14)
	_check(game.shield == 1, "take the entrance shell")
	await _duel("Scout", 23)
	await _go(0, 36)
	await _duel("Toll", 100)
	await _go(0, 30)
	if route == "full":
		await _cargo()
	if route != "east":
		await _potters()
	if route == "full":
		await _vault()
	if route != "west":
		await _quay()
	await _return_over_market()
	_check(game.objective.complete and throws > 0, "finish under attack")
	_check(game.pistol.slot == 1 and not game.pistol.owns(3), "starter only")
	if route == "full":
		_check(game.objective.results() == game.objective.totals(), "all three scores complete")
	else:
		_check(game.objective.results().kills == 10, "clear the ten guards on this route")
	print("RESULT ", route, " mode ", difficulty, " %.1f s, %.1f m, " % [ticks / 60.0, distance],
			fired, " shots, ", throws, " attacks, peak ", peak, " water ", game.pistol.available(),
			" score ", game.objective.results(), "/", game.objective.totals())
	await _wait(72)
	quit(1 if failed else 0)
