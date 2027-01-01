extends "sun_gate.gd"
## Reuse the Sun Gate standing-capsule flood, including its floor and clearance limits.
const RETURN_PATH := [
	Vector3(9, 6, -39), Vector3(9, 6, -12), Vector3(-12, 6, -12),
	Vector3(-12, 6, 22), Vector3(0, 6, 22),
]


func _connected(reached: Dictionary, start: Vector3, end: Vector3) -> bool:
	# Test a point every metre along each axis-aligned run, including both seams.
	var steps := roundi(Vector2(end.x - start.x, end.z - start.z).length())
	for i in steps + 1:
		var point := start.lerp(end, float(i) / steps)
		if not reached.has(_cell(point)):
			print("Disconnected at ", point)
			return false
	return true


func _stairs(reached: Dictionary, foot: Vector3, top: Vector3, key: Key, side: String) -> void:
	_check(_connected(reached, foot, top), side + " stair connects to spawn")
	# Stage at the foot, then climb using only movement input, without a jump.
	var direction := (top - foot).slide(Vector3.UP).normalized()
	session.player.position = foot - direction * 0.5 + Vector3.UP * 0.01
	var event := InputEventKey.new()
	event.physical_keycode = key
	event.pressed = true
	root.push_input(event)
	await _ticks(255)
	event.pressed = false
	root.push_input(event)
	await _ticks(8)
	var feet: Vector3 = session.player.position
	_check(absf(feet.y - top.y) < 0.05 and (feet - top).dot(direction) > 0.5,
			"motor walks over the " + side + " landing seam")


func _run() -> void:
	if change_scene_to_file("res://bucket_bazaar_trial.tscn") != OK:
		quit(1)
		return
	await scene_changed
	session = current_scene
	await _ticks(4)
	_guard_clearance()
	var approach: Vector3 = session.gate.to_global(Vector3(0, 0.01, 2.4))
	var reached := _walking_surface(session.player)
	var area := reached.size() * CELL * CELL
	_check(area >= MIN_AREA, "%.2f m² connected floor at %.2f m spacing" % [area, CELL])

	var goal = session.objective
	var key := _cell(goal.get_node("GalleryKey").global_position - Vector3.UP * 1.15)
	_check(reached.has(key), "tower key has walking access")
	var room := _cell(goal.get_node("Storeroom").global_position - Vector3.UP * 1.3)
	_check(reached.has(room), "storeroom has walking access")
	for i in range(1, RETURN_PATH.size()):
		_check(_connected(reached, RETURN_PATH[i - 1], RETURN_PATH[i]),
				"high return segment %d is connected" % i)

	_check(reached.has(_cell(approach)), "walk to the exit")
	session.player.global_position = approach
	session.player.rotation.y = session.gate.rotation.y + PI
	await _ticks(4)
	await _walk_to_gate()
	session.player.rotation.y = 0
	var distance: float = session.gate.to_local(session.player.global_position).z
	_check(distance > 0 and distance < 0.5 and not goal.complete, "gate blocks keyless exit")
	await _stairs(reached, Vector3(-34, 0, -20), Vector3(-34, 6, -34), KEY_W, "west")
	await _stairs(reached, Vector3(49, 0, -27), Vector3(35, 6, -27), KEY_A, "east")
	session.player.position = RETURN_PATH.back() + Vector3.UP * 0.01
	await _walk_to_gate()
	await _ticks(32)
	_check(session.player.is_on_floor() and absf(session.player.position.y) < 0.05
			and session.player.position.z > 26, "walk off the high return and land on the street")
	# Check the actual pickup volumes at the reachable floor height.
	if reached.has(room):
		session.player.position = reached[room] + Vector3.UP * 0.01
		await _ticks(4)
	for pearl in goal.get_node("Treasures").get_children():
		var floor_cell := _cell(pearl.global_position - Vector3.UP * 0.75)
		_check(reached.has(floor_cell), "%s has walking access" % pearl.name)
		if reached.has(floor_cell):
			session.player.position = reached[floor_cell] + Vector3.UP * 0.01
			await _ticks(4)
	_check(goal.results().treasure == goal.totals().treasure and goal.results().secrets == 1,
			"all pearls and the hidden storeroom register")
	if reached.has(key):
		session.player.position = reached[key] + Vector3.UP * 0.01
		await _ticks(65)
		_check(goal.has_key and session.gate.is_open(), "tower key opens exit")
		session.player.global_position = approach
		session.player.rotation.y = session.gate.rotation.y + PI
		await _walk_to_gate()
		_check(goal.complete and goal.results().kills == 0, "finish without a kill quota")
	print("Bucket Bazaar failures: ", failures)
	quit(0 if failures == 0 else 1)
