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


func _recharge(down: bool, repeated := false) -> void:
	var key := InputEventKey.new()
	key.physical_keycode = KEY_E
	key.pressed = down
	key.echo = repeated
	root.push_input(key)


func _use() -> void:
	_recharge(true)
	_recharge(false)


func _run() -> void:
	var session := preload("res://main.tscn").instantiate()
	session.play_encounter = false
	root.add_child(session)
	await _ticks(6)
	var pistol: Pistol = session.pistol
	var full := Pistol.CAPACITY
	_check(pistol.water == full and not session.spray.visible and session.overlay._remaining == full
			and session.overlay._drowsiness == 0, "spawn awake with a full pistol and matching gauges")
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
	_check(pistol.water == 0 and not session.view._water.visible and session.overlay._remaining == 0
			and session.overlay._drowsiness == 0, "misses drain water without causing drowsiness")
	_click()
	_click(false)
	await _ticks(2)
	_check(pistol.water == 0 and not session.spray.visible and session.overlay._message == "Tank empty",
			"empty fire produces no spray")

	session.player.position = session.station.position + Vector3(0, 0.01, 1.08)
	session.eyes.rotation.x = 0.0
	await _ticks(6)
	_use()
	await _ticks(2)
	_check(session.overlay._near and not pistol.submerged and pistol.water == 0,
			"pressing E beside the barrel is insufficient")
	session.eyes.rotation.x = -1.05
	await _ticks(16)
	_use()
	await _ticks(2)
	_check(pistol.dip == 0 and pistol.water == 0, "wooden lip blocks the dip")

	session.drowsiness = 38.0
	var waterline: Vector3 = session.station.global_position + Vector3.UP * Pistol.Barrel.WATER_Y
	session.eyes.look_at(waterline)
	await _ticks(3)
	_recharge(true)
	await _ticks(18)
	_recharge(true, true)
	_recharge(false)
	await _ticks(2)
	_check(pistol.submerged and session.overlay._dipped
			and session.station.contains_tip(session.view._body.global_position),
			"the prompt appears with the rendered nozzle underwater")
	_check(pistol.water == 0, "early press, holding and key repeat cannot refill")
	session.eyes.rotation.x = 0.0
	_use()
	await _ticks(16)
	_check(not session.overlay._dipped and pistol.water == 0, "turning away invalidates contact immediately")
	session.eyes.look_at(waterline)
	await _ticks(16)
	_use()
	await _ticks(2)
	_check(pistol.water == full and session.view._water.visible and not session.spray.visible
			and session.overlay._remaining == full and session.overlay._drowsiness == 38,
			"a fresh E press refills only water and does not fire")
	await _ticks(16)
	_check(pistol.dip == 0 and not session.overlay._dipped, "full pistol lifts out of the barrel")

	session.eyes.rotation.x = 1.0
	var probe := Pistol.new(session.player, 2, 3)
	_check(probe.fire(1, 3, 1, Basis.IDENTITY).status == "rejected"
			and probe.fire(2, 2, 1, Basis.IDENTITY).status == "rejected" and probe.water == full,
			"wrong round or previous life cannot spend water")
	var miss := probe.fire(2, 3, 1, session.eyes.global_basis)
	_check(miss.status == "shot" and miss.collider == null and probe.water == full - 1,
			"clear sky has no collider")
	# Put the station and player on opposite sides of the physical storeroom wall.
	session.station.position = Vector3(3.36, 0, -6.5)
	session.player.position = Vector3(4.90, 0.01, -6.5)
	await _ticks(3)
	var aim := Basis.looking_at(Vector3(3.65, Pistol.Barrel.WATER_Y, -6.5) - session.eyes.global_position)
	probe.advance(0.25)
	probe.update_dip(0.5, session.station, aim)
	_check(not probe.submerged and not probe.refill(2, 3, 2, session.station, aim)
			and probe.water == full - 1, "a barrel behind cover cannot refill")
	print("ZA-03B practice failures: ", failures)
	quit(0 if failures == 0 else 1)
