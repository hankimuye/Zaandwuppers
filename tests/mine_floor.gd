extends "sun_gate.gd"
## Count the stacked walking surfaces with the gate shut and all crates intact.
const Climber := preload("res://campaign/druul_apien.gd")
const Pistol := preload("res://player/water_pistol.gd")

func _flights(reached: Dictionary, stairs: Array, stacked: Array) -> void:
	for pair in stairs:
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
	for p in stacked:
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


func _survey(pairs: Array, stairs: Array, stacked: Array) -> Dictionary:
	_guard_clearance()
	for pair in pairs:
		var guard = session.get_node("Encounter/Guards/" + pair[0])
		var partner = session.get_node("Encounter/Guards/" + pair[1])
		var hit: Vector3 = guard.splash_center()
		session.watch.jet(hit + Vector3.UP, hit)
		_check(partner.alarm_left > 0.0, pair[0] + " alerts " + pair[1])
	var reached := _walking_surface(session.player)
	var area := reached.size() * CELL * CELL
	_check(area >= MIN_AREA, "%.2f m² connected at %.2f m spacing" % [area, CELL])
	_flights(reached, stairs, stacked)
	var climbers := 0
	for guard in session.guards:
		if guard is Climber:
			climbers += 1
			_check(_wall_lane(guard, reached), "backing and clear landings for " + guard.name)
	_check(climbers >= 2, "introductory and later climbing guards")

	return reached


func _supplies(reached: Dictionary, guns: Array) -> void:
	for item in session.supplies.get_children():
		if item.inside_crate.is_empty():
			_check(reached.has(_cell(item.global_position - Vector3.UP * 0.74)), "reach " + item.name)
		else:
			_check(_can_break(item.inside_crate, reached), "pistol access to " + item.inside_crate)
	for gun in guns:
		_check(gun != null and reached.has(_cell(gun.global_position - Vector3.UP * 0.9)),
				"weapon pickup " + str(gun.name if gun else "missing"))
	for vat in session._vats:
		_check(_can_dip(vat, reached), "pistol can dip in " + vat.name)


func _exit_checks(reached: Dictionary, approach: Vector3) -> void:
	session.player.rotation.y = session.gate.rotation.y + PI
	var goal = session.objective
	var pickup = goal.get_node_or_null("GalleryKey")
	_check(goal.keyless == (pickup == null), "the key matches this level's locks")
	for lever in goal.levers:
		if lever.reward < 0:
			var use_at: Vector3 = lever.to_global(Vector3(0, 0, 1.45))
			_check(reached.has(_cell(use_at)) or session.player.water_at(use_at + Vector3.UP) != null,
					"walking or swimming access to " + lever.name)
	_check(reached.has(_cell(approach)), "walk to the exit")
	session.player.global_position = approach
	await _ticks(4)
	await _walk_to_gate()
	var distance: float = session.gate.to_local(session.player.global_position).z
	_check(distance > 0 and distance < 0.5 and not goal.complete, "gate blocks premature exit")
	_locked()
	_check(await preload("pull_controls.gd").engage(session), "operate the required controls")
	if pickup:
		var foot: Vector3 = pickup.global_position - Vector3.UP * 1.15
		var key := _cell(foot)
		var diving: bool = session.player.water_at(pickup.global_position) != null
		_check(diving or reached.has(key), "key has a walking route or a swim volume")
		if not diving and not reached.has(key):
			return
		session.player.velocity = Vector3.ZERO
		session.player.global_position = (foot if diving else reached[key]) + Vector3.UP * 0.01
	await _ticks(65)
	if goal.exit_guard:
		await _ticks(10)
		_check(goal.has_key and goal.exit_guard.awake and not session.gate.is_open(),
				"the key wakes the guardian and keeps the exit shut")
		_locked()
		goal.exit_guard.soak(100)
		await _ticks(65)
	_check(goal.has_key != goal.keyless and goal.exit_ready and session.gate.is_open(),
			"all required objectives open the exit")
	await _running()
	session.player.global_position = approach
	await _walk_to_gate()
	_check(goal.complete and goal.results() == {"kills": int(goal.exit_guard != null), "secrets": 0, "treasure": 0},
			"no optional enemies or finds required")

	await _optional_finds(reached)


# Collect optional finds separately so none can mask an unintended exit quota.
func _optional_finds(reached: Dictionary) -> void:
	reload_current_scene()
	await scene_changed
	session = current_scene
	var goal = session.objective
	for pearl in goal.get_node("Treasures").get_children():
		var foot: Vector3 = pearl.global_position - Vector3.UP * 0.75
		var cell := _cell(foot)
		# Separate motion tests traverse the flooded and crouch-only passages.
		var special: bool = session.player.water_at(pearl.global_position) != null or pearl.name == &"PearlCrawl"
		_check(special or reached.has(cell), "%s has walking or special access" % pearl.name)
		if special or reached.has(cell):
			session.player.velocity = Vector3.ZERO
			session.player.global_position = (foot if special else reached[cell]) + Vector3.UP * 0.01
			await _ticks(4)
	_check(goal.results().treasure == goal.totals().treasure and goal.results().secrets == goal.totals().secrets,
			"all pearls and secrets register")


func _locked() -> void:
	pass


func _running() -> void:
	pass
