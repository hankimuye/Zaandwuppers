extends "route_comparison.gd"
## Compare pistol, carried blaster and sprint routes. The bridge setting is supplied once, before play.


func _cargo() -> void:
	await _go(0, 26)
	await _duel("Reservoir")
	await _go(0, 13)
	await _vat("Cistern")
	await _go(0, 30)
	await _go(39, 30)
	await _duel("Jeweller")
	await _go(39, 34.5)
	var crate = game.get_node("Courtyard/Salt")
	await _aim(crate.splash_center())
	for i in 6:
		_click()
		await _wait(16)
	_check(crate.broken, "open the cargo stack")
	await _go(39, 42)
	await _go(39, 45)
	_check(game.objective.results().treasure == 1 and game.pistol.pack == 6, "pearl and reserve")
	await _go(39, 30)
	await _go(-38, 30)
	await _duel("Alley")
	await _go(-36, 37)
	await _go(-36, 30)


func _vault() -> void:
	# Drop behind the stalls and enter the vault from its unblocked side.
	await _go(-19, -31)
	await _duel("Vault")
	await _go(-19, -41)
	await _go(-32, -41.5)
	await _go(-34, -44)
	var score: Dictionary = game.objective.results()
	_check(score.secrets == 1 and score.treasure == 2, "vault and second pearl")
	await _go(-32, -41.5)
	await _go(6, -41)
	await _duel("Cellar")
	await _go(20, -41)
	await _go(20, -31)
	await _duel("Caravan")
	await _go(5, -26)
	if game.difficulty >= Difficulty.MEDIUM:
		await _go(3, -23)
		await _duel("Tanner")
		await _go(5, -12)
		await _duel("Haul")
	await _go(5, 13)
	await _go(0, 13)
	await _vat("Cistern")
	await _go(0, 30)


func _potters() -> void:
	await _go(-30, 30)
	await _go(-29.05, 22)
	await _vat("Spice")
	await _go(-30, 18)
	await _duel("Left")
	await _duel("Right")
	await _go(-30, 2)
	await _duel("Awning")
	await _go(-32, -7)
	await _duel("Porter")
	await _go(-30, -12)
	await _go(-36, -16)
	await _vat("Kiln")
	await _go(-34, -19)
	await _go(-34, -38, 0.28)
	await _duel("Spice")
	await _go(-18, -39)
	await _duel("HoistWest")


func _quay() -> void:
	await _go(26, 30)
	await _go(26, 25)
	await _vat("Quay")
	await _go(33, 21)
	await _duel("Fishmonger")
	await _go(34, 17)
	await _go(42, 17)
	await _duel("Rigger")
	await _go(42, 2)
	await _duel("Barge")
	await _go(42, -9)
	# On Hard, a pistol still has ample water to fight from the bend.
	# Stopping to refill here gives Capstan the first shot.
	if game.difficulty == Difficulty.HARD and not carry:
		await _go(44, -15)
		await _duel("Capstan")
		await _go(49, -18)
	else:
		await _go(46, -14)
		await _vat("Dock")
		await _go(46, -16)
		await _go(49, -16)
		await _duel("Capstan")
	await _go(49, -27)
	await _go(31, -27, 0.29)
	await _go(31, -31)
	await _duel("Salt")
	if game.difficulty == Difficulty.HARD:
		await _duel("Pitcher")
		await _duel("HoistEast")
	await _go(31, -39)
	await _go(22, -39)
	if game.difficulty != Difficulty.HARD:
		await _duel("HoistEast")


func _return_over_market(skip_hoist: bool) -> void:
	await _go(0, -39, 0.02)
	_check(game.objective.has_key and player.position.y > 5.95, "reach key on gallery")
	await _go(0, -37)
	# The Hard west blaster has exactly three shots for the bridge.
	# The eastern pair guards the renewable barrel beside the key.
	if not skip_hoist:
		await _go(4, -40)
		await _vat("Hoist")
	await _go(9, -37)
	await _go(9, -23)
	await _duel("Beam")
	await _go(9, -12)
	if game.difficulty == Difficulty.HARD:
		await _duel("Roller")
	await _go(-12, -12)
	await _go(-12, -3)
	await _duel("Walkway")
	await _go(-12, 22)
	await _go(0, 22)
	_check(player.position.y > 5.95, "stay on walkway")
	await _go(0, 34, -0.25)
	_check(player.position.y < 0.05, "drop to entrance")
	await preload("exit_paths.gd").finish(self, "bucket_bazaar")


# Take the shortest street home. Leave the key platform at the gap
# beside the walkway, dropping into sight of the two cistern patrols.
func _rush(route: String) -> void:
	await _wait(8)
	await _go(0, 30)
	if route == "west":
		await _go(-30, 30)
		await _go(-30, -12)
		await _go(-34, -19)
		await _go(-34, -39)
	else:
		await _go(42, 30)
		await _go(42, -9)
		await _go(49, -18)
		await _go(49, -27)
		await _go(31, -27)
		await _go(31, -39)
	await _go(0, -39)
	_check(game.objective.has_key, "tower key on the run")
	await _go(0, -37)
	print("Drop at ", game.drowsiness, "% after ", throws, " attacks")
	await _go(4, -30)
	await _go(4, 13)
	await _go(12.75, 13)
	_check(game.objective.results().kills == 0, "escape without firing")


func _fight(route: String) -> void:
	await _wait(38)
	await _go(0, 43, -0.14)
	_check(game.shield == 1, "take the entrance shell")
	await _duel("Scout")
	await _go(0, 36)
	await _duel("Toll")
	await _go(0, 30)
	if game.difficulty == Difficulty.HARD and route != "full":
		await _duel("Reservoir")
	if route == "full":
		await _cargo()
	if route != "east":
		await _potters()
	if route == "full":
		await _vault()
	if route != "west":
		await _quay()
	await _return_over_market(route == "west" and carry and game.difficulty == Difficulty.HARD)
	if route == "full":
		_check_sweep()
	else:
		var expected := 10
		if game.difficulty == Difficulty.HARD:
			expected += 3 if route == "east" else 2
		_check(game.objective.results().kills == expected, "clear intended guards")


func _run() -> void:
	var route := _start_route(preload("res://bucket_bazaar_trial.tscn"))
	if route.is_empty():
		return
	if sprint:
		await _rush(route)
	else:
		await _fight(route)
	_check(not game.pistol.owns(3), "leave double barrel")
	await _finish_route(route)
