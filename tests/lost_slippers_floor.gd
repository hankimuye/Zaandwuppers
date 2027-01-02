extends "mine_floor.gd"
## Survey the two storeys and dye cellar before any crate is broken or pair lit.
func _run() -> void:
	session = load("res://lost_slippers_trial.tscn").instantiate()
	session.difficulty = session.Watch.Difficulty.HARD
	root.add_child(session)
	session.set_physics_process(false)
	await _ticks(3)
	_guard_clearance()
	var reached := _walking_surface(session.player)
	var area := reached.size() * CELL * CELL
	_check(area >= MIN_AREA, "%.2f m² connected at %.2f m spacing" % [area,CELL])
	var stairs := []
	for side in [-1, 1]:
		stairs.append([Vector3(side * 26, 0, 29), Vector3(side * 26, 6, 15)])
		stairs.append([Vector3(side * 6, 0, -23), Vector3(side * 20, 6, -23)])
	_flights(reached, stairs, [Vector3(0, 6, 1), Vector3(0, 6, -40)])
	for pos: Vector3 in [Vector3(42,-4,23), Vector3(31,-4,0), Vector3(42,-4,-23),
			Vector3(0,6,-50)]:
		_check(reached.has(_cell(pos)), "walk to " + str(pos))
	var goal = session.objective
	for arch in goal.get_node("Pairs").get_children():
		for z in [-3, 0, 3]:
			_check(reached.has(_cell(arch.to_global(Vector3(0, 0, z)))), "%s lane at %d" % [arch.name,z])
	_check(session._crates.size() == 10 and session._vats.size() == 26, "ten crates and 26 refills")
	var start := _cell(Vector3(-36, 0, 0))
	var pearl := _cell(Vector3(-45, 0, 0))
	_check(reached.has(start) and not reached.has(pearl), "drawer excludes a standing player")
	if reached.has(start):
		await _drawer(reached, start, pearl)
	_check(goal.totals().treasure == 5, "five pearls")
	for item in goal.get_node("Treasures").get_children():
		var at := _cell(item.global_position - Vector3.UP * 0.75)
		_check(reached.has(at), "reach " + item.name)
		if reached.has(at):
			goal.advance(1.0/60, reached[at], reached[at], session.gate)
	_check(goal.results().treasure == 5 and not goal.exit_ready, "all pearls without opening the gate")
	_supplies(reached, [session.blaster, session.twin, session.launcher, session.rotary, session.rocket])
	print("Lost Slippers floor failures ", failures)
	quit(1 if failures else 0)


func _drawer(reached: Dictionary, start: Vector3i, pearl: Vector3i) -> void:
	var player = session.player
	player.position = reached[start] + Vector3.UP * 0.01
	player.velocity = Vector3.ZERO
	for i in 350:
		var previous: Vector3 = player.global_position
		player.simulate(Vector2.LEFT, false, false, 1.0 / 60, 1.0, true)
		session.objective.advance(1.0 / 60, previous, player.position, session.gate, player.half_height())
		reached[_cell(player.position)] = player.position
		await physics_frame
	_check(player.crawling and reached.has(pearl), "crawl through the drawer")
	var score: Dictionary = session.objective.results()
	_check(score.secrets == 1 and score.treasure == 1, "one secret and one pearl")
	for i in 330:
		player.simulate(Vector2.RIGHT, false, false, 1.0 / 60)
		await physics_frame
	_check(not player.crawling and player.position.x > -37, "stand on leaving the drawer")
