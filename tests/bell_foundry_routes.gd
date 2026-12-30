extends "mine_run.gd"
## Exercise the same player input as the standalone trial. Keep the starter
## pistol and jump the wave to stay within reach of the lowered head.
const Heavy := preload("res://campaign/ouwe_logger.gd")
const Phase := Heavy.Phase


func _slam(id: String) -> void:
	var guard: Heavy = game.watch.get_node(id)
	var jumped := false
	var help := guard.partner
	await _aim(guard.head_center())
	for i in 1200:
		if guard.sleeping:
			break
		if guard.phase == Phase.STRIKE and not jumped:
			jumped = true
			_key(KEY_SPACE, true)
			_key(KEY_SPACE, false)
		if guard.phase == Phase.REST:
			jumped = false
			if help and not help.sleeping:
				await _duel(help.name, 0)
			elif game.pistol.ready_to_fire():
				var to := guard.head_center() - eyes.global_position
				if -eyes.global_basis.z.dot(to.normalized()) > 0.999 and to.length() < 9.95:
					_click()
		await _follow(guard, 1)
	_check(guard.sleeping, "soak %s at %s, soak %s" % [id, guard.position, guard._soak])
	print("%.1f s  " % (ticks / 60.0), id, " water ", game.pistol.available(),
			" drowsy ", game.drowsiness, " attacks ", throws, " at ", player.position)


func _gnat(id: String) -> void:
	var guard = game.watch.get_node(id)
	await _aim(guard.head_center())
	for i in 8:
		if guard.sleeping:
			break
		_click()
		await _follow(guard, 14)
	_check(guard.sleeping, "soak " + id)


func _fill(id: String, x: float, z: float) -> void:
	await _go(x, z)
	await _vat(id)


func _secret() -> void:
	await _fill("Cast", -34, -51)
	await _go(-24, -50, 0.35)
	await _jumper("Copper")
	await _fill("Hoist", -16, -51)
	await _go(-6, -50, 0.35)
	await _duel("Tin")
	await _go(2, -51)
	_check(game.objective.results().secrets == 1, "climb inside the great bell")
	await _go(-16, -50, -0.32)
	await _go(-34, -50, -0.32)
	if route == "sweep":
		await _fill("Cast", -34, -51)
		await _go(-37, -51)
		await _go(-39, -54)
		await _duel("Shale")
		await _go(-32.5, -54)
		await _go(-32.5, -57)
		await _go(-28, -57)
		await _duel("Cinder")
		await _go(-32.5, -57)
		await _go(-32.5, -54)
		await _go(-32, -52)
		await _go(-34, -50)


func _start() -> void:
	await _go(0, 51)
	await _slam("Smith")
	await _fill("Home", 1.1, 45)
	await _duel("Firebox")
	await _go(-1, 43)
	await _duel("Grit")
	await _fill("Home", 1.1, 45)


func _west() -> void:
	await _fill("West", -12, 49)
	await _go(-17, 49)
	await _duel("Bellows")
	await _duel("Tongs")
	await _go(-27, 49)
	await _jumper("Soot")
	await _fill("Mallet", -30, 49)
	if route == "sweep":
		await _go(-46, 49)
		await _duel("Spout")
		await _go(-47, 51)
		await _duel("Coals")
		await _go(-48, 44)
	await _go(-36, 44)
	await _go(-38, 40)
	await _vat("Ladle")
	await _duel("Boss")
	await _go(-38, 32)
	await _duel("Pig")
	await _fill("Silt", -38, 21)
	await _go(-38, 17)
	await _slam("Dross")
	await _go(-38, 10)
	await _fill("Clay", -34, 3)
	await _go(-36, 1)
	await _roller("Grate")
	await _go(-38, 1)
	await _go(-44, 4)
	await _jumper("Fork")
	await _go(-44, 5)
	await _go(-44, 2)
	await _go(-44, -3)
	await _duel("Fume")
	await _go(-45, -8)
	await _fill("Pour", -40, -10)
	await _go(-41, -16)
	await _duel("Ember")
	await _go(-40, -23.8)
	await _jumper("Slug")
	await _fill("Brick", -40.2, -23.8)
	await _go(-38.5, -24)
	if route == "sweep":
		# Approach the upper west gallery from the far stairs.
		await _go(-40, -31)
		await _go(-49, -31)
		await _climber("Clip")
		await _go(-47, -31)
		await _go(-47, -16, 0.37)
		await _jumper("Span")
		await _fill("Flue", -47, -13)
		await _go(-47, -10)
		await _duel("Peen")
		await _go(-45, -1)
		await _duel("Heat")
		await _fill("Deck", -45, 1)
		await _go(-45, 9)
		await _duel("Kiln")
		await _go(-45, 1)
		await _vat("Deck")
		await _go(-47, -11)
		await _go(-47, -30, -0.3)
		await _go(-40, -31)
	await _go(-40, -34)
	await _gnat("Ladle")
	await _go(-35, -39)
	await _duel("Stream")
	await _duel("Cloud")
	if route in ["bell", "sweep"]:
		await _go(-34, -43)
		await _go(-34, -50)
		await _secret()
		await _go(-34, -43)
		await _go(-34, -39)
	await _go(-29, -39)
	await _fill("Quay", -24, -39)
	await _duel("Spoke")
	await _fill("Gong", -16, -39)
	await _go(-17.5 if route in ["bell", "sweep"] else -17.0, -36)
	await _go(-13, -38)
	await _go(-9, -38)
	await _go(-8, -44)


func _east() -> void:
	await _fill("East", 12, 49)
	await _go(18, 49)
	await _duel("Breeze")
	await _duel("Gale")
	await _go(26, 49)
	await _go(27, 46)
	await _duel("Clamp")
	if route == "sweep":
		await _go(27, 52)
		await _duel("Bar")
	await _fill("Tong", 30, 49)
	await _go(38, 50)
	await _go(45, 52)
	await _go(48, 52)
	await _go(48, 47)
	await _jumper("Oxide")
	await _duel("Pail")
	await _go(48, 52)
	await _go(42, 52)
	await _fill("Stair", 41, 49)
	await _go(41, 33, 0.32)
	await _duel("Stroke")
	await _fill("Tower", 41, 30)
	await _go(47, 22)
	await _roller("Press")
	await _go(48, 17)
	await _climber("Hook")
	await _go(46, 11)
	await _duel("Hammer")
	await _fill("Steam", 46, 7)
	await _go(46, 5)
	await _go(39, 5)
	await _duel("Mallet")
	await _fill("Basin", 36, -1)
	await _go(36, -3)
	await _slam("Founder")
	await _go(36, -10)
	await _fill("Melt", 41, -14)
	await _go(41, -16)
	await _go(44, -17)
	await _duel("Hearth")
	await _go(43, -20)
	await _duel("Rail")
	await _go(51, -25)
	await _go(51, -27)
	await _go(40, -27)
	await _duel("Scrap")
	await _fill("Zinc", 41, -29)
	await _go(41, -34)
	await _go(41, -49, -0.3)
	await _jumper("Iron")
	await _go(41, -51)
	await _fill("Sand", 41, -49)
	if route == "sweep":
		await _go(37, -54)
		await _duel("Pewter")
		await _fill("Sand", 41, -49)
	await _go(36, -49)
	await _go(34, -47)
	await _gnat("Quench")
	await _go(30, -46)
	await _duel("Vat")
	await _vat("Cup")
	await _go(28, -44)
	await _go(23, -45)
	await _duel("Alloy")
	await _go(20, -44)
	await _go(18, -39)
	await _fill("Tray", 16, -39)
	await _go(13, -39)
	await _go(9, -38)
	await _duel("Patina")
	await _go(8, -44)
	await _go(5, -44)


func _round_rail() -> void:
	await _go(-2.8, -4)
	await _go(-2.8, 1)
	await _go(0, 1)


func _return_lane() -> void:
	await _slam("Carillon")
	await _go(0, -45)
	_check(game.objective.has_key, "take the key under the bell")
	await _go(0, -47)
	await _fill("Tongue", 3, -45)
	if route == "sweep":
		await _go(0, -47)
		await _go(0, -51)
		await _roller("Brass")
		await _go(0, -54)
		await _duel("Tongue")
		await _fill("Ring", 4.8, -59)
		await _go(0, -54)
		await _go(0, -47)
	await _go(0, -37)
	await _duel("Bore")
	await _fill("Central", 0, -33)
	await _go(1, -22)
	await _jumper("Steel")
	await _fill("Wall", 1, -21)
	await _go(2, -11)
	await _duel("Spark")
	await _go(0, -10)
	await _duel("Vapour")
	await _vat("Crown")
	await _round_rail()
	await _go(1.7, 3.8)
	await _slam("Muffle")
	if route == "sweep":
		await _fill("Ember", 0, 0)
		await _go(0, 4)
		await _go(-9, 4)
		await _duel("Ash")
		await _fill("Link", -14, 4)
		await _go(0, 4)
	await _go(0, 14)
	await _vat("Clinker")
	await _jumper("Rod")
	await _go(0, 20)
	await _duel("Tong")
	# Continue through the shutter and loop back via the east deck for a full score.
	if route == "sweep":
		await _go(0, 32)
		await _fill("Home", 1.1, 45)
		await _east()
		await _go(0, -39)
		await _go(0, -33)
		await _go(1, -22)
		await _go(2, -11)
		await _go(0, -10)
		await _round_rail()
	await _go(0, 32)
	await _go(0, 64.7)


func _run() -> void:
	headshot_reserve = 18
	var args := OS.get_cmdline_user_args()
	route = "east" if args.is_empty() else args[0]
	mode = ["easy", "medium", "hard"].find(args[1] if args.size() > 1 else "medium")
	if mode < 0 or route not in ["east", "west", "bell", "sweep"] or (route in ["bell", "sweep"] and mode != 1):
		printerr("Use east or west with easy, medium or hard, or use bell medium or sweep medium.")
		quit(1)
		return
	game = load("res://bell_foundry_trial.tscn").instantiate()
	game.difficulty = mode
	root.add_child(game)
	player = game.player
	eyes = game.eyes
	await _start()
	if route == "east":
		await _east()
	else:
		await _west()
	await _return_lane()
	var score: Dictionary = game.objective.results()
	_check(game.objective.complete and throws > 0, "finish under fire")
	if route == "sweep":
		_check(score == game.objective.totals(), "all guards, secrets and treasure")
	elif route in ["bell", "east"]:
		_check(score.treasure == 1, "collect the pearl on this route")
	for slot in range(2, 7):
		_check(game.pistol.slot == 1 and not game.pistol.owns(slot), "pistol only")
	print("RESULT ", route, " mode ", mode, " %.1f s, %.1f m, " % [ticks / 60.0, distance],
			fired, " shots, ", throws, " attacks, peak ", peak, " water ", game.pistol.available(),
			" score ", score, "/", game.objective.totals())
	await _wait(72)
	quit(1 if failed else 0)
