extends "campaign_run.gd"
## Follow the actual pose with mouse motion. Move sideways only after the shell closes.
var roller


func _track(count: int, face := false) -> void:
	for i in count:
		var target: Vector3 = roller.head_center() if face else roller.splash_center()
		var to := target - eyes.global_position
		var yaw := atan2(-to.x, -to.z)
		var pitch := asin(to.normalized().y)
		var correction := Vector2(angle_difference(player.rotation.y, yaw), pitch - eyes.rotation.x)
		var mouse := InputEventMouseMotion.new()
		mouse.screen_relative = -(correction * 0.32).limit_length(0.095) / game.SENSITIVITY
		root.push_input(mouse)
		await _wait(1)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var mode := ["easy", "medium", "hard"].find(args[0] if not args.is_empty() else "medium")
	if mode < 0:
		quit(1)
		return
	game = load("res://beddezeiker_trial.tscn").instantiate()
	game.difficulty = mode
	root.add_child(game)
	player = game.player
	eyes = game.eyes
	roller = game.guards[0]
	await _wait(10)
	_key(KEY_W, true)
	await _track(21, true)
	_click()
	await _track(9, true)
	_key(KEY_W, false)
	_check(roller._soak == 2, "headshot before the tuck")
	await _track(42)
	_check(roller.winding_up and roller.armoured, "close the shell during the warning")
	_click()
	await _track(8)
	_check(roller._soak == 2, "shell deflects a jet")
	_key(KEY_A, true)
	await _track(34)
	_key(KEY_A, false)
	await _track(31)
	print(ticks, " dodge at ", player.position, " roll ended at ", roller.position)
	_check(throws == 1 and peak == 0 and not roller.sand.visible, "dodge one complete roll")
	for tick in 45:
		if roller.phase == roller.Phase.BELLY:
			break
		await _track(1)
	_check(roller.phase == roller.Phase.BELLY, "belly exposed after a miss")
	await _track(17)
	for shot in 2 + mode:
		await _aim(roller.belly_center())
		_click()
		await _wait(20)
		_check(roller._soak == 4 + 2 * shot, "double soak on the belly")
	_check(roller.sleeping and peak == 0 and game.shield == 0, "soak before recovery without a shield")
	await _wait(45)
	await _go(-5, 5)
	_check(game.shield == 1, "shell on the left")
	await _go(-5, -5)
	await _go(0, -8)
	_check(game.objective.has_key, "take the key below the drums")
	await _go(8.7, -4)
	await _go(8.7, 0)
	await _go(8.7, 4)
	await _go(5, 5)
	await _go(0, 10)
	await _go(0, 13)
	var result: Dictionary = game.objective.results()
	_check(game.objective.complete and result == game.objective.totals(), "both pearls and the secret")
	_check(game.pistol.slot == 1 and game.pistol.available() == 8 - mode, "pistol only")
	print("Drum House mode %d %.1f s, %.1f m, %d shots, %d roll, peak %d, water %d " % [
			mode, ticks / 60.0, distance, fired, throws, peak, game.pistol.available()], result)
	await _wait(72)
	quit(1 if failed else 0)
