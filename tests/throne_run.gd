extends "campaign_run.gd"
## Play from the normal spawn using the starting water pistol and ordinary inputs.
const Map := preload("res://sandman_throne_trial.tscn")
var dives := 0
var _diving := {}


func _observe_tick() -> void:
	await super()
	for moth in game.guards:
		if moth.species == "Kraolesketer":
			if moth.sand.visible and not _diving.get(moth, false):
				dives += 1
			_diving[moth] = moth.sand.visible


func _report(label: String) -> void:
	print(label, " ", ticks/60.0, " ", player.position, " fatigue ", game.drowsiness,
			" shield ", game.shield, " water ", game.pistol.available(), " dives ", dives)


func _run() -> void:
	game = Map.instantiate()
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		game.difficulty = ["easy", "medium", "hard"].find(args[0])
	root.add_child(game)
	player = game.player
	eyes = game.eyes
	var boss = game.objective.exit_guard
	await _wait(8)
	await _go(0, 24, -0.22)
	_report("Board")
	_check(game.hand.boarded and not boss.awake, "board before the king wakes")
	for tick in 880:
		if game.hand.docked:
			break
		await _wait(1)
		if tick%120 == 0:
			_report("Ride")
	_check(game.hand.docked and not boss.awake and dives > 0, "cross under attack")
	_report("Dock")
	await _go(0, -34)
	_check(boss.awake and not game.gate.is_open(), "Klaas Vaak guards the last gate")
	_report("Awake")
	if game.difficulty == 2:
		# Take the east double damage to stay within the starting tank and pack.
		await _go(3, -40)
		await _go(24, -41)
		_report("Power")
		await _go(12, -44)
		await _go(0, -43)
		_report("Return")
	else:
		await _go(-6, -41)
	await _go(0, -52, 0.3)
	_report("Fight")
	await _aim(boss.head_center())
	_key(KEY_SHIFT, true)
	for tick in 900:
		if boss.sleeping or game.pistol.available() == 0:
			break
		if tick == 0 or tick % 70 == 35:
			var right := (tick + 35) % 140 < 70
			_key(KEY_D, right)
			_key(KEY_A, not right)
		var to: Vector3 = boss.head_center() - eyes.global_position
		var change := Vector2(angle_difference(player.rotation.y, atan2(-to.x, -to.z)),
				asin(to.normalized().y) - eyes.rotation.x)
		var mouse := InputEventMouseMotion.new()
		mouse.screen_relative = -change.limit_length(0.08) / game.SENSITIVITY
		root.push_input(mouse)
		if game.pistol.ready_to_fire() and to.length() < 10:
			_click()
		await _wait(1)
	for key in [KEY_A, KEY_D, KEY_SHIFT]:
		_key(key, false)
	await _wait(8)
	_report("Last shot")
	_check(boss.sleeping and boss.sand.shots > 0, "defeat the king under fire")
	await _go(7, -54)
	await _go(7, -73)
	await _go(0, -73)
	await _go(0, -78)
	_check(game.objective.complete and game.pistol.slot == game.pistol.STARTER,
			"cross the threshold with the pistol")
	print("RESULT mode ", game.difficulty, " seconds ", ticks/60.0, " distance ", distance,
			" shots ", fired, " bombs ", boss.sand.shots, " peak ", peak, " end ", game.drowsiness)
	quit(1 if failed else 0)
