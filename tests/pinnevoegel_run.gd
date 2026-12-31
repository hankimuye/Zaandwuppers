extends "mine_run.gd"
## Play through both courts with keyboard and mouse events. Let the first
## butterfly help its partner, then catch the second during the wingbeats.
const Butterfly := preload("res://campaign/pinnevoegel.gd")
var dries := 0
var stops := 0


func _dried() -> void:
	dries += 1
	print("%.2f s  dried " % (ticks / 60.0), dries)


func _interrupted() -> void:
	stops += 1
	print("%.2f s  interrupted " % (ticks / 60.0), stops)


func _pair(id: String, partner: String, watch: bool) -> void:
	var bird: Butterfly = game.get_node("Encounter/Guards/" + id)
	var guard = game.get_node("Encounter/Guards/" + partner)
	bird.dried.connect(_dried)
	bird.interrupted.connect(_interrupted)
	await _aim(_eyes_of(guard))
	_click()
	await _wait(6)
	_check(guard._soak > 0 and not guard.sleeping, "leave " + partner + " damp")
	var damp: int = guard._soak
	for tick in 300:
		if bird.phase == Butterfly.Phase.FAN:
			break
		await _follow(bird, 1)
	_check(bird.phase == Butterfly.Phase.FAN, "see " + id + " fan")
	print("%.2f s  " % (ticks / 60.0), id, " fanning ", partner, " at ", guard.position)
	if watch:
		for tick in 180:
			if dries > 0:
				break
			await _follow(bird, 1)
		_check(dries == 1 and guard._soak < damp, "the first partner loses soak")
	await _follow(bird, 18)
	for tick in 300:
		if bird.sleeping:
			break
		var to := bird.head_center() - eyes.global_position
		if to.length() < 9.95 and -eyes.global_basis.z.dot(to.normalized()) > 0.999 \
				and game.pistol.ready_to_fire() and game.pistol.available() > 0:
			_click()
		await _follow(bird, 1)
	_check(bird.sleeping, "soak " + id)
	if not watch:
		_check(stops == 1 and dries == 1 and guard._soak == damp, "the second partner stays damp")
	print("%.2f s  " % (ticks / 60.0), id, " asleep, water ", game.pistol.available(),
			" drowsiness ", game.drowsiness)
	await _duel(partner)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	mode = ["easy", "medium", "hard"].find(args[0] if not args.is_empty() else "medium")
	if mode < 0:
		quit(1)
		return
	game = load("res://pinnevoegel_trial.tscn").instantiate()
	game.difficulty = mode
	root.add_child(game)
	player = game.player
	eyes = game.eyes
	headshot_reserve = 18
	var skip := args.size() > 1 and args[1] == "key"
	if skip:
		await _go(0, -6)
		await _go(-2.2, -15.5)
	else:
		await _go(-3.2, 14.4)
		await _go(-2, 11)
		await _pair("Loom", "Weaver", true)
		await _go(6, 11)
		await _go(11, 9)
		await _go(9.6, 5)
		await _vat("EastBed")
		await _go(0, 1.5)
		_check(game.shield == 2, "take the coral shell")
		await _go(0, -4)
		await _go(1, -7, 0.1)
		await _pair("Satin", "Spinner", false)
		await _go(3, -11)
		await _duel("Needle")
		await _go(-10, -9)
		await _go(-17, -12)
		await _go(-10, -12)
	await _go(0, -22)
	_check(game.objective.has_key, "take the key under the crescent")
	if skip:
		await _go(-2.2, -10)
	await _go(0, -6)
	await _go(0, 4)
	await _go(0, 21.6)
	var score: Dictionary = game.objective.results()
	if skip:
		_check(game.objective.complete and fired == 0 and score == {"kills": 0, "secrets": 0, "treasure": 0},
				"key alone opens the exit")
	else:
		_check(game.objective.complete and score == game.objective.totals(), "all guards, pearls and secret")
		_check(game.pistol.slot == 1 and throws > 0, "pistol under fire")
	print("RESULT Moon Court mode %d %.1f s, %.1f m, %d shots, %d attacks, peak %d, water %d " % [
			mode, ticks / 60.0, distance, fired, throws, peak, game.pistol.available()], score)
	await _wait(78)
	quit(1 if failed else 0)
