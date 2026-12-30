extends "campaign_run.gd"
## Keyboard and mouse from the winding house to the ore gate. No inventory grants.
var route: String
var mode: int


func _vat(id: String) -> void:
	if game.pistol.water < game.pistol.CAPACITY:
		await super._vat(id)


func _follow(guard, count: int) -> void:
	for i in count:
		var to: Vector3 = guard.head_center() - eyes.global_position
		var yaw := atan2(-to.x, -to.z)
		var pitch := asin(to.normalized().y)
		var turn := Vector2(angle_difference(player.rotation.y, yaw), pitch - eyes.rotation.x)
		var mouse := InputEventMouseMotion.new()
		mouse.screen_relative = -(turn * 0.26).limit_length(0.06) / game.SENSITIVITY
		root.push_input(mouse)
		await _wait(1)


func _climber(id: String) -> void:
	var guard = game.get_node("Encounter/Guards/" + id)
	for i in 315:
		if i >= 14 and guard.winding_up and eyes.global_position.distance_to(guard.head_center()) < 9.9:
			break
		await _follow(guard, 1)
	await _follow(guard, 10)
	for i in 5:
		if guard.sleeping:
			break
		await _aim(guard.head_center())
		_click()
		await _follow(guard, 17)
		if guard.phase == guard.Phase.DROP:
			await _follow(guard, 34)
	_check(guard.sleeping, "soak " + id + " at " + str(guard.position))
	print("%.1f s  " % (ticks / 60.0), id, " water ", game.pistol.available(), " peak ", peak)


func _entry() -> void:
	await _wait(16)
	await _go(-8, 41, 0.24)
	_check(game.shield == 2, "shell on approach")
	await _climber("Scout")
	if route == "full":
		await _go(-19, 41)
		await _go(-19, 18)
		await _duel("Brace")
		await _go(-19, -8)
		await _duel("Cache")
		await _go(-19, -15)
		await _go(-19, 40)
		await _go(-12, 40)
		await _go(-12, 45)
		await _refill(game.station)
		await _go(-12, 40)
	await _go(0, 39)
	await _duel("Timber")
	await _go(11, 38)
	await _duel("Chain")
	await _go(15, 37)
	await _go(14, 36)
	await _vat("Rim")
	await _go(15, 31, -0.16)
	await _go(15, 13, -0.33)
	await _duel("Spool")
	await _go(15, 11)
	await _go(17, 0, 0.27)
	await _climber("Hook")
	await _go(21, 1)
	await _duel("Yoke")
	await _go(13, 8)
	await _go(12, 10)
	await _vat("Fork")


func _scaffold() -> void:
	await _go(10, 9, -0.18)
	await _go(-5, 9, -0.32)
	await _jumper("Spoke")
	await _go(-8, 9)
	await _go(-16, 10)
	await _go(-15, 12)
	await _vat("Axle")
	await _go(-18, 10)
	await _duel("Tooth")
	await _go(-28, 10)
	await _go(-30, 7)
	await _duel("Chest")
	await _go(-32, 5)
	await _vat("Slate")
	await _go(-30, 0)
	await _duel("Vein")
	await _go(-30, -9)
	await _go(-29, -16, 0.26)
	await _climber("Flint")
	await _go(-31, -21)
	await _vat("Flint")
	await _go(-30, -23)
	await _duel("Rope")
	await _go(-30, -27)
	await _go(-28, -33)
	await _duel("Loft")
	await _go(-23, -38)
	await _go(-23, -40)
	await _vat("Loft")
	await _go(-21, -38)
	await _jumper("Beacon")
	await _go(-12, -40)
	await _duel("Glint")
	await _go(-10, -40)
	await _go(-10, -36)
	await _go(-4, -36)
	await _vat("Key")
	await _go(-4, -39)


func _cut() -> void:
	await _go(26, 7)
	await _duel("Pin")
	await _go(31, 7)
	await _go(34, 7)
	await _duel("Bore")
	await _go(38, 5)
	await _vat("East")
	await _go(38, 3)
	await _go(42, 4)
	await _go(42, 0, -0.21)
	await _go(42, -16, -0.33)
	await _go(42, -18)
	await _duel("Salt")
	await _duel("Clay")
	await _go(44, -19)
	await _vat("Shade")
	await _go(42, -25)
	await _duel("Dust")
	await _go(42, -32)
	await _go(42, -39, 0.26)
	await _climber("Chute")
	await _go(40, -37)
	await _vat("Cut")
	await _go(40, -39)
	await _go(36, -39)
	await _duel("Seam")
	await _go(33, -39)
	await _go(29, -39)
	await _jumper("Ore")
	await _go(22, -39)
	await _go(19, -39)
	await _duel("Sill")
	await _go(16, -40)
	await _vat("Sill")
	await _go(10, -39)
	await _duel("Glass")
	await _go(10, -36)
	await _go(2, -36)


func _take_key() -> void:
	await _go(0, -39)
	_check(game.objective.has_key, "gold lamp key")
	if route == "scaffold" and mode == 2:
		# Take the drink past the key before turning to face the high guard.
		await _go(2, -39)
	await _go(0, -41, 0.3)
	await _climber("Crown")
	await _go(-2, -36)
	await _vat("Key")
	await _go(0, -35)
	await _go(0, -30, -0.23)
	await _go(0, -15, -0.32)
	await _duel("Foot")
	await _go(0, -13)


func _stores() -> void:
	await _go(-8, -11)
	await _duel("Hold")
	await _go(-16, -11)
	await _go(-17, -7)
	await _vat("West")
	await _go(-17, -5)
	await _duel("Spill")
	await _go(-17, 9)
	await _duel("Mallet")
	await _go(-24, 17)
	await _vat("Loads")
	await _go(-24.6, 18.45)
	await _go(-26, 20)
	await _jumper("Wharf")
	await _go(-24, 29)
	await _climber("Siding")
	await _go(-24, 32)
	await _vat("Well")
	await _go(-26, 34)
	await _go(-22, 36)
	await _duel("Shade")
	await _go(-7, 35)
	await _duel("Bench")
	await _go(-4, 35)
	await _go(2, 36)
	await _duel("Pay")
	await _go(2, 42)
	await _duel("Stores")
	await _go(-9, 42)
	await _go(3, 42)
	await _go(7, 39)
	await _vat("Shed")
	await _go(8.5, 39)
	await _go(8, 35)
	await _go(-7, 35)
	await _go(-7, 16)
	await _go(-16, 12)
	await _go(-16, -10)
	await _go(0, -11)


func _yard() -> void:
	await _go(7, -12)
	await _vat("Pump")
	await _go(12, -11)
	await _jumper("Pump")
	await _go(19, -6)
	await _go(19, -3)
	await _duel("Switch")
	await _go(21, -3)
	await _vat("Bins")
	await _go(20, 5)
	await _go(24, 8, 0.28)
	await _climber("Sorting")
	await _go(19, 9)
	await _duel("Hall")
	await _go(17, 16)
	await _vat("Track")
	await _go(19, 18)
	await _duel("Steel")
	await _duel("Blue")
	await _go(21, 22)
	await _go(24, 24)
	await _duel("Brass")
	await _go(29, 29)
	await _duel("Bolt")
	await _go(30, 34)
	await _vat("Gate")
	await _go(32, 34)
	await _jumper("Gate")
	await _go(32, 42)
	await _go(32, 49)


func _run() -> void:
	headshot_reserve = 16
	var args := OS.get_cmdline_user_args()
	route = "scaffold" if args.is_empty() else args[0]
	mode = ["easy", "medium", "hard"].find(args[1] if args.size() > 1 else "medium")
	if mode < 0 or route not in ["scaffold", "cut", "full"]:
		quit(1)
		return
	game = load("res://chalk_shaft_trial.tscn").instantiate()
	game.difficulty = mode
	root.add_child(game)
	player = game.player
	eyes = game.eyes
	await _entry()
	if route != "cut":
		await _scaffold()
	if route == "full":
		await _go(-10, -36)
		await _go(-10, -38)
		await _go(-29, -39)
		await _go(-29, 9)
		await _go(13, 9)
	if route != "scaffold":
		await _cut()
	await _take_key()
	if route == "full":
		await _stores()
	await _yard()
	var score: Dictionary = game.objective.results()
	if route == "full":
		_check(score == game.objective.totals(), "all guards, both pearls and the secret")
	_check(game.objective.complete and throws > 0, "finish under attack")
	_check(game.pistol.slot == 1 and not game.pistol.owns(2) and not game.pistol.owns(3), "pistol only")
	print("RESULT ", route, " mode ", mode, " %.1f s, %.1f m, " % [ticks / 60.0, distance],
			fired, " shots, ", throws, " attacks, peak ", peak, " water ", game.pistol.available(),
			" score ", score, "/", game.objective.totals())
	await _wait(72)
	quit(1 if failed else 0)
