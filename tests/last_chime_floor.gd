extends "mine_floor.gd"
## Survey all four floors and the cellar before breaking crates or opening the exit.
func _run() -> void:
	session = load("res://last_chime_trial.tscn").instantiate()
	session.difficulty = session.Watch.Difficulty.HARD
	root.add_child(session)
	session.set_physics_process(false)
	await _ticks(3)
	_guard_clearance()
	var reached := _walking_surface(session.player)
	var area := reached.size() * CELL * CELL
	_check(area >= MIN_AREA, "%.2f m² connected at %.2f m spacing" % [area, CELL])
	var stairs := []
	for foot: Vector3 in [Vector3(-10, 0, 10), Vector3(8, 6, -8), Vector3(-10, 12, 4),
			Vector3(31, 0, 24), Vector3(31, 6, -2), Vector3(31, 12, -22)]:
		stairs.append([foot, foot + Vector3(0, 6, -14)])
	_flights(reached, stairs, [])
	for pos: Vector3 in [Vector3(21.5, 6, 1), Vector3(21.5, 12, -26), Vector3(21, 18, -39),
			Vector3(-36, -4, 0), Vector3(0, 12, 11), Vector3(-32, 0, -28),
			Vector3(0, 18, -24), Vector3(0, 18, -41)]:
		_check(reached.has(_cell(pos)), "walk to %s" % pos)
	var goal = session.objective
	for lever in goal.levers:
		var use_at: Vector3 = lever.to_global(Vector3(0, 0, 1.45))
		_check(reached.has(_cell(use_at)), "reach " + lever.name)
	_check(session._crates.size() == 10 and session._vats.size() == 25, "all crates and vats")
	_check(session._weapon_pickups.size() == 6, "six extra weapons")
	_supplies(reached, session._weapon_pickups)
	for pearl in goal.get_node("Treasures").get_children():
		var at := _cell(pearl.global_position - Vector3.UP * 0.75)
		_check(reached.has(at), "walk to " + pearl.name)
		if reached.has(at):
			goal.advance(1.0 / 60, reached[at], reached[at], session.gate)
	var score: Dictionary = goal.results()
	_check(score.secrets == 1 and score.treasure == 6 and not goal.exit_ready,
			"all treasure and the clock secret before opening the exit")
	print("Last Chime floor failures ", failures)
	quit(1 if failures else 0)
