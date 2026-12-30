extends SceneTree
## Focused positioning and input checks, separate from the continuous gameplay routes.
var game
var failures := 0
var checks := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
	print("PASS " if condition else "FAIL ", label)


func _tap(key: Key) -> void:
	var e := InputEventKey.new()
	e.keycode = key
	e.physical_keycode = key
	for down in [true, false]:
		e.pressed = down
		root.push_input(e)


func _click(at: Vector2) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.position = at
	for down in [true, false]:
		e.pressed = down
		root.push_input(e, true)


func _run() -> void:
	if change_scene_to_file("res://sun_gate_trial.tscn") != OK:
		quit(1)
		return
	await scene_changed
	game = current_scene
	await physics_frame
	var first = game.guards[0]
	var second = game.guards[1]
	var starts := {}
	for guard in game.guards:
		starts[guard] = guard.position
	var visits := {}
	for frame in 330:
		await physics_frame
		for guard in game.guards:
			var end: Vector3 = starts[guard] + Vector3(guard.beat.x, 0, guard.beat.y)
			if guard.position.distance_to(end) < 0.05:
				visits[guard] = true
	_check(visits.size() == game.guards.size(), "every guard reaches its far post")
	_check(game.drowsiness == 0 and first.alarm_left == 0, "entrance is quiet until approached")
	_tap(KEY_ESCAPE)
	var row := (game.overlay.size * 0.5 - Vector2(0, 34)) as Vector2
	_click(row - Vector2(146, 0))
	_check(not game.paused and game.watch.difficulty == 1 and first.recovery_seconds == first.REST,
			"old mouse selector resumes without changing difficulty")
	# Too far to throw, but still able to see its partner near the gate.
	var post: Vector3 = second.position
	var shot_from: Vector3 = game.eyes.global_position
	game.watch.jet(shot_from, first.splash_center())
	for frame in 36:
		await physics_frame
	var aim := shot_from - post
	var angle := angle_difference(second.rotation.y, atan2(aim.x, aim.z))
	_check(second.alarm_left > 0 and second.position == post and absf(angle) < 0.02
			and not second.winding_up, "distant partner faces the shot without throwing")
	for frame in 340:
		await physics_frame
	_check(second.alarm_left == 0 and second.position != post, "alarm fades into patrol")
	_tap(KEY_ESCAPE)
	_tap(KEY_RIGHT)
	_check(game.watch.difficulty == 1 and first.recovery_seconds == first.REST,
			"pause cannot change the difficulty")
	_tap(KEY_RIGHT)
	_check(game.watch.difficulty == 1 and game.overlay.difficulty == 1,
			"repeated key cannot select Hard")
	_tap(KEY_ESCAPE)
	# Take opposite sides of the solid east entrance wall. The near miss should
	# alert the exposed guard without reaching its partner in the next street.
	first.position = Vector3(4, 0, 40)
	second.position = Vector3(18, 0, 40)
	await physics_frame
	game.watch.jet(Vector3(3, 0.8, 43), Vector3(3, 0.8, 38))
	_check(first.alarm_left > 0 and second.alarm_left == 0, "a wall blocks the shared alert")
	_check(first._model._meshes[&"hood"] == second._model._meshes[&"hood"]
			and first._model._sand != second._model._sand, "shared geometry and separate sand materials")
	_check(first.find_children("*", "Label3D", true, false).is_empty(), "no floating warning text")
	var ordinary = game.watch.get_node("WestStairs")
	_check(first._model._sand.get_shader_parameter("copper_crest") == true
			and ordinary._model._sand.get_shader_parameter("copper_crest") == false,
			"only veterans wear copper crests")
	first.soak(4)
	_check(not first.sleeping and first._model._wet > 0.75 and second._model._wet == 0
			and second.alarm_left == 0, "two headshots dampen the Medium veteran behind the wall")
	first.soak(1)
	for frame in 36:
		await physics_frame
	_check(first.sleeping and first._model._pool.visible and not first._model._open.visible
			and game.objective.results().kills == 1, "the fifth point leaves one sleeping heap")
	ordinary.soak(3)
	_check(ordinary.sleeping, "ordinary Medium guard still takes three points")
	_tap(KEY_R)
	for frame in 20:
		await process_frame
		if current_scene != null and current_scene != game:
			break
	if current_scene == null or current_scene == game:
		print("FAIL retry did not reload the trial")
		quit(1)
		return
	game = current_scene
	await physics_frame
	_check(game.watch.difficulty == 1 and game.overlay.difficulty == 1,
			"retry retains selected difficulty")
	_check(not game.guards[0].sleeping and game.guards[0].alarm_left == 0
			and game.objective.results().kills == 0, "retry resets the encounter")
	for mode in [0, 2]:
		current_scene.free()
		game = load("res://sun_gate_trial.tscn").instantiate()
		game.difficulty = mode
		root.add_child(game)
		current_scene = game
		await physics_frame
		var guard = game.guards[0]
		var normal = game.watch.get_node("WestStairs")
		normal.soak(1 if mode == 0 else 3)
		_check(not normal.sleeping, "ordinary patrol survives one point short on mode %d" % mode)
		normal.soak(1)
		_check(normal.sleeping, "ordinary patrol keeps its threshold on mode %d" % mode)
		guard.soak(2 if mode == 0 else 5)
		_check(not guard.sleeping, "veteran stays active one point short on mode %d" % mode)
		guard.soak(1)
		_check(guard.sleeping, "veteran sleeps at three on Easy and six on Hard")
	print("Watch ", checks - failures, "/", checks)
	quit(1 if failures else 0)
