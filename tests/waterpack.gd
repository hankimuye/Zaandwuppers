extends SceneTree
## Exercise a carried pack and the ordinary supply through the courtyard controls.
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


func _trigger(down: bool) -> void:
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = down
	root.push_input(click)


func _tap() -> void:
	_trigger(true)
	_trigger(false)
	await _ticks(2)


func _visit(item: Node3D) -> void:
	var feet := item.global_position
	feet.y = roundf(feet.y - 0.74) + 0.01
	session.player.global_position = feet
	await _ticks(4)


func _dip(vat) -> void:
	session.player.global_position = vat.global_position + vat.global_basis.z * 1.05 + Vector3.UP * 0.01
	session.eyes.look_at(vat.global_position + Vector3.UP * vat.water_y)
	await _ticks(20)
	await _press(KEY_E)


func _run() -> void:
	change_scene_to_file("res://main.tscn")
	await scene_changed
	session = current_scene
	for korrel in session.korrels:
		korrel.soak(korrel.SOAK_REQUIRED)
	await _ticks(4)
	var spawn: Vector3 = session.player.global_position
	var pistol = session.pistol
	var first: Node3D = session.supplies.get_node("Waterpack")
	var second := first.duplicate() as Node3D
	second.position = Vector3(3.2, 0.74, 8.7)
	session.supplies.add_child(second)
	_check(first.visible and pistol.pack == 0 and session.overlay._pack == 0,
			"the player starts without a waterpack")
	session.shield = 2
	session.drowsiness = 35
	session.eyes.rotation.x = 1.0
	await _visit(session.rocket)
	await _visit(first)
	_check(not first.visible and pistol.pack == 6 and pistol.water == 12
			and session.overlay._pack == 6 and session.overlay._remaining == 12,
			"a full gun can collect six separate units")
	_check(pistol.slot == 6 and session.overlay._slot == 6 and session.view._rocket.visible,
			"collecting a pack leaves the rocket launcher equipped")
	await _press(KEY_1)
	_check(session.shield == 2 and session.drowsiness == 35 and session.double_left == 0
			and session.objective.results().treasure == 0, "the pack affects only water")
	await _press(KEY_ESCAPE)
	await _ticks(30)
	await _tap()
	_check(not session.paused and pistol.pack == 6 and pistol.water == 12,
			"pausing and clicking to resume preserves both supplies")
	await _tap()
	await _tap()
	_check(pistol.water == 12 and pistol.pack == 5 and session.overlay._pack == 5,
			"a miss spends pack water first and a cooldown click costs nothing")
	await _visit(second)
	_check(second.visible and pistol.pack == 5, "a partial pack leaves the second pickup available")
	# Step away from the spare pickup and let the starter shot recover.
	session.player.global_position = spawn
	await _ticks(4)
	await _press(KEY_6)
	_check(pistol.slot == 6 and pistol.pack == 5 and pistol.water == 12,
			"equipping and switching keep both amounts")
	await _tap()
	_check(pistol.pack == 0 and pistol.water == 11 and session.overlay._pack == 0
			and session.overlay._remaining == 11 and session.projectiles.get_child_count() == 1,
			"one rocket takes the last five pack units and one ordinary unit")
	await _visit(second)
	_check(not second.visible and pistol.pack == 6 and pistol.water == 11,
			"the empty pack disappears and the second can be collected")
	await _press(KEY_1)
	await _ticks(65)
	await _tap()
	await _ticks(14)
	var medium = session.get_node("Encounter/Vats/Medium")
	await _dip(medium)
	_check(pistol.water == 12 and pistol.pack == 5 and medium.remaining == 5,
			"the vat tops up just the missing ordinary unit")
	await _press(KEY_E)
	_check(pistol.pack == 5 and medium.remaining == 5, "another press cannot refill the pack")

	await _press(KEY_R)
	session = current_scene
	pistol = session.pistol
	first = session.supplies.get_node("Waterpack")
	_check(first.visible and pistol.pack == 0 and pistol.water == 12 and session.overlay._pack == 0,
			"retry drops the carried pack and restores the pickup")
	await _visit(session.rocket)
	await _visit(session.rotary)
	session.eyes.rotation.x = 1.0
	_trigger(true)
	await _ticks(110)
	_check(pistol.water == 0 and pistol.pack == 0, "the rotary gun runs dry")
	await _visit(first)
	await _ticks(15)
	_check(pistol.pack == 6 and pistol.water == 0, "collecting a pack cannot revive a dry burst")
	_trigger(false)
	_trigger(true)
	await _ticks(26)
	_trigger(false)
	_check(pistol.water == 0 and pistol.pack == 2 and session.overlay._pack == 2,
			"a fresh burst fires four jets entirely from the pack")
	await _press(KEY_6)
	await _ticks(10)
	await _dip(session.get_node("Encounter/Vats/Small"))
	session.eyes.rotation.x = 1.0
	await _ticks(18)
	await _tap()
	_check(pistol.slot == 6 and pistol.pack == 2 and pistol.water == 3 and pistol.ready_to_fire()
			and session.projectiles.get_child_count() == 0,
			"five combined units cannot launch a rocket or spend either balance")
	print("ZA-04H waterpack failures: ", failures)
	quit(0 if failures == 0 else 1)
