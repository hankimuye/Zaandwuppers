extends "campaign_run.gd"
## Keyboard and mouse only. Dodge the first nip, then draw both guards at the lock.
var gnat
var sentry


func _track(count: int) -> void:
	for i in count:
		var to: Vector3 = gnat.head_center() - eyes.global_position
		var change := Vector2(angle_difference(player.rotation.y, atan2(-to.x, -to.z)),
				asin(to.normalized().y) - eyes.rotation.x)
		var mouse := InputEventMouseMotion.new()
		mouse.screen_relative = -(change * 0.28).limit_length(0.082) / game.SENSITIVITY
		root.push_input(mouse)
		await _wait(1)


func _watch(phase: int, limit: int) -> void:
	for i in limit:
		if gnat.phase == phase:
			return
		await _track(1)
	_check(false, "reach phase %d from %d" % [phase, gnat.phase])


func _burst() -> void:
	for i in 7:
		if gnat.sleeping:
			break
		_click()
		await _track(14)
		print("Shot ", fired, " tick ", ticks, " soak ", gnat._soak)
	_check(gnat.sleeping, "soak " + gnat.name)


func _solo() -> void:
	gnat = game.guards[0]
	await _watch(gnat.Phase.BRAKE, 120)
	await _track(12)
	_key(KEY_A, true)
	await _wait(25)
	_key(KEY_A, false)
	await _watch(gnat.Phase.RECOVER, 60)
	_check(peak == 0 and not gnat._nip.struck, "one walking sidestep slips past the siphon")
	await _track(21)
	await _burst()
	await _wait(28)
	_check(game.guards[1].alarm_left == 0.0 and sentry.alarm_left == 0.0, "lock pair stays local")


func _pair() -> void:
	gnat = game.guards[1]
	await _aim(gnat.splash_center())
	await _track(12)
	_click()
	await _track(6)
	_check(sentry.alarm_left > 0 and gnat.alarm_left > 0, "long shot brings both guards into play")
	for i in 150:
		if gnat.winding_up:
			break
		await _wait(1)
	_check(gnat.winding_up, "the Mogge stops across the lane")
	print("Mixed warning at ", ticks, " from ", gnat.position, " with Korrel ", sentry.position)
	await _track(15)
	await _watch(gnat.Phase.RECOVER, 58)
	_check(gnat._nip.struck and game.shield == 0, "standing still costs the shell")
	await _track(16)
	await _burst()
	await _go(-1.6, -7.2, -0.08)
	await _duel("Lockwatch")
	_check(throws >= 3 and game.shield == 0 and peak > 0, "overlapping pressure lands a second hit")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var mode := ["easy", "medium", "hard"].find(args[0] if not args.is_empty() else "medium")
	if mode < 0:
		quit(1)
		return
	game = load("res://mogge_trial.tscn").instantiate()
	game.difficulty = mode
	root.add_child(game)
	player = game.player
	eyes = game.eyes
	if "key" in args:
		await _go(2.4, -12.5)
		await _go(0, -16)
		await _go(1.7, 9.5)
		await _go(0, 15.5)
		_check(game.objective.complete and game.objective.results() == {"kills": 0, "secrets": 0, "treasure": 0},
				"key alone opens the return gate")
		print("Key only %.1f s, peak %d, attacks %d" % [ticks / 60.0, peak, throws])
		quit(1 if failed else 0)
		return
	sentry = game.guards[2]
	await _solo()
	await _go(-3.6, 5)
	_check(game.shield == 1, "collect the shell")
	await _go(3.15, 0.0)
	await _vat("Quayside")
	await _go(0, -1.7)
	await _pair()
	await _go(-3.4, -8.4)
	await _go(-5.6, -11, -0.22)
	await _go(0, -16)
	_check(game.objective.has_key, "key by the lock")
	await _go(3.65, -4)
	await _go(8, -4, -0.15)
	await _go(2.6, -4)
	await _go(0, 15.5)
	var score: Dictionary = game.objective.results()
	_check(game.objective.complete and score == game.objective.totals(), "both pearls and secret")
	_check(game.pistol.slot == 1, "pistol only")
	print("RESULT Reed Quay mode %d %.1f s, %.1f m, %d shots, %d attacks, peak %d, water %d " % [
			mode, ticks / 60.0, distance, fired, throws, peak, game.pistol.available()], score)
	await _wait(64)
	quit(1 if failed else 0)
