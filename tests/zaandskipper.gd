extends SceneTree
## Follow the marked ground, dodge, walk to the coral shell and interrupt a storm.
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


func _warning() -> bool:
	for i in 310:
		if session.guards[0].winding_up:
			return true
		await physics_frame
	return false


func _key(code: Key, ticks := 0) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = true
	root.push_input(event)
	await _ticks(ticks)
	event.pressed = false
	root.push_input(event)


func _shoot(height: float) -> void:
	session.eyes.look_at(session.guards[0].global_position + Vector3.UP * height)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	root.push_input(click)
	click.pressed = false
	root.push_input(click)
	await _ticks(14)


func _run() -> void:
	change_scene_to_file("res://zaandskipper_trial.tscn")
	await scene_changed
	session = current_scene
	var guard = session.guards[0]
	var storm: Node3D = guard.sand
	var warned := await _warning()
	var mark := storm.global_position
	_check(warned and storm.visible and mark.distance_to(session.player.global_position) < 0.1
			and session.drowsiness == 0, "the storm first marks the ground under the player")
	root.focus_exited.emit()
	await _ticks(120)
	_check(session.paused and guard.winding_up and storm.visible and storm.global_position == mark
			and session.drowsiness == 0, "focus loss suspends the entire warning")
	await _key(KEY_ESCAPE)
	var first := Engine.get_physics_frames()
	await _ticks(106)
	_check(guard.winding_up and session.drowsiness == 0, "the warning itself is harmless")
	await _ticks(4)
	_check(not guard.winding_up and storm.visible and session.drowsiness == 35,
			"the storm erupts after 1.8 seconds and adds 35 points")
	await _ticks(80)
	_check(not storm.visible and session.drowsiness == 35 and session.overlay._drowsiness == 35,
			"standing in the entire storm only counts once")

	warned = await _warning()
	_check(warned and abs(Engine.get_physics_frames() - first - 300) <= 1,
			"warnings repeat every five seconds of play")
	await _key(KEY_D, 42)
	_check(storm.visible and storm.global_position.is_equal_approx(mark)
			and session.player.position.x > mark.x + 2.25, "the mark stays behind when dodging")
	await _ticks(70)
	_check(not guard.winding_up and storm.visible and session.drowsiness == 35,
			"the second storm misses outside the marked patch")

	await _key(KEY_D, 35)
	await _key(KEY_W, 85)
	_check(session.shield == 2, "walking along the right wall collects the coral shell")
	warned = await _warning()
	await _ticks(190)
	_check(warned and session.shield == 1 and session.overlay._shield == 1
			and session.drowsiness == 35, "one pearl blocks the whole storm")
	# The path to the coral shell crosses the rifle pickup. Switch back
	# before testing pistol strength and the interruption window.
	await _key(KEY_1, 2)

	warned = await _warning()
	await _shoot(1.7)
	_check(warned and guard.winding_up and guard._soak == 1, "a face hit deals one and leaves the warning active")
	await _shoot(0.4)
	_check(not guard.winding_up and not storm.visible and guard._soak == 3,
			"a base hit deals two and interrupts the warning")
	await _ticks(100)
	_check(session.shield == 1 and session.drowsiness == 35, "the interrupted storm never strikes")
	for i in 6:
		await _shoot(0.4)
	_check(guard._soak == 15 and not guard.sleeping and session.objective.results().kills == 0,
			"fifteen points leave the guard awake")
	await _shoot(1.7)
	_check(guard._soak == 16 and guard.sleeping and session.objective.results().kills == 1
			and session.objective.totals().kills == 1 and session.pistol.water == 3,
			"two ordinary and seven base hits put the Zaandskipper to sleep")
	await _shoot(0.4)
	await _ticks(310)
	_check(not storm.visible and session.shield == 1 and session.objective.results().kills == 1,
			"the sleeping guard cannot attack or count twice")
	await _key(KEY_R)
	await _ticks(5)
	session = current_scene
	_check(session.guards.size() == 1 and session.guards[0]._soak == 0 and not session.guards[0].sand.visible
			and session.objective.results().kills == 0 and session.shield == 0
			and session.drowsiness == 0 and session.pistol.water == 12, "retry resets the trial")
	guard = session.guards[0]
	warned = await _warning()
	await _ticks(107)
	var last_chance: bool = warned and guard.winding_up
	await _shoot(0.4)
	_check(last_chance and not guard.sand.visible and session.drowsiness == 0
			and guard._soak == 2 and session.overlay._message.contains("Storm stopped"),
			"a base shot on the eruption tick wins before the storm can hit")
	print("ZA-04I.2 Zaandskipper failures: ", failures)
	quit(0 if failures == 0 else 1)
