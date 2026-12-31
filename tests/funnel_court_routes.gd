extends "mine_run.gd"
## Continuous fresh-pistol runs. All movement and shots go through the input map.
const Heavy := preload("res://campaign/ouwe_logger.gd")
const Phase := Heavy.Phase
var stopped := 0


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


func _storm(id: String) -> void:
	var guard = game.watch.get_node(id)
	await _aim(guard.global_position + Vector3.UP * 0.53)
	for i in 12:
		if guard.sleeping:
			break
		var marked: bool = guard.winding_up and guard.sand.visible
		_click()
		await _wait(2)
		if marked and not guard.sleeping and not guard.sand.visible:
			stopped += 1
		await _wait(18)
	_check(guard.sleeping, "soak caster " + id)
	print("%.1f s  " % (ticks / 60.0), id, " water ", game.pistol.available(),
			" drowsy ", game.drowsiness, " interrupted ", stopped)


func _dodge() -> void:
	await _go(0, 51)
	var guard = game.watch.get_node("Break")
	await _wait(38)
	_check(guard.winding_up and guard.sand.visible, "orange ring at the first cast")
	var mark: Vector3 = guard.sand.global_position
	await _turn(Vector3.FORWARD, -0.44)
	_key(KEY_SHIFT, true)
	_key(KEY_D, true)
	await _wait(41)
	_key(KEY_D, false)
	_key(KEY_SHIFT, false)
	await _wait(8)
	await _aim(mark + Vector3.UP * 0.9)
	await _wait(63)
	_check(player.position.distance_to(mark) > 2.25 and game.shield == 2 and game.drowsiness == 0,
			"leave the marked circle before it erupts")
	await _aim(guard.global_position + Vector3.UP * 1.33)
	for i in 200:
		if guard.winding_up:
			break
		await _wait(1)
	await _wait(33)
	_check(guard.winding_up and guard.sand.visible, "watch the second cast")
	await _storm("Break")
	_check(stopped == 1 and game.shield == 2, "one interruption, no shield damage")
	await _wait(25)
	print("DODGE ", ticks / 60.0, " s ", fired, " shots, attacks ", throws)


func _start() -> void:
	await _go(0, 51)
	await _storm("Break")
	_check(stopped > 0, "interrupt the opening warning with a pistol jet")
	await _fill("Home", -1.2, 45)


func _lookout() -> void:
	var before: int = game.objective.results().treasure
	await _go(-35, 10)
	await _go(-35, -6, 0.33)
	await _duel("Pearl")
	await _go(-32, -10)
	await _go(-35, -11)
	_check(game.objective.results().treasure == before + 1, "find the pearl above the aqueduct")
	await _go(-35, 9, -0.32)
	await _go(-32, 12)


func _riser() -> void:
	await _fill("Riser", -12, 49)
	await _go(-14, 49)
	await _duel("Brass")
	await _duel("Rust")
	await _go(-25, 49)
	await _duel("Groove")
	await _vat("Step")


func _arcade() -> void:
	if route == "sweep":
		await _go(-25, 49)
	else:
		await _riser()
	await _go(-40, 49)
	await _duel("Roof")
	await _vat("Wood")
	await _go(-40, 46)
	await _go(-45, 46)
	await _duel("Clod")
	await _go(-45, 35)
	await _duel("Cross")
	await _fill("Carve", -44, 25.4)
	await _go(-45, 23)
	await _storm("Ring")
	await _go(-44, 13)
	await _go(-43, 12)
	await _go(-43, 7)
	await _go(-41, 4)
	await _duel("Vent")
	await _vat("Hinge")
	await _go(-35, 7)
	await _duel("Crank")
	await _go(-26, 9)
	await _go(-23, 12)
	await _jumper("Spanner")
	await _go(-20, 23)
	await _duel("Brick")
	await _go(-26, 9)
	await _go(-35, 7)
	await _fill("Hinge", -41, 4)
	await _go(-44, 0)
	await _duel("Winchman")
	await _go(-44, -12)
	await _jumper("Coal")
	await _fill("Steam", -42.6, -21)
	await _go(-41, -25)
	await _duel("Grit")
	await _fill("Steam", -42.6, -21)
	await _go(-38, -28)
	await _go(-33, -26)
	await _storm("Torrent")
	await _go(-28, -35)
	await _duel("Scour")
	await _fill("Reef", -28, -42)
	await _go(-32, -47)
	await _roller("Ferry")
	await _go(-28, -49)
	await _jumper("Plate")
	await _go(-26, -52)
	await _go(-23, -53)
	await _duel("Swirl")
	await _fill("Rope", -19, -56)
	await _go(-17, -40)
	await _go(0, -40)
	await _go(0, -45)


func _high() -> void:
	await _riser()
	await _go(-25, 29, 0.32)
	await _storm("Turbine")
	await _vat("Turn")
	await _go(-25, 21)
	await _go(-32, 19)
	await _climber("Gable")
	await _go(-32, 12)
	await _jumper("Windlass")
	if route in ["lookout", "sweep"]:
		await _lookout()
	await _go(-26, 12)
	await _duel("Stud")
	await _fill("Lift", -25, 5)
	await _go(-25, -3)
	await _duel("Spike")
	await _fill("Span", -21, -4)
	await _storm("Beam")
	await _go(-16, -4)
	await _fill("Bell", -7, -4)
	await _gnat("Winch")
	await _go(-5, -4)
	await _duel("Nut")
	await _fill("Bolt", 7, -4)
	await _roller("Lintel")
	await _go(10, -4)
	await _go(19, -4)
	await _duel("Pitch")
	await _fill("Tip", 22, -4)
	await _go(27, -8)
	await _storm("Breeze")
	await _fill("Wing", 27, -10)
	await _go(27, -19)
	await _duel("Drum")
	await _fill("Brake", 27, -21)
	await _go(27, -25)
	await _duel("Gear")
	await _fill("End", 26, -32)
	await _go(26, -34)
	await _go(26, -49, -0.3)
	if route == "sweep":
		# The spillway patrol at the foot of the stairs is already asleep.
		await _go(17, -48)
		await _go(17, -40)
		await _go(0, -40)
		return
	await _jumper("Slip")
	await _duel("Beacon")
	await _vat("Shore")
	await _go(23, -49)
	await _duel("Foam")
	await _go(17, -48)
	await _go(17, -40)
	await _fill("Pump", 7, -42)
	await _go(0, -45)


func _low() -> void:
	await _fill("Inlet", 12, 49)
	await _duel("Palm")
	await _duel("Sail")
	await _go(19, 49)
	if route == "sweep":
		await _go(26, 50)
		await _go(30, 52)
		await _jumper("Mud")
		await _go(35, 52)
		await _duel("Whip")
		await _go(40, 46)
		await _go(40, 43)
		await _duel("Bailer")
		await _go(40, 46)
		await _go(27, 46)
	await _fill("Bar", 25, 46)
	await _go(25, 42)
	await _storm("Bucket")
	await _fill("Bow", 25, 31)
	await _go(30, 24)
	await _gnat("Wake")
	await _duel("Tow")
	await _fill("Mast", 33, 24)
	if route == "sweep":
		await _go(22, 22)
		await _jumper("Deck")
		await _fill("Mast", 33, 24)
	await _go(42, 21)
	await _climber("Grip")
	await _vat("Grip")
	await _go(35, 21)
	await _fill("Hatch", 35, 15)
	await _go(35, 12)
	await _go(38, 10)
	await _slam("Wharf")
	await _fill("Wharf", 35, 3)
	await _go(39, 1)
	await _storm("Backwash")
	if route == "sweep":
		await _fill("Wharf", 35, 3)
		await _go(35, 1)
		await _go(28, 1)
		await _duel("Salt")
		await _go(22, -1.5)
		await _duel("Shingle")
		await _go(35, 1)
		await _go(39, 1)
	await _fill("Pipe", 40, -11)
	await _duel("Eddy")
	if route in ["drain", "sweep"]:
		await _go(37, -15.5)
		await _go(28.5, -15.5)
		await _duel("Pipe")
		await _go(28.5, -22)
		_check(game.objective.results().secrets == 1, "find the spill pipe from the east bank")
		await _go(28.5, -28.5)
		await _go(36, -28.5)
	else:
		await _fill("Oyster", 40, -22)
	await _jumper("Float")
	await _go(40, -30)
	await _duel("Seal")
	await _fill("Sea", 40, -34)
	await _go(42, -38)
	await _roller("Boulder")
	await _go(42, -49)
	await _duel("Outfall")
	await _fill("Spar", 41, -50)
	await _go(34, -50)
	await _jumper("Slip")
	await _go(26, -49)
	await _duel("Beacon")
	await _vat("Shore")
	await _go(20, -53)
	await _duel("Foam")
	await _fill("Gable", 19, -53)
	await _go(17, -53)
	await _go(17, -40)
	await _go(7, -42)
	await _vat("Pump")
	await _go(0, -45)


func _return_lane() -> void:
	await _storm("Wheel")
	await _fill("Vane", 0, -51)
	await _go(0, -54)
	_check(game.objective.has_key, "take the key below the pump")
	await _go(0, -58)
	await _duel("Thrust")
	await _duel("Spring")
	await _fill("Vane", 0, -51)
	await _go(0, -43)
	await _duel("Crown")
	await _fill("Spout", 0, -38)
	await _go(2, -30)
	await _fill("Inlay", 3, -27)
	await _storm("Vortex")
	await _go(-5, -20)
	await _duel("Bay")
	await _fill("Core", -4, -15)
	await _go(-3, -10)
	await _duel("Bowl")
	await _jumper("Spray")
	await _fill("Surge", 0, -3)
	await _storm("Undertow")
	await _go(0, 3)
	await _duel("Fin")
	await _go(0, 10)
	await _duel("Jet")
	await _fill("Swirl", 0, 12)
	await _go(0, 15)
	await _duel("Spoke")
	await _go(1.5, 21)
	await _duel("Spill")
	await _go(1.5, 26)
	await _go(-2, 29)
	await _go(-2, 35)
	await _go(0, 44)


# Cross the cleared basin between circuits, keeping to the openings in the rails.
func _back_to_apron() -> void:
	await _go(2, -30)
	await _go(3, -27)
	await _go(-4, -15)
	await _go(-3, -10)
	await _go(0, -3)
	await _go(0, 3)
	await _go(0, 15)
	await _go(1.5, 21)
	await _go(1.5, 26)
	await _go(-2, 29)
	await _go(-2, 35)
	await _go(0, 44)


func _run() -> void:
	headshot_reserve = 18
	var args := OS.get_cmdline_user_args()
	route = "high" if args.is_empty() else args[0]
	mode = ["easy", "medium", "hard"].find(args[1] if args.size() > 1 else "medium")
	if mode < 0 or route not in ["high", "low", "drain", "lookout", "dodge", "arcade", "sweep"] or (
			route not in ["high", "low"] and mode != 1):
		printerr("Choose high or low with easy, medium or hard. Use Medium for the other routes.")
		quit(1)
		return
	game = load("res://funnel_court_trial.tscn").instantiate()
	game.difficulty = mode
	root.add_child(game)
	player = game.player
	eyes = game.eyes
	if route == "dodge":
		await _dodge()
		quit(1 if failed else 0)
		return
	await _start()
	if route in ["high", "lookout"]:
		await _high()
	elif route == "arcade":
		await _arcade()
	else:
		await _low()
	await _return_lane()
	if route == "sweep":
		await _go(0, 49)
		await _high()
		await _back_to_apron()
		await _go(0, 49)
		await _arcade()
		await _back_to_apron()
	await _go(0, 64.7)
	var score: Dictionary = game.objective.results()
	_check(game.objective.complete and throws > 0, "finish under fire")
	if route == "sweep":
		_check(score == game.objective.totals(), "all guards, both pearls and the drain secret")
	if route in ["lookout", "drain"]:
		_check(score.treasure == 1, "the route awards a pearl")
	_check(stopped >= 3, "interrupt multiple warnings on the route")
	for slot in range(2, 7):
		_check(game.pistol.slot == 1 and not game.pistol.owns(slot), "pistol only")
	print("RESULT ", route, " mode ", mode, " %.1f s, %.1f m, " % [ticks / 60.0, distance],
			fired, " shots, ", throws, " attacks, peak ", peak, " water ", game.pistol.available(),
			" score ", score, "/", game.objective.totals())
	await _wait(72)
	quit(1 if failed else 0)
