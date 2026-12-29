extends SceneTree
## Keep the bottom bar in sync with actual pickups, controls and sand hits.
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


func _press(code: Key) -> void:
	var key := InputEventKey.new()
	key.physical_keycode = code
	key.pressed = true
	root.push_input(key)
	key.pressed = false
	root.push_input(key)
	await _ticks(3)


func _visit(item: Node3D) -> void:
	session.player.global_position = Vector3(item.global_position.x, 0.01, item.global_position.z)
	await _ticks(3)


func _slots() -> Array[int]:
	var owned: Array[int] = []
	for slot in range(1, 7):
		if session.overlay.has_weapon(slot):
			owned.append(slot)
	return owned


func _run() -> void:
	change_scene_to_file("res://main.tscn")
	await scene_changed
	session = current_scene
	await _ticks(4)
	var hud = session.overlay
	var spawn: Vector3 = session.player.global_position
	_check(_slots() == [1] and hud._slot == 1 and hud._strength == 1 and hud._remaining == 12,
			"only the starter pistol is available at spawn")
	await _press(KEY_6)
	_check(_slots() == [1] and hud._slot == 1, "a locked selection stays dim")
	await _visit(session.rocket)
	_check(_slots() == [1, 6] and hud._slot == 6 and hud._strength == 6 and session.view._rocket.visible,
			"the launcher pickup highlights slot six and preserves the pistol")
	await _visit(session.supplies.get_node("Waterpack"))
	_check(hud._slot == 6 and hud._remaining == 12 and hud._pack == 6 and session.view._rocket.visible,
			"collecting reserve water leaves the launcher equipped")
	for weapon in [session.blaster, session.twin, session.launcher, session.rotary]:
		await _visit(weapon)
	_check(_slots() == [1, 2, 3, 4, 5, 6] and hud._slot == 5, "all six collected weapons are available")
	await _press(KEY_1)
	_check(hud._slot == 1 and hud._strength == 1 and hud.has_weapon(6) and session.view._starter.visible,
			"switching to the pistol keeps the launcher available")
	await _visit(session.supplies.get_node("Gold"))
	_check(hud._shield == 3 and hud._drowsiness == 0, "the gold shell fills all three pearls")
	session.player.global_position = spawn
	for i in 320:
		if session.shield < 3:
			break
		await physics_frame
	_check(session.shield == 2 and hud._shield == 2 and hud._drowsiness == 0 and session.drowsiness == 0,
			"a Korrel removes one pearl without raising drowsiness")
	await _visit(session.supplies.get_node("Double"))
	_check(hud._double > 0 and hud._strength == 2, "the countdown and boosted strength agree")
	session.player.global_position = spawn
	await _ticks(3)
	session.eyes.look_at(session.guards[0].global_position + Vector3.UP * 0.55)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	root.push_input(click)
	click.pressed = false
	root.push_input(click)
	await _ticks(3)
	_check(hud._pack == 5 and hud._remaining == 12, "a shot spends reserve water first")
	await _press(KEY_R)
	session = current_scene
	hud = session.overlay
	_check(_slots() == [1] and hud._slot == 1 and hud._strength == 1 and hud._remaining == 12
			and hud._shield == 0 and hud._pack == 0 and hud._double == 0, "retry resets the entire bar")
	print("Status bar failures: ", failures)
	quit(0 if failures == 0 else 1)
