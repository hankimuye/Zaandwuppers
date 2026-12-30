extends "mine_run.gd"
## Drive the player with ordinary keys and mouse motion through a complete attempt.


func _ambush(id: String) -> void:
	var guard = game.get_node("Encounter/Guards/" + id)
	var sidestep := false
	for i in 490:
		if guard.sleeping:
			break
		var target: Vector3 = guard.global_position + Vector3.UP * 0.42
		if guard.splashable():
			target = guard.head_center()
		var to := target - eyes.global_position
		var turn := Vector2(angle_difference(player.rotation.y, atan2(-to.x, -to.z)),
				asin(to.normalized().y) - eyes.rotation.x)
		var mouse := InputEventMouseMotion.new()
		mouse.screen_relative = -(turn * 0.27).limit_length(0.058) / game.SENSITIVITY
		root.push_input(mouse)
		if not sidestep and guard.phase == guard.Phase.TUNNEL and guard._travel >= 4.5:
			sidestep = true
			_key(KEY_A, true)
		elif sidestep and guard.phase == guard.Phase.STRIKE:
			sidestep = false
			_key(KEY_A, false)
		if guard.splashable() and not guard.winding_up and to.length() <= 9.9 \
				and turn.length() < 0.058 and game.pistol.ready_to_fire():
			_click()
		await _wait(1)
	_key(KEY_A, false)
	_check(guard.sleeping, "soak " + id + " at " + str(guard.position))
	print("%.1f s  " % (ticks / 60.0), id, " water ", game.pistol.available(), " peak ", peak)


func _entry() -> void:
	await _ambush("Rasp")
	await _go(0, 55)
	await _go(0, 44)
	await _go(0, 38)
	await _duel("Dust")
	await _duel("Grain")
	await _go(0, 31)
	await _go(0, 30)
	await _vat("Fork")
	await _go(0, 31)


func _spiral_arch() -> void:
	await _go(-8, 31)
	await _duel("Drift")
	await _go(-16, 30)
	await _duel("Pin")
	await _go(-24, 28)
	await _duel("Sifter")
	await _go(-25, 27)
	await _vat("Spiral")
	await _go(-24, 26)
	await _go(-24, 16)
	await _go(-24, 8)
	await _go(-22, 9)
	await _vat("Niche")
	await _go(-24, 8)


func _tunnel() -> void:
	await _go(-26, 8)
	await _ambush("Fossil")
	await _go(-37, 8)
	await _duel("Rope")
	await _go(-44, 8)
	await _duel("Wedge")
	await _go(-46, 6)
	await _go(-48, 4)
	await _vat("West")
	await _go(-46, 4)
	await _go(-46, 2)
	await _go(-46, -14, 0.32)


func _platform() -> void:
	await _duel("Scarf")
	if route == "full":
		await _go(-43, -19)
	else:
		await _go(-43, -17)
	await _vat("Bench")
	await _go(-49, -22)
	await _climber("Horn")
	await _go(-44, -22)
	await _jumper("Chaff")
	await _go(-35, -25)
	await _vat("Rig")
	await _go(-32, -22)


func _helix() -> void:
	await _go(-17, -22, 0.32)
	await _go(-15, -21)
	await _vat("Turn")
	await _duel("Clasp")
	await _go(-9, -22)
	await _duel("Brace")
	await _go(-5, -24)
	await _go(0, -28)


func _spiral() -> void:
	await _spiral_arch()
	await _tunnel()
	await _platform()
	await _helix()


func _fan() -> void:
	await _go(9, 31)
	await _duel("Tray")
	await _go(17, 31)
	await _duel("Lug")
	await _go(24, 26)
	await _duel("Mouth")
	await _go(26, 26)
	await _vat("Fan")
	await _go(24, 24)
	await _go(24, 12)
	await _go(23, 12)
	await _vat("Slip")
	await _go(24, 12)
	await _roller("Nail")
	await _go(24, -6)
	await _duel("Lip")
	await _go(31, -5)
	await _vat("Bend")
	await _go(32, -7)
	await _jumper("Twist")
	await _go(45, -7)
	await _go(49, -8)
	await _climber("Hook")
	await _go(47, -11)
	await _vat("Wall")
	await _go(44.5, -15)
	await _duel("Teeth")
	await _go(44.5, -23)
	await _go(44.5, -38, 0.33)
	await _duel("Rim")
	await _go(43, -44)
	await _duel("Mesh")
	await _go(38, -44)
	await _go(38, -42)
	await _vat("Arch")
	await _go(32, -44)
	await _go(17, -44, 0.33)
	await _go(15, -43)
	await _vat("East")
	await _go(14, -44)
	await _roller("Stop")
	await _go(7, -44)
	await _go(2, -43)
	await _go(0, -45)


func _lowers() -> void:
	await _go(-11, 8)
	await _go(-11, 1)
	await _duel("Sink")
	await _go(-10, -5)
	await _vat("Cove")
	await _go(-11, -11)
	await _go(0, -11)
	await _duel("Flour")
	await _go(2, -11)
	await _jumper("Tip")
	await _go(0, -11)
	await _go(-11, -11)
	await _go(-12, -14)
	await _roller("Skid")
	await _go(-12, -25)
	await _go(-7, -27)
	await _duel("Sand")
	await _go(-4, -29)
	await _vat("Ink")
	await _go(0, -27)
	await _go(5, -27)
	await _duel("Ink")
	await _go(12, -27)
	await _go(12, -22)
	await _ambush("Marl")
	await _go(24, -22)
	await _go(24, -25)
	await _vat("Pool")
	await _go(24, -27)
	await _go(24, -32)
	await _duel("Fine")
	await _go(24, -36)
	await _go(24, -42)
	await _go(12, -42)
	await _duel("Shade")
	await _go(12, -43)
	await _go(0, -45)
	await _climber("Vault")
	await _go(2, -45)
	await _vat("Chalk")
	await _go(-3, -43)
	await _duel("Bead")
	await _go(-14, -42)
	await _go(-20, -42)
	await _ambush("Clay")
	await _go(-25, -42)
	await _go(-26, -41)
	await _vat("Pit")
	await _go(-32, -42)
	await _duel("Fuse")
	await _go(-38, -44)
	await _go(-39, -40)
	await _jumper("Bur")
	await _go(-39, -35)
	await _go(-36, -26)
	await _duel("Silt")
	await _duel("Grit")
	await _go(-31, -25)
	await _go(-38, -26)
	await _go(-37, -40)
	await _vat("Reed")
	await _go(-39, -47)
	await _go(-44, -47)
	await _go(-44, -29, 0.31)


func _circuit() -> void:
	await _spiral_arch()
	await _lowers()
	await _platform()
	await _helix()
	await _go(-15, -22)
	await _go(-32, -22, -0.31)
	await _go(-44, -22)
	await _go(-46, 3, -0.31)
	await _go(-46, 6)
	await _go(-48, 4)
	await _vat("West")
	await _duel("Wedge")
	await _duel("Rope")
	await _go(-37, 8)
	await _ambush("Fossil")
	await _go(-24, 8)
	await _go(-24, 27)
	await _go(0, 31)
	await _fan()


func _key_west() -> void:
	await _duel("Throne")
	await _go(0, -35)
	_check(game.objective.has_key, "key between the shells")
	await _go(0, -45)
	await _climber("Spire")
	await _go(2, -45)
	await _vat("Apex")
	await _go(0, -35)


func _key_east() -> void:
	await _climber("Spire")
	await _go(2, -45)
	await _vat("Apex")
	await _go(0, -44)
	await _duel("Throne")
	await _go(0, -35)
	_check(game.objective.has_key, "key between the shells")


func _return_bridge() -> void:
	await _go(0, -31)
	await _go(0, -25)
	await _go(2, -26)
	await _vat("Key")
	await _go(0, -18)
	await _duel("Rail")
	await _go(0, -7)
	await _ambush("Split")
	await _go(0, 9)
	await _go(-2, 9)
	await _vat("Crown")
	await _go(0, 21)
	await _duel("Brass")
	await _go(8, 22)
	await _duel("Tine")
	await _go(15, 22)
	await _go(17, 23)
	await _vat("Span")
	await _go(17, 22)
	await _duel("Span")
	await _go(25, 22)
	await _go(25, 25)
	await _go(25, 41, -0.32)
	await _roller("Lock")
	await _go(23, 45)
	await _vat("Foot")
	await _go(25, 48)
	await _go(25, 61, -0.29)
	await _duel("Bolt")
	await _go(27, 61)
	await _vat("Gate")
	await _jumper("Tusk")
	await _go(25, 63)
	await _go(25, 69)


func _run() -> void:
	headshot_reserve = 18
	var args := OS.get_cmdline_user_args()
	route = "spiral" if args.is_empty() else args[0]
	mode = ["easy", "medium", "hard"].find(args[1] if args.size() > 1 else "medium")
	if mode < 0 or route not in ["spiral", "fan", "full"]:
		quit(1)
		return
	game = load("res://whispering_forks_trial.tscn").instantiate()
	game.difficulty = mode
	root.add_child(game)
	player = game.player
	eyes = game.eyes
	await _entry()
	if route == "spiral":
		await _spiral()
		await _key_west()
	else:
		if route == "full":
			await _circuit()
		else:
			await _fan()
		await _key_east()
	await _return_bridge()
	var score: Dictionary = game.objective.results()
	if route == "full":
		_check(score == game.objective.totals(), "all guards, both pearls and the secret")
	_check(game.objective.complete and throws > 0, "finish under fire")
	_check(game.pistol.slot == 1 and not game.pistol.owns(2) and not game.pistol.owns(3)
			and not game.pistol.owns(5), "pistol only")
	print("RESULT ", route, " mode ", mode, " %.1f s, %.1f m, " % [ticks / 60.0, distance],
			fired, " shots, ", throws, " attacks, peak ", peak, " water ", game.pistol.available(),
			" score ", score, "/", game.objective.totals())
	await _wait(72)
	quit(1 if failed else 0)
