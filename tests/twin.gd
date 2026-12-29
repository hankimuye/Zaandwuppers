extends SceneTree
## Aim between two Korrels, then at a single practice target.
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


func _tap(input: InputEvent) -> void:
	input.pressed = true
	root.push_input(input)
	input.pressed = false
	root.push_input(input)
	await _ticks(2)


func _press(code: Key) -> void:
	var key := InputEventKey.new()
	key.physical_keycode = code
	await _tap(key)


func _fire() -> void:
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	await _tap(click)


func _run() -> void:
	change_scene_to_file("res://main.tscn")
	await scene_changed
	session = current_scene
	await _ticks(4)
	var pistol = session.pistol
	var spawn: Vector3 = session.player.position
	var twin: Vector3 = session.twin.global_position - Vector3.UP * 0.89
	var left: Node3D = session.korrels[0]
	var right: Node3D = session.korrels[1]
	await _press(KEY_3)
	_check(pistol.slot == 1 and not pistol.owns(3) and session.twin.visible,
			"slot three is locked before the pickup")
	session.player.position = twin
	await _ticks(3)
	_check(pistol.slot == 3 and pistol.owns(3) and not pistol.owns(2)
			and not session.twin.visible and pistol.water == 12,
			"the double barrel can be found before the blaster")

	session.player.position = spawn
	await _ticks(3)
	session.eyes.look_at(left.global_position + Vector3.UP * 0.76)
	await _fire()
	_check(left._soak == 0 and right._soak == 0 and pistol.water == 9,
			"an out-of-range burst spends exactly three water units")
	await _ticks(40)
	session.player.position = twin
	await _ticks(3)
	session.eyes.look_at(left.global_position.lerp(right.global_position, 0.5) + Vector3.UP * 0.76)
	await _fire()
	_check(left.sleeping and right.sleeping and left._soak == 2 and right._soak == 2 and pistol.water == 6,
			"one close burst soaks both Korrels, one barrel each")
	_check(session.objective.results().kills == 2 and session.objective.totals().kills == 2,
			"the same burst earns two of two kills")

	await _press(KEY_1)
	await _ticks(22)
	await _fire()
	_check(pistol.slot == 1 and pistol.water == 6, "switching cannot cut the double barrel delay short")
	await _ticks(15)
	await _fire()
	await _ticks(13)
	await _press(KEY_3)
	await _fire()
	_check(pistol.slot == 3 and pistol.water == 2, "both guns draw from one supply after the delay")
	await _ticks(40)
	await _fire()
	_check(pistol.water == 2 and session.objective.results().kills == 2,
			"insufficient water prevents a partial burst and scores stay fixed")

	session.player.position = session.station.position + Vector3(0, 0.01, 1.08)
	session.eyes.look_at(session.station.global_position + Vector3.UP * session.station.water_y)
	await _ticks(18)
	var contact: bool = pistol.submerged and session.station.contains_tip(session.view.nozzle(0)) \
			and session.station.contains_tip(session.view.nozzle(1))
	await _press(KEY_E)
	_check(contact and pistol.slot == 3 and pistol.water == 12, "dip and E refill the double barrel")
	await _ticks(16)
	session.player.position = session.supplies.get_node("Double").global_position - Vector3.UP * 0.73
	await _ticks(4)
	var target: Node3D = session.get_node("Practice/Targets/Yard")
	session.eyes.look_at(target.global_position + Vector3.UP * 1.61)
	await _fire()
	_check(target.last_power == 8 and pistol.water == 9, "two boosted barrels stack on one target for one cost")

	await _press(KEY_R)
	await _ticks(4)
	session = current_scene
	_check(session.pistol.slot == 1 and not session.pistol.owns(3) and session.twin.visible
			and session.pistol.water == 12 and session.objective.results().kills == 0
			and not session.korrels[0].sleeping and not session.korrels[1].sleeping,
			"retry restores both opponents, the pickup and a full starter")
	session.player.position = twin
	await _ticks(180)
	left = session.korrels[0]
	right = session.korrels[1]
	_check(left.sand.visible and right.sand.visible and left.sand != right.sand,
			"both nearby guards can have independent throws in flight")
	left.soak(2)
	await _ticks(2)
	_check(not left.sand.visible and right.sand.visible and session.objective.results().kills == 1,
			"soaking one guard cancels only its throw and leaves the score at one of two")
	print("ZA-04D double barrel failures: ", failures)
	quit(0 if failures == 0 else 1)
