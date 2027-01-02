extends "mine_floor.gd"
## Survey the two courts separately so a cell on the clock face, a gap in
## the shaft or a static shortcut cannot contribute to the connected area.
func _run() -> void:
	session = load("res://sandman_throne_trial.tscn").instantiate()
	session.difficulty = session.Watch.Difficulty.HARD
	root.add_child(session)
	session.set_physics_process(false)
	await _ticks(3)
	_guard_clearance()
	var hand = session.hand
	hand.rotation.y = -PI / 2
	await _ticks(2)
	var south := _walking_surface(session.player)
	session.player.position = Vector3(0, 0.001, -31)
	var north := _walking_surface(session.player)
	_check(not south.has(_cell(session.player.position)) and not north.has(_cell(Vector3(0,0,66))),
			"no unassisted route between the courts")
	var reached := south.duplicate()
	reached.merge(north)
	var area := reached.size() * CELL * CELL
	_check(area >= MIN_AREA, "%.2f m² walkable excluding the moving hand" % area)
	var stairs := []
	for side in [-1, 1]:
		stairs.append([Vector3(side*10, 0, 44), Vector3(side*24, 6, 44)])
		stairs.append([Vector3(side*32, 0, 70), Vector3(side*32, 6, 56)])
	_flights(reached, stairs, [])
	for pos: Vector3 in [Vector3(0, 0, 28.5), Vector3(0, 0, -28.5), Vector3(0, 0, -52),
			Vector3(0, 0, -76), Vector3(0, -4, 56)]:
		_check(reached.has(_cell(pos)), "walk to %s" % pos)
	_check(session._vats.size() == 19 and session._crates.size() == 8
			and session._weapon_pickups.size() == 6, "vats, crates and gun count")
	_supplies(reached, session._weapon_pickups)
	var goal = session.objective
	for pearl in goal.get_node("Treasures").get_children():
		var at := _cell(pearl.global_position - Vector3.UP * 0.75)
		_check(reached.has(at), "walk to " + pearl.name)
		if reached.has(at):
			goal.advance(1.0 / 60, reached[at], reached[at], session.gate)
	var score: Dictionary = goal.results()
	_check(score.secrets == 1 and score.treasure == 7 and not goal.exit_ready,
			"seven pearls, one secret and no victory without the boss")
	print("Throne floor failures ", failures)
	quit(1 if failures else 0)
