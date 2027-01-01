extends "mine_floor.gd"
## Walkable surface with the loom latched and then open. The low fold
## is tested using real movement, excluded from both standing surveys.


func _run() -> void:
	session = load("res://quilt_gardens_trial.tscn").instantiate()
	session.difficulty = session.Watch.Difficulty.HARD
	root.add_child(session)
	session.set_physics_process(false)
	await _ticks(4)
	_guard_clearance()
	var reached := _walking_surface(session.player)
	var area := reached.size() * CELL * CELL
	_check(area >= MIN_AREA, "%.2f m² connected at %.2f m spacing before release" % [area, CELL])
	_flights(reached, [
		[Vector3(-34, 0, 30), Vector3(-34, 6, 16)],
		[Vector3(-34, 0, -30), Vector3(-34, 6, -16)],
		[Vector3(14, 0, 0), Vector3(0, 6, 0)],
	], [Vector3(-10, 6, 0)])
	for emblem in ["Moon", "Star"]:
		var lever = session.objective.get_node("Levers/" + emblem)
		var at := _cell(lever.global_position + Vector3.BACK*1.25)
		_check(reached.has(at) and session.objective.focus(reached[at] + Pistol.EYE, Vector3.FORWARD) == lever,
				"walk to and face " + emblem + " lever")
	_check(reached.has(_cell(Vector3(0, 0, -34))), "loom approach")
	var key := _cell(session.objective.get_node("GalleryKey").global_position - Vector3.UP*1.15)
	var exit := _cell(Vector3(38, 0, -56))
	_check(not reached.has(key) and not reached.has(exit), "loom separates key garden")
	session.objective.get_node("Passage").open_step(1.0)
	await _ticks(3)
	reached = _walking_surface(session.player)
	_check(reached.has(key) and reached.has(exit), "%.2f m² with key and exit" % (reached.size()*CELL*CELL))

	var start := _cell(Vector3(-18, 0, -10))
	var fold := _cell(Vector3(-27, 0, -10))
	_check(reached.has(start) and not reached.has(fold), "pearl needs a crawl")
	if reached.has(start):
		await _crawl(reached, start, fold)
	for pearl in session.objective.get_node("Treasures").get_children():
		_check(reached.has(_cell(pearl.global_position - Vector3.UP*0.75)), "reach " + pearl.name)
	_supplies(reached, [session.blaster, session.twin, session.launcher, session.rotary, session.rocket])
	print("Quilt Gardens failures ", failures)
	quit(1 if failures else 0)


func _crawl(reached: Dictionary, start: Vector3i, fold: Vector3i) -> void:
	var player = session.player
	player.position = reached[start] + Vector3.UP*0.01
	player.velocity = Vector3.ZERO
	for i in 280:
		var previous: Vector3 = player.global_position
		player.simulate(Vector2.LEFT, false, false, 1.0/60, 1.0, true)
		session.objective.advance(1.0/60, previous, player.global_position, session.gate, player.half_height())
		reached[_cell(player.position)] = player.position
		await physics_frame
	_check(player.crawling and reached.has(fold), "crawl through the loose seam")
	var result: Dictionary = session.objective.results()
	_check(result.secrets == 1 and result.treasure == 1, "crawl scores a secret and pearl")
	for i in 280:
		player.simulate(Vector2.RIGHT, false, false, 1.0/60)
		await physics_frame
	_check(not player.crawling and player.position.x > -19.5, "stand again after the fold")
