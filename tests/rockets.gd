extends SceneTree
## Drive slot six through the courtyard's real input and shared supply at 60 Hz.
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


func _press(code: Key) -> void:
	var key := InputEventKey.new()
	key.physical_keycode = code
	key.pressed = true
	root.push_input(key)
	key.pressed = false
	root.push_input(key)
	await _ticks(2)


func _trigger(down: bool) -> void:
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = down
	root.push_input(click)


func _tap() -> void:
	_trigger(true)
	_trigger(false)


func _run() -> void:
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var session = current_scene
	await _ticks(4)
	var pistol = session.pistol
	var spawn: Vector3 = session.player.position
	var left = session.korrels[0]
	await _press(KEY_6)
	_check(pistol.slot == 1 and not pistol.owns(6) and session.rocket.visible,
			"slot six stays locked until collection")
	session.eyes.rotation.x = 1.0
	_tap()
	await _ticks(14)
	session.player.position = session.rocket.position - Vector3.UP * 0.89
	await _ticks(3)
	_check(pistol.slot == 6 and pistol.owns(6) and not session.rocket.visible
			and not pistol.owns(2) and not pistol.owns(3) and not pistol.owns(4)
			and not pistol.owns(5) and pistol.water == 11,
			"the rocket launcher equips independently and preserves the existing supply")

	session.player.position = spawn
	await _ticks(3)
	session.eyes.look_at(left.position + Vector3.UP * 0.55)
	_tap()
	session.eyes.rotation.x = 1.0
	await _ticks(3)
	_check(pistol.water == 5 and session.overlay._remaining == 5 and left._soak == 0
			and session.projectiles.get_child_count() == 1 and not session.spray.visible,
			"a rocket spends six units at launch before it can hit")
	await _press(KEY_1)
	root.focus_exited.emit()
	await _ticks(75)
	_check(session.paused and left._soak == 0 and session.projectiles.get_child_count() == 1,
			"focus loss freezes the rocket in flight")
	await _press(KEY_ESCAPE)
	await _ticks(58)
	_check(left.sleeping and left._soak == 6, "a turn and switch preserve the original shot")
	_tap()  # Tick 65 after launch, excluding the paused frames.
	await _ticks(2)
	_check(pistol.slot == 1 and pistol.water == 5 and pistol.ready_to_fire(),
			"the shared delay blocks tick 65 and ends on tick 66")
	await _press(KEY_6)
	_tap()
	await _ticks(3)
	_check(pistol.slot == 6 and pistol.water == 5 and session.overlay._remaining == 5
			and session.projectiles.get_child_count() == 0, "five units cannot buy a partial rocket")

	session.player.position = session.station.position + Vector3(0, 0.01, 1.08)
	session.eyes.look_at(session.station.global_position + Vector3.UP * session.station.water_y)
	await _press(KEY_E)
	await _ticks(18)
	_check(pistol.submerged and session.station.contains_tip(session.view.nozzle(0))
			and pistol.water == 5, "a press before the visible nozzle dips cannot refill later")
	await _press(KEY_E)
	_check(pistol.slot == 6 and pistol.water == 12 and session.overlay._remaining == 12,
			"a fresh E press restores two rockets")

	session.player.position = spawn
	var disc = session.targets.get_node("Yard")
	session.eyes.look_at(disc.to_global(disc.CENTRE))
	await _ticks(18)
	_trigger(true)
	await _ticks(75)
	_trigger(false)
	_check(pistol.water == 6 and disc.last_power == 6,
			"holding the trigger beyond the delay fires exactly one rocket")
	var gallery = session.targets.get_node("Gallery")
	session.eyes.look_at(gallery.to_global(gallery.CENTRE))
	_tap()
	await _ticks(3)
	_check(pistol.water == 0 and session.projectiles.get_child_count() == 1,
			"a second click launches the last six units")
	await _press(KEY_R)
	await _ticks(55)
	session = current_scene
	_check(session.pistol.slot == 1 and session.pistol.water == 12 and not session.pistol.owns(6)
			and session.rocket.visible and session.projectiles.get_child_count() == 0
			and session.objective.results().kills == 0 and session.targets.get_node("Gallery").last_power == 0,
			"retry clears the airborne rocket and restores the pickup and guards")
	print("ZA-04G launcher failures: ", failures)
	quit(0 if failures == 0 else 1)
