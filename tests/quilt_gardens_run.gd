extends "mine_run.gd"
## Keyboard and mouse only. Break up the first pair and race the sentries to the loom.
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
	print(label, "  %.2f s  " % (ticks / 60.0), player.position, "  drowsiness ", game.drowsiness,
			" water ", game.pistol.available(), " shots ", fired, " attacks ", throws)
	_check(game.pistol.slot == game.pistol.STARTER, "only the starter pistol")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	mode = ["easy", "medium", "hard"].find(args[0] if not args.is_empty() else "medium")
	if mode < 0:
		quit(1)
		return
	game = load("res://quilt_gardens_trial.tscn").instantiate()
	game.difficulty = mode
	root.add_child(game)
	player = game.player
	eyes = game.eyes
	await _wait(8)
	if mode == 2:
		await _east_first()
		await _go(0, -24)
	else:
		await _west_first()
		await _go(1, -30)
	_check(game.objective.get_node("Passage").is_open() and not game.gate.is_open(), "loom leads to the key")
	_report("Loom")
	await _go(0, -46)
	_check(game.objective.has_key, "take loom key")
	await _go(0, -53)
	await _go(38, -53)
	await _go(38, -59)
	_report("Arch")
	_check(game.objective.complete and throws > 0 and fired > 0, "reach the east garden exit under fire")
	print("Quilt Gardens ", mode, "  %.1f m" % distance, "  peak ", peak, "  ", game.objective.results())
	quit(1 if failed else 0)


func _west_first() -> void:
	await _go(0, 40)
	await _fight("LinenWing")
	await _duel("Linen")
	_report("Linen")
	await _go(0, 34.8)
	await _go(-34, 34.8)
	await _go(-34, 12)
	_report("Terrace")
	await _go(-34, -1.4)
	await _pull("Moon")
	await _wait(25)
	_check(not game.objective.get_node("Passage").is_open(), "one lever is insufficient")
	_report("Moon")
	await _go(-33.8, 0)
	await _go(-6, 0)
	await _go(16, 0)
	_report("Crossing")
	await _go(37, 0)
	await _go(37, -1.35)
	await _pull("Star")
	await _wait(25)
	_report("Star")
	await _go(34.5, -1.35)
	await _go(33, -24)
	await _go(28, -21)
	await _go(12, -25)


func _east_first() -> void:
	await _go(0, 40)
	await _fight("LinenWing")
	# Run along the inside edge of the path, clear of the bomb launcher.
	await _go(0, 31.7)
	await _go(37, 31.7)
	await _go(37, 18)
	_report("East")
	await _go(37, -1.35)
	await _pull("Star")
	_check(not game.objective.get_node("Passage").is_open(), "star alone keeps the loom shut")
	_report("Star")
	await _go(32, -3)
	await _go(16, 0)
	await _go(-8, 0)
	await _go(-29, 2.75)
	_report("Terrace")
	await _go(-34, -1.4)
	await _pull("Moon")
	_report("Moon")
	# Sidestep the moon post while still facing the northern flight.
	_key(KEY_SHIFT, true)
	_key(KEY_D, true)
	await _wait(16)
	_key(KEY_D, false)
	_key(KEY_SHIFT, false)
	await _go(-34, -13)
	await _go(-34, -33)
	await _go(-24, -32)
	# Cut behind the tower to approach the loom from the side.
	await _go(-9, -32)
	await _go(-7, -24)
