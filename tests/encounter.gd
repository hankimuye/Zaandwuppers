extends SceneTree
## Exercise the courtyard's first opponent through the live session.
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
	print("PASS " if ok else "FAIL ", label)


func _until(condition: Callable) -> bool:
	for i in 360:
		if condition.call():
			return true
		await physics_frame
	return false


func _key(code: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = down
	root.push_input(event)


func _run() -> void:
	var session := preload("res://main.tscn").instantiate()
	root.add_child(session)
	var sand: Node3D = session.korrels[0].sand
	var korrel: CharacterBody3D = session.korrels[0]
	var warning := func(): return korrel.winding_up and not sand.visible
	var flying := func(): return sand.visible
	var landed := func(): return not sand.visible
	var warned := await _until(func(): return korrel.winding_up or sand.visible)
	_check(warned and warning.call() and session.drowsiness == 0, "warning precedes the throw")
	var launched := await _until(flying)
	var at_release := sand.global_position
	root.focus_exited.emit()
	for i in 20:
		await physics_frame
	_check(launched and session.paused and sand.visible and sand.global_position == at_release
			and session.drowsiness == 0, "focus loss freezes airborne sand")
	_key(KEY_ESCAPE, true)
	_key(KEY_ESCAPE, false)
	var hit := await _until(landed)
	_check(hit and session.drowsiness == 20 and session.overlay._drowsiness == 20,
			"one throw raises drowsiness and its HUD meter once")

	# Add cover after release so only the projectile's collision can stop it.
	launched = await _until(flying)
	var wall := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(3, 4, 0.2)
	shape.shape = box
	wall.add_child(shape)
	wall.position = sand.global_position.lerp(session.eyes.global_position, 0.5)
	root.add_child(wall)
	var blocked := await _until(landed)
	_check(launched and blocked and sand.global_position.z <= wall.position.z
			and session.drowsiness == 20, "solid cover stops flying sand")
	wall.queue_free()

	launched = await _until(flying)
	var start: float = session.player.position.x
	_key(KEY_D, true)
	for i in 24:
		await physics_frame
	_key(KEY_D, false)
	var missed := await _until(landed)
	_check(launched and missed and session.player.position.x > start + 1 and session.drowsiness == 20,
			"a sidestep after release dodges the throw")

	warned = await _until(warning)
	session.eyes.look_at(korrel.global_position + Vector3.UP * 0.45)
	var water: int = session.pistol.water
	for shot in 2:
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = true
		root.push_input(click)
		click.pressed = false
		root.push_input(click)
		await physics_frame
		if shot == 0:
			_check(not korrel.sleeping and korrel._soak == 1 and session.pistol.water == water - 1
					and session.objective.results().kills == 0, "one starter hit wets the Korrel without a kill")
			for i in 13:
				await physics_frame
	_check(warned and korrel.sleeping and session.pistol.water == water - 2
			and session.objective.results().kills == 1, "a second starter hit interrupts the wind-up")
	var attacked_again := await _until(func(): return sand.visible or korrel.winding_up)
	_check(korrel.sleeping and korrel.collision_layer == 0 and not attacked_again
			and session.drowsiness == 20, "sleeping Korrel stays harmless and clears the path")
	print("ZA-03C encounter failures: ", failures)
	quit(0 if failures == 0 else 1)
