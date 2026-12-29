extends SceneTree
## Walk into the gate in three states and replay with different optional results.
var failures := 0
var session


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
	print("PASS " if ok else "FAIL ", label)


func _ticks(count: int) -> void:
	for i in count:
		await physics_frame


func _key(code: Key, down: bool) -> void:
	var key := InputEventKey.new()
	key.physical_keycode = code
	key.pressed = down
	root.push_input(key)


func _place(x: float, y: float, z: float) -> void:
	session.player.position = Vector3(x, y + 0.01, z)
	session.player.velocity = Vector3.ZERO
	await _ticks(4)


func _walk_to_exit() -> void:
	_key(KEY_S, true)
	await _ticks(55)
	_key(KEY_S, false)
	await _ticks(3)


func _score(kills: int, secrets: int, treasure: int) -> bool:
	var result: Dictionary = session.objective.results()
	return result.kills == kills and result.secrets == secrets and result.treasure == treasure


func _replay() -> void:
	_key(KEY_R, true)
	_key(KEY_R, false)
	for i in 20:
		await process_frame
		if current_scene != null and current_scene != session:
			session = current_scene
			await _ticks(3)
			return
	_check(false, "R must start a new attempt")
	quit(1)


func _run() -> void:
	change_scene_to_file("res://main.tscn")
	await scene_changed
	session = current_scene
	await _ticks(4)
	await _walk_to_exit()
	_check(session.player.position.z > 9.4 and session.player.position.z < 9.9
			and not session.objective.complete, "locked gate physically blocks the player")
	await _place(0, 3, -7)
	_check(session.objective.has_key and not session.objective.complete and _score(0, 0, 0),
			"the gallery key leaves the storeroom secret and all scores untouched")
	await _ticks(70)
	await _place(0, 0, 8)
	root.focus_exited.emit()
	await _walk_to_exit()
	_check(session.paused and session.player.position.z == 8 and not session.objective.complete,
			"paused input cannot cross the open gate")
	_key(KEY_ESCAPE, true)
	_key(KEY_ESCAPE, false)
	await _walk_to_exit()
	_check(session.objective.complete and session.player.position.z > 10 and _score(0, 0, 0),
			"an unlocked exit works without any kills, secrets or treasure")
	var finish: Vector3 = session.player.position
	_key(KEY_W, true)
	await _ticks(35)
	_key(KEY_W, false)
	_check(session.player.position == finish and _score(0, 0, 0), "finish freezes play and results")

	await _replay()
	_check(not session.objective.has_key and not session.objective.complete, "replay clears the key and finish")
	for korrel in session.korrels:
		session.eyes.look_at(korrel.position + Vector3.UP * 0.85)
		for shot in 2:
			var click := InputEventMouseButton.new()
			click.button_index = MOUSE_BUTTON_LEFT
			click.pressed = true
			root.push_input(click)
			click.pressed = false
			root.push_input(click)
			await _ticks(14)
	await _place(0, 0, -7)
	_check(not session.objective.has_key and not session.objective.complete and _score(2, 1, 0),
			"the room below the key counts one secret without unlocking the gate")
	await _place(-2, 0, -7)
	await _place(0, 0, -3)
	await _place(-2, 0, -7)
	_check(_score(2, 1, 1), "revisiting the room and first treasure awards neither twice")
	await _place(2, 0, -8.2)
	await _place(0, 3, -7)
	await _ticks(70)
	await _place(0, 0, 8)
	await _walk_to_exit()
	_check(session.objective.complete and _score(2, 1, 2)
			and not session.pistol.owns(2) and not session.pistol.owns(3),
			"starter-only finish retains all three independent totals")
	await _replay()
	await _walk_to_exit()
	_check(_score(0, 0, 0) and session.player.position.z < 9.9 and not session.objective.complete,
			"replay clears optional results and closes the gate again")
	await _place(2, 0, -8.2)
	await _place(0, 3, -7)
	await _ticks(70)
	await _place(0, 0, 8)
	await _walk_to_exit()
	var hud = session.overlay
	_check(session.objective.complete and _score(0, 1, 1)
			and hud._percentage(hud._results.treasure, hud._totals.treasure) == "50%",
			"finishing with a single pearl shows half of the available treasure")
	_check(hud._percentage(2, 3) == "66%" and hud._percentage(0, 0) == "—",
			"results round down and show a dash for an empty category")
	print("ZA-04B level failures: ", failures)
	quit(0 if failures == 0 else 1)
