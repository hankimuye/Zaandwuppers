extends "mine_floor.gd"
## Survey the two standing routes before and after the rail moves. Crawl space
## is measured separately with the actual player and stays out of both areas.


func _run() -> void:
	session = load("res://midnight_nursery_trial.tscn").instantiate()
	session.difficulty = session.Watch.Difficulty.HARD
	root.add_child(session)
	session.set_physics_process(false)
	await _ticks(4)
	_guard_clearance()
	var reached := _walking_surface(session.player)
	var area := reached.size() * CELL * CELL
	_check(area >= MIN_AREA, "%.2f m² connected at %.2f m spacing with rail raised" % [area, CELL])
	_flights(reached, [
		[Vector3(-23, 0, 34), Vector3(-23, 6, 20)],
		[Vector3(23, 0, 34), Vector3(23, 6, 20)],
		[Vector3(-31, 0, -34), Vector3(-31, 6, -20)],
		[Vector3(31, 0, -34), Vector3(31, 6, -20)],
		[Vector3(-21, 6, 18), Vector3(-21, 12, 4)],
		[Vector3(21, 6, 18), Vector3(21, 12, 4)],
	], [Vector3(-19, 6, -5), Vector3(-19, 12, -5), Vector3(19, 6, -5), Vector3(19, 12, -5)])
	_check(_crossing(reached, 6, -12), "lower walk connects the two bunks")
	_check(not reached.has(_cell(Vector3(0, 12, 0))), "raised bed rail leaves a gap")
	var handle = session.objective.handle
	var at := _cell(handle.to_global(Vector3(0, 0, 1.25)))
	_check(reached.has(at) and session.objective.focus(reached[at] + Pistol.EYE,
			-handle.global_basis.z) == handle, "walk to and operate the west lever before crossing")
	var key := _cell(session.objective.get_node("GalleryKey").global_position - Vector3.UP * 1.15)
	_check(reached.has(key), "east key reachable before the lever")
	_check(reached.has(_cell(Vector3(-42, 0, -52))), "exit approach reachable before release")
	session.objective.rail.lower(2.0)
	await _ticks(3)
	reached = _walking_surface(session.player)
	var lowered := reached.size() * CELL * CELL
	_check(lowered > area, "%.2f m² connected with rail lowered" % lowered)
	_check(_crossing(reached, 12, 0), "continuous upper shortcut from bunk to bunk")
	_check(_crossing(reached, 6, -12) and _crossing(reached, 0, 0), "lower routes stay open")

	var start := _cell(Vector3(36, 0, -4))
	var pearl := _cell(Vector3(48, 0, -4))
	_check(reached.has(start) and not reached.has(pearl), "chest pearl needs a crawl")
	if reached.has(start):
		await _crawl(reached, start, pearl)
	var treasures: Array = session.objective.get_node("Treasures").get_children()
	_check(treasures.size() == 4, "four treasure pearls")
	for item in treasures:
		_check(reached.has(_cell(item.global_position - Vector3.UP * 0.75)), "reach " + item.name)
	_check(session._crates.size() == 10 and session._vats.size() == 27, "ten crates and 27 refill sites")
	_supplies(reached, [session.blaster, session.twin, session.launcher, session.rotary, session.rocket])
	print("Midnight Nursery floor failures ", failures)
	quit(1 if failures else 0)


func _crossing(reached: Dictionary, y: int, z: int) -> bool:
	for i in range(-36, 37):
		if not reached.has(_cell(Vector3(i * CELL, y, z))):
			return false
	return true


func _crawl(reached: Dictionary, start: Vector3i, pearl: Vector3i) -> void:
	var player = session.player
	player.position = reached[start] + Vector3.UP * 0.01
	player.velocity = Vector3.ZERO
	for i in 380:
		var previous: Vector3 = player.global_position
		player.simulate(Vector2.RIGHT, false, false, 1.0 / 60, 1.0, true)
		session.objective.advance(1.0 / 60, previous, player.global_position, session.gate, player.half_height())
		reached[_cell(player.position)] = player.position
		await physics_frame
	_check(player.crawling and reached.has(pearl), "crawl under the brass latch to the pearl")
	var result: Dictionary = session.objective.results()
	_check(result.secrets == 1 and result.treasure == 1, "toy chest scores one secret and one pearl")
	for i in 350:
		player.simulate(Vector2.LEFT, false, false, 1.0 / 60)
		await physics_frame
	_check(not player.crawling and player.position.x < 38.5, "stand after leaving the chest")
