extends SceneTree
## Drive the real session with physical keys at the project's 60 Hz physics rate.
var player: CharacterBody3D
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
	print("PASS " if ok else "FAIL ", label, " at ", player.position)


func _key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = pressed
	root.push_input(event)


func _ticks(count: int) -> void:
	for i in count:
		await physics_frame


func _place(x: float, z: float) -> void:
	player.position = Vector3(x, 0.01, z)
	player.velocity = Vector3.ZERO
	player.reset_physics_interpolation()
	await _ticks(6)


func _walk(code: Key, count: int) -> void:
	_key(code, true)
	await _ticks(count)
	_key(code, false)
	await _ticks(8)


func _run() -> void:
	var scene: PackedScene = load("res://main.tscn")
	if scene == null or not scene.can_instantiate():
		quit(1)
		return
	var session := scene.instantiate()
	session.play_encounter = false
	root.add_child(session)
	player = session.get_node("Player")
	var eyes: Camera3D = player.get_node("Eyes")
	await _ticks(8)
	_check(player.is_on_floor() and absf(player.position.y) < 0.02, "grounded spawn")

	_key(KEY_W, true)
	await _ticks(16)
	_check(player.velocity.z < -3.9 and player.position.z < 7.0, "walk forward")
	_key(KEY_SHIFT, true)
	await _ticks(16)
	_check(player.velocity.z < -6.9, "run")
	_key(KEY_SPACE, true)
	var before := player.position
	root.focus_exited.emit()
	await _ticks(8)
	_check(session.paused and player.position == before, "focus loss freezes movement")
	_key(KEY_ESCAPE, true)
	_key(KEY_ESCAPE, false)
	await _ticks(12)
	_check(not session.paused and player.position.is_equal_approx(before) and player.is_on_floor(),
			"resume discards held movement and queued jump")
	for code in [KEY_W, KEY_SHIFT, KEY_SPACE]:
		_key(code, false)

	_key(KEY_SPACE, true)
	await _ticks(16)
	_check(player.position.y > 0.7, "jump")
	await _ticks(42)
	_check(player.is_on_floor(), "holding space does not repeat jump")
	_key(KEY_SPACE, false)
	await _walk(KEY_S, 100)
	_check(player.position.z > 9.5 and player.position.z < 9.7, "courtyard wall stops capsule")

	await _place(-6.4, 3.0)
	await _walk(KEY_W, 143)
	_check(player.is_on_floor() and absf(player.position.y - 3.0) < 0.03
			and player.position.z < -5.0, "climb stairs to gallery")
	await _walk(KEY_S, 147)
	_check(player.is_on_floor() and absf(player.position.y) < 0.03
			and player.position.z > 2.5, "walk down to courtyard")

	await _place(0.0, -3.0)
	await _walk(KEY_W, 24)
	_key(KEY_SPACE, true)
	_key(KEY_SPACE, false)
	var peak := 0.0
	for i in 30:
		await physics_frame
		peak = maxf(peak, player.position.y)
	_check(peak > 0.15 and peak < 0.32 and player.is_on_floor(), "low beam limits jump")
	await _walk(KEY_W, 26)
	_check(player.position.z < -5.8, "walk under beam into storeroom")
	await _walk(KEY_S, 51)
	_check(player.position.z > -3.2, "exit storeroom")

	var look := InputEventMouseMotion.new()
	look.screen_relative = Vector2(90, -1800)
	root.push_input(look)
	_check(player.rotation.y < -0.1 and is_equal_approx(eyes.rotation.x, deg_to_rad(85)),
			"mouse yaw and limited pitch")
	_key(KEY_ESCAPE, true)
	_key(KEY_ESCAPE, false)
	var sight := player.rotation
	var menu_open: bool = session.paused
	root.push_input(look)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	root.push_input(click)
	_check(menu_open and not session.paused and player.rotation == sight, "pause ignores look until click to resume")
	session.queue_free()
	await process_frame
	print("ZA-03A failures: ", failures)
	quit(0 if failures == 0 else 1)
