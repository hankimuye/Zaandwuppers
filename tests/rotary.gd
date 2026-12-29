extends SceneTree
## Drive single presses and sustained fire through the courtyard at 60 Hz.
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


func _run() -> void:
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var session = current_scene
	await _ticks(4)
	var pistol = session.pistol
	var spawn: Vector3 = session.player.position
	var gallery = session.targets.get_node("Gallery")
	var left = session.korrels[0]
	var right = session.korrels[1]
	await _press(KEY_5)
	_check(pistol.slot == 1 and not pistol.owns(5) and session.rotary.visible,
			"slot five stays locked until collection")
	session.player.position = session.rotary.position - Vector3.UP * 0.89
	await _ticks(3)
	_check(pistol.slot == 5 and pistol.owns(5) and not session.rotary.visible
			and not pistol.owns(2) and not pistol.owns(3) and not pistol.owns(4),
			"the rotary pickup equips independently")
	session.player.position = spawn
	await _press(KEY_1)
	var switched: bool = pistol.slot == 1
	await _press(KEY_5)
	_check(switched and pistol.slot == 5, "keys 1 and 5 switch between owned guns")

	session.eyes.look_at(gallery.to_global(gallery.CENTRE))
	_trigger(true)
	_trigger(false)
	session.eyes.rotation = Vector3.ZERO
	await _ticks(17)
	_check(gallery.last_power == 1 and pistol.water == 11,
			"a quick tap fires once at the distant disc using the original aim")
	session.eyes.look_at(left.position + Vector3.UP * 0.55)
	_trigger(true)
	await _ticks(8)
	_check(left._soak == 1 and pistol.water == 10, "one body hit in the first eight ticks")
	await _ticks(1)
	_check(left.sleeping and left._soak == 2 and pistol.water == 9,
			"the second jet fires exactly eight ticks after the first")
	session.eyes.look_at(right.position + Vector3.UP * 1.10)
	await _ticks(8)
	_check(right.sleeping and right._soak == 2 and session.objective.results().kills == 2
			and pistol.water == 8, "the next jet follows the new aim and doubles head soak")
	_trigger(false)
	await _ticks(18)
	_check(pistol.water == 8 and session.overlay._remaining == 8, "release ends the burst")

	_trigger(true)
	await _ticks(2)
	await _press(KEY_1)
	await _press(KEY_5)
	await _ticks(16)
	_check(pistol.slot == 5 and pistol.water == 7, "switching away and back cancels held fire")
	_trigger(false)
	_trigger(true)
	await _ticks(2)
	root.focus_exited.emit()
	await _ticks(18)
	var paused: bool = session.paused and pistol.water == 6
	await _press(KEY_ESCAPE)
	await _ticks(18)
	_check(paused and not session.paused and pistol.water == 6,
			"focus loss pauses play and resuming cannot restart held fire")
	_trigger(false)

	session.player.position = session.supplies.get_node("Double").position - Vector3.UP * 0.73
	await _ticks(3)
	var yard = session.targets.get_node("Yard")
	session.eyes.look_at(yard.to_global(yard.CENTRE))
	_trigger(true)
	await _ticks(2)
	_check(yard.last_power == 2 and session.overlay._strength == 2 and pistol.water == 5,
			"double damage applies once per jet at the normal cost")
	await _ticks(55)
	_check(pistol.water == 0 and session.overlay._remaining == 0 and not session.spray.visible,
			"the burst spends the last water unit and stops")

	session.player.position = session.station.position + Vector3(0, 0.01, 1.08)
	session.eyes.look_at(session.station.global_position + Vector3.UP * session.station.water_y)
	await _ticks(18)
	_check(pistol.submerged and pistol.water == 0, "a held trigger cannot refill the gun")
	await _press(KEY_E)
	session.eyes.rotation = Vector3.ZERO
	await _ticks(28)
	_check(pistol.water == 12 and pistol.dip == 0.0, "refilling cannot revive a dry burst")
	_trigger(false)
	_trigger(true)
	await _ticks(9)
	_check(pistol.water == 10, "a fresh press starts a new burst after refilling")
	await _press(KEY_R)
	await _ticks(18)
	session = current_scene
	_check(session.pistol.slot == 1 and session.pistol.water == 12 and not session.pistol.owns(5)
			and session.rotary.visible and session.objective.results().kills == 0,
			"retry during a burst restores the starter, pickup and guards")
	_trigger(false)
	await _barrels(session)
	print("ZA-04F rotary failures: ", failures)
	quit(0 if failures == 0 else 1)


func _barrels(session) -> void:
	var pistol = session.pistol
	var spawn: Vector3 = session.player.position
	session.eyes.rotation.x = 1.0
	_trigger(true)
	await _ticks(20)
	session.player.position = session.rotary.position - Vector3.UP * 0.89
	await _ticks(12)
	_trigger(false)
	_check(pistol.water == 11 and pistol.slot == 5,
			"holding the starter trigger cannot start a burst on pickup")

	session.player.position = spawn + Vector3.BACK * 1.2
	var gallery = session.targets.get_node("Gallery")
	session.eyes.look_at(gallery.to_global(gallery.CENTRE))
	_trigger(true)
	_trigger(false)
	var barrels = session.view._rotary._rotor.get_children()
	await _ticks(10)
	_check(pistol.water == 10 and gallery.last_power == 0, "the jet falls short beyond 14 m")
	_check(barrels.size() == 3 and barrels[2].global_position.is_equal_approx(session.view.nozzle(0)),
			"one shot brings the next visible barrel to the top firing position")

	session.player.position = spawn
	var wall := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1, 0.8, 0.04)
	shape.shape = box
	wall.add_child(shape)
	wall.position = spawn + Vector3(0, 1.45, -0.40)
	session.add_child(wall)
	await _ticks(2)
	session.eyes.look_at(session.korrels[0].position + Vector3.UP * 0.52)
	_trigger(true)
	await _ticks(18)
	_trigger(false)
	await _ticks(10)
	_check(pistol.water == 7 and session.korrels[0]._soak == 0
			and barrels[2].global_position.is_equal_approx(session.view.nozzle(0)),
			"near cover blocks all three jets during a complete revolution")

	var vat = session.get_node("Encounter/Vats/Small")
	session.player.position = vat.position + vat.global_basis.z * 1.05
	var waterline: Vector3 = vat.position + Vector3.UP * vat.water_y
	var edge: Vector3 = waterline + vat.global_basis.x * 0.175
	session.eyes.look_at(edge)
	await _ticks(18)
	var tip: Vector3 = edge + session.eyes.global_basis.x * 0.07 - Vector3.UP * 0.045
	_check(vat.contains_tip(tip) and not pistol.submerged,
			"the upper nozzle alone cannot authorise a dip at the rim")
	session.eyes.look_at(waterline)
	await _ticks(18)
	var inside: bool = pistol.submerged
	for barrel in barrels:
		inside = inside and vat.contains_tip(barrel.global_position)
	_check(inside, "all three modelled tips reach the small vat together")
	_trigger(true)
	await _ticks(2)
	await _press(KEY_E)
	session.eyes.rotation = Vector3.ZERO
	await _ticks(24)
	_trigger(false)
	_check(pistol.water == 10 and vat.remaining == 0,
			"a press during the dip cannot shoot after a three-unit refill")

	_trigger(true)
	await _ticks(3)
	session.player.position = session.blaster.position - Vector3.UP * 0.89
	await _ticks(16)
	_trigger(false)
	_check(pistol.slot == 2 and pistol.water == 9,
			"an automatic weapon pickup ends a rotary burst without firing the blaster")
