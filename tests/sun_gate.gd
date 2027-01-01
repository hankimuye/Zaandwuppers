extends SceneTree
## Measure the connected walking surface at spawn, with crates intact and the exit shut.
const CELL := 0.25
const MIN_AREA := 8000.0
const STATIC_MASK := 1 | 2 | 32  # Ignore player, guards and attacks.
const DIRECTIONS := [Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]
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


func _walk_to_gate() -> void:
	var event := InputEventKey.new()
	event.physical_keycode = KEY_S
	event.pressed = true
	root.push_input(event)
	await _ticks(95)
	event.pressed = false
	root.push_input(event)
	await _ticks(5)


func _cell(at: Vector3) -> Vector3i:
	# Separate storeys. A standing capsule needs more than a metre between them.
	return Vector3i(roundi(at.x / CELL), roundi(at.y), roundi(at.z / CELL))


func _walking_surface(player: CharacterBody3D) -> Dictionary:
	var space := player.get_world_3d().direct_space_state
	var shape := player.get_node("Capsule") as CollisionShape3D
	var body := PhysicsShapeQueryParameters3D.new()
	body.shape = shape.shape
	body.collision_mask = STATIC_MASK
	var ray := PhysicsRayQueryParameters3D.new()
	ray.collision_mask = STATIC_MASK
	var up := Vector3.UP * player.floor_snap_length
	var min_normal := cos(player.floor_max_angle)
	var spawn := player.global_position.snapped(Vector3(CELL, 0.01, CELL))
	# Keep downward rays off exact shared edges of two touching Jolt shapes.
	spawn += Vector3(0.025, 0.0, 0.025)
	var queue := PackedVector3Array([spawn])
	var reached := {_cell(spawn): spawn}
	var head := 0
	while head < queue.size():
		var start := queue[head]
		head += 1
		for direction: Vector3 in DIRECTIONS:
			var next := start + direction * CELL
			if reached.has(_cell(next)):
				continue
			ray.from = next + up
			ray.to = next - up
			var hit := space.intersect_ray(ray)
			if hit.is_empty() or hit.normal.y < min_normal:
				continue
			var feet: Vector3 = hit.position
			var id := _cell(feet)
			if reached.has(id):
				continue
			# Clear the capsule's curved base on the stair wedges and their seams.
			body.transform = Transform3D(Basis.IDENTITY, feet + shape.position + Vector3.UP * 0.05)
			if not space.intersect_shape(body, 1).is_empty():
				continue
			reached[id] = feet
			queue.append(feet)
	return reached


func _guard_clearance() -> void:
	var query := PhysicsShapeQueryParameters3D.new()
	query.collision_mask = STATIC_MASK
	var space := session.player.get_world_3d().direct_space_state as PhysicsDirectSpaceState3D
	var blocked := PackedStringArray()
	for guard: CharacterBody3D in session.guards:
		# Use the actual movement capsule, just clear of its supporting floor.
		var owner_id: int = guard.get_shape_owners()[0]
		query.shape = guard.shape_owner_get_shape(owner_id, 0)
		query.transform = guard.global_transform * guard.shape_owner_get_transform(owner_id)
		query.transform.origin.y += 0.02
		if not space.intersect_shape(query, 1).is_empty():
			blocked.append(guard.name)
	_check(blocked.is_empty(), "guards clear of scenery" if blocked.is_empty()
			else "blocked guards " + ", ".join(blocked))


func _run() -> void:
	if change_scene_to_file("res://sun_gate_trial.tscn") != OK:
		quit(1)
		return
	await scene_changed
	session = current_scene
	await _ticks(4)
	_guard_clearance()
	var spawn: Vector3 = session.player.position
	var reached := _walking_surface(session.player)
	var area := reached.size() * CELL * CELL
	_check(area >= MIN_AREA, "%.2f m² connected floor at %.2f m spacing" % [area, CELL])
	for x in [-29, 29]:
		var clear := true
		for step in 12:
			var point := Vector3(x, 0, -17).lerp(Vector3(x, 5, -28), step / 11.0)
			if not reached.has(_cell(point)):
				clear = false
		_check(clear, "walking access along the %s stairs" % ("west" if x < 0 else "east"))
		# Independently exercise the real capsule across the top seam.
		session.player.position = Vector3(x, 0.01, -16.5)
		var event := InputEventKey.new()
		event.physical_keycode = KEY_W
		event.pressed = true
		root.push_input(event)
		await _ticks(212)
		event.pressed = false
		root.push_input(event)
		await _ticks(8)
		var feet: Vector3 = session.player.position
		_check(feet.y > 4.97 and feet.z < -28.5, "motor reaches gallery at x=%d" % x)
	session.player.position = spawn
	var goal = session.objective
	var key := _cell(goal.get_node("GalleryKey").global_position - Vector3.UP * 1.15)
	_check(reached.has(key), "the upstairs key connects to spawn without jumping")
	var inner = goal.get_node("InnerGate")
	var second: Vector3 = goal.get_node("ExitKey").global_position - Vector3.UP * 1.15
	_check(not reached.has(_cell(second)), "door A blocks every approach to B")
	_check(reached.has(_cell(Vector3(0, 0, 11.25))), "door A reachable from entry court")
	_check(goal.has_node("StartLine") and session.gate._sign.text == "EXIT B",
			"start and exit stay visible while the door is locked")
	var room := _cell(goal.get_node("Storeroom").global_position - Vector3.UP * 1.3)
	_check(reached.has(room), "the storeroom connects independently of the gallery")
	for pearl in goal.get_node("Treasures").get_children():
		if pearl.name == &"PearlCrawl":
			continue # Tested through the low opening with movement input.
		var cell := _cell(pearl.global_position - Vector3.UP * 0.75)
		_check(reached.has(cell), "%s has walking access" % pearl.name)

	await _walk_to_gate()
	var distance: float = session.gate.to_local(session.player.global_position).z
	_check(distance > 0 and distance < 0.5 and not goal.complete, "the gate blocks a keyless exit")
	if reached.has(key):
		# Exercise pickups and the actual gate separately from the grid estimate.
		session.player.position = second + Vector3.UP * 0.01
		await _ticks(3)
		_check(not goal.has_key and not inner.is_open(), "cannot collect B before A")
		session.player.position = reached[key] + Vector3.UP * 0.01
		await _ticks(6)
		_check(goal.has_first and not goal.has_key and not inner.is_open(), "A starts the inner door")
		session._pause(true)
		await _ticks(65)
		_check(not inner.is_open(), "pause freezes the opening door")
		session._pause(false)
		await _ticks(61)
		_check(inner.is_open() and not session.gate.is_open(), "A alone never opens the exit")
		session.player.position = Vector3(0, 0.01, 11.55)
		var walk := InputEventKey.new()
		walk.physical_keycode = KEY_W
		walk.pressed = true
		root.push_input(walk)
		await _ticks(66)
		walk.pressed = false
		root.push_input(walk)
		await _ticks(60)
		_check(goal.has_key and session.gate.is_open(), "walking through A to B opens the exit")
		session.player.position = spawn
		await _walk_to_gate()
		_check(goal.complete and goal.results().kills == 0, "walking out finishes without a kill quota")
	print("Sun Gate failures: ", failures)
	quit(0 if failures == 0 else 1)
