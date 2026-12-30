extends "campaign_run.gd"
## Live keyboard and mouse run. Draw each shell into a bash, dodge at
## walking speed and take the flank before the next turn.
const Bearer := preload("res://campaign/inkel.gd")
var crab: Bearer
var sentry


func _track(count: int, shell := false) -> void:
	for i in count:
		var point := crab.shell_center() if shell else crab.head_center()
		var to := point - eyes.global_position
		var change := Vector2(angle_difference(player.rotation.y, atan2(-to.x, -to.z)),
				asin(to.normalized().y) - eyes.rotation.x)
		var mouse := InputEventMouseMotion.new()
		mouse.screen_relative = -(change * 0.30).limit_length(0.085) / game.SENSITIVITY
		root.push_input(mouse)
		await _wait(1)


func _dodge(side: Key) -> void:
	for i in 145:
		if crab.winding_up:
			break
		await _track(1, true)
	_check(crab.winding_up, "see the shell flash")
	print("Warning ", ticks, " at ", crab.position, " player ", player.position, " partner ", sentry.position)
	await _track(11, true)
	_key(side, true)
	await _track(42)
	_key(side, false)
	for i in 56:
		if crab.phase == Bearer.Phase.REST:
			break
		await _track(1)
	_check(crab.phase == Bearer.Phase.REST and not crab._shove.struck, "sidestep " + crab.name)
	print("Miss ", ticks, " at ", crab.position, " player ", player.position)
	await _track(6)


func _fight(index: int, side: Key, stop := false) -> void:
	crab = game.guards[index]
	await _track(18, true)
	_click()
	await _track(6, true)
	_check(crab._soak == 0 and crab.alarm_left > 0, "shell stops the first jet")
	_check((sentry.alarm_left > 0) == (index == 1), "only the nearby Korrel answers the splash")
	await _dodge(side)
	var hard: bool = game.difficulty == 2
	for i in 10:
		if crab.sleeping:
			break
		# Circle past the rim in the open court. At the narrow arch take
		# two openings so the second dodge leads away from the buttress.
		if hard and index == 0 and i == 1 and not stop:
			_key(side, true)
		if hard and index == 1 and i == 6:
			await _dodge(KEY_A)
		_click()
		await _track(13)

	_key(side, false)
	if stop:
		await _track(42)
		_check(not crab.sleeping and crab._soak == 12 and crab._shove.struck
				and game.drowsiness == Bearer.Shove.HIT and throws == 2,
				"standing still after one dodge lets the shell turn and counter")
		print("RESULT Stand still after dodge: soak ", crab._soak, " drowsiness ", game.drowsiness)
		return
	_check(crab.sleeping, "soak " + crab.name)
	print("Soaked ", crab.name, " ", ticks, " water ", game.pistol.available(),
			" drowsiness ", game.drowsiness, " shield ", game.shield, " attacks ", throws)
	await _wait(26)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var mode := ["easy", "medium", "hard"].find(args[0] if not args.is_empty() else "medium")
	if mode < 0:
		quit(1)
		return
	game = load("res://inkel_trial.tscn").instantiate()
	game.difficulty = mode
	root.add_child(game)
	player = game.player
	eyes = game.eyes
	sentry = game.guards[2]
	if "key" in args:
		await _go(-2.5, 6)
		await _go(-2.5, -4)
		await _go(-1.6, -13)
		await _go(0, -20)
		await _go(2.5, -13)
		await _go(2.5, 4)
		await _go(0, 17.6)
		_check(game.objective.complete and game.objective.results() == {
				"kills": 0, "secrets": 0, "treasure": 0}, "key alone opens the return gate")
		print("RESULT Key only %.1f s, peak %d, attacks %d" % [ticks / 60.0, peak, throws])
		quit(1 if failed else 0)
		return
	headshot_reserve = 12
	if mode == 2 and "stop" in args:
		await _fight(0, KEY_A, true)
		quit(1 if failed else 0)
		return
	await _fight(0, KEY_A)
	await _go(-4, 9)
	_check(game.shield == 2, "take the coral shell")
	await _go(-3.3, 0)
	await _vat("West")
	await _go(0, -0.5)
	await _go(0, -4)
	await _fight(1, KEY_D)
	await _go(3.2, -8)
	await _vat("EastOuter")
	await _go(0, -9)
	await _duel("Outrider")
	await _go(-6, -16)
	await _go(-7.65, -18.7)
	await _go(0, -20)
	_check(game.objective.has_key, "take the key")
	await _go(6.5, -12)
	await _go(8, -9)
	await _go(8, -4)
	await _go(8, -1.5)
	await _go(6, 1)
	await _go(0, 7)
	await _go(0, 17.6)
	var score: Dictionary = game.objective.results()
	_check(game.objective.complete and score == game.objective.totals(), "all guards, pearls and secret")
	_check(game.pistol.slot == 1 and throws >= 3, "pistol only under fire")
	print("RESULT Shell Jetty mode %d %.1f s, %.1f m, %d shots, %d attacks, peak %d, water %d " % [
			mode, ticks / 60.0, distance, fired, throws, peak, game.pistol.available()], score)
	await _wait(64)
	quit(1 if failed else 0)
