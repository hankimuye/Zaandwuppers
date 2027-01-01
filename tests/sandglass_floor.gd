extends "sun_gate.gd"
## The crown, crossing and buried gallery all feed a walkable descent to the gate.
const STAIRS := [
	[Vector3(-24,12,17), Vector3(-24,18,31)],
	[Vector3(-39,0,45), Vector3(-39,12,17)],
	[Vector3(-32,6,-40), Vector3(-32,12,-26)],
	[Vector3(30,6,-40), Vector3(30,12,-26)],
	[Vector3(29,6,4), Vector3(29,12,-10)],
	[Vector3(14,0,38), Vector3(14,6,24)],
]


func _run() -> void:
	if change_scene_to_file("res://sandglass_trial.tscn") != OK:
		quit(1)
		return
	await scene_changed
	session = current_scene
	await _ticks(4)
	_guard_clearance()
	# The two squads patrol different floors. A blocked partner cannot hear a call.
	for pair in [["Ruby", "Dial"], ["Wheel", "Track"]]:
		var sentry = session.get_node("Encounter/Guards/" + pair[0])
		var partner = session.get_node("Encounter/Guards/" + pair[1])
		var at: Vector3 = sentry.splash_center()
		session.watch.jet(at + Vector3.LEFT * 2.0, at)
		_check(partner.alarm_left > 0, "%s alerts %s across the lane" % pair)
	var approach := Vector3(0,0.01,51.15)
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
	for p in [Vector3(0,18,46), Vector3(2,12,-20), Vector3(0,6,-46), Vector3(22,6,9)]:
		_check(reached.has(_cell(p)) and reached.has(_cell(p.slide(Vector3.UP))),
				"two accessible heights at %s" % p)
	var goal = session.objective
	var key := _cell(goal.get_node("GalleryKey").global_position - Vector3.UP*1.15)
	_check(reached.has(key), "walking access to gold dial key")
	_check(reached.has(_cell(Vector3(0,0,39))), "walking access to bell lever under the start")
	for item in session.supplies.get_children():
		if item.inside_crate.is_empty():
			_check(reached.has(_cell(item.position - Vector3.UP*0.74)), "reach " + item.name)
	_check(reached.has(_cell(session.rocket.position - Vector3.UP*0.9)), "rocket pickup")
	session.player.position = approach
	await _ticks(4)
	await _walk_to_gate()
	var distance: float = session.gate.to_local(session.player.global_position).z
	_check(distance > 0 and distance < 0.5 and not goal.complete, "gate blocks keyless exit")
	for pearl in goal.get_node("Treasures").get_children():
		var cell := _cell(pearl.global_position - Vector3.UP * 0.75)
		_check(reached.has(cell), "%s has walking access" % pearl.name)
		if reached.has(cell):
			session.player.position = reached[cell] + Vector3.UP * 0.01
			await _ticks(4)
	_check(goal.results().treasure == goal.totals().treasure and goal.results().secrets == 1, "all pearls and vault register")
	if reached.has(key):
		_check(await preload("pull_controls.gd").engage(session), "operate the bell lever")
		_check(not goal.exit_ready, "lever alone does not open exit")
		session.player.position = reached[key] + Vector3.UP * 0.01
		await _ticks(65)
		_check(goal.has_key and session.gate.is_open(), "dial key and bell lever open exit")
		session.player.position = approach
		await _walk_to_gate()
		_check(goal.complete and goal.results().kills == 0, "finish without a kill quota")
	print("Sandglass failures ", failures)
	quit(1 if failures else 0)
