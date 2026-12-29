extends SceneTree
## Exercise slot four through the session's input and shared water supply at 60 Hz.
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


func _tap(event: InputEvent) -> void:
	event.pressed = true
	root.push_input(event)
	event.pressed = false
	root.push_input(event)


func _press(code: Key) -> void:
	var key := InputEventKey.new()
	key.physical_keycode = code
	_tap(key)
	await _ticks(2)


func _fire() -> void:
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	_tap(click)


func _run() -> void:
	change_scene_to_file("res://main.tscn")
	await scene_changed
	session = current_scene
	await _ticks(4)
	var pistol = session.pistol
	var spawn: Vector3 = session.player.position
	var left: Node3D = session.korrels[0]
	var right: Node3D = session.korrels[1]
	var between := left.global_position.lerp(right.global_position, 0.5)
	await _press(KEY_4)
	_check(pistol.slot == 1 and not pistol.owns(4) and session.launcher.visible,
			"slot four is locked before collection")
	session.eyes.rotation.x = 1.0
	_fire()
	await _ticks(14)
	session.player.position = session.station.position + session.station.global_basis.z * 1.05
	session.eyes.look_at(session.station.global_position + Vector3.UP * session.station.water_y)
	await _ticks(18)
	_check(pistol.submerged and pistol.slot == 1 and not pistol.owns(4),
			"the barrel approach leaves the pistol equipped and the launcher available")
	session.eyes.rotation = Vector3.ZERO
	await _ticks(16)
	session.player.position = session.launcher.global_position - Vector3.UP * 0.89
	await _ticks(3)
	_check(pistol.slot == 4 and pistol.owns(4) and not pistol.owns(2) and not pistol.owns(3)
			and not session.launcher.visible and pistol.water == 11,
			"the launcher equips independently without replenishing the pistol's supply")

	session.player.position = spawn
	await _ticks(3)
	session.eyes.look_at(between)
	_fire()
	session.eyes.rotation.x = 1.0  # Turn before the action reaches the next physics tick.
	await _ticks(3)
	_check(pistol.water == 7 and session.overlay._remaining == 7 and not session.spray.visible
			and left._soak == 0 and right._soak == 0, "a lob spends four units before it lands")
	await _press(KEY_1)
	root.focus_exited.emit()
	await _ticks(65)
	_check(session.paused and left._soak == 0 and right._soak == 0,
			"losing focus holds the bomb in flight")
	await _press(KEY_ESCAPE)
	await _ticks(38)
	_fire()  # Still inside the launcher's 51-tick firing delay.
	await _ticks(2)
	_check(pistol.slot == 1 and pistol.water == 7, "switching and pausing cannot shorten the delay")
	await _ticks(10)
	_check(left.sleeping and right.sleeping and session.objective.results().kills == 2,
			"the original aim survives a turn and weapon switch, soaking both guards on landing")

	await _press(KEY_4)
	session.eyes.look_at(between)
	_fire()
	await _ticks(55)
	_check(pistol.slot == 4 and pistol.water == 3 and session.objective.results().kills == 2,
			"a second lob can fire after cooldown without scoring the same guards again")
	_fire()
	await _ticks(2)
	_check(pistol.water == 3 and session.overlay._remaining == 3,
			"three remaining units cannot fund a partial bomb")

	session.player.position = session.station.position + Vector3(0, 0.01, 1.08)
	session.eyes.look_at(session.station.global_position + Vector3.UP * session.station.water_y)
	await _ticks(18)
	_fire()
	await _ticks(2)
	_check(pistol.submerged and session.station.contains_tip(session.view.nozzle(0))
			and pistol.water == 3, "the launcher dips its visible nozzle and waits for E")
	await _press(KEY_E)
	_check(pistol.slot == 4 and pistol.water == 12 and session.overlay._remaining == 12,
			"a fresh E press refills the launcher")
	await _ticks(16)
	session.player.position = spawn
	await _ticks(3)
	session.eyes.look_at(between)
	_fire()
	await _ticks(3)
	_check(pistol.water == 8, "the refilled launcher fires again")
	await _press(KEY_R)
	await _ticks(65)
	session = current_scene
	_check(session.pistol.slot == 1 and session.pistol.water == 12 and not session.pistol.owns(4)
			and session.launcher.visible and session.objective.results().kills == 0
			and session.korrels[0]._soak == 0 and session.korrels[1]._soak == 0,
			"retry restores the pickup and clears a bomb still in flight")
	print("ZA-04E launcher failures: ", failures)
	quit(0 if failures == 0 else 1)
