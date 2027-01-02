extends "island_progress.gd"
## Staged contacts with real switch input and isolated campaign saves.
## See last_chime_run.gd for continuous live play.
var reports: Array[Vector3] = []


func _fresh_tower(label: String) -> void:
	var stage = game.session
	_check(game.current == 19 and stage.overlay.level_code == "4-4" and stage.difficulty == 2
			and stage.hero == game.heroes[1] and not stage.objective.wound
			and not stage.objective.has_key and stage.objective.held == 0
			and not stage.gate.is_open() and stage.pistol.slot == Pistol.ROCKET
			and stage.pistol.water == 17, label + " with Naatjen, Hard and the rocket launcher")


func _handle(id: String) -> void:
	var goal = game.session.objective
	reports.clear()
	goal.sounded.connect(reports.append)
	var lever = goal.get_node("Levers/" + id)
	var use_at: Vector3 = lever.to_global(Vector3(0, 0, 1.45))
	game.session.player.rotation.y = lever.global_rotation.y
	game.session.eyes.rotation.x = -0.29
	await _place(use_at.x, use_at.z, use_at.y)
	await _tap(KEY_E)
	_check(goal.wound and goal.levers[0].pulled and goal.levers[1].pulled
			and not goal.exit_ready, id + " winds both handles once")
	_check(goal.operate(lever) == "" and reports == [lever.global_position],
			"only the operated handle makes a sound, once")


func _strike() -> void:
	var stage = game.session
	var goal = stage.objective
	await _place(0, -24, 12)
	await _place(3.5, -24, 18)
	_check(goal.held == 0 and not goal.swinging, "ignore the lower floor and the outer rim")
	await _place(0, -24, 18)
	await _ticks(45)
	var partial: float = goal.held
	await _place(4, -24, 18)
	await _ticks(8)
	_check(partial > 0 and is_equal_approx(goal.held, partial) and not goal.swinging,
			"leaving the plate pauses the turn")
	await _place(0, -24, 18)
	for i in 245:
		if goal.swinging:
			break
		await _ticks(1)
	_check(goal.swinging and not goal.exit_ready and not stage.gate.is_open(),
			"the clapper has to reach the bell")
	await _ticks(32)
	_check(goal.exit_ready and not goal.complete, "the strike releases the gate")
	await _ticks(52)
	_check(reports.size() == 2 and reports[1] == goal.plate.global_position,
			"one sound report at the bell across two visits")
	_check(stage.gate.is_open() and not goal.complete, "only crossing the gate scores")
	stage.player.rotation.y = 0
	await _place(0, -41.5, 18)
	_key(KEY_W, true)
	await _ticks(22)
	_key(KEY_W, false)


func _run() -> void:
	var seed := Library.Save.new()
	seed.route.completed = 17
	var gun := Pistol.new(null, 1, 1, true, true)
	gun.collect_weapon(Pistol.ROCKET)
	gun.water = 17
	seed.gear = Library.Save.Gear.new(gun, 0, 0.0)
	var save := Library.Save.new()
	_check(Library.begin(save, 1, 2, seed) == "", "write a Lost Slippers entry")
	ids[2] = save.id
	await _launch(2)
	_check(game.current == 18, "resume 4-3")
	for arch in game.session.objective.get_node("Pairs").get_children():
		var at: Vector3 = arch.global_position
		await _place(at.x, at.z, at.y)
	await _finish()
	await _tap(KEY_ENTER)
	_fresh_tower("enter after Lost Slippers")
	_check(Library._location(18) == "4-4 · Last Chime", "load menu names the tower")
	await _handle("Inside")
	await _place(0, -24, 18)
	_check(game.session.objective.held == 0, "lever alone does not start the bell")
	game.session.drowsiness = 100
	await _tap(KEY_R)
	_fresh_tower("retry")
	await _place(-32, -28)
	await _place(0, -24, 18)
	_check(game.session.objective.held == 0, "key alone does not start the bell")
	await _launch(2)
	_fresh_tower("reload")
	await _place(7, 11, 12)
	await _place(0, 11, 12)
	var score: Dictionary = game.session.objective.results()
	_check(game.session.pistol.slot == Pistol.RIFLE and score.secrets == 1
			and score.treasure == 1, "rifle and pearl behind the dial")
	await _handle("Outside")
	await _place(-32, -28)
	await _strike()
	_check(game.session.objective.complete and game.route.completed == 19
			and game.session.overlay.saved and game.session.overlay.next_level == "4-5",
			"save the entry to the last level")
	var saved: int = game.save.generation
	await _tap(KEY_R)
	_check(game.replay and _fresh_pistol(game.session), "replay with a fresh pistol")
	await _place(-32, -28)
	await _handle("Inside")
	await _strike()
	_check(game.session.objective.complete and not game.session.overlay.saved
			and game.save.generation == saved, "leave the original checkpoint alone")
	await _launch(2)
	_check(game.current == 20 and game.session.pistol.slot == Pistol.RIFLE
			and game.session.difficulty == 2 and game.session.hero == game.heroes[1],
			"restore 4-5 with rifle and original profile")
	game.free()
	for row in Library.games():
		if row.id == ids[2]:
			_check(Library.erase(row) == "", "remove the staged save")
	print("Last Chime checkpoint failures ", failures)
	quit(1 if failures else 0)
