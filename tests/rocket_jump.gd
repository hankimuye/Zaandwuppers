extends SceneTree
## Compare the same jump with different shots at 60 Hz in the live courtyard.
var session
var player: CharacterBody3D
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


func _start(slot := 6) -> void:
	change_scene_to_file("res://main.tscn")
	await scene_changed
	session = current_scene
	player = session.player
	session.pistol.collect_weapon(slot)
	session.view.equip(slot)
	session.eyes.rotation.x = -session.PITCH_LIMIT
	await _ticks(5)


func _tap(event: InputEvent) -> void:
	event.pressed = true
	root.push_input(event)
	event.pressed = false
	root.push_input(event)


func _key(code: Key) -> void:
	var key := InputEventKey.new()
	key.physical_keycode = code
	_tap(key)


func _fire() -> void:
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	_tap(click)


func _peak(pause_midair := false) -> float:
	var start := player.position.y
	var height := 0.0
	for i in 86:
		await physics_frame
		height = maxf(height, player.position.y - start)
		if pause_midair and i == 12:
			var at := player.position
			var speed := player.velocity
			root.focus_exited.emit()
			await _ticks(10)
			_check(session.paused and speed.y > 0 and player.position == at and player.velocity == speed,
					"focus loss freezes the ascent without losing momentum")
			_key(KEY_ESCAPE)
	return height


func _run() -> void:
	await _start()
	_key(KEY_SPACE)
	var ordinary := await _peak()
	_check(ordinary > 0.90 and ordinary < 0.96 and player.is_on_floor(), "normal jump height and landing")
	_fire()
	var grounded := await _peak()
	_check(grounded < 0.01 and session.pistol.water == 6, "a grounded rocket spends water without lifting")

	await _start()
	session.shield = 2
	session.drowsiness = 25
	_key(KEY_SPACE)
	_fire()
	var boosted := await _peak(true)
	_check(boosted >= 3.75 and boosted <= 4.0 and player.is_on_floor(), "rocket jump clears the gallery height and lands")
	_check(session.pistol.water == 6 and session.overlay._remaining == 6 and session.shield == 2
			and session.drowsiness == 25, "one jump costs six water without spending a pearl or causing sleepiness")
	session.double_left = 15.0
	_key(KEY_SPACE)
	_fire()
	var doubled := await _peak()
	_check(absf(doubled - boosted) < 0.02 and session.pistol.water == 0, "double damage gives no extra lift")
	_key(KEY_SPACE)
	_fire()
	var empty := await _peak()
	_check(absf(empty - ordinary) < 0.02 and session.pistol.water == 0, "an empty launcher gives only a normal jump")

	await _start()
	var start := player.position
	session.eyes.rotation.x = deg_to_rad(-62)
	_key(KEY_SPACE)
	_fire()
	var angled := await _peak()
	_check(angled > ordinary and angled < boosted and player.position.z > start.z + 0.15,
			"an angled rocket trades height for push away from the burst")

	await _start()
	session.eyes.rotation.x = deg_to_rad(-30)
	_key(KEY_SPACE)
	_fire()
	var distant := await _peak()
	_check(absf(distant - ordinary) < 0.02 and session.pistol.water == 6,
			"a rocket that lands beyond the player's reach gives no lift")

	await _start(4)
	_key(KEY_SPACE)
	_fire()
	var bomb := await _peak()
	_check(absf(bomb - ordinary) < 0.02 and session.pistol.water == 8, "a water bomb gives no rocket lift")

	await _start()
	player.position = Vector3(0, 0.01, -4.5)
	await _ticks(5)
	_key(KEY_SPACE)
	_fire()
	var limited := await _peak()
	_check(limited > 0.15 and limited < 0.32 and player.is_on_floor() and session.pistol.water == 6,
			"the storeroom lintel stops a rocket jump")

	await _start()
	player.position = Vector3(9, 3.01, -2)
	await _ticks(5)
	var right := InputEventKey.new()
	right.physical_keycode = KEY_D
	right.pressed = true
	root.push_input(right)
	_key(KEY_SPACE)
	_fire()
	var gallery := await _peak()
	right.pressed = false
	root.push_input(right)
	_check(gallery > 3.6 and player.position.x > 10.5 and player.position.x < 10.7
			and player.is_on_floor() and absf(player.position.y - 3.0) < 0.02,
			"a jump higher than the outer wall lands back on the gallery despite holding right")
	print("Rocket jump failures: ", failures)
	quit(0 if failures == 0 else 1)
