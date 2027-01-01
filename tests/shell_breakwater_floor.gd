extends "mine_floor.gd"
const Bearer := preload("res://campaign/inkel.gd")
const Mogge := preload("res://campaign/mogge.gd")
const BANK := 11.5
const STAIRS := [
	[Vector3(-50, 0, 29), Vector3(-50, 6, 15)],
	[Vector3(-50, 6, -4), Vector3(-50, 12, -18)],
	[Vector3(50, 0, 29), Vector3(50, 6, 15)],
	[Vector3(50, 6, -4), Vector3(50, 12, -18)],
	[Vector3(-12, 0, -11), Vector3(-12, 6, 3)],
	[Vector3(28, 0, 3), Vector3(28, 6, -11)],
	[Vector3(28, 6, -22), Vector3(28, 12, -36)],
]


func _run() -> void:
	if change_scene_to_file("res://shell_breakwater_trial.tscn") != OK:
		quit(1)
		return
	await scene_changed
	session = current_scene
	await _ticks(4)
	var reached := _survey([["Mend", "Creel"], ["Lime", "Trowel"]], STAIRS,
			[Vector3(-31, 6, 8), Vector3(24, 6, -15), Vector3(0, 12, -44)])
	_supplies(reached, [session.blaster, session.twin, session.launcher, session.rotary, session.rocket])
	await _exit_checks(reached, Vector3(-46, 0.01, 59.9))
	# The exit checks reload the level, clearing the survey's jet alarms.
	_partners()
	await _flanks("Mend", "Creel", [Vector2(-47, 37), Vector2(-44, 27)])
	await _flanks("Creel", "Mend", [Vector2(-46, 38), Vector2(-48, 29)])
	await _flanks("Lime", "Trowel", [Vector2(30, 36), Vector2(26, 33)])
	await _flanks("Trowel", "Lime", [Vector2(27, 35), Vector2(29, 24)])
	await _vault()
	print("Shell Breakwater failures ", failures)
	quit(1 if failures else 0)


func _partners() -> void:
	var shells := 0
	var gnats := 0
	for guard in session.guards:
		if not (guard is Bearer or guard is Mogge) or not guard.partner:
			continue
		var partner = guard.partner
		partner.soak(1)
		_check(guard.alarm_left > 0 and partner.alarm_left == 0, partner.name + " calls " + guard.name)
		if guard is Bearer:
			shells += 1
			guard.deflect()
		else:
			gnats += 1
			guard.soak(1)
		_check(partner.alarm_left > 0, guard.name + " calls " + partner.name)
	_check(shells == 4 and gnats == 2, "four shell and two Mogge patrols have partners")


# An impact at the same guard should send its helper to a different
# post depending on which side the player is attacking from.
func _flanks(caller: String, helper: String, positions: Array[Vector2]) -> void:
	for i in positions.size():
		reload_current_scene()
		await scene_changed
		session = current_scene
		await _ticks(3)
		var lead = session.watch.get_node(caller)
		var wing = session.watch.get_node(helper)
		var post: Vector2 = wing.flank_posts[i]
		var start: Vector3 = wing.position
		session.player.position = Vector3(positions[i].x, 0.001, positions[i].y)
		lead.soak(1)
		await _ticks(10)
		var target: Vector3 = wing.position + wing._lane.toward(wing.position)
		_check(wing.alarm_left > 0 and wing.position.distance_to(start) > 0.5
				and Vector2(target.x, target.z).distance_to(post) < 0.02,
				"%s helps %s from %s" % [helper, caller, post])


func _blocked(x: float, distance := 2 * BANK) -> bool:
	# Sweep the player's capsule towards the opposite bank.
	var shape := session.player.get_node("Capsule") as CollisionShape3D
	var sweep := PhysicsShapeQueryParameters3D.new()
	sweep.shape = shape.shape
	sweep.collision_mask = STATIC_MASK
	sweep.transform = Transform3D(Basis.IDENTITY, Vector3(x, 0.02, 47) + shape.position)
	sweep.motion = Vector3.LEFT * signf(x) * distance
	return root.world_3d.direct_space_state.cast_motion(sweep)[0] < 1.0


func _banks_closed() -> bool:
	# Stop at each near edge. A single barrier on the far side cannot pass this check.
	return _blocked(-BANK, 2.0) and _blocked(BANK, 2.0)


func _deck_at(x: float) -> bool:
	var ray := PhysicsRayQueryParameters3D.create(Vector3(x, 0.18, 47), Vector3(x, -0.18, 47), 1)
	var hit := root.world_3d.direct_space_state.intersect_ray(ray)
	return not hit.is_empty() and hit.normal.y > 0.95


func _locked() -> void:
	_check(session.get_node("Courtyard/Clam").open_amount == 0.0
			and session.get_node("Courtyard/Bridge").open_amount == 0.0, "clam and bridge start closed")
	_check(not _deck_at(0.0) and _banks_closed(), "both banks block the open gap")


func _running() -> void:
	var clam = session.get_node("Courtyard/Clam")
	var bridge = session.get_node("Courtyard/Bridge")
	var shell: float = clam.open_amount
	var deck: float = bridge.open_amount
	_check(shell > 0 and shell < 1 and deck > 0 and deck < 1, "key and submerged lever start both mechanisms")
	session._pause(true)
	await _ticks(12)
	_check(clam.open_amount == shell and bridge.open_amount == deck, "pause holds both mechanisms")
	session._pause(false)
	await _ticks(45)
	_check(is_equal_approx(clam.open_amount, 1.0) and bridge.open_amount < 1.0
			and _banks_closed(), "clam opens before the crossing is safe")
	await _ticks(48)
	_check(is_equal_approx(bridge.open_amount, 1.0) and not _blocked(-BANK) and not _blocked(BANK),
			"player clears the completed bridge from either bank")
	_check(_supported(), "continuous ground across the bridge")


func _supported() -> bool:
	# Probe cell centres so a ray never lands exactly between two colliders.
	for i in ceili(2 * BANK / CELL):
		if not _deck_at((i + 0.5) * CELL - BANK):
			return false
	return true


func _vault() -> void:
	reload_current_scene()
	await scene_changed
	session = current_scene
	await _ticks(3)
	var player = session.player
	var start := Vector3(46, -1.54, 48)
	var below := Vector3(46, -5.95, 48)
	var toward_key := Vector3.BACK * 6
	_check(player.test_move(Transform3D(Basis.IDENTITY, start), toward_key)
			and not player.test_move(Transform3D(Basis.IDENTITY, below), toward_key),
			"vault roof forces a dive and the submerged passage fits the player")
	for side in [-1, 1]:
		player.position = start
		player.velocity = Vector3.ZERO
		var event := InputEventKey.new()
		event.physical_keycode = KEY_A if side < 0 else KEY_D
		event.pressed = true
		root.push_input(event)
		await _ticks(133)
		event.pressed = false
		root.push_input(event)
		await _ticks(8)
		_check((player.position.x - 46) * side > 7 and player.position.y > -0.05
				and player.is_on_floor() and not player.swimming, "walk out of pool on side %d" % side)
