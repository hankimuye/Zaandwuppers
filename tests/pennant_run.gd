extends "campaign_run.gd"
## One uninterrupted pistol run. Dodge after takeoff and fire during recovery.
var jumper


func _watch(count: int) -> void:
	for i in count:
		var to: Vector3 = jumper.splash_center() - eyes.global_position
		var yaw := atan2(-to.x, -to.z)
		var pitch := asin(to.normalized().y)
		var correction := Vector2(angle_difference(player.rotation.y, yaw), pitch - eyes.rotation.x)
		var event := InputEventMouseMotion.new()
		event.screen_relative = -(correction * 0.24).limit_length(0.069) / game.SENSITIVITY
		root.push_input(event)
		await _wait(1)


func _dodge(key: Key) -> void:
	for tick in 240:
		if jumper.phase == jumper.Phase.AIR:
			break
		await _watch(1)
	_check(jumper.phase == jumper.Phase.AIR, "takeoff")
	var mark: Vector3 = jumper.sand.global_position
	print(ticks, " takeoff ", jumper.position, " to ", mark, " player ", player.position)
	await _watch(11)
	_key(key, true)
	_key(KEY_SHIFT, true)
	for tick in 65:
		if jumper.phase == jumper.Phase.LAND:
			break
		await _watch(1)
	_key(key, false)
	_key(KEY_SHIFT, false)
	await _watch(12)
	print(ticks, " landed ", jumper.position, " player ", player.position, " drowsy ", game.drowsiness)
	_check(jumper.phase == jumper.Phase.LAND and jumper.position.distance_to(mark) < 0.02,
			"jump ends on the committed mark")
	_check(game.drowsiness == 0, "sidestep after takeoff")


func _run() -> void:
	change_scene_to_file("res://pennant_trial.tscn")
	await scene_changed
	game = current_scene
	player = game.player
	eyes = game.eyes
	jumper = game.guards[0]
	await _wait(57)
	_key(KEY_W, true)
	await _wait(34)
	_key(KEY_W, false)
	await _dodge(KEY_D)
	for shot in 2:
		await _aim(jumper.splash_center())
		_click()
		await _watch(21)
	_check(jumper._soak == 2, "two body shots during recovery")
	_key(KEY_S, true)
	await _watch(60)
	_key(KEY_S, false)
	await _dodge(KEY_A)
	for shot in 2:
		await _aim(jumper.global_position + Vector3.UP * 1.32)
		_click()
		await _wait(19)
	_check(jumper.sleeping and game.pistol.available() == 8, "two headshots finish the jumper")
	await _wait(43)
	await _go(0, -9.5)
	_check(game.objective.has_key, "key at the sun arch")
	await _go(-4.15, -9.5)
	await _go(-4.15, -12.55)
	await _go(-5.45, -12.55)
	await _go(-4.15, -12.55)
	await _go(-4.15, -9.5)
	await _go(5.5, -9.5)
	await _go(5.5, -12.35)
	await _go(5.5, -9.5)
	await _go(0, -9.5)
	await _go(0, -13.8)
	var result: Dictionary = game.objective.results()
	_check(game.objective.complete and result == game.objective.totals(), "full pistol finish")
	print("Pennant Walk %.1f s, %.1f m, %d shots, %d jumps, peak %d " % [
			ticks / 60.0, distance, fired, throws, peak], result)
	quit(1 if failed else 0)
