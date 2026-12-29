extends SceneTree
## Exercise the water pistol and pressure blaster in one live courtyard attempt.
var failures := 0
var session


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


func _fire() -> void:
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	root.push_input(click)
	click.pressed = false
	root.push_input(click)
	await _ticks(2)


func _run() -> void:
	change_scene_to_file("res://main.tscn")
	await scene_changed
	session = current_scene
	await _ticks(4)
	var pistol = session.pistol
	var spawn: Vector3 = session.player.position
	var gallery: Node3D = session.get_node("Practice/Targets/Gallery")
	await _press(KEY_2)
	_check(pistol.slot == 1 and not pistol.owns(2) and session.blaster.visible,
			"the blaster must be collected before selection")
	session.eyes.look_at(gallery.global_position + Vector3.UP * 1.61)
	await _fire()
	_check(gallery.last_power == 0 and pistol.water == 11, "the gallery is beyond starter range")

	session.player.position = session.blaster.global_position - Vector3.UP * 0.89
	await _ticks(14)
	_check(pistol.slot == 2 and pistol.owns(2) and not session.blaster.visible and pistol.water == 11,
			"the pickup equips the blaster without adding water")
	session.player.position = spawn
	await _ticks(3)
	await _fire()
	_check(gallery.last_power == 2 and pistol.water == 9, "the blaster reaches the same target at strength two")
	await _press(KEY_1)
	await _fire()
	_check(pistol.slot == 1 and pistol.water == 9, "switching guns cannot bypass the firing interval")
	await _ticks(12)
	await _press(KEY_2)
	_check(not pistol.ready_to_fire(), "the blaster is still recovering after 19 ticks across switches")
	session.eyes.look_at(session.korrels[0].global_position + Vector3.UP * 0.55)
	await _fire()
	_check(session.korrels[0].sleeping and session.korrels[0]._soak == 2
			and session.objective.results().kills == 1 and pistol.water == 7,
			"tick 20 permits the next blaster shot and one body hit puts the Korrel to sleep")

	session.eyes.rotation.x = 1.0
	for i in 4:
		await _ticks(18)
		await _fire()
	_check(pistol.water == 1 and not session.spray.visible, "one unit cannot fire the blaster and stays available")
	await _press(KEY_1)
	await _fire()
	_check(pistol.water == 0 and session.spray.visible, "the starter uses the last unit")

	session.player.position = session.station.position + Vector3(0, 0.01, 1.08)
	session.eyes.look_at(session.station.global_position + Vector3.UP * session.station.water_y)
	await _ticks(30)
	await _press(KEY_2)
	_check(pistol.submerged and pistol.slot == 1, "switching cannot interrupt a dip")
	await _press(KEY_E)
	await _ticks(16)
	_check(pistol.water == 12 and pistol.slot == 1, "refill restores shared water without a delayed switch")
	await _press(KEY_2)
	session.player.position = session.supplies.get_node("Double").global_position - Vector3.UP * 0.73
	await _ticks(4)
	var yard: Node3D = session.get_node("Practice/Targets/Yard")
	session.eyes.look_at(yard.global_position + Vector3.UP * 1.61)
	await _fire()
	_check(yard.last_power == 4 and session.overlay._strength == 4 and pistol.water == 10,
			"double damage multiplies blaster strength only and the HUD matches the hit")

	session.player.position = session.station.position + Vector3(0, 0.01, 1.08)
	session.eyes.look_at(session.station.global_position + Vector3.UP * session.station.water_y)
	await _ticks(34)
	var contact: bool = pistol.submerged and session.station.contains_tip(session.view._body.global_position)
	await _press(KEY_E)
	_check(contact and pistol.slot == 2 and pistol.water == 12,
			"the blaster dips into the same barrel and refills the missing two units")

	await _press(KEY_R)
	await _ticks(4)
	session = current_scene
	_check(session.pistol.slot == 1 and not session.pistol.owns(2) and session.blaster.visible
			and session.pistol.water == 12, "replay restores the pickup and the starter loadout")
	print("ZA-04C weapon failures: ", failures)
	quit(0 if failures == 0 else 1)
