extends SceneTree
## Try the mixed courtyard from spawn, then check individual weapon outcomes.
var session
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
	print("PASS " if ok else "FAIL ", label)


func _ticks(count: int) -> void:
	for i in count:
		await physics_frame


func _until(condition: Callable) -> bool:
	for i in 270:
		if condition.call():
			return true
		await physics_frame
	return false


func _key(code: Key, duration := 0) -> void:
	var key := InputEventKey.new()
	key.physical_keycode = code
	key.pressed = true
	root.push_input(key)
	await _ticks(duration)
	key.pressed = false
	root.push_input(key)
	await _ticks(3)


func _shoot(guard: Node3D, height: float) -> void:
	await _fire(guard.global_position + Vector3.UP * height)


func _fire(point: Vector3) -> void:
	session.eyes.look_at(point)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	root.push_input(click)
	click.pressed = false
	root.push_input(click)
	await _ticks(14)


func _start() -> void:
	change_scene_to_file("res://mixed_trial.tscn")
	await scene_changed
	session = current_scene
	await _ticks(4)


func _run() -> void:
	await _start()
	var korrel = session.guards[0]
	var kieper = session.guards[1]
	var score = session.objective
	var hud = session.overlay
	_check(score.totals().kills == 2 and score.results().kills == 0,
			"both guards count towards the same attempt")
	var thrown := await _until(func(): return kieper.sand.visible or korrel.sand.visible)
	_check(thrown and kieper.sand.visible and not korrel.sand.visible and not korrel.winding_up,
			"only the Zaandkieper attacks from the starting distance")
	var hit := await _until(func(): return session.drowsiness > 0)
	_check(hit and hud._drowsiness == 25, "the first ball lands for 25 points")

	# Advance past gun 3, strafe to the turquoise shell, then switch back to gun 1.
	await _key(KEY_W, 46)
	await _key(KEY_A, 23)
	await _key(KEY_1)
	_check(korrel.winding_up and hud._shield == 1 and hud._slot == 1,
			"approaching triggers the Korrel warning and collects one shield pearl")
	var pinch := await _until(func(): return korrel.sand.visible and kieper.winding_up)
	var point: Vector3 = korrel.sand.global_position
	var clock: float = kieper._time
	root.focus_exited.emit()
	await _ticks(25)
	_check(pinch and session.paused and korrel.sand.visible and korrel.sand.global_position == point
			and kieper.winding_up and kieper._time == clock,
			"pause freezes the airborne pinch and the other guard's wind-up")
	await _key(KEY_ESCAPE)
	var blocked := await _until(func(): return session.shield == 0)
	_check(blocked and hud._shield == 0 and hud._drowsiness == 25,
			"the pinch spends one pearl without increasing drowsiness")
	await _ticks(15)
	await _fire(korrel._zones.to_global(Vector3.UP * 1.05))
	_check(korrel.sleeping and not kieper.sleeping and score.results().kills == 1
			and hud._message.contains("Korrel"), "the Korrel headshot names and scores the first sleeper")
	var second := await _until(func(): return session.drowsiness > 25)
	_check(second and hud._drowsiness == 50, "the surviving Zaandkieper finishes its attack")
	await _shoot(kieper, 0.55)
	_check(kieper._soak == 1 and hud._message.contains("Zaandkieper") and score.results().kills == 1,
			"the next hit names the Zaandkieper and leaves the score unchanged")
	await _shoot(kieper, 1.05)
	await _shoot(kieper, 1.05)
	_check(kieper.sleeping and hud._message.contains("Zaandkieper") and score.results().kills == 2
			and session.pistol.water == 8, "four pistol shots finish both guards and score two of two")
	await _key(KEY_R)
	session = current_scene
	_check(session.guards.size() == 2 and not session.guards[0].sleeping and not session.guards[1].sleeping
			and session.objective.results().kills == 0 and session.drowsiness == 0
			and session.pistol.water == 12 and session.supplies.get_node("Turquoise").visible,
			"retry restores both guards, the shell, water, score and wakefulness")
	await _overlap()
	await _paired_hits()
	print("ZA-04K mixed encounter failures: ", failures)
	quit(0 if failures == 0 else 1)


func _overlap() -> void:
	await _key(KEY_W, 33)
	_check(session.pistol.slot == 3 and session.overlay._message.contains("Land both streams"),
			"the double barrel pickup gives a close-range tip")
	await _key(KEY_1)
	var pinch = session.guards[0].sand
	var ball = session.guards[1].sand
	var both := await _until(func(): return pinch.visible and ball.visible)
	await _fire(ball.global_position)
	_check(both and ball._burst and pinch.visible and session.overlay._message.contains("Sandball stopped"),
			"one jet stops the packed ball while the loose sand keeps flying")
	await _ticks(60)
	_check(session.drowsiness == 20 and session.pistol.water == 11 and session.objective.results().kills == 0,
			"only the pinch hits and interception earns no kill")


func _paired_hits() -> void:
	var between := Vector3(-0.25, 0, 1.075)
	await _start()
	session.player.position = session.twin.position - Vector3.UP * 0.89
	await _ticks(3)
	await _fire(session.guards[0]._zones.to_global(Vector3.UP * 0.42))
	_check(session.pistol.water == 9 and session.guards[0]._soak == 4 and session.guards[1]._soak == 0
			and session.objective.results().kills == 1 and session.overlay._message.contains("Korrel"),
			"a double burst concentrates on the Korrel and leaves the Zaandkieper dry")

	await _start()
	session.pistol.collect_weapon(4)
	await _fire(between)
	await _ticks(32)
	_check(session.pistol.water == 8 and session.guards[0].sleeping and session.guards[1]._soak == 2
			and session.objective.results().kills == 1 and _mixed_message(),
			"one bomb reports different outcomes for the two guards")

	await _start()
	session.pistol.collect_weapon(6)
	await _shoot(session.guards[1], 0.6)
	await _ticks(18)
	var note: String = session.overlay._message
	_check(session.pistol.water == 6 and session.objective.results().kills == 2
			and note.contains("Korrel & Zaandkieper soaked") and not note.contains("Two Korrels"),
			"a direct rocket and its splash score both species once")


func _mixed_message() -> bool:
	var note: String = session.overlay._message
	return note.contains("Korrel soaked") and note.contains("Zaandkieper dampened")
