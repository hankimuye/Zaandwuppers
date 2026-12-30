extends "campaign_run.gd"
## Follow the climber using mouse motion, sidestep both shots, then spoil its next pair.
var climber


func _watch(count: int) -> void:
	for i in count:
		var to: Vector3 = climber.head_center() - eyes.global_position
		var yaw := atan2(-to.x, -to.z)
		var pitch := asin(to.normalized().y)
		var correction := Vector2(angle_difference(player.rotation.y, yaw), pitch - eyes.rotation.x)
		var mouse := InputEventMouseMotion.new()
		mouse.screen_relative = -(correction * 0.28).limit_length(0.062) / game.SENSITIVITY
		root.push_input(mouse)
		await _wait(1)


func _run() -> void:
	change_scene_to_file("res://druul_apien_trial.tscn")
	await scene_changed
	game = current_scene
	player = game.player
	eyes = game.eyes
	climber = game.guards[0]
	await _wait(12)
	_key(KEY_W, true)
	await _watch(82)
	_key(KEY_W, false)
	for key: Key in [KEY_A, KEY_D]:
		for i in 80:
			if throws >= (1 if key == KEY_A else 2):
				break
			await _watch(1)
		print(ticks, " throw ", throws, " at ", player.position, " from ", climber.position)
		await _watch(8)
		_key(key, true)
		await _watch(27)
		_key(key, false)
	_check(throws == 2, "two separate releases")
	for i in 120:
		if climber.winding_up:
			break
		await _watch(1)
	_check(climber.winding_up and peak == 0, "avoid both shots and track the next perch")
	await _watch(29)
	_click()
	await _watch(8)
	_check(climber.phase == climber.Phase.DROP and climber._soak == 2, "headshot cancels next draw")
	await _watch(46)
	_check(climber.phase == climber.Phase.RECOVER, "land awake")
	await _aim(climber.splash_center())
	_click()
	await _wait(21)
	_check(climber._soak == 3, "one body hit during recovery")
	await _aim(climber.head_center())
	_click()
	await _wait(48)
	_check(climber.sleeping and game.pistol.available() == 9, "finish on the floor")
	await _go(1.75, -1.7, -0.085)
	_check(game.objective.has_key, "take the key below the wall")
	await _go(-4.1, 4.5)
	await _go(6.7, 2.5)
	await _go(5.8, 6)
	await _go(0, 9.4)
	await _go(0, 13)
	var result: Dictionary = game.objective.results()
	_check(game.objective.complete and result == game.objective.totals(), "full pistol finish")
	print("Chalk Gallery %.1f s, %.1f m, %d shots, %d throws, peak %d " % [
			ticks / 60.0, distance, fired, throws, peak], result)
	await _wait(72)
	quit(1 if failed else 0)
