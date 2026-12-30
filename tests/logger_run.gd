extends "mine_run.gd"
## Play with keyboard and mouse events. Start by trying the dry crust. Back
## out of the first ring, then jump on the downswing to hold firing range.
const Heavy := preload("res://campaign/ouwe_logger.gd")
const Phase := Heavy.Phase


func _fight(actor: Heavy, paired: bool, heavy_first := false) -> void:
	var slams := 0
	var seen := false
	var jumped := false
	var backing := false
	var partner := paired and not heavy_first
	await _aim(actor.head_center())
	for tick in 1200:
		if actor.sleeping:
			break
		if actor.phase == Phase.LIFT and not seen:
			seen = true
			slams += 1
			if slams == 1 and not paired:
				_click()
				await _follow(actor, 10)
				_check(actor._soak == 0 and actor.armoured, "opening jet glances off the dry crust")
				_key(KEY_S, true)
				backing = true
		if actor.phase == Phase.STRIKE and not backing and not jumped:
			jumped = true
			_key(KEY_SPACE, true)
			_key(KEY_SPACE, false)
		if actor.phase == Phase.IMPACT and backing:
			_key(KEY_S, false)
			backing = false
		if actor.phase == Phase.REST:
			seen = false
			jumped = false
			if partner:
				partner = false
				await _duel("Ringer", 0)
			elif game.pistol.ready_to_fire():
				var to: Vector3 = actor.head_center() - eyes.global_position
				if -eyes.global_basis.z.dot(to.normalized()) > 0.999 and to.length() < 9.95:
					_click()
		await _follow(actor, 1)
	_check(actor.sleeping and slams >= mode + 1, "soak " + actor.name)
	print("%.2f " % (ticks / 60.0), actor.name, " asleep after ", slams, " slams, shots ", fired,
			" water ", game.pistol.available(), " drowsy ", game.drowsiness, " at ", player.position)
	await _wait(38)


func _sidestep() -> void:
	await _go(0, 14.4, 0.08)
	var smith: Heavy = game.guards[0]
	for i in 200:
		if smith.phase == Phase.LIFT:
			break
		await _follow(smith, 1)
	_check(smith.phase == Phase.LIFT, "face the raised forepaws")
	await _follow(smith, 12)
	_key(KEY_A, true)
	await _wait(35)
	_key(KEY_A, false)
	await _wait(70)
	_check(game.drowsiness == 38 and throws == 1, "a short walking sidestep leaves feet inside the rim")
	print("RESULT sidestep peak ", peak, " at ", player.position)


func _bypass() -> void:
	await _go(-5, 12)
	await _go(-9, 6)
	await _go(-9, -7)
	await _go(-8, -15)
	await _go(0, -22)
	await _go(8, -16)
	await _go(9, -6)
	await _go(9, 2)
	await _go(9, 10)
	await _go(0, 16)
	await _go(0, 21.6)
	var score: Dictionary = game.objective.results()
	_check(game.objective.complete and score.kills == 0 and fired == 0, "return with key alone")
	print("RESULT bypass %.1f s, %.1f m, " % [ticks / 60.0, distance], throws, " attacks, peak ", peak, " ", score)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var test := args[0] if not args.is_empty() else "medium"
	mode = ["easy", "medium", "hard"].find(test)
	if test in ["sidestep", "bypass"]:
		mode = 1
	elif test == "pressure":
		mode = 2
	if mode < 0:
		quit(1)
		return
	game = load("res://bell_yard_trial.tscn").instantiate()
	game.difficulty = mode
	root.add_child(game)
	player = game.player
	eyes = game.eyes
	headshot_reserve = 18
	if test in ["sidestep", "bypass"]:
		if test == "sidestep":
			await _sidestep()
		else:
			await _bypass()
		quit(1 if failed else 0)
		return
	await _go(0, 14.4, 0.08)
	await _fight(game.guards[0], false)
	_check(game.drowsiness == 0, "dodge the unaided slams")
	await _go(6, 11)
	await _go(11, 9)
	await _go(9.6, 5)
	await _vat("Press")
	await _go(0, 1.5)
	_check(game.shield == 2, "take the coral shell")
	await _go(0, -4)
	await _go(1, -7, 0.13)
	await _fight(game.guards[1], true, test == "pressure")
	if test == "pressure":
		_check(game.shield == 0 and peak >= 12 and not game.guards[2].sleeping,
				"ignoring the Korrel costs both shield charges and drowsiness")
		print("RESULT pressure ", throws, " attacks, peak ", peak,
				" shield ", game.shield, " water ", game.pistol.available())
		await _duel("Ringer", 0)
	await _go(-10, -9)
	await _go(-17, -12)
	await _go(-10, -12)
	await _go(0, -22)
	_check(game.objective.has_key, "take the key at the bell")
	await _go(0, -6)
	await _go(0, 4)
	await _go(0, 21.6)
	var score: Dictionary = game.objective.results()
	_check(game.objective.complete and score == game.objective.totals(), "both heavies, partner, pearls and secret")
	_check(game.pistol.slot == 1 and throws >= 3, "pistol under fire")
	print("RESULT Bell Yard mode ", mode, " %.1f s, %.1f m, " % [ticks / 60.0, distance],
			fired, " shots, ", throws, " attacks, peak ", peak, " shield ", game.shield, " water ", game.pistol.available(), " ", score)
	await _wait(78)
	quit(1 if failed else 0)
