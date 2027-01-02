extends "island_progress.gd"
## Staged interactions and real checkpoint writes in an isolated user directory.
## lost_slippers_run.gd walks both routes under fire instead.


func _fresh_room(label: String) -> void:
	var stage = game.session
	_check(game.current == 18 and stage.overlay.level_code == "4-3" and stage.difficulty == 2
			and stage.hero == game.heroes[1] and stage.objective.pairs == [0, 0]
			and not stage.gate.is_open() and stage.pistol.slot == Pistol.RIFLE
			and stage.pistol.water == 17, label + " with Naatjen, Hard and the scoped rifle")


func _match(order: Array) -> void:
	var goal = game.session.objective
	for id in order:
		var at: Vector3 = goal.get_node("Pairs/" + id).global_position
		await _place(at.x, at.z, at.y)
		_check(goal.exit_ready == (id == order.back()) and not goal.complete,
				"only the final pad unlocks the gate after " + id)
	await _ticks(60)
	_check(game.session.gate.is_open() and not goal.complete, "walk out to score")
	await _finish()


func _run() -> void:
	var seed := Library.Save.new()
	seed.route.completed = 16
	var gun := Pistol.new(null, 1, 1, true, true)
	gun.collect_weapon(Pistol.RIFLE)
	gun.water = 17
	seed.gear = Library.Save.Gear.new(gun, 0, 0.0)
	var save := Library.Save.new()
	_check(Library.begin(save, 1, 2, seed) == "", "write a Nursery entry")
	ids[2] = save.id
	await _launch(2)
	_check(game.current == 17, "resume 4-2")
	await _finish()
	await _tap(KEY_ENTER)
	_fresh_room("enter after Midnight Nursery")
	_check(Library._location(17) == "4-3 · Lost Slippers", "campaign menu names this level")
	await _place(26, 6)
	await _place(-26, 38)
	_check(game.session.objective.pairs == [0, 0], "ignore the floor below and a near miss")
	await _place(-26, 35)
	await _place(-26, 39)
	await _place(-26, 35)
	_check(game.session.objective.pairs == [1, 0] and not game.session.objective.exit_ready,
			"repeated crossings count once")
	game.session.drowsiness = 100.0
	await _tap(KEY_R)
	_fresh_room("retry")
	await _place(0, -23)
	await _launch(2)
	_fresh_room("reload")
	await _match(["HighMoon", "LowSun", "LowMoon", "HighSun"])
	_check(game.session.objective.complete and game.route.completed == 18
			and game.session.overlay.saved and game.session.overlay.next_level == "4-4",
			"complete both pairs and save the next entry")
	var saved: int = game.save.generation
	await _tap(KEY_R)
	_check(game.replay and game.session.objective.pairs == [0, 0] and _fresh_pistol(game.session),
			"replay with empty pairs and a fresh pistol")
	await _match(["LowMoon", "HighMoon", "HighSun", "LowSun"])
	_check(game.session.objective.complete and not game.session.overlay.saved
			and game.save.generation == saved, "leave the original checkpoint alone")
	await _launch(2)
	_check(game.current == 19 and game.session.pistol.slot == Pistol.RIFLE
			and game.session.difficulty == 2 and game.session.hero == game.heroes[1],
			"resume 4-4 with the original profile and rifle")
	game.free()
	for row in Library.games():
		if row.id == ids[2]:
			_check(Library.erase(row) == "", "remove the staged save")
	print("Lost Slippers checkpoint failures ", failures)
	quit(1 if failures else 0)
