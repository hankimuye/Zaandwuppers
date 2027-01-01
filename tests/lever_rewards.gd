extends "sun_gate.gd"
## Walkable approaches to the optional dispensers, with the original crates
## and roster intact. Stage the last step and let the normal E action run.
const Campaign := preload("res://campaign/island_run.gd")
const REWARDS := {
	1: {"Waterpack": 7},
	6: {"Pump": 2},
	8: {"WestFork": 0, "EastFork": 3},
	10: {"Overlook": 0},
}


func _run() -> void:
	for slot in REWARDS:
		session = Campaign.LEVELS[slot].instantiate()
		root.add_child(session)
		session.set_physics_process(false)
		await _ticks(3)
		var goal = session.objective
		_check(goal.levers.size() == REWARDS[slot].size(), session.name + " dispenser count")
		# Satisfy the other exit conditions for one query, before using any
		# dispenser. Restore the original state before the next physics step.
		var had_key: bool = goal.has_key
		goal.has_key = not goal.keyless
		if goal.exit_guard:
			goal.exit_guard.sleeping = true
		_check(goal.exit_ready, session.name + " all dispensers optional")
		goal.has_key = had_key
		if goal.exit_guard:
			goal.exit_guard.sleeping = false
		var reached := _walking_surface(session.player)
		for lever in goal.levers:
			var tier: int = REWARDS[slot].get(String(lever.name), -1)
			_check(tier >= 0 and tier == lever.reward, lever.name + " expected tier")
			await _exercise(lever, tier, reached)
		session.free()
	print("Lever reward failures ", failures)
	quit(1 if failures else 0)


func _press() -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.keycode = KEY_E
		event.physical_keycode = KEY_E
		event.pressed = down
		root.push_input(event)
	await physics_frame


func _exercise(lever, tier: int, reached: Dictionary) -> void:
	var player = session.player
	var feet: Vector3 = lever.to_global(Vector3(0, 0, 1.4))
	var label: String = lever.name + " "
	_check(reached.has(_cell(feet)), label + "walking route from spawn to " + str(feet))
	player.global_position = feet + Vector3.UP*0.01
	player.velocity = Vector3.ZERO
	player.rotation.y = lever.global_rotation.y
	session.eyes.rotation.x = -0.3
	session.set_physics_process(true)
	await _ticks(4)
	_check(player.is_on_floor() and player.global_position.distance_to(feet) < 0.06,
			label + "standing 1.4 m in front")
	var eye = session.eyes
	_check(session.objective.focus(eye.global_position, -eye.global_basis.z) == lever,
			label + "clear sight of control")
	var ready: bool = session.objective.exit_ready
	var before: int = session.supplies.get_child_count()
	await _press()
	var released: bool = lever.pulled and session.supplies.get_child_count() == before + 1
	_check(released, label + "E releases one item")
	if released:
		var item = session.supplies.get_child(before)
		_check(item.tier == tier and item.in_reach(0.0, player.global_position),
				label + "correct tier in reach")
		await _ticks(1)
		var received: bool = session.double_left > 0 if tier == 0 else (
				session.pistol.pack == session.pistol.PACK_CAPACITY if tier == 7 else session.shield == tier)
		_check(not item.visible and received, label + "collected without moving")
	await _ticks(26)
	await _press()
	_check(session.supplies.get_child_count() == before + 1 and lever.travel == 1.0,
			label + "second E cannot repeat")
	_check(session.objective.exit_ready == ready, label + "unchanged exit condition")
	session.set_physics_process(false)
