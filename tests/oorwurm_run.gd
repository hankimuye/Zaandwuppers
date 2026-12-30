extends "campaign_run.gd"
## Walk across the locked line. Keep the moving head in view through the recoil.
var burrower


func _track(count: int, face := false) -> void:
	for i in count:
		var target: Vector3 = burrower.global_position + Vector3.UP * 0.42
		if burrower.splashable():
			target = burrower.head_center() if face else burrower.splash_center()
		var to := target - eyes.global_position
		var turn := Vector2(angle_difference(player.rotation.y, atan2(-to.x, -to.z)),
				asin(to.normalized().y) - eyes.rotation.x)
		var mouse := InputEventMouseMotion.new()
		mouse.screen_relative = -(turn * 0.24).limit_length(0.051) / game.SENSITIVITY
		root.push_input(mouse)
		await _wait(1)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var mode := ["easy", "medium", "hard"].find(args[0] if not args.is_empty() else "medium")
	if mode < 0:
		quit(1)
		return
	game = load("res://oorwurm_trial.tscn").instantiate()
	game.difficulty = mode
	root.add_child(game)
	player = game.player
	eyes = game.eyes
	burrower = game.guards[0]
	for i in 195:
		if burrower.phase == burrower.Phase.TUNNEL and burrower._travel >= 4.5:
			break
		await _track(1)
	_check(not burrower.splashable() and throws == 1, "committed furrow on approach")
	print("Walk at tick ", ticks, " travel ", burrower._travel)
	_key(KEY_A, true)
	await _track(38)
	_key(KEY_A, false)
	for i in 125:
		if burrower.phase == burrower.Phase.STRIKE and not burrower.winding_up:
			break
		await _track(1, true)
	_check(peak == 0 and burrower.phase == burrower.Phase.STRIKE, "avoid the snap at walking speed")
	print("Snap at tick ", ticks, " from ", burrower.position, " player ", player.position)
	await _track(8, true)
	for i in 7:
		if burrower.sleeping:
			break
		_click()
		await _track(14, true)
		print(ticks, " soak ", burrower._soak)
	_check(burrower.sleeping and throws == 1 and peak == 0, "soak before the next dive")
	await _wait(46)
	await _go(-3.5, 5)
	_check(game.shield == 1, "take the shell after the fight")
	await _go(-3.5, -5)
	await _go(-7, -5)
	await _go(-3, -5)
	await _go(0, -9)
	_check(game.objective.has_key, "key under the fossil")
	await _go(3, 0)
	await _go(7, 0)
	await _go(3, 0)
	await _go(0, 9)
	await _go(0, 14)
	var result: Dictionary = game.objective.results()
	_check(game.objective.complete and result == game.objective.totals(), "both pearls and the secret")
	_check(game.pistol.slot == 1 and game.pistol.available() == 12 - fired, "pistol only")
	print("RESULT Amber Cut mode %d %.1f s, %.1f m, %d shots, %d ambush, peak %d, water %d " % [
			mode, ticks / 60.0, distance, fired, throws, peak, game.pistol.available()], result)
	await _wait(72)
	quit(1 if failed else 0)
