extends SceneTree
## Drive the actual practice scene with mouse and keyboard events.
const Pistol := preload("res://player/water_pistol.gd")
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


func _click(down := true) -> void:
	var input := InputEventMouseButton.new()
	input.button_index = MOUSE_BUTTON_LEFT
	input.pressed = down
	root.push_input(input)


func _use() -> void:
	var key := InputEventKey.new()
	key.physical_keycode = KEY_E
	key.pressed = true
	root.push_input(key)
	key.pressed = false
	root.push_input(key)


func _run() -> void:
	var session := preload("res://main.tscn").instantiate()
	root.add_child(session)
	await _ticks(6)
	var pistol: Pistol = session.pistol
	var full := Pistol.CAPACITY
	_check(pistol.water == full and not session.spray.visible, "spawn ready with full tank")
	_click()
	root.focus_exited.emit()
	_click(false)
	_click()  # Resume only.
	await _ticks(15)
	_check(not session.paused and pistol.water == full, "focus cancels fire and resume click is consumed")
	_click(false)

	var target := session.get_node("Practice/Targets/Yard") as StaticBody3D
	session.player.look_at(target.position)
	_click()
	session.player.rotation.y = 0.0  # Turn before the next tick.
	await _ticks(2)
	_check(pistol.water == full - 1 and session.spray.visible and target._flash > 0.0
			and session.overlay._message == "Hit!", "fire uses aim at press and flashes the target")
	_click(false)
	_click()
	await _ticks(18)
	_check(pistol.water == full - 1 and not session.spray.visible,
			"rapid second press and held button cause no later shot")
	_click(false)
	_use()
	await _ticks(2)
	_check(pistol.water == full - 1, "cannot refill from spawn")
	_click()
	_click(false)
	await _ticks(2)
	_check(pistol.water == full - 2 and session.overlay._message == "Miss",
			"hitting the closed door spends one shot")
	await _ticks(13)

	session.eyes.rotation.x = 1.0
	for i in full - 2:
		_click()
		_click(false)
		await _ticks(14)
	_check(pistol.water == 0 and not session.view._water.visible, "sky misses drain the visible tank")
	_click()
	_click(false)
	await _ticks(2)
	_check(pistol.water == 0 and not session.spray.visible and session.overlay._message == "Tank empty",
			"empty fire produces no spray")

	session.player.position = session.station.position + Vector3(0, 0.01, 1.4)
	await _ticks(6)
	_check(session.overlay._near and pistol.water == 0, "approach prompts without automatic refill")
	_use()
	await _ticks(2)
	_check(pistol.water == full and session.view._water.visible and not session.spray.visible,
			"E refills without firing")

	var probe := Pistol.new(session.player, 2, 3)
	_check(probe.fire(1, 3, 1, Basis.IDENTITY).status == "rejected"
			and probe.fire(2, 2, 1, Basis.IDENTITY).status == "rejected" and probe.water == full,
			"wrong round or previous life cannot spend water")
	var miss := probe.fire(2, 3, 1, session.eyes.global_basis)
	_check(miss.status == "shot" and miss.collider == null and probe.water == full - 1,
			"clear sky has no collider")
	# Put the station and player on opposite sides of the physical storeroom wall.
	session.station.position = Vector3(3.55, 0, -6.5)
	session.player.position = Vector3(5.03, 0.01, -6.5)
	await _ticks(3)
	_check(not probe.refill(2, 3, 2, session.station) and probe.water == full - 1,
			"a nearby tank behind cover cannot refill")
	print("ZA-03B practice failures: ", failures)
	quit(0 if failures == 0 else 1)
