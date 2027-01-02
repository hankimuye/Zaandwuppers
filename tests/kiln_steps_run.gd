extends "route_comparison.gd"
## Kiln Steps. Follow both approaches with a pistol, carried blaster or no shots.
var _passed_ridge := false


func _short_flights() -> void:
	await _go(-11, 30)
	await _duel("Shovel")
	if game.difficulty == Difficulty.HARD:
		await _go(-18, 30)
		await _duel("SetterPin")
	await _go(-23, 26)
	await _vat("Clay")
	await _go(-27, 24)
	await _go(-27, 19, 0.21)
	await _duel("Bellows", 24)
	await _go(-27, 11, 0.16)
	await _duel("Setter")
	await _go(-39, 10)
	await _go(-39, 1, 0.3)
	await _duel("Draught")
	await _go(-39, -7, 0.14)
	await _go(-40, -9)
	await _duel("Hearth")
	await _go(-41, -9)
	await _vat("Copper")
	# Deal with the reinforcement before leaving if it has already turned the corner.
	var bead = game.get_node_or_null("Encounter/Guards/Bead")
	if bead and player.position.distance_to(bead.position) < 8:
		await _duel("Bead")
	await _go(-40, -12)
	await _go(-41.5 if sprint else -40, -16)
	await _duel("Stoker")
	if bead and not bead.sleeping:
		await _duel("Bead")
	await _go(-40, -21)
	await _go(-34, -22)
	await _duel("Sagger")
	await _go(-31, -28)
	await _go(-29, -29)
	await _vat("Stove")
	await _go(-24, -28, 0.22)
	await _go(-19, -28, 0.24)
	await _duel("Lintel")
	await _go(-9, -32 if sprint else -30, 0.21)


func _long_flight() -> void:
	await _go(11, 30)
	await _duel("Painter")
	await _go(26, 28)
	await _vat("Glaze")
	await _go(31, 29)
	await _go(31, 26)
	await _duel("Left")
	await _duel("Right")
	await _go(31, 15)
	await _duel("Spray")
	await _go(33, 12)
	await _duel("Spout")
	if game.difficulty >= Difficulty.MEDIUM:
		await _duel("Glaze")
	await _go(33, 5)
	await _vat("Cooling")
	await _go(35, 2)
	await _go(35, -15, 0.35)
	await _duel("Watcher")
	await _go(35, -22 if game.difficulty == Difficulty.HARD else -25, 0.18)
	# A guard chasing downhill can pass us on the long stair.
	var ridge = game.get_node("Encounter/Guards/Ridge")
	_passed_ridge = not carry and ridge.position.y < 8.9
	if not _passed_ridge:
		await _duel("Ridge")
	if game.difficulty == Difficulty.HARD:
		await _duel("Shard", 4)
	if carry:
		await _go(37, -26)
		await _vat("High")
	await _go(35, -29)
	await _go(30, -30)
	await _duel("Bridge")
	await _go(26 if game.difficulty == Difficulty.HARD and carry else 20, -30)
	await _duel("Balcony")
	await _go(14, -30, 0.2)


func _below() -> void:
	# Drop off the west side of the crown. The arch hides a second, cold firebox.
	await _go(-10, -17, -0.6)
	await _wait(20)
	await _duel("Ash")
	await _go(-10, -22)
	await _duel("Glazier")
	await _go(-10, -27)
	await _go(-8, -27)
	await _go(-8, -37)
	await _go(-10, -38)
	_check(game.shield == 2 and game.objective.results().treasure == 1
			and game.objective.results().secrets == 1, "cold kiln coral and pearl")
	await _go(-8, -37)
	await _go(-8, -27)
	await _go(-6, -27)
	await _vat("Vault")
	await _go(-20, -27)
	await _go(-20, -40)
	await _go(-26, -40)
	await _duel("Vent")
	await _go(-20, -40)
	await _go(-20, -20)
	await _go(-14, -16)
	await _go(-8, -12)
	await _duel("Claypit")
	await _go(-9, 1)
	await _duel("Timber")
	await _go(-9, 12)
	await _vat("Pump")
	await _go(-8, 9)
	await _go(17, 9)
	await _go(17, -12)
	await _duel("Pipe")
	await _go(17, -17)
	await _go(15, -27)
	await _go(17, -27)
	await _go(16, -31)
	await _duel("Lime")
	await _go(16, -43.5)
	await _go(31, -43.5)
	await _go(31, -37)
	await _duel("Vault")
	await _go(31, -43.5)
	await _go(32, -42)
	await _go(40, -42)
	_check(game.objective.results().treasure == 2, "second pearl below the landing")
	await _go(31, -43.5)
	await _go(31, -23)
	await _go(18, -23)
	await _go(17, -15)
	await _go(17, 9)
	await _go(-9, 9)
	await _go(-9, 12)
	await _vat("Pump")
	await _go(-7, 12)
	await _go(-7, 30)
	await _go(-33, 30)
	await _duel("Porter")
	await _go(-37, 34)
	var crate = game.get_node("Courtyard/Charcoal")
	await _aim(crate.splash_center())
	for i in 6:
		_click()
		await _wait(16)
	await _go(-37, 40)
	_check(crate.broken and game.pistol.pack == 6, "open kiln fuel and take reserve")
	await _go(-37, 30)
	await _go(0, 30)


func _crown_lever() -> void:
	await _go(9 if player.position.x > 4 else -1, -30, 0.12)
	# On the long circuit this thrower can track the player to the far side of the lever.
	var crown = game.get_node("Encounter/Guards/Crown")
	if not sprint and not carry and player.position.distance_to(crown.position) > 9.9:
		await _go(5, -28.5)
	await _duel("Crown")
	await _go(4, -30, 0.28)
	_check(player.position.y > 8.95 and not game.objective.exit_ready, "reach the locked crown terrace")
	await _pull("Kiln")
	_check(game.objective.exit_ready and not game.objective.has_key, "release the gate without a key")
	await _go(2, -32)
	await _vat("Tower")
	if not sprint:
		# Stay on the left after refilling to collect the drink before the drop.
		await _go(2, -26, -0.12)
	await _go(4, -26, -0.12)


func _descend() -> void:
	var before: int = game.shield
	await _go(4, -19.25, -0.32)
	_check(absf(player.position.y - 6) < 0.05
			and (before > 0 or not game.supplies.get_node("ReturnShell").visible),
			"reach shell after first drop")
	await _duel("Chute")
	# Cut left around the surviving guard on the first shelf.
	await _go(2.4 if sprint and game.difficulty == Difficulty.HARD else 4, -6, -0.12)
	await _go(4, 2, -0.32)
	_check(absf(player.position.y - 3) < 0.05, "land on second shelf")
	await _duel("Cinders")
	if game.difficulty == Difficulty.HARD:
		await _duel("Pot")
	await _go(4, 13, 0.04)
	await _go(4, 25, -0.15)
	_check(player.position.y < 0.05, "drop into the firing court")
	await _go(0, 30)
	await _go(0, 54)


func _run() -> void:
	var route := _start_route(preload("res://kiln_steps_trial.tscn"))
	if route.is_empty():
		return
	await _wait(38)
	await _go(0, 42, 0.02)
	_check(game.shield == 1, "entrance shell")
	await _duel("Fireman")
	await _go(0, 30)
	if route != "east":
		await _short_flights()
	if route == "full":
		await _below()
	if route != "west":
		await _long_flight()
	await _crown_lever()
	await _descend()
	_check(not game.pistol.owns(4), "skip the bomb launcher")
	if route == "full":
		_check_sweep()
	elif sprint:
		_check(game.objective.results().kills == 0, "avoid the guards")
	else:
		var expected := 12 if route == "west" else 13
		expected += int(game.difficulty >= Difficulty.MEDIUM) + 2 * int(game.difficulty == Difficulty.HARD)
		_check(game.objective.results().kills == expected - int(_passed_ridge), "direct route guards")
		if not carry:
			_check(game.pistol.slot == 1 and not game.pistol.owns(2), "starter only")
	await _finish_route(route)
