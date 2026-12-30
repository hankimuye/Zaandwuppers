extends "sun_gate.gd"
## Count the stacked walking surfaces with the gate shut and all crates intact.
const Climber := preload("res://campaign/druul_apien.gd")
const Pistol := preload("res://player/water_pistol.gd")
const STAIRS := [
	[Vector3(15, 12, 14), Vector3(15, 18, 28)],
	[Vector3(-4, 6, 9), Vector3(10, 12, 9)],
	[Vector3(42, 6, -14), Vector3(42, 12, 0)],
	[Vector3(0, 0, -16), Vector3(0, 6, -30)],
	[Vector3(24, 0, -16), Vector3(24, 6, -30)],
	[Vector3(-16, 0, 34), Vector3(-16, 6, 20)],
]


func _flights(reached: Dictionary) -> void:
	for pair in STAIRS:
		var clear := true
		for i in 29:
			var p: Vector3 = pair[0].lerp(pair[1], i / 28.0)
			# Test actual height across the seam between two rounded bands.
			var gap := INF
			for dy in [-1, 0, 1]:
				var at: Vector3 = reached.get(_cell(p) + Vector3i.UP * dy, Vector3.INF)
				gap = minf(gap, absf(p.y - at.y))
			if gap > 0.13:
				clear = false
				print("Missing tread ", p)
				break
		_check(clear, "flight %s to %s" % pair)
	for p in [Vector3(0, 18, 42), Vector3(-19, 18, -15), Vector3(27, 12, 6),
			Vector3(0, 6, -39), Vector3(-27, 6, -14)]:
		_check(reached.has(_cell(p)) and reached.has(_cell(p.slide(Vector3.UP))),
				"two accessible heights at %s" % p)


func _wall_lane(guard: Climber, reached: Dictionary) -> bool:
	# Use the authored transform. Even an idle apien moves before the first sample.
	var start := guard._anchor
	var last := Vector3.ZERO
	for mark: Vector3 in Climber.MARKS + [Climber.MARKS[0]]:
		var perch := start * mark
		var foot := start * mark.slide(Vector3.UP)
		if not reached.has(_cell(foot)) or guard.test_move(Transform3D(start.basis, perch),
				foot + Vector3.UP * 0.025 - perch):
			print("Blocked landing ", foot)
			return false
		for i in 13:
			var grip := start * last.lerp(mark, i / 12.0)
			if not guard._supported(grip):
				print("Unsupported grip ", grip)
				return false
		last = mark
	return true


func _can_break(id: StringName, reached: Dictionary) -> bool:
	# Leave the crate intact for measurement. Trace the starter jet from
	# a reachable cell using the same eye and muzzle rays as the player.
	for crate in session._crates:
		if crate.name != id:
			continue
		for direction: Vector3 in DIRECTIONS:
			var cell := _cell(crate.global_position + direction * 2.0)
			if not reached.has(cell):
				continue
			var eye: Vector3 = reached[cell] + Pistol.EYE
			var aim := Basis.looking_at(crate.splash_center() - eye)
			var jet: Dictionary = session.pistol._stream(eye, aim, Pistol.WEAPONS[Pistol.STARTER].reach, 0)
			if jet.collider == crate:
				return true
	return false


func _can_dip(vat: Pistol.Barrel, reached: Dictionary) -> bool:
	# A solid barrel occupies its own cell. Aim from nearby reachable ground
	# and let the pistol check distance, rim clearance and the first surface.
	var water: Vector3 = vat.global_position + Vector3.UP * vat.water_y
	for i in 8:
		var offset := Vector3.RIGHT.rotated(Vector3.UP, i * TAU / 8.0)
		for radius in [1.0, 1.25, 0.75]:
			var cell := _cell(vat.global_position + offset * radius)
			if not reached.has(cell):
				continue
			session.player.global_position = reached[cell] + Vector3.UP * 0.01
			var eye: Vector3 = session.player.global_position + Pistol.EYE
			var contact: Dictionary = session.pistol._water_contact(Basis.looking_at(water - eye))
			if contact.get("source") == vat:
				return true
	return false


func _run() -> void:
	if change_scene_to_file("res://chalk_shaft_trial.tscn") != OK:
		quit(1)
		return
	await scene_changed
	session = current_scene
	await _ticks(4)
	_guard_clearance()
	var hoist = session.get_node("Courtyard/Hoist")
	var skip: Vector3 = hoist.loads[0].position
	var weight: Vector3 = hoist.loads[1].position
	for pair in [["Yoke","Pin"], ["Brass","Bolt"]]:
		var guard = session.get_node("Encounter/Guards/" + pair[0])
		var partner = session.get_node("Encounter/Guards/" + pair[1])
		var hit: Vector3 = guard.splash_center()
		session.watch.jet(hit + Vector3.UP, hit)
		_check(partner.alarm_left > 0.0, pair[0] + " alerts " + pair[1])
	var reached := _walking_surface(session.player)
	var area := reached.size() * CELL * CELL
	_check(area >= MIN_AREA, "%.2f m² connected at %.2f m spacing" % [area, CELL])
	_flights(reached)
	var climbers := 0
	for guard in session.guards:
		if guard is Climber:
			climbers += 1
			_check(_wall_lane(guard, reached), "backing and clear landings for " + guard.name)
	_check(climbers >= 2, "introductory and later climbing guards")

	var goal = session.objective
	var key := _cell(goal.get_node("GalleryKey").global_position - Vector3.UP * 1.15)
	_check(reached.has(key), "walk to the key from the scaffold")
	for item in session.supplies.get_children():
		if item.inside_crate.is_empty():
			_check(reached.has(_cell(item.global_position - Vector3.UP * 0.74)), "reach " + item.name)
		else:
			_check(_can_break(item.inside_crate, reached), "pistol access to " + item.inside_crate)
	for gun in [session.blaster, session.twin]:
		_check(gun != null and reached.has(_cell(gun.global_position - Vector3.UP * 0.9)),
				"weapon pickup " + str(gun.name if gun else "missing"))
	for vat in session._vats:
		_check(_can_dip(vat, reached), "pistol can dip in " + vat.name)

	var approach := Vector3(32, 0.01, 47.15)
	_check(reached.has(_cell(approach)), "walk to the exit")
	session.player.global_position = approach
	await _ticks(4)
	await _walk_to_gate()
	var distance: float = session.gate.to_local(session.player.global_position).z
	_check(distance > 0 and distance < 0.5 and not goal.complete, "gate blocks keyless exit")
	_check(hoist.time == 0.0, "locked winding engine")
	if reached.has(key):
		session.player.global_position = reached[key] + Vector3.UP * 0.01
		await _ticks(65)
		_check(goal.has_key and session.gate.is_open(), "key opens exit")
		var lift: float = hoist.loads[0].position.y - skip.y
		var rotation_z: float = hoist.wheel.rotation.z
		_check(lift > 0.2 and rotation_z < 0 and is_equal_approx(lift,weight.y-hoist.loads[1].position.y),
				"key starts the wheel and the loads move in opposite directions")
		session._pause(true)
		await _ticks(12)
		_check(hoist.wheel.rotation.z == rotation_z, "hoist pauses with the fight")
		session._pause(false)
		session.player.global_position = approach
		await _walk_to_gate()
		_check(goal.complete and goal.results() == {"kills": 0, "secrets": 0, "treasure": 0},
				"exit with the key alone")

	# Collect optional finds separately so none can mask an unintended exit quota.
	reload_current_scene()
	await scene_changed
	session = current_scene
	goal = session.objective
	for pearl in goal.get_node("Treasures").get_children():
		var cell := _cell(pearl.global_position - Vector3.UP * 0.75)
		_check(reached.has(cell), "%s has walking access" % pearl.name)
		if reached.has(cell):
			session.player.global_position = reached[cell] + Vector3.UP * 0.01
			await _ticks(4)
	_check(goal.results().treasure == 2 and goal.results().secrets == 1, "both pearls and secret register")
	print("Chalk Shaft failures ", failures)
	quit(1 if failures else 0)
