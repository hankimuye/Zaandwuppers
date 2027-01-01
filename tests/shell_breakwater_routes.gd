extends "sunken_run.gd"
## Play with the starting pistol. Target choice is scripted. Only keyboard
## and mouse events move the player, fire, refill or collect the key.


func _entry() -> void:
	await _go(-46, 52)
	await _shell("Cockle")
	await _duel("Gaff")
	await _go(-46, 47)
	await _fill("Dock", -46.3, 39)
	await _duel("Mend")
	await _duel("Creel")
	if route == "full":
		await _go(-50, 37)
		await _duel("Knot")


func _high() -> void:
	await _fill("Fork", -49.8, 30)
	await _go(-50, 14, 0.32)
	await _duel("Luff")
	await _fill("Mast", -50, 10)
	await _duel("Stern")
	await _go(-50, 6)
	await _jumper("Rope")
	await _go(-50, -4)
	await _go(-50, -19, 0.33)
	await _duel("Hood")
	await _vat("Crown")
	await _go(-50, -24)
	await _shell("Spiral")
	await _go(-50, -29)
	await _duel("Lure")
	await _fill("Spire", -50.9, -39)
	if route == "full":
		await _go(-51, -43)
		await _gnat("Wind")
		await _go(-51, -45)
		await _duel("Vane")
		await _fill("Nest", -47.2, -48)
		await _go(-55, -51)
		await _go(-50, -40)
	await _go(-44, -40)
	await _roller("Crimp")
	await _go(-33, -40)
	await _duel("Fife")
	await _fill("Pipe", -30, -40)
	await _go(-19, -40)
	await _jumper("Drum")
	await _go(-19, -51)
	await _duel("Shanty")
	await _vat("Bell")
	await _go(-9, -51)
	await _duel("Bell")
	await _go(1, -51)
	await _duel("Nail")
	await _go(2, -51)
	await _fill("Gong", 7, -51)
	await _go(7, -47)
	await _roller("Pitch")
	await _go(8, -41)
	await _go(15, -41)
	await _duel("Hook")
	await _fill("Rope", 18, -41)
	await _go(27, -41)
	await _jumper("Sinker")
	await _go(32, -41)
	await _duel("Bait")
	await _fill("Gust", 41, -41)
	await _duel("Cross")
	await _go(50, -41)
	await _duel("Breeze")
	await _go(50, -30)
	await _duel("Spray")
	await _vat("Panel")
	await _go(50, -18)
	await _go(50, -4, -0.32)
	await _roller("Tack")
	if game.pistol.available() < 10:
		# Get clear of the rim, then step in square for a deeper dip.
		await _go(49, -4)
		await _fill("Flare", 50.1, -3)
	else:
		await _fill("Flare", 50, -3)
	await _go(50, 3)
	await _duel("Reel")
	await _go(50, 7)
	await _duel("Cleat")
	await _fill("Light", 50, 14)
	await _go(50, 30, -0.32)
	await _jumper("Dusk")
	await _vat("Beach")


func _low() -> void:
	await _go(-46, 41)
	await _fill("Reef", -30, 40)
	await _go(-27, 37)
	await _go(-30, 38)
	await _roller("Cork")
	# Deal with the jetty patrol here. Once alerted they can pursue
	# down the entire low route and leave the bridge undefended.
	await _duel("Jetty")
	await _go(-26, 43)
	await _go(-22, 44)
	await _duel("Fuse")
	await _go(-26, 43)
	await _go(-27, 38)
	await _go(-30, 26)
	await _duel("Float")
	await _fill("Foam", -30, 22)
	await _go(-33, 17)
	await _duel("Kelp")
	await _fill("Cellar", -34, 6)
	await _go(-34, 0)
	await _climber("Loft")
	await _go(-34, -6)
	await _duel("Break")
	await _fill("Channel", -32.3, -13)
	await _go(-32, -19)
	await _go(-36, -19)
	await _go(-38, -24)
	await _shell("Whelk", KEY_D)
	await _fill("Sound", -34, -24.2)
	await _go(-32, -24)
	await _duel("Auger")
	await _go(-20, -24)
	await _jumper("Chisel")
	await _fill("Column", -12, -23)
	if route == "full":
		await _vault()
	await _go(-12, -20)
	await _duel("Chain")
	await _go(-12, -14)
	await _go(-5, -13)
	await _fill("Silt", -4.8, -10.2)
	await _roller("Rivet")
	await _go(2, -7)
	await _duel("Spar")
	if mode == 2:
		await _go(4, -8)
	await _fill("Pool", 2, 5)
	await _go(8, 5)
	await _climber("Lintel")
	await _go(13, 5)
	await _duel("Brine")
	await _go(14, 7)
	await _fill("Bay", 21, 5)
	await _go(27, 5)
	await _duel("Plank")
	await _go(30, 6)
	await _go(28, 12)
	await _jumper("Bolt")
	await _fill("Surf", 29, 20)
	await _duel("Lime")
	await _go(29, 26)
	await _duel("Trowel")
	await _fill("Brick", 29, 36)
	await _go(29, 34)
	await _go(26, 35)
	await _go(26, 37.5)
	await _go(38, 37)


func _vault() -> void:
	await _go(-14, -33)
	await _go(-14, -37)
	await _gnat("Lamp")
	await _fill("Hollow", -12, -44)
	await _duel("Wick")
	await _go(-12, -42)
	await _go(-21, -42)
	await _duel("Cob")
	await _go(-12, -42)
	await _fill("Hollow", -12, -44)
	await _go(-3, -44)
	await _duel("Echo")
	await _go(0, -53)
	await _go(0, -44)
	await _go(8, -44)
	await _duel("Gunwale")
	await _fill("Vault", 11, -44)
	await _go(20, -44)
	await _jumper("Stave")
	await _fill("Dune", 28, -40)
	await _go(29, -37)
	await _duel("Cove")
	await _go(27, -44)
	await _go(-12, -44)
	await _go(-12, -38)
	await _go(-14, -34)
	await _fill("Column", -12, -23)


func _links() -> void:
	# Return along the parapet and investigate both intermediate landings.
	await _go(50, 14, 0.32)
	await _go(50, -4)
	await _go(50, -19, 0.32)
	await _go(50, -41)
	await _go(28, -41)
	await _go(28, -36)
	await _go(28, -22, -0.32)
	await _duel("Tin")
	await _go(28, -18)
	await _jumper("Oxide")
	await _fill("Metal", 28, -16)
	await _go(28, -22)
	await _go(28, -37, 0.32)
	await _go(28, -41)
	await _go(7, -41)
	await _go(7, -51)
	await _go(-19, -51)
	await _go(-19, -40)
	await _go(-50, -40)
	await _go(-50, -18)
	await _go(-50, -3, -0.32)
	await _go(-50, 8)
	await _go(-43, 8)
	await _duel("Bobbin")
	await _fill("Loom", -32, 8)
	await _duel("Cloth")
	await _go(-21, 8)
	await _duel("Spool")
	await _fill("Cord", -12, 8)
	await _go(-50, 8)
	await _go(-50, 15)
	await _go(-50, 30, -0.32)
	await _go(-46, 36)


func _dive() -> void:
	await _go(46, 48, -0.5)
	_key(KEY_C, true)
	await _wait(73)
	_key(KEY_C, false)
	_check(player.underwater and not game.objective.has_key, "dive in front of the shell")
	await _go(46, 54, 0.0)
	_check(game.objective.has_key and player.underwater, "take the key below the shell")
	_check(not game.objective.exit_ready, "the key alone leaves the bridge retracted")
	await _pull("Pearl")
	_check(player.underwater and game.objective.exit_ready, "open the bridge while submerged")
	if route == "full":
		await _go(42, 56, 0.0)
		await _go(50, 56, 0.0)
		await _go(46, 53, 0.0)
	await _go(46, 48, 0.0)
	_check(player.air > 0, "return to open water in one breath")
	_key(KEY_SPACE, true)
	await _wait(72)
	_key(KEY_SPACE, false)
	_check(player.swimming and not player.underwater, "surface between the steps")


func _home() -> void:
	await _go(48, 38)
	if route == "low":
		await _jumper("Dusk")
	await _shell("Conch")
	await _go(46, 41)
	await _duel("Lode")
	var recover: bool = game.drowsiness >= 60
	if recover:
		# Take the landing drink and refill behind the arch before
		# exposing ourselves to the thrower on the bridge approach.
		await _go(50, 30)
		await _go(48, 37)
		await _fill("Shell", 46, 39.6)
	await _dive()
	await _go(38, 48)
	_check(not player.swimming and player.position.y > -0.05, "walk out on the west steps")
	if recover:
		await _go(37, 49)
	else:
		await _go(36, 47)
	await _duel("Hull")
	if recover:
		await _go(27, 50)
	await _go(25, 47)
	await _roller("Keel")
	await _fill("Bank", 14, 47)
	await _go(-7, 47)
	if route == "high":
		await _duel("Fuse")
	await _go(-13, 47)
	if route == "high":
		await _duel("Jetty")
	await _go(-46, 47)
	await _go(-46, 63.6)


# Stop at the next turn so the same comparison works before either loss.
# Neither a forced defeat nor a kill quota is a campaign requirement.
func _sprint() -> void:
	for point in [Vector2(-30, 41), Vector2(-30, 18), Vector2(-34, 11),
			Vector2(-32, -19), Vector2(-36, -19), Vector2(-36, -24), Vector2(-12, -24)]:
		await _go(point.x, point.y)
	_check(fired == 0 and not game.objective.has_key and throws > 0, "sprint under fire")
	_check(mode == 0 or peak > 0, "running straight through the bend has a cost")
	print("RESULT rush mode ", mode, " %.1f s, %.1f m, " % [ticks / 60.0, distance],
			throws, " attacks, peak ", peak)


func _run() -> void:
	headshot_reserve = 18
	var args := OS.get_cmdline_user_args()
	route = "high" if args.is_empty() else args[0]
	mode = ["easy", "medium", "hard"].find(args[1] if args.size() > 1 else "medium")
	if mode < 0 or route not in ["high", "low", "full", "rush"]:
		quit(1)
		return
	game = load("res://shell_breakwater_trial.tscn").instantiate()
	game.difficulty = mode
	root.add_child(game)
	player = game.player
	eyes = game.eyes
	if route == "rush":
		await _sprint()
		quit(1 if failed else 0)
		return
	await _entry()
	if route != "low":
		await _high()
	if route == "full":
		await _links()
	if route != "high":
		await _low()
	await _home()
	var score: Dictionary = game.objective.results()
	if route == "full":
		_check_sweep(4)
	_check(game.objective.complete and throws > 0, "finish under fire")
	for slot in range(2, 7):
		_check(game.pistol.slot == 1 and not game.pistol.owns(slot), "pistol only")
	print("RESULT ", route, " mode ", mode, " %.1f s, %.1f m, " % [ticks / 60.0, distance],
			fired, " shots, ", throws, " attacks, peak ", peak, " water ", game.pistol.available(),
			" score ", score, "/", game.objective.totals())
	await _wait(72)
	quit(1 if failed else 0)
