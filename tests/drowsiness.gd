extends SceneTree
## Compare the same movement inputs at 60 Hz and recover with a courtyard drink.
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


func _key(code: Key, pressed: bool) -> void:
	var key := InputEventKey.new()
	key.physical_keycode = code
	key.pressed = pressed
	root.push_input(key)


func _tap(code: Key) -> void:
	_key(code, true)
	_key(code, false)


func _start_speed() -> float:
	_key(KEY_D, true)
	await _ticks(3)
	var speed: float = session.player.velocity.x
	_key(KEY_D, false)
	await _ticks(4)
	return speed


func _wait_hit() -> void:
	var before: float = session.drowsiness
	var pearls: int = session.shield
	for i in 320:
		await physics_frame
		if session.shield != pearls or session.drowsiness != before:
			return


func _run() -> void:
	change_scene_to_file("res://main.tscn")
	await scene_changed
	session = current_scene
	await _ticks(4)
	var player = session.player
	var vision: ColorRect = session.get_node("Canvas/DrowsyVision")
	var spawn: Vector3 = player.position
	var awake := await _start_speed()
	session.drowsiness = 89
	var normal := await _start_speed()
	_check(not vision.visible and is_equal_approx(normal, awake) and awake > 0,
			"the view and movement remain normal through 89%")
	session.drowsiness = 90
	await _ticks(20)
	var tired := await _start_speed()
	_check(vision.visible and session.overlay._drowsiness == 90 and session.overlay._sleep_warning
			and is_equal_approx(tired / normal, 0.64),
			"at 90% the blur is active and the same sidestep starts more slowly")
	_check(vision.get_index() < session.overlay.get_index() and vision.mouse_filter == Control.MOUSE_FILTER_IGNORE,
			"the effect draws below the HUD and ignores mouse events")
	session.drowsiness = 99
	await _ticks(20)
	var critical := await _start_speed()
	_check(critical > 0 and critical < tired and is_zero_approx(player.velocity.x),
			"response worsens towards sleep but releasing the key still stops the player")
	var mouse := InputEventMouseMotion.new()
	mouse.screen_relative = Vector2(50, -25)
	root.push_input(mouse)
	_tap(KEY_SPACE)
	await physics_frame
	_check(is_equal_approx(player.rotation.y, -50 * session.SENSITIVITY)
			and is_equal_approx(session.eyes.rotation.x, 25 * session.SENSITIVITY)
			and is_equal_approx(player.velocity.y, player.JUMP_SPEED), "aim and jump stay precise")
	var position: Vector3 = player.position
	root.focus_exited.emit()
	await _ticks(8)
	_check(session.paused and player.position == position and session.drowsiness == 99,
			"focus loss freezes the attempt while drowsy")
	_tap(KEY_ESCAPE)
	await _ticks(45)
	player.rotation.y = 0
	var drink: Node3D = session.supplies.get_node("Drink20")
	player.position = Vector3(drink.position.x, 0.01, drink.position.z)
	await _ticks(20)
	var recovered := await _start_speed()
	_check(not drink.visible and not vision.visible and not session.overlay._sleep_warning and session.drowsiness == 79
			and is_equal_approx(recovered, normal), "a small drink clears the blur and restores response")
	session.drowsiness = 80
	var shell: Node3D = session.supplies.get_node("Turquoise")
	player.position = Vector3(shell.position.x, 0.01, shell.position.z)
	await _ticks(3)
	player.position = spawn
	await _wait_hit()
	_check(not shell.visible and session.shield == 0 and session.drowsiness == 80 and not vision.visible,
			"the shell takes the Korrel hit at 80% without impairing the player")
	session.drowsiness = 70
	await _wait_hit()
	await _ticks(20)
	_check(session.drowsiness == 90 and vision.visible, "an unblocked Korrel hit activates the blur")
	await _wait_hit()
	_check(session.drowsiness == 100 and not vision.visible,
			"the next unprotected hit ends the attempt and clears the effect")
	_tap(KEY_R)
	await _ticks(5)
	session = current_scene
	var fresh := await _start_speed()
	_check(session.drowsiness == 0 and not session.get_node("Canvas/DrowsyVision").visible
			and is_equal_approx(fresh, normal), "retry restores full control and a clear view")
	print("Drowsiness failures: ", failures)
	quit(0 if failures == 0 else 1)
