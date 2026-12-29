extends SceneTree
## Test pickups, one whole attempt and the real restart action at 60 Hz.
var failures := 0
var session


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, name: String) -> void:
	if not ok:
		failures += 1
	print("PASS " if ok else "FAIL ", name)


func _ticks(count: int) -> void:
	for i in count:
		await physics_frame


func _collect(label: String) -> void:
	var item: Node3D = session.supplies.get_node(label)
	session.player.position = Vector3(item.position.x, 0.01, item.position.z)
	await _ticks(3)


func _press(code: Key) -> void:
	var key := InputEventKey.new()
	key.physical_keycode = code
	key.pressed = true
	root.push_input(key)
	key.pressed = false
	root.push_input(key)


func _shoot_at(target: Node3D, height := 1.61) -> void:
	session.eyes.look_at(target.global_position + Vector3.UP * height)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	root.push_input(click)
	click.pressed = false
	root.push_input(click)
	await _ticks(2)


func _retry() -> void:
	_press(KEY_R)
	await scene_changed
	session = current_scene
	await _ticks(3)


func _run() -> void:
	change_scene_to_file("res://main.tscn")
	await scene_changed
	session = current_scene
	await _ticks(4)
	await _collect("Coral")
	_check(session.shield == 2 and not session.supplies.get_node("Coral").visible,
			"two pearls equip two hits of protection")
	await _collect("Turquoise")
	_check(session.shield == 2 and session.supplies.get_node("Turquoise").visible,
			"weaker shell is left in place")
	await _collect("Gold")
	_check(session.shield == 3 and session.overlay._shield == 3, "gold replaces rather than stacks")
	await _collect("Double")
	var boosted: float = session.double_left
	root.focus_exited.emit()
	await _ticks(25)
	_check(boosted > 14.0 and session.double_left == boosted, "double damage pauses with play")
	_press(KEY_ESCAPE)
	var target: Node3D = session.get_node("Practice/Targets/Yard")
	await _shoot_at(target)
	_check(target.last_power == 2 and session.pistol.water == 11, "one boosted hit costs one shot")
	await _ticks(15)
	session.player.position = Vector3(0, 0.01, 7.6)
	await _ticks(4)
	await _shoot_at(session.korrels[0], 0.55)
	_check(session.korrels[0].sleeping and session.korrels[0]._soak == 2 and session.pistol.water == 10,
			"one boosted splash applies two units to one Korrel")
	await _retry()
	_check(not session.korrels[0].sleeping and session.shield == 0 and session.double_left == 0.0
			and session.drowsiness == 0 and session.pistol.water == 12
			and session.supplies.get_node("Double").visible, "restart clears effects and restores supplies")

	await _collect("Turquoise")
	_check(session.shield == 1, "turquoise protects against one hit")
	session.player.position = Vector3(0, 0.01, 7.6)
	for i in 320:
		if session.shield == 0:
			break
		await physics_frame
	_check(session.shield == 0 and session.drowsiness == 0 and session.overlay._shield == 0
			and session.overlay._drowsiness == 0, "the last pearl disappears without raising drowsiness")
	await _collect("Double")
	session.player.position = Vector3(0, 0.01, 7.6)
	await _ticks(905)
	var normal_target: Node3D = session.get_node("Practice/Targets/Yard")
	await _shoot_at(normal_target)
	_check(session.double_left == 0.0 and normal_target.last_power == 1,
			"normal damage returns after 15 seconds of play")
	await _ticks(200)
	var supply: int = session.pistol.water
	await _shoot_at(normal_target)
	_check(session.drowsiness == 100 and session.pistol.water == supply,
			"five unblocked hits end the attempt and stop firing")
	await _retry()
	_check(session.drowsiness == 0 and session.overlay._drowsiness == 0 and session.pistol.water == 12
			and not session.korrels[0].sand.visible and not session.korrels[1].sand.visible,
			"retry after sleep starts awake with no stale sand")
	# Let the same Korrel land a hit before and after the player equips gold.
	for i in 320:
		if session.drowsiness > 0:
			break
		await physics_frame
	_check(session.drowsiness == 20 and session.overlay._drowsiness == 20,
			"an unprotected hit raises both the meter and drowsiness to 20%")
	await _collect("Gold")
	_check(session.overlay._shield == 3 and session.overlay._message == "Gold shell",
			"the HUD identifies the gold shell and shows all three pearls")
	session.player.position = Vector3(0, 0.01, 7.6)
	for i in 320:
		if session.shield < 3:
			break
		await physics_frame
	_check(session.shield == 2 and session.overlay._shield == 2
			and session.drowsiness == 20 and session.overlay._drowsiness == 20,
			"the next hit drops gold from three pearls to two while drowsiness stays at 20%")
	print("ZA-03C equipment failures: ", failures)
	quit(0 if failures == 0 else 1)
