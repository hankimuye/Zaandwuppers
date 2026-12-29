extends SceneTree
## Check the same pair from spawn, the sheltered vat and each side of the wall.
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


func _key(code: Key) -> void:
	var key := InputEventKey.new()
	key.physical_keycode = code
	key.pressed = true
	root.push_input(key)
	key.pressed = false
	root.push_input(key)
	await _ticks(4)


func _shoot(guard: Node3D, count := 1) -> void:
	for i in count:
		session.eyes.look_at(guard.global_position + Vector3.UP * 1.05)
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = true
		root.push_input(click)
		click.pressed = false
		root.push_input(click)
		await _ticks(14)


func _quiet(count: int) -> bool:
	for i in count:
		await physics_frame
		for guard in session.guards:
			if guard.winding_up or guard.sand.visible:
				return false
	return session.drowsiness == 0


func _retreat() -> void:
	# Trigger a real throw, then strafe behind the wall before the release.
	change_scene_to_file("res://corner_trial.tscn")
	await scene_changed
	session = current_scene
	var kieper = session.guards[1]
	session.player.position = Vector3(3.5, 0.01, 4.95)
	await _ticks(116)
	_check(kieper.winding_up, "standing in the open starts a sandball wind-up")
	var left := InputEventKey.new()
	left.physical_keycode = KEY_A
	left.pressed = true
	root.push_input(left)
	await _ticks(34)
	left.pressed = false
	root.push_input(left)
	var ball = kieper.sand
	for i in 100:
		await physics_frame
		if ball._burst:
			break
	var feet: Vector3 = session.player.position
	var impact: Vector3 = ball.global_position
	var offset := Vector2(feet.x - impact.x, feet.z - impact.z)
	_check(ball._burst and absf(impact.z - 3.58) < 0.02 and offset.length() < ball.OUTER
			and feet.z > 4.22 and session.drowsiness == 0,
			"the wall stops the incoming ball and screens a player inside the splash radius")


func _run() -> void:
	change_scene_to_file("res://corner_trial.tscn")
	await scene_changed
	session = current_scene
	var korrel = session.guards[0]
	var kieper = session.guards[1]
	var vat = session.station
	var pistol = session.pistol
	var yard = session.get_node("Courtyard")
	_check(yard.level_id == &"courtyard_corner" and yard.revision == 1
			and korrel.species == "Korrel" and kieper.species == "Zaandkieper",
			"the corner layout has its own identity and reuses the mixed pair")
	_check(await _quiet(250), "neither guard starts an attack during a full cycle at spawn")
	await _shoot(korrel)
	await _shoot(kieper)
	_check(pistol.slot == 1 and pistol.water == 10 and korrel._soak == 0 and kieper._soak == 0,
			"the wall stops both aimed starter shots while charging for each")

	session.player.position = Vector3(0, 0.01, 6.0)
	session.eyes.look_at(vat.global_position + Vector3.UP * vat.water_y)
	var safe := await _quiet(90)
	_check(safe and pistol.submerged and pistol.source == vat and pistol.water == 10 and vat.remaining == 6,
			"dipping in cover is safe and transfers nothing before E")
	await _key(KEY_E)
	_check(pistol.water == 12 and vat.remaining == 4, "the first refill draws only the two missing units")
	await _ticks(14)  # Let the nozzle lift clear before firing.
	await _shoot(kieper, 5)
	session.eyes.look_at(vat.global_position + Vector3.UP * vat.water_y)
	await _ticks(18)
	await _key(KEY_E)
	_check(pistol.water == 11 and vat.remaining == 0 and kieper._soak == 0,
			"five shots from cover leave room for all four remaining units")
	await _key(KEY_E)
	_check(pistol.water == 11 and vat.remaining == 0, "another press cannot draw from a dry vat")

	session.player.position = Vector3(3.5, 0.01, 4.95)
	await _ticks(18)
	_check(kieper.winding_up and not korrel.winding_up, "the right lane exposes the player to the Zaandkieper")
	await _shoot(kieper, 3)
	_check(kieper.sleeping and not korrel.sleeping and session.objective.results().kills == 1,
			"the right lane gives the starter pistol a clear shot at the Zaandkieper")
	session.player.position = Vector3(-3.4, 0.01, 4.95)
	await _ticks(18)
	_check(korrel.winding_up, "the Korrel sees the player in the left lane")
	await _shoot(korrel)
	_check(korrel.sleeping and session.objective.results().kills == 2 and session.objective.totals().kills == 2
			and pistol.slot == 1 and pistol.water == 7, "the pistol finishes both guards from the two lanes")
	await _key(KEY_R)
	session = current_scene
	_check(session.station.remaining == 6 and session.pistol.water == 12 and session.objective.results().kills == 0
			and not session.guards[0].sleeping and not session.guards[1].sleeping,
			"retry restores the six-unit vat, the pistol, both guards and the score")
	# Repeat the left approach first with both guards ready to attack.
	await _ticks(115)
	session.player.position = Vector3(-3.4, 0.01, 4.95)
	await _ticks(18)
	_check(session.guards[0].winding_up and not session.guards[1].winding_up,
			"on a fresh attempt the left lane exposes the player only to the Korrel")
	await _retreat()
	print("ZA-04M corner failures: ", failures)
	quit(0 if failures == 0 else 1)
