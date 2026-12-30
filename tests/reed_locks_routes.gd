extends "mine_run.gd"
## Walk the actual approaches with a new pistol. The route chooses targets,
## but all movement, firing and dipping go through keyboard and mouse events.


func _gnat(id: String, dodge := false) -> void:
	var guard = game.get_node("Encounter/Guards/" + id)
	await _aim(guard.head_center())
	if dodge:
		for i in 145:
			if guard.winding_up:
				break
			await _follow(guard, 1)
		_check(guard.winding_up, "see the first wing flash")
		await _follow(guard, 9)
		_key(KEY_A, true)
		await _wait(24)
		_key(KEY_A, false)
		for i in 65:
			if guard.phase == guard.Phase.RECOVER:
				break
			await _follow(guard, 1)
		_check(not guard._nip.struck, "sidestep the first nip")
		await _follow(guard, 19)
	else:
		await _follow(guard, 8)
	for i in 8:
		if guard.sleeping:
			break
		_click()
		await _follow(guard, 14)
	_check(guard.sleeping, "soak " + id + " at " + str(guard.position))
	print("%.1f s  " % (ticks / 60.0), id, " water ", game.pistol.available(),
			" drowsy ", game.drowsiness, " attacks ", throws)


func _fill(id: String, x: float, z: float) -> void:
	await _go(x, z)
	await _vat(id)


func _entry() -> void:
	await _gnat("Skiff", true)
	await _go(0, 66)
	await _go(0, 55)
	await _fill("Bow", -1, 52)
	await _duel("Bilge")
	await _duel("Rope")
	await _go(0, 48)
	await _go(0, 45)


func _west() -> void:
	await _go(-11, 45)
	await _duel("Tar")
	await _fill("Port", -14, 47)
	await _go(-19, 45)
	await _duel("Bow")
	await _go(-26, 45)
	await _go(-26, 39)
	await _jumper("Boom")
	await _go(-26, 35)
	if route == "full":
		await _wharf()
	await _fill("Foot", -28, 30)
	await _go(-26, 29)
	await _go(-26, 14, 0.32)
	await _duel("Grip")
	await _go(-26, 9)
	await _duel("Chip")
	await _fill("Loft", -29, 11)
	await _go(-32, 6)
	await _go(-47, 6, 0.32)
	await _duel("BoomArm")
	await _go(-51, 6)
	await _fill("Top", -53, 5)
	await _go(-51, 3)
	await _gnat("Gust")
	await _go(-51, -3)
	await _duel("Gaff")
	await _fill("Rope", -53, -10)
	await _go(-51, -14)
	await _duel("Hoist")
	await _go(-51, -24)
	await _roller("Roller")
	await _go(-51, -26)
	await _fill("High", -49, -26)
	await _go(-51, -36)
	await _duel("Gear")
	await _go(-51, -42)
	await _fill("Rail", -53, -43)
	await _go(-51, -47)
	await _duel("Hook")
	await _go(-51, -50)
	await _go(-46, -50)
	await _go(-31, -50, -0.32)
	await _duel("Chime")
	await _fill("West", -28, -54)
	await _go(-24, -53)
	await _duel("Hinge")
	# Tackle reaches the near edge sooner after the short Easy duel or the wharf detour.
	await _go(-23 if mode == 0 or route == "full" else -22, -53)
	await _jumper("Tackle")
	await _go(-16, -52)
	await _fill("Deck", -13, -54)
	if route != "full":
		await _go(-11, -54)


func _east() -> void:
	if route == "full":
		await _cross()
		await _tolls()
	else:
		await _east_entry()
	await _reed_bend()


func _east_entry() -> void:
	await _go(12, 45)
	await _duel("Pike")
	await _fill("Starboard", 15, 47)
	await _go(19, 45)
	await _duel("Reel")
	await _go(26, 43)
	await _duel("Hopper")
	await _go(26, 37)


func _reed_bend() -> void:
	await _go(30, 30)
	await _fill("Post", 29, 29)
	await _go(31, 26)
	if route != "full":
		await _duel("Mud")
	await _go(31, 18)
	await _go(31, 15)
	await _gnat("Needle")
	await _go(30, 10)
	await _duel("Wing")
	await _fill("Wake", 32, 11)
	await _go(29, 11)
	await _go(29, 5)
	await _go(30, -4)
	await _go(34, -4)
	await _duel("Float")
	await _climber("Clasp")
	await _fill("Rush", 35, -6)
	await _go(42, -7)
	await _duel("Oar")
	await _go(47, -7)
	await _fill("Mill", 50, -10)
	await _go(47, -10)
	await _jumper("Reed")
	await _go(47, -16)
	await _go(47, -20)
	await _gnat("Skate")
	await _go(47, -23)
	await _duel("Rush")
	await _fill("Bollard", 49, -21)
	await _go(47, -34)
	await _fill("Reed", 45, -34)
	await _go(41, -38)
	await _duel("Eel")
	await _duel("Shell")
	if route == "full":
		await _go(31, -38)
		await _go(27, -37)
		await _duel("Knot")
		await _go(19, -33)
		await _go(25, -35)
		await _fill("Inlet", 25, -39)
		await _go(36, -39)
	await _fill("Stone", 40, -42)
	await _go(41, -50)
	await _duel("Foil")
	await _go(37, -52)
	await _go(36, -57)
	await _duel("Sack")
	await _go(35, -55)
	await _fill("Bay", 36, -54)
	await _go(34, -52)
	await _go(19, -52, 0.31)
	await _duel("Tine")
	await _fill("East", 17, -55)
	await _go(14, -52)
	await _go(12, -54)
	await _duel("Hull")
	await _go(10, -53)
	await _duel("Dial")
	await _go(4, -54)


func _home() -> void:
	await _gnat("Sun")
	if route == "west":
		await _go(-3, -54)
		await _duel("Dial")
	await _fill("Helm", -3, -50)
	await _go(0, -55)
	_check(game.objective.has_key, "take the key below the wheel")
	await _go(0, -47)
	await _go(0, -42)
	await _go(0, -27, -0.31)
	await _duel("Gauge")
	await _go(0, -22)
	await _duel("Jet")
	await _go(0, -12)
	await _fill("Tide", -1, -10)
	await _roller("Socket")
	await _go(0, -6)
	await _go(0, 1)
	await _duel("Drain")
	await _fill("Water", -2, 9)
	await _go(0, 10)
	await _gnat("Swift")
	await _go(0, 15)
	await _duel("Bolt")
	await _go(0, 20)
	await _jumper("Spring")
	await _go(0, 27)
	await _go(0, 38)
	await _go(0, 78.6)


# Reverse the high crossing, then take the overhead link to the reed beds.
func _cross() -> void:
	await _go(-22, -53)
	await _go(-30, -50)
	await _go(-31, -44)
	await _duel("Prow")
	await _go(-31, -50)
	await _go(-32, -50)
	await _go(-47, -50, 0.3)
	await _go(-51, -50)
	await _go(-51, 6)
	await _go(-46, 6)
	await _go(-31, 6, -0.3)
	await _go(-15, 6)
	await _duel("Spoke")
	await _fill("Link", -14, 7)
	await _go(2, 6)
	await _duel("Crossbow")
	await _fill("Arm", 16, 7)
	await _go(17, 6)
	await _duel("Band")
	await _go(24, 6)
	await _go(24, 10)
	await _go(24, 25, -0.3)
	await _go(30, 26)
	await _duel("Mud")
	await _go(26, 30)
	await _duel("Hopper")
	await _go(26, 37)
	await _duel("Reel")
	await _go(22, 43)
	await _duel("Pike")
	await _fill("Starboard", 15, 47)
	await _go(26, 43)
	await _go(26, 37)


func _wharf() -> void:
	await _fill("Red", -28, 36)
	await _go(-31, 41)
	await _duel("Netter")
	await _fill("Net", -37, 42)
	await _go(-40, 38)
	await _duel("Rind")
	await _go(-42, 37)
	await _go(-51, 38)
	await _go(-51, 34)
	await _roller("Fender")
	await _go(-49, 31)
	await _go(-49, 28)
	await _climber("Loft")
	await _go(-47, 22)
	await _go(-47, 11)
	await _go(-44, 11)
	await _go(-41, 11)
	await _duel("Billet")
	await _fill("Cut", -43, 9)
	await _go(-45, 4)
	await _go(-40, 6)
	await _go(-33, 6)
	await _gnat("Gleam")
	await _go(-29, 5)
	await _go(-29, -3)
	await _duel("Skein")
	await _go(-29, -12)
	await _fill("Pier", -29, -16)
	await _go(-31, -18)
	await _duel("Pontoon")
	await _go(-45, -19)
	await _go(-27, -19)
	await _duel("Slip")
	await _go(-26, -20)
	await _go(-26, -27)
	await _go(-25, -31)
	await _duel("Wrench")
	await _go(-27, -36)
	await _go(-27, -23)
	await _go(-27, 8)
	await _go(-32, 13)
	await _go(-32, 32)
	await _go(-26, 32)
	await _go(-26, 35)


func _tolls() -> void:
	await _fill("Blue", 27, 40)
	await _go(31, 42)
	await _duel("Hemp")
	await _fill("Line", 38, 47)
	await _go(45, 39)
	await _gnat("Midge")
	await _go(46, 36)
	await _duel("Toll")
	await _fill("Keel", 46, 32)
	await _go(54, 36)
	await _go(54, 55)
	await _duel("Lens")
	await _go(31, 55)
	await _go(35, 55)
	await _go(36, 44)
	await _go(31, 38)
	await _go(26, 37)


func _run() -> void:
	headshot_reserve = 18
	var args := OS.get_cmdline_user_args()
	route = "west" if args.is_empty() else args[0]
	mode = ["easy", "medium", "hard"].find(args[1] if args.size() > 1 else "medium")
	if mode < 0 or route not in ["west", "east", "full"]:
		quit(1)
		return
	game = load("res://reed_locks_trial.tscn").instantiate()
	game.difficulty = mode
	root.add_child(game)
	player = game.player
	eyes = game.eyes
	await _entry()
	if route != "east":
		await _west()
	if route != "west":
		await _east()
	await _home()
	var score: Dictionary = game.objective.results()
	if route == "full":
		_check(score == game.objective.totals(), "all guards, pearls and secret")
	_check(game.objective.complete and throws > 0, "finish under fire")
	_check(game.pistol.slot == 1 and not game.pistol.owns(2) and not game.pistol.owns(3)
			and not game.pistol.owns(4) and not game.pistol.owns(5), "pistol only")
	print("RESULT ", route, " mode ", mode, " %.1f s, %.1f m, " % [ticks / 60.0, distance],
			fired, " shots, ", throws, " attacks, peak ", peak, " water ", game.pistol.available(),
			" score ", score, "/", game.objective.totals())
	await _wait(72)
	quit(1 if failed else 0)
