extends "stien_run.gd"
## Short approach on the real overlook. Use only input from spawn to the gate.


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	mode = ["easy", "medium", "hard"].find(args[0] if not args.is_empty() else "medium")
	if mode < 0:
		quit(1)
		return
	game = load("res://skallebieter_trial.tscn").instantiate()
	game.difficulty = mode
	root.add_child(game)
	player = game.player
	eyes = game.eyes
	var boss = game.objective.exit_guard
	await _wait(24)
	_check(not boss.awake and not boss.splashable(), "dormant at spawn")
	_key(KEY_W, true)
	await _wait(55)
	_key(KEY_W, false)
	await _wait(10)
	_check(boss.awake and not game.gate.is_open(), "key summons the guardian")
	await _aim(boss.head_center())
	await _duel_boss(boss)
	_check(boss.sleeping and game.objective.exit_ready, "guardian defeated")
	await _wait(70)
	_check(game.gate.is_open() and not boss.sand.visible, "gate opens and all bombs stop")
	print("WIN mode ", mode, " ticks ", ticks, " shots ", fired, " bombs ", boss.sand.shots,
			" peak ", peak, " water ", game.pistol.available())
	await _go(0, -32)
	await _go(0, -17, -0.30)
	await _go(0, -7)
	_check(game.objective.complete and game.objective.results().kills == 1, "one sub-boss, one exit")
	quit(1 if failed else 0)
