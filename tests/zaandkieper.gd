extends SceneTree
## Exercise the single Zaandkieper through real player input and physics ticks.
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


func _until(condition: Callable) -> bool:
	for i in 300:
		if condition.call():
			return true
		await physics_frame
	return false


func _key(code: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = down
	root.push_input(event)


func _shoot(height: float) -> void:
	session.eyes.look_at(session.guards[0].global_position + Vector3.UP * height)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	root.push_input(click)
	click.pressed = false
	root.push_input(click)
	await _ticks(2)


func _run() -> void:
	change_scene_to_file("res://zaandkieper_trial.tscn")
	await scene_changed
	session = current_scene
	await _ticks(4)
	var spawn: Vector3 = session.player.global_position
	var guard = session.guards[0]
	var ball: Node3D = guard.sand
	var launched := func(): return ball.visible
	var finished := func(): return not ball.visible
	_check(session.guards.size() == 1 and session.objective.totals().kills == 1
			and session.objective.results().kills == 0, "the trial counts one awake opponent")

	var warned := await _until(func(): return guard.winding_up or ball.visible)
	var start := Engine.get_physics_frames()
	var held: bool = guard.winding_up and not ball.visible
	var fired := await _until(launched)
	var warning_ticks := Engine.get_physics_frames() - start
	_check(warned and held and fired and abs(warning_ticks - 72) <= 1,
			"the arm warns for 1.2 seconds before the first release")
	var release := ball.global_position
	root.focus_exited.emit()
	await _ticks(25)
	_check(session.paused and ball.visible and ball.global_position == release
			and session.drowsiness == 0, "focus loss freezes the airborne sandball")
	_key(KEY_ESCAPE, true)
	_key(KEY_ESCAPE, false)
	var rose := await _until(func(): return ball.global_position.y > release.y + 0.5 or not ball.visible)
	_check(rose and ball.visible and ball.global_position.z > release.z
			and session.drowsiness == 0, "the ball climbs towards the player before it can hit")
	var ended := await _until(finished)
	_check(ended and session.drowsiness == 25 and session.overlay._drowsiness == 25,
			"standing still takes one 25-point hit including the burst")

	fired = await _until(launched)
	var second_release := Engine.get_physics_frames()
	_key(KEY_D, true)
	await _ticks(42)
	_key(KEY_D, false)
	ended = await _until(finished)
	_check(fired and ended and session.player.position.x > spawn.x + 2.3
			and session.drowsiness == 25, "sidestepping after release dodges the entire splash")

	var shell: Node3D = session.supplies.get_node("Gold")
	session.player.global_position = shell.global_position - Vector3.UP * 0.73
	await _ticks(4)
	var protected: bool = session.shield == 3 and not shell.visible
	session.player.global_position = spawn
	fired = await _until(launched)
	_check(fired and Engine.get_physics_frames() - second_release == 240,
			"uninterrupted releases are four seconds apart")
	ended = await _until(finished)
	_check(protected and fired and ended and session.shield == 2 and session.overlay._shield == 2
			and session.drowsiness == 25 and session.overlay._drowsiness == 25,
			"a direct sandball and its burst cost only one pearl and no drowsiness")

	await _shoot(0.55)
	_check(guard._soak == 1 and not guard.sleeping, "a starter body shot deals one point")
	await _ticks(12)
	await _shoot(1.10)
	_check(guard._soak == 3 and not guard.sleeping, "a headshot adds two points")
	await _ticks(12)
	await _shoot(0.55)
	_check(guard._soak == 4 and not guard.sleeping and session.objective.results().kills == 0,
			"four points leave the Zaandkieper able to throw")
	fired = await _until(launched)
	await _shoot(0.55)
	_check(fired and guard._soak == 5 and guard.sleeping and not ball.visible
			and session.pistol.water == 8 and session.objective.results().kills == 1,
			"the fifth point cancels the flying ball and earns one kill")
	await _ticks(14)
	await _shoot(0.55)
	await _ticks(260)
	_check(not ball.visible and session.shield == 2 and session.drowsiness == 25
			and guard._soak == 5 and session.objective.results().kills == 1,
			"the sleeping heap cannot score twice or launch another ball")

	_key(KEY_R, true)
	await _ticks(5)
	_key(KEY_R, false)
	session = current_scene
	_check(session.guards.size() == 1 and session.objective.results().kills == 0
			and not session.guards[0].sleeping and not session.guards[0].sand.visible
			and session.shield == 0 and session.drowsiness == 0 and session.pistol.water == 12,
			"retry restores the single guard, water and protection state")
	var screen := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(4, 4, 0.1)
	screen.position = Vector3(0, 2, 4)
	screen.add_child(shape)
	session.add_child(screen)
	guard = session.guards[0]
	var threatened := await _until(func(): return guard.winding_up or guard.sand.visible)
	_check(not threatened and session.drowsiness == 0, "the guard waits while tall cover hides the player")
	screen.position.y = -0.8
	var struck := await _until(func(): return session.drowsiness > 0)
	_check(struck and session.drowsiness == 25, "lowering the wall exposes the player to the next lob")
	print("ZA-04I Zaandkieper failures: ", failures)
	quit(0 if failures == 0 else 1)
