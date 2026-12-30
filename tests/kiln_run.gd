extends "sun_gate_run.gd"
## One continuous Medium attempt. All input goes through normal movement and aim.


func _to_tick(tick: int) -> void:
	await _wait(maxi(0, tick - ticks))


func _strafe(key: Key, count: int) -> void:
	_key(key, true)
	await _wait(count)
	_key(key, false)


func _run() -> void:
	change_scene_to_file("res://kiln_trial.tscn")
	await scene_changed
	game = current_scene
	player = game.player
	eyes = game.eyes
	var keeper = game.guards[0]
	var lob = keeper.sand
	await _to_tick(158)
	await _strafe(KEY_D, 97)
	_check(game.drowsiness == 10, "a steady strafe catches the outer blast")
	await _wait(8)
	await _strafe(KEY_A, 97)
	await _to_tick(398)
	await _strafe(KEY_D, 27)
	_check(lob.visible and not lob._burst, "reverse after release")
	await _strafe(KEY_A, 70)
	_check(game.drowsiness == 10, "change direction to dodge")
	# Let the next warning start, then step behind the kiln.
	await _to_tick(607)
	_key(KEY_SHIFT, true)
	await _strafe(KEY_A, 35)
	_key(KEY_SHIFT, false)
	await _to_tick(757)
	_check(not keeper._clear(keeper.position + Vector3.UP * 1.3,
			player.position + Vector3.UP * 1.55), "kiln blocks sight")
	_check(game.drowsiness == 10 and lob.global_position.y > 2.0
			and absf(lob.global_position.x + 3) < 0.02 and lob.global_position.z > 7.7,
			"packed shot clips the east face near the corner")
	_key(KEY_SHIFT, true)
	await _strafe(KEY_D, 35)
	_key(KEY_SHIFT, false)
	await _strafe(KEY_D, 43)
	await _to_tick(920)
	_check(lob.visible and not lob._burst, "packed ball in flight")
	# Reacquire the moving ball once the initial turn finishes.
	await _aim(lob.global_position)
	await _aim(lob.global_position)
	_click()
	await _wait(4)
	_check(lob._burst and keeper._soak == 0 and game.pistol.water == 11,
			"one starter jet stops the ball")
	await _wait(32)
	await _fight("Keeper")
	await _go(0, 1)
	await _fight("Lookout", 83)
	await _go(0, -10.4)
	_check(game.objective.has_key, "take the arch key")
	await _go(0, 15)
	_check(game.objective.complete and game.objective.results().kills == 2
			and game.pistol.slot == 1, "finish with both guards asleep")
	print("Kiln Yard %.1f s " % (ticks / 60.0), fired, " shots, ", throws,
			" attacks, ", game.pistol.available(), " left, peak ", peak)
	await _wait(60)
	quit(1 if failed else 0)
