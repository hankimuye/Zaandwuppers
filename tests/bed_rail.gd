extends "sun_gate.gd"
## Staged mechanical tests complement the continuous input routes.
const Nursery := preload("res://midnight_nursery_trial.tscn")


func _tap(code: Key) -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.physical_keycode = code
		event.pressed = down
		root.push_input(event)
	await _ticks(2)


func _blocked(from: Vector3, to: Vector3) -> bool:
	var ray := PhysicsRayQueryParameters3D.create(from, to, 1)
	return not session.player.get_world_3d().direct_space_state.intersect_ray(ray).is_empty()


func _check_span(open: bool) -> void:
	for s in [-1, 1]:
		var at := Vector3(8*s, 12.9, 0)
		_check(_blocked(at + Vector3.LEFT, at + Vector3.RIGHT) != open,
				"approach %d open = %s" % [s, open])
		var edge := Vector3(0, 12.5, 2.92*s)
		_check(_blocked(edge + Vector3.FORWARD, edge + Vector3.BACK) == open,
				"handrail %d ready = %s" % [s, open])
	_check(_blocked(Vector3(0, 13, 0), Vector3(0, 11, 0)) == open, "deck ready = " + str(open))
	_check(not _blocked(Vector3(0, 7, -13), Vector3(0, 7, -11)), "lower walk unobstructed")


func _run() -> void:
	session = Nursery.instantiate()
	session.difficulty = 0
	root.add_child(session)
	await _ticks(4)
	var goal = session.objective
	var control = goal.handle
	var ray := PhysicsRayQueryParameters3D.create(Vector3(45, 14, -4), Vector3(45, 0, -4), 1)
	var hit: Dictionary = session.player.get_world_3d().direct_space_state.intersect_ray(ray)
	_check(not hit.is_empty() and hit.position.y > 7.3 and hit.position.y < 7.6, "solid rounded chest lid")
	_check_span(false)
	session.player.global_position = control.to_global(Vector3(0, 0.01, 1.65))
	session.player.rotation.y = control.global_rotation.y
	session.eyes.rotation.x = -0.29
	await _ticks(3)
	_check(not session.overlay.lever_prompt.is_empty(), "upper handle in reach")
	await _tap(KEY_E)
	await _ticks(28)
	var angle: float = goal.rail.travel
	_check(control.pulled and angle > 0.0 and angle < 1.0, "lever sets both halves in motion")
	_check_span(false)
	await _tap(KEY_ESCAPE)
	await _ticks(85)
	_check(session.paused and goal.rail.travel == angle, "pause stops the rail")
	_check_span(false)
	await _tap(KEY_ESCAPE)
	await _ticks(48)
	_check(not session.paused and goal.rail.travel == 1.0, "resume and settle")
	_check_span(true)
	_check(not goal.exit_ready and not session.gate.is_open(), "lever alone cannot finish")
	await _tap(KEY_E)
	_check(goal.rail.travel == 1.0 and goal.lever_hint().is_empty(), "no second toggle")
	session.free()
	print("Bed rail failures ", failures)
	quit(1 if failures else 0)
