extends "route_comparison.gd"
## From the upper gallery to the gate by ordinary movement and water weapon input.


func _crown() -> void:
	await _wait(30)
	await _go(0,42,-0.08)
	_check(game.shield == 2, "coral shell")
	await _duel("First")
	await _go(-11,41)
	await _duel("Beacon")
	await _go(-19,41)
	await _duel("Wind")
	if game.difficulty == Difficulty.HARD:
		await _duel("Balance")
	await _go(-22,39)
	await _vat("Top")
	await _go(-24,39)
	await _go(-24,34)
	await _go(-24,31,-0.28)
	await _go(-24,16,-0.33)
	await _duel("Step")
	await _go(-24,13)
	await _go(-26,8)
	await _vat("Sixty")
	await _duel("Clock")
	await _go(-24,-1)
	await _duel("Pin")
	if game.difficulty >= Difficulty.MEDIUM:
		await _duel("Face")
	await _go(-24,-11)
	await _go(-26,-16)
	await _duel("Fork")
	await _go(-25,-19)
	await _go(-24,-20)
	await _vat("Split")


func _bridge() -> void:
	await _go(-16,-20)
	await _duel("Red")
	if carry:
		if game.difficulty == Difficulty.HARD:
			await _go(-11,-20)
		await _duel("Neck")
	await _go(-8,-20)
	if carry:
		await _duel("Ruby")
	else:
		await _duel("Neck",21)
	await _go(3,-20)
	if game.difficulty != Difficulty.HARD:
		await _go(3,-21)
		await _vat("Chime")
	if not carry:
		await _duel("Ruby")
	if game.difficulty >= Difficulty.MEDIUM:
		await _duel("Staff")
	await _go(15,-20)
	await _duel("Dial")
	if game.difficulty != Difficulty.HARD:
		await _go(19,-18)
		await _vat("Gold")
	await _go(23,-19)
	await _duel("Crown")


func _tunnels() -> void:
	await _go(-32,-23)
	await _go(-32,-26,-0.23)
	await _go(-32,-41,-0.29)
	await _go(-32,-44)
	await _duel("Rust")
	await _duel("Clay")
	if game.difficulty != Difficulty.HARD:
		await _go(-29,-47)
		await _vat("Entry")
		await _go(-29,-44)
	await _go(-24,-45)
	await _duel("Hatch")
	await _go(-15,-45)
	await _duel("Brass")
	# A carried blaster can reach both defenders from the near side.
	if carry:
		await _duel("Vault")
		if game.difficulty == Difficulty.HARD:
			await _duel("Glass")
	else:
		await _go(-14,-46)
		await _vat("Shade")
	await _go(-6,-45)
	if not carry:
		if game.difficulty == Difficulty.HARD:
			await _duel("Glass")
		await _duel("Vault")
	await _go(0,-46)
	await _go(5,-45)
	await _duel("Spring")
	await _go(7,-46)
	await _vat("Spring")
	await _go(12,-45)
	await _duel("Salt")
	await _duel("Sand")
	await _go(22,-45)
	await _duel("Lever")
	await _go(28,-46)
	await _go(31,-44)
	await _vat("Ladder")
	await _go(30,-40,0.21)
	await _go(30,-25,0.25)
	await _go(27,-23)
	await _duel("Dial")
	await _duel("Crown")


func _take_dial_key(from_tunnels: bool) -> void:
	# The stairs leave a clear long shot at the jumper before the key.
	if from_tunnels and carry:
		await _duel("Sun")
	await _go(32,-19,-0.06)
	_check(game.objective.has_key, "dial key")
	if not (from_tunnels and carry):
		await _duel("Sun")
	if game.pistol.available() < 15:
		await _go(31,-16)
		await _vat("Key")


func _descent() -> void:
	await _go(29,-12)
	await _go(29,-10,-0.21)
	await _go(29,5,-0.30)
	await _duel("Fall")
	# Face the closing patrol before the refill barrel gets between us.
	var pressed: bool = game.difficulty == Difficulty.HARD and game.pistol.available() < 15
	await _go(31 if pressed else 29,11)
	await _duel("Hour")
	# When the bridge patrol follows us down the ramp, break across the
	# terrace and save the last water for the lever instead of standing still.
	if pressed:
		await _go(19,19)
		await _go(14,22)
		return
	if game.difficulty == Difficulty.HARD:
		await _duel("Clapper")
	if game.pistol.available() < 15:
		await _go(29,14)
		await _go(30,14)
		await _vat("Ramp")
	await _go(19,19)
	await _duel("Scale")
	await _go(13,18)
	await _duel("Palm")
	if game.pistol.available() < 15:
		await _go(12,21)
		await _vat("Turn")


func _return(sweep: bool) -> void:
	await _go(14,24,-0.22)
	await _go(14,39,-0.30)
	await _duel("Amber")
	await _go(14,41)
	await _go(10,41)
	await _vat("Hall")
	await _go(9,39)
	await _go(4,35)
	await _duel("Watch")
	await _duel("Teal")
	await _go(0,39)
	_check(not game.objective.exit_ready, "the key alone leaves the gate locked")
	await _pull("Bell")
	await _go(0,42)
	await _duel("Door")
	if sweep:
		await _stores()
	await _go(0,54,0.045)


func _spiral() -> void:
	await _go(12,16)
	await _go(6,16)
	await _go(0,13.25)
	for i in range(3,25,3):
		var p := Vector3.BACK.rotated(Vector3.UP,-PI*i/24)*13.25
		await _go(p.x,p.z,0.14)
	_check(game.objective.results().treasure == 1, "spiral pearl")
	for i in range(21,-1,-3):
		var p := Vector3.BACK.rotated(Vector3.UP,-PI*i/24)*13.25
		await _go(p.x,p.z,-0.18)
	await _go(6,16)
	await _go(13,16)
	await _go(12,19)


func _stores() -> void:
	await _go(0,38)
	await _go(-10,37)
	await _go(-10,31)
	await _vat("Under")
	await _go(-10,36)
	await _go(-17,36)
	await _duel("Bay")
	await _go(-30,34)
	await _go(-30,41)
	await _duel("Hook")
	await _go(-30,49)
	await _go(-37,49)
	await _go(-39,48)
	await _vat("Climb")
	await _go(-39,50)
	await _go(-48,50)
	await _go(-48,9)
	await _go(-35,10)
	if game.difficulty == Difficulty.HARD:
		await _duel("Lower")
	await _duel("Foot")
	await _go(-40,4)
	await _duel("Jar")
	await _go(-40,-8)
	await _vat("Stone")
	await _go(-40,-12)
	await _duel("Strike")
	await _go(-40,-23)
	await _go(-31,-23)
	await _go(-24,-23)
	await _duel("Pendulum")
	await _go(-24,-29)
	await _go(-21,-29)
	await _duel("Bottle")
	await _go(-21,-25)
	await _vat("Water")
	await _go(-21,-9)
	await _go(-21,4)
	await _duel("Gate")
	await _go(-21,-23)
	await _go(-21,-25)
	await _vat("Water")
	await _go(-21,-28)
	await _go(-24,-30)
	await _duel("Shadow")
	await _go(-24,-37)
	await _go(-20,-40)
	await _go(-18,-37)
	await _go(-18,-45)
	await _duel("Mallet")
	await _go(-7,-45)
	await _go(-7,-47)
	await _vat("Back")
	await _go(-7,-45)
	await _go(0,-46)
	await _go(0,-43)
	await _go(9,-43)
	await _duel("VaultRoof")
	await _go(20,-43)
	await _go(20,-26)
	await _duel("Tock")
	await _go(21,-21)
	await _vat("Return")
	await _go(21,-17)
	await _duel("Tick")
	await _go(22,-10)
	await _go(32,-10)
	await _duel("Basin")
	await _go(22,-8)
	await _go(21,2)
	await _go(23,6.5)
	await _duel("Low")
	await _go(22,16)
	await _vat("Falls")
	await _go(21,25)
	await _go(26,25)
	await _duel("Wheel")
	await _go(36,25)
	if game.difficulty >= Difficulty.MEDIUM:
		await _duel("Gong")
	await _go(37,19)
	await _duel("Piston")
	await _go(43,19)
	await _go(43,24)
	await _duel("Track")
	await _go(44,32)
	await _vat("Calm")
	await _go(43,34)
	await _go(43,42)
	await _go(14,42)
	await _go(0,42)


func _run() -> void:
	var route := _start_route(preload("res://sandglass_trial.tscn"), "bridge", "tunnels")
	if route.is_empty():
		return
	await _crown()
	if route != "tunnels":
		await _bridge()
	if route == "full":
		await _go(-24,-20)
		await _vat("Split")
	if route != "bridge":
		await _tunnels()
	await _take_dial_key(route != "bridge")
	await _descent()
	if route == "full":
		await _spiral()
	await _return(route == "full")
	if route == "full":
		_check_sweep()
	if not carry:
		_check(game.pistol.slot == 1 and not game.pistol.owns(6), "pistol only")
	await _finish_route(route)
