extends "mine_floor.gd"
const Mogge := preload("res://campaign/mogge.gd")
const STAIRS := [
	[Vector3(-26, 0, 29), Vector3(-26, 6, 15)],
	[Vector3(-22, 0, -18), Vector3(-22, 6, -4)],
	[Vector3(-32, 6, 6), Vector3(-46, 12, 6)],
	[Vector3(-32, 6, -50), Vector3(-46, 12, -50)],
	[Vector3(24, 0, 24), Vector3(24, 6, 10)],
	[Vector3(34, 0, -52), Vector3(20, 6, -52)],
	[Vector3(0, 0, -28), Vector3(0, 6, -42)],
]


func _run() -> void:
	if change_scene_to_file("res://reed_locks_trial.tscn") != OK:
		quit(1)
		return
	await scene_changed
	session = current_scene
	await _ticks(4)
	var reached := _survey([["Tar", "Bow"], ["Pike", "Reel"]], STAIRS,
			[Vector3(-27, 6, 4), Vector3(1, 6, 6), Vector3(29, 6, 5)])
	_check(_path(reached, Vector3(-31, 6, 6), Vector3(31, 6, 6)), "walk across the upper lock deck")
	_check(_path(reached, Vector3(-32, 0, -19), Vector3(-45, 0, -19)), "walk out to the maintenance pier")
	_check(_path(reached, Vector3(40, 0, 27), Vector3(40, 0, 26)), "south slipway approach")
	_check(_path(reached, Vector3(40, 0, 3), Vector3(40, 0, 4)), "north slipway approach")
	_check(_vault_passage(-5.96), "standing capsule fits through the submerged arch")
	_check(not _vault_passage(-1.74), "surface swimmers must dive to reach the vault")
	_patrols(reached)
	_supplies(reached, [session.blaster, session.twin, session.launcher, session.rotary])
	await _exit_checks(reached, Vector3(-46, 0.01, 40))
	# The exit checks reload the level. Try both calls without earlier jet alarms.
	_partners()
	print("Reed Locks failures ", failures)
	quit(1 if failures else 0)


func _path(reached: Dictionary, start: Vector3, end: Vector3) -> bool:
	var steps := ceili(start.distance_to(end) / CELL)
	for i in steps + 1:
		var point := start.lerp(end, float(i) / steps)
		if not reached.has(_cell(point)):
			print("Gap at ", point)
			return false
	return true


func _patrols(reached: Dictionary) -> void:
	for guard in session.guards:
		if not guard is Mogge:
			continue
		var start: Transform3D = guard._anchor
		var left := Vector3(-1.05, -Mogge.EYE_LINE, 0)
		var right := Vector3(1.05, -Mogge.EYE_LINE, 0)
		_check(_path(reached, start * left, start * right), "walking floor below " + guard.name)


func _partners() -> void:
	var pairs := 0
	for guard in session.guards:
		if not guard is Mogge or not guard.partner:
			continue
		pairs += 1
		var partner = guard.partner
		partner.soak(1)
		_check(guard.alarm_left > 0 and partner.alarm_left == 0, partner.name + " calls " + guard.name)
		guard.soak(1)
		_check(partner.alarm_left > 0, guard.name + " calls " + partner.name)
	_check(pairs == 6, "six Mogge and Korrel patrols")


func _vault_passage(y: float) -> bool:
	var shape := session.player.get_node("Capsule") as CollisionShape3D
	var sweep := PhysicsShapeQueryParameters3D.new()
	sweep.shape = shape.shape
	sweep.collision_mask = STATIC_MASK
	sweep.transform = Transform3D(Basis.IDENTITY, Vector3(40, y, 15) + shape.position)
	sweep.motion = Vector3.RIGHT * 21
	return root.world_3d.direct_space_state.cast_motion(sweep)[0] == 1.0


func _blocked() -> bool:
	# Sweep the player's actual capsule through the shortcut, ignoring patrols.
	var shape := session.player.get_node("Capsule") as CollisionShape3D
	var sweep := PhysicsShapeQueryParameters3D.new()
	sweep.shape = shape.shape
	sweep.collision_mask = STATIC_MASK
	sweep.transform = Transform3D(Basis.IDENTITY, Vector3(0, 0.02, 31) + shape.position)
	sweep.motion = Vector3.BACK * 4.0
	return root.world_3d.direct_space_state.cast_motion(sweep)[0] < 1.0


func _overhead_hit() -> bool:
	# Jets hit scenery but ignore the player-only jump stop above the gate.
	var ray := PhysicsRayQueryParameters3D.create(Vector3(0, 13, 31), Vector3(0, 13, 35), 1)
	return not root.world_3d.direct_space_state.intersect_ray(ray).is_empty()


func _locked() -> void:
	var sluice = session.get_node("Courtyard/Sluice")
	_check(sluice.open_amount == 0.0 and _blocked(), "closed sluice blocks the shortcut before the key")
	_check(not _overhead_hit(), "clear space above the lowered gate on the scenery layer")


func _running() -> void:
	var sluice = session.get_node("Courtyard/Sluice")
	var amount: float = sluice.open_amount
	_check(amount > 0.0 and amount < 1.0, "key starts opening the sluice")
	session._pause(true)
	await _ticks(12)
	_check(sluice.open_amount == amount, "pause holds the sluice")
	session._pause(false)
	await _ticks(60)
	_check(is_equal_approx(sluice.open_amount, 1.0) and not _blocked(), "resume opens the shortcut")
	_check(_overhead_hit(), "raised gate still blocks impacts above the shortcut")
