extends "sun_gate.gd"
## Verify both ascents and the lower circuit with unbroken crates and a closed gate.
const FLIGHTS := [
	[Vector3(-27, 0, 22), Vector3(-27, 3, 15)],
	[Vector3(-39, 3, 5), Vector3(-39, 6, -2)],
	[Vector3(-24, 6, -28), Vector3(-17, 9, -28)],
	[Vector3(35, 0, 1), Vector3(35, 9, -20)],
]


func _flight_clear(reached: Dictionary, bottom: Vector3, top: Vector3) -> bool:
	var count := roundi(top.distance_to(bottom))
	for i in count+1:
		var p := bottom.lerp(top, float(i)/count)
		var cell := _cell(p)
		# Round-off by a cell near the transition between integer height bands.
		var seen := false
		for dy in [-1, 0, 1]:
			var sample: Vector3 = reached.get(cell + Vector3i.UP * dy, Vector3.INF)
			if absf(sample.y - p.y) < 0.12:
				seen = true
				break
		if not seen:
			print("Missing ", p)
			return false
	return true


func _run() -> void:
	if change_scene_to_file("res://kiln_steps_trial.tscn") != OK:
		quit(1)
		return
	await scene_changed
	session = current_scene
	await _ticks(4)
	_guard_clearance()
	var spawn: Vector3 = session.player.position
	var reached := _walking_surface(session.player)
	var area := reached.size() * CELL * CELL
	_check(area >= MIN_AREA, "%.2f m² connected floor at %.2f m spacing" % [area, CELL])
	for pair in FLIGHTS:
		_check(_flight_clear(reached, pair[0], pair[1]), "climb from %s to %s" % pair)
	var goal = session.objective
	_check(goal.keyless and not goal.get_node_or_null("GalleryKey"), "kiln has no key")
	var crown := _cell(Vector3(4, 9, -30))
	var room := _cell(goal.get_node("Storeroom").global_position - Vector3.UP * 1.3)
	_check(reached.has(crown) and reached.has(room), "crown lever approach and cold kiln")
	_check(reached.has(_cell(Vector3(26, 9, -30)))
			and reached.has(_cell(Vector3(26, 0, -30))), "crossing and service passage around east store")
	for item in session.supplies.get_children():
		# The downhill shell is tested from above in the continuous input runs.
		if item.inside_crate.is_empty() and item.name != "ReturnShell":
			_check(reached.has(_cell(item.position - Vector3.UP * 0.74)), "reach " + item.name)
	_check(reached.has(_cell(session.launcher.position - Vector3.UP * 0.9)), "water-bomb launcher")
	await _walk_to_gate()
	var distance: float = session.gate.to_local(session.player.global_position).z
	_check(distance > 0 and distance < 0.5 and not goal.complete, "gate blocks exit before the lever")
	for pearl in goal.get_node("Treasures").get_children():
		var cell := _cell(pearl.global_position - Vector3.UP * 0.75)
		_check(reached.has(cell), "%s has walking access" % pearl.name)
		if reached.has(cell):
			session.player.position = reached[cell] + Vector3.UP * 0.01
			await _ticks(4)
	_check(goal.results().treasure == goal.totals().treasure and goal.results().secrets == 1, "pearls and cold store register")
	if reached.has(crown):
		_check(await preload("pull_controls.gd").engage(session), "operate the crown lever")
		await _ticks(65)
		_check(goal.get_node("Levers/Kiln").pulled and session.gate.is_open(), "kiln lever opens exit")
		session.player.position = spawn
		await _walk_to_gate()
		_check(goal.complete and goal.results().kills == 0, "finish without a kill quota")
	print("Kiln Steps failures: ", failures)
	quit(0 if failures == 0 else 1)
