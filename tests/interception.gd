extends SceneTree
## Shoot three real throws from the Zaandkieper with the starter pistol.
var session
var ball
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


func _throw() -> void:
	for i in 300:
		if ball.visible and not ball._burst:
			await _ticks(25)
			return
		await physics_frame
	_check(false, "expected the next throw")


func _fire(at: Vector3) -> void:
	session.eyes.look_at(at)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	root.push_input(click)
	click.pressed = false
	root.push_input(click)
	await _ticks(2)


func _run() -> void:
	change_scene_to_file("res://zaandkieper_trial.tscn")
	await scene_changed
	session = current_scene
	var guard = session.guards[0]
	ball = guard.sand
	await _throw()
	var aim: Vector3 = ball.global_position
	var disc = session.targets.get_node("Yard")
	var original: Vector3 = disc.global_position
	disc.global_position = session.eyes.global_position.lerp(aim, 1.4) - disc.CENTRE
	await physics_frame
	aim = ball.global_position
	await _fire(aim)
	_check(ball.visible and ball._burst and session.overlay._message.contains("Sandball stopped")
			and session.pistol.water == 11, "one starter jet stops the ball and spends one unit")
	_check(disc.last_power == 0 and guard._soak == 0 and session.objective.results().kills == 0,
			"the jet stops before the target behind the ball and earns no kill")

	root.focus_exited.emit()
	await _ticks(45)
	_check(session.paused and ball.visible and ball._burst, "pause freezes the harmless splash")
	var resume := InputEventKey.new()
	resume.physical_keycode = KEY_ESCAPE
	resume.pressed = true
	root.push_input(resume)
	resume.pressed = false
	root.push_input(resume)
	await _ticks(12)
	await _fire(aim)
	_check(ball.visible and ball._burst and disc.last_power == 1 and session.pistol.water == 10,
			"the next jet passes through the fading splash and wets the target")
	disc.global_position = original
	await _ticks(70)
	_check(not ball.visible and session.drowsiness == 0 and session.overlay._drowsiness == 0,
			"the stopped ball fades without a delayed hit")

	await _throw()
	await _fire(ball.global_position + Vector3.RIGHT)
	_check(ball.visible and not ball._burst and session.pistol.water == 9,
			"a shot beside the next ball spends water and leaves it flying")
	await _ticks(70)
	_check(not ball.visible and session.drowsiness == 25, "the missed throw still hits once")

	var spawn: Vector3 = session.player.global_position
	var shell: Node3D = session.supplies.get_node("Gold")
	session.player.global_position = shell.global_position - Vector3.UP * 0.73
	await _ticks(4)
	session.player.global_position = spawn
	await _throw()
	await _fire(ball.global_position)
	_check(ball._burst and session.overlay._message.contains("Sandball stopped")
			and session.pistol.water == 8, "a later throw can be stopped again")
	await _ticks(70)
	_check(session.shield == 3 and session.overlay._shield == 3 and session.drowsiness == 25
			and session.overlay._drowsiness == 25, "interception preserves every pearl and drowsiness")
	print("ZA-04J interception failures: ", failures)
	quit(0 if failures == 0 else 1)
