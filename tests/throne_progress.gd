extends "island_progress.gd"
## Staged contacts isolate the moving platform and final checkpoint.
## throne_run.gd covers the live journey with all enemies attacking.


func _fresh(label: String) -> void:
	var stage = game.session
	_check(game.current == 20 and stage.overlay.level_code == "4-5" and stage.difficulty == 2
			and stage.hero == game.heroes[1] and not stage.hand.boarded
			and not stage.objective.exit_guard.awake and not stage.gate.is_open()
			and stage.pistol.slot == Pistol.RIFLE and stage.pistol.water == 17, label)
	# Suppress attacks while testing the geometry. Keep all collision bodies.
	stage.guards.clear()


func _fall() -> void:
	var stage = game.session
	await _place(0, 25)
	_check(stage.hand.boarded, "contact starts the hand")
	await _ticks(60)
	stage._pause(true)
	var at: Vector3 = stage.player.position
	var then: float = stage.hand.rotation.y
	await _ticks(30)
	_check(stage.player.position == at and stage.hand.rotation.y == then, "pause freezes the ride")
	stage._pause(false)
	stage.shield = 3
	_key(KEY_D, true)
	await _ticks(100)
	_key(KEY_D, false)
	_check(stage.drowsiness == 100 and stage.shield == 3 and not stage.objective.complete
			and stage.overlay.defeat_title.contains("clock"), "fall ends the attempt through a full shield")
	_check(game.route.completed == 19 and not stage.overlay.saved, "a fall never commits a result")


func _finish_throne() -> void:
	var stage = game.session
	var boss = stage.objective.exit_guard
	_check(not boss.splashable(), "no rifle or rocket shortcut from the starting side")
	await _place(0, -34)
	_check(not boss.awake, "unqualified contact cannot bypass the clock")
	await _place(0, 25)
	await _place(0, 30)
	_check(not stage.hand.boarded, "stepping back keeps the hand in reach")
	await _place(0, 24)
	var start: float = stage.player.position.length()
	await _ticks(850)
	_check(stage.hand.docked and absf(stage.player.position.length() - start) < 0.3
			and stage.player.position.z < -23 and stage.player.is_on_floor(),
			"the physical hand carries a standing rider from VI to XII")
	_check(not boss.awake, "wait on the opposite bank")
	_key(KEY_W, true)
	await _ticks(98)
	_key(KEY_W, false)
	_check(boss.awake and boss.splashable() and not stage.gate.is_open(), "step ashore to fight")
	boss.soak(1000)
	await _ticks(65)
	_check(boss.sleeping and stage.gate.is_open() and not stage.objective.complete,
			"victory opens the rear door without scoring the unwalked exit")
	await _place(0, -76.45)
	_key(KEY_W, true)
	await _ticks(24)
	_key(KEY_W, false)
	_check(stage.objective.complete, "walk out behind the throne")


func _run() -> void:
	var seed := Library.Save.new()
	seed.route.completed = 19
	var gun := Pistol.new(null, 1, 1, true, true)
	gun.collect_weapon(Pistol.RIFLE)
	gun.water = 17
	seed.gear = Library.Save.Gear.new(gun, 0, 0.0)
	var save := Library.Save.new()
	_check(Library.begin(save, 1, 2, seed) == "", "write the last checkpoint")
	ids[2] = save.id
	await _launch(2)
	_fresh("load 4-5 with Naatjen, rifle and Hard")
	_check(Library._location(19) == "4-5 · The Sandman's Throne", "named save")
	await _fall()
	await _tap(KEY_R)
	_fresh("retry from the same checkpoint")
	await _finish_throne()
	_check(game.route.completed == 20 and game.session.overlay.saved
			and game.session.overlay.result_title == "Campaign complete" and game.save.gear == null,
			"save a complete campaign without pending gear")
	var generation: int = game.save.generation
	await _tap(KEY_R)
	_check(game.replay and _fresh_pistol(game.session), "replay starts with pistol")
	game.session.guards.clear()
	await _finish_throne()
	_check(not game.session.overlay.saved and game.save.generation == generation, "replay protects save")
	await _launch(2)
	_check(game.current == 0 and game.route.completed == 20 and Library._location(20) == "Campaign complete",
			"reload the completed campaign in the courtyard")
	game.free()
	for row in Library.games():
		if row.id == ids[2]:
			_check(Library.erase(row) == "", "remove only the test profile")
	print("Throne progress failures ", failures)
	quit(1 if failures else 0)
