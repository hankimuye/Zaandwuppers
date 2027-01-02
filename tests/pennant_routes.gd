extends "route_comparison.gd"
## Both climbs and the gate below the mast by ordinary input.


func _muster() -> void:
	await _wait(30)
	await _go(-20,42)
	_check(game.shield == 1, "collect shell")
	var first = game.guards[0]
	for i in 130:
		if first.sand.visible:
			break
		await _wait(1)
	_check(first.sand.visible, "first leap")
	await _wait(10)
	_key(KEY_D, true)
	_key(KEY_SHIFT, true)
	await _wait(27)
	_key(KEY_D, false)
	_key(KEY_SHIFT, false)
	await _wait(9)
	_check(game.shield == 1, "avoid the first landing")
	await _duel("Pennon")
	await _go(-17, 30)
	if game.difficulty == Difficulty.HARD:
		await _duel("Plume")
	await _duel("Hank")


# The sweep enters the stores from the return stairs, crosses beneath both
# battlements and comes back around the heel of the blue ramp.
func _stores() -> void:
	await _go(-20,22)
	await _go(-20,12,0.18)
	await _duel("Cleat")
	await _go(-20,8)
	await _go(-12,8)
	await _duel("Beater")
	await _go(-12,-6)
	await _go(-12,-21)
	await _duel("Selvedge")
	await _go(-13,-29.5)
	await _go(-18,-29)
	await _vat("Stock")
	await _go(-4,-29.5)
	await _duel("Knot")
	if game.difficulty == Difficulty.HARD:
		await _duel("Weave")
	await _go(7,-29)
	await _go(12,-31)
	await _duel("Hem")
	await _go(14,-31)
	await _vat("Depot")
	await _go(14,-29.5)
	await _go(19,-30)
	await _go(19,-23.5)
	await _go(30,-23.5)
	await _duel("Halyard")
	await _go(30,-16)
	await _go(36,-14)
	await _duel("Bollard")
	await _go(41,-13)
	await _go(47,-12)
	await _go(46,0)
	await _go(47,6)
	await _go(40,6)
	await _duel("Shuttle")
	await _go(36,6)
	await _duel("Twill")
	if game.difficulty == Difficulty.HARD:
		await _go(36,-3)
	else:
		await _go(32,3)
		await _duel("Vane")
	await _vat("Cloth")
	await _go(30,-2)
	await _go(32,-6)
	await _go(24,-6)
	await _duel("Pennant")
	if game.difficulty >= Difficulty.MEDIUM:
		await _duel("Tassel")
	await _go(22,2)
	await _go(22,8)
	await _go(32,9)
	await _go(32,21)
	await _duel("Tenter")
	await _go(30,24)
	await _go(24,24)
	await _go(21,28)
	if game.difficulty == Difficulty.HARD:
		await _duel("Keel")
	await _vat("Rope")
	await _go(19,28)
	await _go(21,31)
	await _duel("Canvas")
	await _go(23,40)
	await _go(30,40)
	await _duel("Cutter")
	await _go(6,40)
	await _duel("Dyer")
	await _go(-4,40)
	await _go(-4,33.5)
	await _go(-10,33.5)
	await _go(-9,28)
	await _vat("Rise")
	await _go(-12,30)
	await _go(-17,30)


func _arcade() -> void:
	await _go(-20,26)
	# The blaster can reach both guards from the refill corner.
	if carry:
		await _duel("Rally")
	if game.difficulty != Difficulty.HARD or carry:
		await _go(-27,26)
		if carry:
			await _duel("Spool")
		await _vat("Flags")
	await _go(-31,24)
	if not carry:
		await _duel("Rally")
		await _duel("Spool")
	await _go(-36,22)
	await _go(-37,17)
	await _duel("Warp")
	await _duel("Weft")
	await _go(-37,8)
	await _duel("Cord")
	await _go(-37,3)
	if game.difficulty != Difficulty.HARD or carry:
		await _go(-39,1)
		await _vat("Arch")
	await _go(-37,-4)
	if game.difficulty >= Difficulty.MEDIUM:
		await _duel("Broker")
	await _go(-37,-11)
	await _duel("Spinner")
	await _go(-37,-25)
	await _duel("Skein")
	await _go(-37,-33)
	await _go(-35,-33)
	if game.pistol.available() < 12:
		await _vat("Loom")
	await _go(-30,-36)
	await _duel("Swallow")
	await _go(-19,-36)
	await _duel("Dye")
	if game.difficulty != Difficulty.HARD:
		await _go(-11,-37)
		await _vat("Stair")
	await _go(-6,-36,0.16)
	await _go(7.5,-36,0.21)
	await _duel("Salute")
	await _go(15,-36)
	await _go(17,-32)
	await _duel("Sleeve")
	await _go(20,-30)
	if game.difficulty == Difficulty.HARD:
		await _duel("Fire")
	if game.pistol.available() < 12:
		await _vat("Shade")
	await _go(27,-31)
	await _duel("Carillon")
	await _go(30,-31)
	await _go(30,-26,0.19)
	await _go(30,-20,0.25)
	await _duel("Stripe")
	# The pressure blaster can stop the jumper from the top of the stairs.
	if carry:
		await _duel("Vane")
	await _go(30,-12)
	if not carry:
		await _duel("Vane")
	# On Hard the mast can be covered from the other approach. Stay moving.
	if game.difficulty != Difficulty.HARD:
		await _go(29,-7)
		await _vat("Mast")


func _bridge() -> void:
	await _go(-9,28)
	await _vat("Rise")
	await _go(-6,29,0.18)
	await _go(11,29,0.26)
	await _duel("Jack")
	await _go(20,29,0.13)
	await _go(19,33)
	await _duel("Streamer")
	if game.difficulty != Difficulty.HARD or not carry:
		await _go(18,38)
		await _vat("Top")
	await _go(21,41)
	if carry:
		await _duel("Blue")
	await _go(30,41)
	if not carry:
		await _duel("Blue")
	await _go(38,41)
	if carry:
		await _duel("Flank")
	await _go(38,34)
	if not carry:
		await _duel("Flank")
	await _go(38,24,0.15)
	if game.difficulty >= Difficulty.MEDIUM:
		await _duel("Loom")
	await _go(38,16,0.02)
	await _duel("Foretop",21)
	await _go(38,10)
	await _duel("Gale")
	await _go(38,6)
	if game.difficulty == Difficulty.HARD:
		await _go(36,-3)
	else:
		await _go(32,3)
		await _duel("Vane")


func _return_walk(secret := false) -> void:
	await _go(32,-4,0.07)
	_check(game.objective.has_key, "mast key")
	await _go(28,-5)
	if game.difficulty != Difficulty.HARD:
		await _duel("Swivel")
	await _go(20,-5,-0.13)
	await _go(12.75,-5,-0.25)
	_check(absf(player.position.y-6) < 0.05, "drop to the low pennants")
	if secret:
		await _go(12,-5)
		await _go(12,-14)
		await _go(8,-14)
		await _go(12,-14)
		await _go(12,-5)
	await _go(8,-5)
	await _duel("Lip")
	await _go(-3,-5)
	await _go(-3,-3)
	await _vat("Watch")
	await _go(-7,-5,-0.2)
	await _go(-20,-5,-0.21)
	await _go(-20,0)
	await _duel("Cleat")
	await _go(-20,13,0.04)
	await _go(-20,25,-0.14)


func _run() -> void:
	var route := _start_route(preload("res://pennant_run_trial.tscn"))
	if route.is_empty():
		return
	await _muster()
	if route == "full":
		await _stores()
		await _arcade()
		await _return_walk(true)
		await _go(-17,30)
		await _bridge()
	elif route == "west":
		await _arcade()
	else:
		await _bridge()
	await _return_walk()
	await preload("exit_paths.gd").finish(self, "pennant_run")
	if route == "full":
		_check_sweep()
	if not carry:
		_check(game.pistol.slot == 1 and not game.pistol.owns(5), "pistol only")
	await _finish_route(route)
