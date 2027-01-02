extends "route_comparison.gd"
## Real input from the square. Use exactly one handle and the normal bell plate.
const Map := preload("res://last_chime_trial.tscn")


func _leg(x: float, z: float, pitch := -0.035) -> void:
	await _go(x, z, pitch)
	print("%.1f " % (ticks / 60.0), player.position, " drowsy ", game.drowsiness,
			" shield ", game.shield, " attacks ", throws)


func _run() -> void:
	var route := _start_route(Map, "inside", "outside")
	if route == "full":
		printerr("Choose inside or outside")
		quit(1)
		return
	if route.is_empty():
		return
	await _wait(8)
	await _leg(0, 39, 0.18)
	await _duel("Tick")
	await _leg(-36, 39)
	await _leg(-36, 17)
	await _duel("WestTurn")
	if game.difficulty == Difficulty.HARD:
		# A direct dash to the handle gets caught by the crossfire on Hard.
		await _leg(-34, -17)
		await _leg(-32, -25)
	else:
		await _leg(-36, -21)
	await _leg(-32, -28)
	_check(game.objective.has_key and not game.objective.exit_ready, "find the west key")
	if route == "inside":
		await _inside()
	else:
		await _outside()
	_check(game.objective.wound and not game.gate.is_open(), "wind the linked handles")
	await _leg(0, -24, 0.44)
	if not sprint:
		# Shoot the storm maker at the foot of the funnel during the turn.
		var guard = game.get_node("Encounter/Guards/LastStorm")
		if game.pistol.slot != game.pistol.STARTER:
			_key(KEY_1, true)
			_key(KEY_1, false)
			await _wait(1)
		await _aim(guard.global_position + Vector3.UP * 0.28)
		if game.difficulty == Difficulty.HARD:
			await _dodge(guard)
		else:
			for i in 10:
				if guard.sleeping or game.objective.swinging:
					break
				_click()
				await _wait(21)
		_check(guard.sleeping, "stop the final storm maker")
	for tick in 250:
		if game.objective.swinging:
			break
		await _wait(1)
	_check(game.objective.swinging, "start the bell under the clapper")
	await _leg(0, -43, 0.03)
	await _finish_route(route)


func _dodge(guard: Node3D) -> void:
	# Sprint about two metres to either side, tracking the funnel with the mouse.
	var base := guard.global_position + Vector3.UP * 0.28
	_key(KEY_SHIFT, true)
	for i in 245:
		if game.objective.swinging:
			break
		if i == 0 or i % 36 == 18:
			var right := (i + 18) % 72 < 36
			_key(KEY_D, right)
			_key(KEY_A, not right)
		var to := base - eyes.global_position
		var change := Vector2(angle_difference(player.rotation.y, atan2(-to.x, -to.z)),
				asin(to.normalized().y) - eyes.rotation.x)
		var mouse := InputEventMouseMotion.new()
		mouse.screen_relative = -change.limit_length(0.08) / game.SENSITIVITY
		root.push_input(mouse)
		if not guard.sleeping and game.pistol.ready_to_fire() and game.pistol.available() > 0:
			_click()
		await _wait(1)
	for key in [KEY_A, KEY_D, KEY_SHIFT]:
		_key(key, false)


func _inside() -> void:
	await _leg(-32, -12)
	await _leg(-17, -12)
	await _leg(-17, 12)
	await _leg(-10, 12)
	await _leg(-10, -6, 0.28)
	await _leg(-17, -6)
	await _leg(-17, -12.5)
	await _pull("Inside")
	await _leg(-17, -6)
	await _leg(8, -6)
	await _leg(8, -26, 0.28)
	await _leg(-17, -26)
	await _leg(-17, 7)
	await _leg(-10, 7)
	await _leg(-10, -15, 0.28)
	await _leg(0, -15, 0.19)


func _outside() -> void:
	await _leg(-32, -39)
	await _leg(43, -39)
	await _leg(43, 29)
	await _leg(31, 29)
	await _leg(31, 4, 0.22)
	await _leg(37, 3.5)
	await _pull("Outside")
	if game.difficulty == Difficulty.HARD:
		await _leg(35, 3.5)
		await _leg(36.5, -0.5)
		await _leg(31, -0.5)
	else:
		await _leg(31, 4)
	await _leg(31, -19, 0.25)
	await _leg(31, -39, 0.28)
	if game.difficulty == Difficulty.HARD:
		# Take the gold shell behind the east pillar before holding the plate.
		await _leg(18, -39)
		await _leg(18, -26)
		await _leg(6, -24)
	else:
		await _leg(0, -39)
