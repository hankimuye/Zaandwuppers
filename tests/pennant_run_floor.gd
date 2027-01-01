extends "sun_gate.gd"
## Measure all connected storeys with intact crates. The one-way lip has a separate motion test.
const STAIRS := [
	[Vector3(-6,0,-36), Vector3(8,6,-36)],
	[Vector3(30,6,-26), Vector3(30,9,-19)],
	[Vector3(-6,0,29), Vector3(15,9,29)],
	[Vector3(-20,0,21), Vector3(-20,3,14)],
	[Vector3(-14,3,-5), Vector3(-7,6,-5)],
]


func _run() -> void:
	if change_scene_to_file("res://pennant_run_trial.tscn") != OK:
		quit(1)
		return
	await scene_changed
	session = current_scene
	await _ticks(4)
	_guard_clearance()
	# The two squads patrol different floors. A blocked partner cannot hear a call.
	for pair in [["Blue", "Flank"], ["Canvas", "Cutter"]]:
		var sentry = session.get_node("Encounter/Guards/" + pair[0])
		var partner = session.get_node("Encounter/Guards/" + pair[1])
		var at: Vector3 = sentry.splash_center()
		session.watch.jet(at + Vector3.LEFT * 2.0, at)
		_check(partner.alarm_left > 0, "%s alerts %s across the lane" % pair)
	var approach: Vector3 = session.gate.to_global(Vector3(0, 0.01, 2.4))
	var reached := _walking_surface(session.player)
	var area := reached.size() * CELL * CELL
	_check(area >= MIN_AREA, "%.2f m² connected at %.2f m spacing" % [area, CELL])
	for pair in STAIRS:
		var clear := true
		for i in 29:
			var p: Vector3 = pair[0].lerp(pair[1], i/28.0)
			var height := INF
			for dy in [-1,0,1]:
				var at: Vector3 = reached.get(_cell(p) + Vector3i.UP*dy, Vector3.INF)
				height = minf(height, absf(p.y - at.y))
			if height > 0.13:
				clear = false
		_check(clear, "flight %s to %s" % pair)
	for p in [Vector3(38,9,17), Vector3(30,6,-35), Vector3(8,6,-14), Vector3(-20,3,6)]:
		_check(reached.has(_cell(p)) and reached.has(_cell(p.slide(Vector3.UP))),
				"two accessible heights at %s" % p)
	var goal = session.objective
	var key := _cell(goal.get_node("GalleryKey").global_position - Vector3.UP*1.15)
	_check(reached.has(key), "walking access to signal mast key")
	for item in session.supplies.get_children():
		if item.inside_crate.is_empty():
			_check(reached.has(_cell(item.position - Vector3.UP*0.74)), "reach " + item.name)
	_check(reached.has(_cell(session.rotary.position - Vector3.UP*0.9)), "rotary pickup")
	_check(reached.has(_cell(approach)), "walk to the exit")
	session.player.global_position = approach
	session.player.rotation.y = session.gate.rotation.y + PI
	await _ticks(4)
	await _walk_to_gate()
	session.player.rotation.y = 0
	var distance: float = session.gate.to_local(session.player.global_position).z
	_check(distance > 0 and distance < 0.5 and not goal.complete, "gate blocks keyless exit")
	for pearl in goal.get_node("Treasures").get_children():
		var cell := _cell(pearl.global_position - Vector3.UP * 0.75)
		_check(reached.has(cell), "%s has walking access" % pearl.name)
		if reached.has(cell):
			session.player.position = reached[cell] + Vector3.UP * 0.01
			await _ticks(4)
	_check(goal.results().treasure == goal.totals().treasure and goal.results().secrets == 1, "all pearls and low recess register")
	if reached.has(key):
		session.player.position = reached[key] + Vector3.UP * 0.01
		await _ticks(65)
		_check(goal.has_key and session.gate.is_open(), "signal key opens exit")
		session.player.global_position = approach
		session.player.rotation.y = session.gate.rotation.y + PI
		await _walk_to_gate()
		_check(goal.complete and goal.results().kills == 0, "finish without a kill quota")
	print("Pennant Run failures ", failures)
	quit(1 if failures else 0)
