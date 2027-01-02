extends "guard_trial.gd"
## Staged checks alongside the continuous pistol fight in skallebieter_run.gd.
const Trial := preload("res://skallebieter_trial.tscn")


func _summon(mode: int) -> void:
	await _load_trial(Trial, mode)
	var boss = game.guards[0]
	boss.soak(100)
	_check(not boss.splashable() and not boss.awake and not boss.sleeping and not boss.visible,
			"no early hits on the hidden guardian")
	game.player.position = Vector3(0, 6.01, -32)
	await _step(25)
	var low: Vector3 = boss.head_center()
	_check(boss.visible and not boss.splashable() and game.objective.has_key
			and not game.objective.exit_ready, "key starts the rise with exit closed")
	game._pause(true)
	await _step(16)
	_check(boss.head_center().is_equal_approx(low) and boss.sand.shots == 0, "pause freezes rise")
	game._pause(false)
	await _step(48)
	_check(boss.splashable() and boss.head_center().y > low.y + 1 and not game.gate.is_open(),
			"raised head exposed, key alone cannot start the tide")


func _run() -> void:
	for mode in 3:
		await _summon(mode)
		var boss = game.guards[0]
		for i in 350:
			await _step()
			if game.drowsiness >= 100 or (boss.sand.shots >= 3 + mode and not boss.sand.visible):
				break
		_check(boss.sand.shots == 3 + mode, "first volley on mode %d" % mode)
		_check(game.drowsiness == (75 if mode == 0 else 100),
				"standing still at the key takes %d%% drowsiness on mode %d" % [game.drowsiness, mode])
	await _summon(2)
	var guard = game.guards[0]
	game.player.position = Vector3(8, 6.01, -34)
	await _step(140)
	_check(guard.sand.shots == 0, "pillar covers the east refill")
	game.player.position = Vector3(-8, 6.01, -34)
	await _step(140)
	_check(guard.sand.shots == 0, "pillar covers the west refill")
	game.player.position = Vector3(0, 6.01, -34)
	await _step(60)
	_check(guard.sand.shots == 1, "first shot after leaving cover")
	if guard.sand.shots == 1:
		var bomb = guard.sand.bombs[0]
		var point: Vector3 = bomb.global_position
		game._pause(true)
		await _step(30)
		_check(point == bomb.global_position and guard.sand.shots == 1, "pause freezes flight")
		game._pause(false)
		var water_before: int = game.pistol.water
		_shoot(point)
		_check(bomb._target.collision_layer == 0 and game.pistol.slot == game.Pistol.STARTER \
				and game.pistol.water == water_before - 1, "intercept a live bomb with one pistol shot")
		await _step(38)
		_check(guard.sand.shots > 1, "interception leaves the volley running")
		guard.soak(100)
		guard.awaken()
		await _step(65)
		var safe: bool = guard.sleeping and not guard.splashable() and not guard.sand.visible
		for other in guard.sand.bombs:
			safe = safe and other._target.collision_layer == 0
		_check(safe and game.drowsiness == 0 and game.gate.is_open() and game.objective.results().kills == 1,
				"guardian falls once, cancels remaining bombs and opens the exit")
	print("Skallebieter ", checks, " checks, ", failures, " failures")
	quit(1 if failures else 0)
