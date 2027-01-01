extends "sun_gate.gd"
## Staged checks complement the uninterrupted pistol route. Try Star first.
const Trial := preload("res://quilt_gardens_trial.tscn")


func _tap(code: Key) -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.physical_keycode = code
		event.pressed = down
		root.push_input(event)
	await _ticks(2)


func _face(at: Vector3, yaw := 0.0) -> void:
	session.player.global_position = at + Vector3.UP * 0.01
	session.player.velocity = Vector3.ZERO
	session.player.rotation.y = yaw
	session.eyes.rotation.x = -0.29
	await _ticks(3)


func _run() -> void:
	session = Trial.instantiate()
	root.add_child(session)
	await _ticks(3)
	var goal = session.objective
	var loom = goal.get_node("Passage")
	var moon = goal.get_node("Levers/Moon")
	var star = goal.get_node("Levers/Star")
	var key = goal.get_node("GalleryKey")
	await _face(key.position - Vector3.UP * 1.15)
	_check(not goal.has_key, "a jump past the wall cannot skip the loom")
	await _face(star.position + Vector3.BACK * 3.2)
	await _tap(KEY_E)
	_check(not star.pulled, "distant lever stays put")
	await _face(star.position + Vector3.BACK * 1.45, PI)
	await _tap(KEY_E)
	_check(not star.pulled and session.overlay.lever_prompt.is_empty(), "no use behind the player")
	var at := Vector3(37, 0, -1.55)
	await _face(at)
	var block := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(1, 2, 0.08)
	block.add_child(shape)
	block.position = at + Vector3(0, 1, -0.73)
	session.add_child(block)
	await _ticks(2)
	await _tap(KEY_E)
	_check(not star.pulled and session.overlay.lever_prompt.is_empty(), "no use through cover")
	block.free()
	await _ticks(3)
	_check(not session.overlay.lever_prompt.is_empty(), "lever prompt in reach")
	await _tap(KEY_ESCAPE)
	await _tap(KEY_E)
	_check(session.paused and not star.pulled, "pause blocks the lever")
	await _tap(KEY_ESCAPE)
	await _tap(KEY_E)
	var travel: float = star.travel
	await _tap(KEY_ESCAPE)
	await _ticks(24)
	_check(travel > 0 and travel < 1 and travel == star.travel, "pause freezes handle travel")
	await _tap(KEY_ESCAPE)
	await _ticks(24)
	_check(star.pulled and star.travel == 1 and not moon.pulled and not loom.is_open()
			and goal.lever_hint() == moon.hint, "star leaves the moon to find")
	await _face(moon.position + Vector3.BACK * 1.45)
	await _tap(KEY_E)
	_check(moon.pulled and not loom.is_open(), "gate takes time to slide")
	await _ticks(55)
	_check(loom.is_open() and not goal.exit_ready and goal.lever_hint().is_empty(), "both levers release only the loom")
	await _face(key.position - Vector3.UP * 1.15)
	_check(goal.has_key and goal.exit_ready and not goal.complete, "key releases the exit, crossing still required")
	session.free()
	session = Trial.instantiate()
	root.add_child(session)
	await _ticks(3)
	_check(not session.objective.has_key and not session.objective.get_node("Passage").is_open()
			and not session.objective.levers[0].pulled and not session.objective.levers[1].pulled,
			"new attempt resets both handles, gate and key")
	session.free()
	print("Loom failures ", failures)
	quit(1 if failures else 0)
