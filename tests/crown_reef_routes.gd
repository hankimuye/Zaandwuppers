extends "sunken_run.gd"
## Keyboard and mouse runs with the starter pistol. Both ascents join at the arch.


func _below() -> void:
	await _go(34, 9)
	await _duel("Peel")
	await _go(27, 9)
	await _duel("Stern")
	await _fill("Cut", 23, 9.8)
	await _go(20, 9)
	await _go(17, 9)
	await _duel("Prow")
	await _go(15, 9)
	await _fill("Spring", 7.2, 9)
	await _go(6, 1)
	await _go(4, -1)
	await _duel("Pond")
	await _go(-5, 0)
	await _shell("Shelf", KEY_D)
	await _go(-5, -4)
	await _duel("Nail")
	await _fill("Low", -10.8, -7)
	await _go(-15, -9)
	await _duel("Dross")
	await _go(-11, -9)
	await _go(-9, -16)
	await _go(0, -16)
	await _storm("Grotto")
	await _go(0, -18)
	await _fill("PearlBed", 1.05, -18)
	await _go(0, -25)
	await _duel("Rill")
	await _fill("Shaft", -3, -25.95)
	await _go(0, -20)
	await _go(6, -20)
	await _duel("Salt")
	await _go(9, -20)
	await _jumper("Lode")
	await _go(0, -20)
	await _fill("PearlBed", 1.05, -18)
	await _go(3, -14)
	await _go(-5, -1)
	await _go(-7, 6)
	await _jumper("Moor")
	await _go(-5, -1)
	await _go(6, -1)
	await _go(8, 9)
	await _go(23, 9)
	await _go(36, 9)


func _shells() -> void:
	await _fill("Star", 12, 49)
	await _duel("Mint")
	await _duel("Flute")
	await _go(23, 49)
	if route == "sweep":
		await _go(31, 52)
		await _duel("Rampart")
		await _go(38, 52)
		await _jumper("Quill")
		await _fill("Spar", 40.8, 48.8)
		await _go(42, 44)
		await _duel("Edge")
		await _go(38, 45)
		await _go(36, 49)
	await _fill("Conch", 31, 49)
	await _go(29, 49)
	await _go(31, 44)
	await _go(31, 39)
	await _shell("Conch")
	await _go(31, 35)
	await _duel("Winkle")
	await _fill("Inlet", 31, 30)
	await _go(31, 27)
	await _go(36, 27)
	await _duel("Chip")
	if route == "sweep":
		await _go(41, 25)
		await _duel("Dock")
		await _go(38, 26)
	await _fill("Pearl", 36, 25.4)
	await _go(34, 22)
	await _go(36, 22)
	await _shell("Clam", KEY_D)
	if player.position.x < 34.0:
		await _go(36, 21)
	await _fill("Clam", 36, 11)
	await _go(36, 9)
	await _jumper("Fret")
	if route == "sweep":
		await _below()
	await _go(36, 0)
	if route == "sweep":
		await _go(39, -1)
		await _go(43, 0)
		await _climber("Lace")
		await _vat("Lace")
		await _go(44, -4)
		await _duel("Tusk")
		await _go(43, 0)
		await _go(36, 0)
	await _fill("Foot", 36, -2)
	await _go(36, -17, 0.32)
	await _storm("Curl")
	await _vat("Curl")
	await _go(36, -20)
	if route == "sweep":
		await _go(40, -19)
		await _duel("Sill")
		await _go(36, -20)
	await _go(28, -20)
	if route == "sweep":
		await _go(22, -20)
		await _duel("Lime")
		await _go(28, -20)
		await _vat("Heel")
	await _go(28, -38, 0.32)
	await _shell("Cove")
	await _fill("Cove", 28, -37)
	await _go(28, -38)
	if mode == 2:
		# Step off the painted path for a shell before entering the arch.
		await _go(34.5, -42.7)
		_check(game.shield == 2, "take a shell beyond the final step")
		await _go(28, -38)
	if route == "sweep":
		await _go(37, -40)
		await _duel("Rock")
		await _go(40, -43)
		await _go(36, -47)
		await _go(36, -49)
		await _roller("Dusk")
		await _go(36, -52)
		await _go(34, -56)
		await _go(31, -57)
		await _gnat("Mast")
		await _fill("Mast", 23, -57.8)
		await _duel("Kelp")
		await _go(21, -47)
		await _go(21, -43)


func _beach() -> void:
	await _go(-33, 49)
	await _go(-33, 53)
	await _jumper("Gaff")
	await _go(-36, 52)
	await _duel("Pike")
	await _fill("Cask", -43, 50)
	await _go(-44, 40)
	await _roller("Sand")
	await _fill("Lagoon", -42.2, 28)
	await _go(-43, 39)
	await _go(-23, 39)
	await _go(-23, 36)
	await _duel("Hut")
	await _go(-23, 42)
	await _go(-31, 43)


func _overlook() -> void:
	await _go(-43, -13)
	await _go(-35, -13)
	await _roller("Tail")
	await _go(-24, -13)
	await _go(-24, -21)
	await _duel("Moss")
	await _go(-21, -21)
	_check(game.objective.results().treasure == 1, "find the pearl beyond the parapet")
	await _go(-24, -23)
	await _fill("Moss", -24, -29.8)
	await _go(-24, -13)
	await _go(-43, -13)


func _west_tower() -> void:
	await _go(-41, -48)
	await _go(-41, -55)
	await _jumper("Wake")
	await _go(-29, -57)
	await _duel("Drift")
	await _go(-21, -57)
	await _duel("Wave")
	await _fill("Shrine", -16.2, -56)
	await _go(-38, -57)
	await _go(-41, -48)
	await _go(-42, -39)


func _crypt() -> void:
	await _go(8, -52)
	await _go(18, -53)
	await _go(18, -59)
	await _go(14, -59)
	await _go(0, -59, -0.37)
	await _duel("Cave")
	await _fill("Vault", -6, -54)
	await _shell("Vault")
	await _go(-6, -43)
	var score: Dictionary = game.objective.results()
	_check(score.secrets == 1 and score.treasure == 2, "turn beneath the arch for the second pearl")
	await _fill("Vault", -6, -54)
	await _go(-6, -59)
	await _go(0, -59)
	await _go(15, -59, 0.31)
	await _go(18, -59)
	await _go(18, -53)
	await _go(8, -52)
	await _go(0, -51)


func _terraces() -> void:
	await _fill("Port", -12, 49)
	await _duel("Pearl")
	await _duel("Foam")
	if route == "sweep":
		await _go(-17, 53)
		await _go(-17, 49)
	await _go(-31, 49)
	await _duel("Cap")
	await _vat("Rise")
	if route in ["vault", "sweep"]:
		await _beach()
	await _go(-31, 36)
	await _go(-31, 21, 0.3)
	await _storm("Fan")
	await _vat("Fan")
	await _go(-31, 15)
	if route in ["vault", "sweep"]:
		await _go(-26, 12)
		await _duel("Swell")
		await _go(-31, 15)
	await _go(-37, 15)
	await _jumper("Spur")
	await _go(-43, 16)
	await _climber("Grip")
	await _fill("Spur", -42, 17)
	await _go(-43, 8)
	await _go(-43, -8, 0.31)
	await _duel("Red")
	await _vat("Ledge")
	if route in ["vault", "sweep"]:
		await _overlook()
	await _go(-43, -20)
	await _storm("Fire")
	await _fill("Fire", -44, -21)
	await _go(-43, -30)
	await _duel("Quartz")
	await _go(-43, -38)
	await _gnat("Wing")
	await _duel("Bar")
	await _fill("Bay", -42, -39)
	if route in ["vault", "sweep"]:
		await _west_tower()
	await _go(-35, -40)
	await _storm("Spray")
	await _vat("Spray")
	await _go(-23, -40)
	await _duel("Mine")
	await _fill("Mine", -20, -40)
	await _go(-10, -40)


func _summit() -> void:
	if route in ["shells", "sweep"]:
		# Take the supporting Korrel before the heavy can screen it.
		await _duel("Page")
		await _go(6, -37.5)
		await _duel("Ink")
		# On Hard, use the reserve on the crest before the next wave.
		if mode != 2:
			await _fill("Court", 8, -41)
	else:
		await _go(-6, -41)
		await _duel("Ink")
		await _fill("Royal", -8, -41)
	# On the long circuit the logger already controls the centre. Hold the east vat.
	if route != "sweep":
		await _go(0, -40)
	await _slam("Regent")
	await _fill("Royal", -8, -41)
	await _go(-6, -45)
	await _storm("Jewel")
	await _fill("Arch", 0, -51)
	await _duel("Shard")
	await _go(0, -52)
	_check(game.objective.has_key, "take the key beyond the crown")
	await _go(0, -50)
	await _fill("Arch", 0, -51)


func _descend() -> void:
	await _go(0, -37)
	await _vat("Gold")
	await _go(0, -19, -0.4)
	await _storm("Gilt")
	await _vat("Landing")
	await _go(0, -13)
	await _duel("White")
	await _go(0, -9)
	await _vat("Bridge")
	if route in ["vault", "sweep"]:
		if route == "sweep":
			# Leave room between the barrel and the pillar for the crossing.
			await _roller("Crest")
			await _go(0, -5)
		await _go(-6, -7)
		await _jumper("Stone")
		await _go(6, -7)
		await _duel("Needle")
		await _fill("Bridge", 0, -9)
	if route != "sweep":
		await _roller("Crest")
	await _go(0, 0)
	await _vat("Rope")
	await _go(0, 2)
	await _go(0, 17, -0.32)
	await _go(0, 38)


func _run() -> void:
	headshot_reserve = 18
	var args := OS.get_cmdline_user_args()
	route = "terraces" if args.is_empty() else args[0]
	mode = ["easy", "medium", "hard"].find(args[1] if args.size() > 1 else "medium")
	if mode < 0 or route not in ["terraces", "shells", "vault", "sweep"] or (
			route in ["vault", "sweep"] and mode != 1):
		printerr("Choose terraces or shells with easy, medium or hard. Use Medium for vault and sweep.")
		quit(1)
		return
	game = load("res://crown_reef_trial.tscn").instantiate()
	game.difficulty = mode
	root.add_child(game)
	player = game.player
	eyes = game.eyes
	await _go(0, 51)
	await _storm("Tide")
	await _fill("Tide", 0, 45)
	await _go(0, 49)
	if route in ["shells", "sweep"]:
		await _shells()
		await _go(25, -40)
		await _duel("Tile")
		await _fill("Tile", 20, -40)
		await _go(10, -40)
	else:
		await _terraces()
	await _summit()
	if route == "vault":
		await _crypt()
	await _descend()
	if route == "sweep":
		await _go(0, 49)
		await _terraces()
		await _go(0, -40)
		await _go(0, -51)
		await _crypt()
		await _go(0, -37)
		await _go(0, -19, -0.4)
		await _go(0, 2)
		await _go(0, 17, -0.32)
	await _go(0, 64.7)
	var score: Dictionary = game.objective.results()
	_check(game.objective.complete and throws > 0, "finish under fire")
	if route == "sweep":
		_check(score == game.objective.totals(), "all guards, both pearls and the crypt secret")
	if route == "vault":
		_check(score.treasure == 2 and score.secrets == 1, "both pearls and the crypt secret")
	_check(stopped >= 3, "interrupt multiple warnings on the route")
	for slot in range(2, 7):
		_check(game.pistol.slot == 1 and not game.pistol.owns(slot), "pistol only")
	print("RESULT ", route, " mode ", mode, " %.1f s, %.1f m, " % [ticks / 60.0, distance],
			fired, " shots, ", throws, " attacks, peak ", peak, " water ", game.pistol.available(),
			" score ", score, "/", game.objective.totals())
	await _wait(72)
	quit(1 if failed else 0)
