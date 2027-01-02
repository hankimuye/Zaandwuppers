extends "mine_run.gd"
## Keyboard and mouse only. Climb the bunks, cross the folding rail and find the ship.
func _fight(id: String) -> void:
	var enemy = game.get_node("Encounter/Guards/" + id)
	await _aim(enemy.head_center())
	for tick in 240:
		if enemy.sleeping:
			break
		var to: Vector3 = enemy.head_center() - eyes.global_position
		if to.length() < 9.95 and -eyes.global_basis.z.dot(to.normalized()) > 0.999 \
				and game.pistol.ready_to_fire() and game.pistol.available() > 0:
			_click()
		await _follow(enemy, 1)
	_check(enemy.sleeping, "soak " + id + " at " + str(enemy.position))


func _report(label: String) -> void:
	# Measure the gap between remembering the player and being close enough
	# for a pistol fight. This sample never influences movement or aim.
	var hunting := 0
	var close := 0
	var reach: float = game.pistol.WEAPONS[game.pistol.STARTER].reach
	for guard in game.guards:
		if guard.sleeping or not guard.hunt.committed:
			continue
		hunting += 1
		var point: Vector3 = guard.splash_center()
		if point.distance_to(eyes.global_position) <= reach and guard._clear(point, eyes.global_position):
			close += 1
	print(label, "  %.2f s  " % (ticks / 60.0), player.position, "  drowsiness ", game.drowsiness,
			" water ", game.pistol.available(), " shots ", fired, " attacks ", throws,
			" hunting ", hunting, " clear within pistol reach ", close)
	_check(game.pistol.slot == game.pistol.STARTER, "only the starter pistol")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	mode = ["easy", "medium", "hard"].find(args[0] if not args.is_empty() else "medium")
	if mode < 0:
		quit(1)
		return
	game = load("res://midnight_nursery_trial.tscn").instantiate()
	game.difficulty = mode
	root.add_child(game)
	player = game.player
	eyes = game.eyes
	await _wait(8)
	var east := "east" in args
	await _go(0,40)
	await _fight("SailorWing")
	await _duel("Sailor")
	_report("Horse")
	var side := 1 if east else -1
	await _go(0,38)
	await _go(23*side,38)
	await _go(22*side,19)
	_report("Footboard")
	await _go(21*side,2)
	_report("Upper bunk")
	if east:
		await _go(19,1)
		await _go(19,-12)
		await _go(31,-12)
		_check(game.objective.has_key and not game.gate.is_open(), "key needs the west lever")
		await _go(19,-12)
		await _go(19,0)
		await _go(21,2)
		await _go(21,18.96)
		await _go(11,18.96)
		await _go(11,-12)
		await _go(-14,-15)
		await _go(-15,-10)
		await _go(-15,15)
		await _go(-15,18.95)
		await _go(-21,18.9)
		await _go(-21,2)
	if mode == 2:
		await _go(-18,2)
	await _go(-15,-2)
	await _pull("RailLever")
	if mode == 2:
		await _go(-15,0)
		await _wait(36)
	else:
		await _wait(72)
	_check(game.objective.rail.travel == 1, "both rails settle")
	_report("Lever")
	if not east:
		if mode == 2:
			await _go(19,0)
			await _go(19,-6)
			await _go(25,-6)
			await _go(30,-10)
		else:
			await _go(-13,0)
			await _go(19,0)
			await _go(19,-12)
		await _go(31,-12)
	_report("Key")
	_check(game.objective.has_key and game.objective.exit_ready, "key plus switch releases the exit")
	if mode == 1 and east:
		# The old 82% drowsiness sprint off the top bunk is now fatal.
		# Descend both west flights, passing the block on its outside.
		await _go(-18,2)
		await _go(-21,2)
		await _go(-21,18.95)
		await _go(-33,18.95)
		await _go(-33,14)
		await _go(-36.5,12)
		await _go(-36.5,-12)
		await _go(-31,-16)
		await _go(-31,-35)
		_report("Ship")
		await _go(-42,-35)
	elif mode == 2 and not east:
		await _go(30,-36)
		_report("Ship")
		if "keel" in args:
			await _go(32,-44)
			_check(not game.supplies.get_node("Keel").visible, "collect the east book stack drink")
			await _go(30,-42.7)
			await _go(19,-42.7)
		else:
			await _go(16,-40)
		await _go(8,-46)
		await _go(-3,-48)
		# Cut behind the pursuing guard before collecting the shell.
		await _go(-20,-39)
		await _go(-28,-38)
		if "hook" in args:
			await _go(-33,-40)
			await _go(-32,-46)
			_check(not game.supplies.get_node("Hook").visible, "collect the west book stack drink")
		await _go(-41,-43)
		_check(game.supplies.get_node("Keel").visible == ("keel" not in args)
				and game.supplies.get_node("Hook").visible == ("hook" not in args),
				"only collect drinks at the stacks on a deliberate detour")
	else:
		await _go(-31*side,-18)
		await _go(-31*side,-35)
		_report("Ship")
		await _go(-42,-35)
	await _go(-42,-55)
	_report("Arch")
	_check(game.objective.complete and throws > 0 and fired > 0, "walk out under fire")
	print("Midnight Nursery ", mode, "  %.1f m" % distance, "  peak ", peak, "  ", game.objective.results())
	quit(1 if failed else 0)
