extends "campaign_run.gd"
## A complete run with input only. Dodge a first pass and counter on the next.
var moth


func _track(count: int) -> void:
	for i in count:
		var to: Vector3 = moth.head_center() - eyes.global_position
		var change := Vector2(angle_difference(player.rotation.y, atan2(-to.x, -to.z)),
				asin(to.normalized().y) - eyes.rotation.x)
		var mouse := InputEventMouseMotion.new()
		mouse.screen_relative = -(change * 0.28).limit_length(0.082) / game.SENSITIVITY
		root.push_input(mouse)
		await _wait(1)


func _watch(phase: int, limit: int) -> void:
	for i in limit:
		if moth.phase == phase:
			return
		await _track(1)
	_check(false, "reach phase %d from %d" % [phase, moth.phase])


func _evade(key: Key) -> void:
	await _watch(moth.Phase.DIVE, 90)
	print("Dive ", throws, " at ", ticks, " from ", moth.position, " towards ", player.position)
	_key(key, true)
	await _wait(23)
	_key(key, false)
	await _watch(moth.Phase.FLARE, 50)
	_check(peak == 0 and not moth._dive.struck, "walk clear of the dive")
	await _track(17)


func _burst(shots: int) -> void:
	for i in shots:
		if moth.sleeping:
			break
		_click()
		await _track(13)
		print("Shot ", fired, " tick ", ticks, " soak ", moth._soak)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var mode := ["easy", "medium", "hard"].find(args[0] if not args.is_empty() else "medium")
	if mode < 0:
		quit(1)
		return
	game = load("res://kraolesketer_trial.tscn").instantiate()
	game.difficulty = mode
	root.add_child(game)
	player = game.player
	eyes = game.eyes
	moth = game.guards[0]
	await _watch(moth.Phase.HOVER, 130)
	await _evade(KEY_A)
	await _burst(1)
	_check(moth._soak == 2 and not moth.sleeping, "exposed face after a miss")
	await _watch(moth.Phase.HOVER, 320)
	await _track(12)
	await _burst(1)
	_check(moth._soak == 4, "face exposed during hover")
	await _evade(KEY_D)
	await _burst(4)
	_check(moth.sleeping and throws == 2 and peak == 0, "end the second pass without taking a hit")
	await _wait(38)
	await _go(-4, 6)
	_check(game.shield == 1, "collect the shell")
	await _go(-4, -6)
	await _go(-8, -6)
	await _go(-4, -6)
	await _go(0, -10)
	_check(game.objective.has_key, "key below the twin lamps")
	await _go(4, 2)
	await _go(8, 2)
	await _go(4, 2)
	await _go(0, 10)
	await _go(0, 15)
	var score: Dictionary = game.objective.results()
	_check(game.objective.complete and score == game.objective.totals(), "both pearls and secret")
	_check(game.pistol.slot == 1 and game.pistol.available() == 12 - fired, "pistol only")
	print("RESULT Lamp Gallery mode %d %.1f s, %.1f m, %d shots, %d dives, peak %d, water %d " % [
			mode, ticks / 60.0, distance, fired, throws, peak, game.pistol.available()], score)
	await _wait(64)
	quit(1 if failed else 0)
