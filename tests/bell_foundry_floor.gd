extends "mine_floor.gd"
const Heavy := preload("res://campaign/ouwe_logger.gd")
const Gnat := preload("res://campaign/mogge.gd")
const STAIRS := [
	[Vector3(-47, 0, 33), Vector3(-47, 6, 19)],
	[Vector3(-47, 0, -29), Vector3(-47, 6, -15)],
	[Vector3(41, 0, 48), Vector3(41, 6, 34)],
	[Vector3(41, 0, -48), Vector3(41, 6, -34)],
	[Vector3(14, 0, -10), Vector3(28, 6, -10)],
	[Vector3(-32, 0, -51), Vector3(-18, 6, -51)],
	[Vector3(-14, 6, -51), Vector3(0, 12, -51)],
]


func _run() -> void:
	if change_scene_to_file("res://bell_foundry_trial.tscn") != OK:
		quit(1)
		return
	await scene_changed
	session = current_scene
	await _ticks(4)
	var reached := _survey([["Tongs", "Bellows"], ["Breeze", "Gale"]], STAIRS,
			[Vector3(-47, 6, 4), Vector3(2, 12, -51), Vector3(-16, 6, -51)])
	_supplies(reached, [session.blaster, session.twin, session.launcher, session.rotary, session.rocket])
	_pit_edges()
	await _exit_checks(reached, Vector3(16, 0.01, 46.6))
	_check(_blocked() and session.get_node("Courtyard/GreatBell").ring_time == 0,
			"retry resets the shutter and clapper")
	var pairs := 0
	for guard in session.guards:
		if not (guard is Heavy or guard is Gnat) or not guard.partner:
			continue
		var partner = guard.partner
		partner.soak(1)
		_check(guard.alarm_left > 0 and partner.alarm_left == 0, partner.name + " calls " + guard.name)
		if guard is Heavy:
			guard.deflect()
		else:
			guard.soak(1)
		_check(partner.alarm_left > 0, guard.name + " calls " + partner.name)
		pairs += 1
	_check(pairs == 6, "four Ouwe logger pairs and two Mogge pairs")
	print("Bell Foundry failures ", failures)
	quit(1 if failures else 0)


func _pit_edges() -> void:
	# Two west beds and two east beds. Use the same height and mask as a wave.
	for edge: Vector3 in [Vector3(-28, 0, 15), Vector3(-28, 0, -8), Vector3(28, 6, 8), Vector3(28, 6, -17)]:
		var step := Vector3.RIGHT if edge.x < 0 else Vector3.LEFT
		var point := edge + Vector3.UP * 0.2
		var ray := PhysicsRayQueryParameters3D.create(point - step, point + step, 1 | 2)
		var hit: Dictionary = session.player.get_world_3d().direct_space_state.intersect_ray(ray)
		_check(not hit.is_empty(), "the rail stops a sand wave at " + str(edge))
		var jump := Transform3D(Basis.IDENTITY, edge - step + Vector3.UP * 3)
		_check(session.player.test_move(jump, step * 2), "a boosted jump stays out of the pit at " + str(edge))


func _blocked() -> bool:
	var start := Transform3D(Basis.IDENTITY, Vector3(0, 0.02, 33))
	return session.player.test_move(start, Vector3.FORWARD * 6.0)


func _locked() -> void:
	_check(_blocked(), "shutter blocks the direct route from spawn")
	_check(session.get_node("Courtyard/GreatBell").ring_time == 0, "the clapper waits for the key")


func _running() -> void:
	var door = session.get_node("Courtyard/ReturnGate")
	var bell = session.get_node("Courtyard/GreatBell")
	var t: float = door.open_amount
	var ring: float = bell.ring_time
	_check(t > 0 and t < 1 and ring > 0, "the same key starts the shutter and the clapper")
	session._pause(true)
	await _ticks(28)
	_check(door.open_amount == t and bell.ring_time == ring, "pause holds both")
	session._pause(false)
	await _ticks(72)
	_check(is_equal_approx(door.open_amount, 1.0) and not _blocked(), "the central exit passage clears")
	await _ticks(125)
	_check(is_equal_approx(bell.ring_time, 4.0), "the bell settles after four seconds")
