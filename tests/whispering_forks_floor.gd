extends "mine_floor.gd"
const Burrower := preload("res://campaign/oorwurm.gd")
const STAIRS := [
	[Vector3(-46, 0, 2), Vector3(-46, 6, -12)],
	[Vector3(-44, 0, -44), Vector3(-44, 6, -30)],
	[Vector3(-32, 6, -22), Vector3(-18, 12, -22)],
	[Vector3(44.5, 0, -23), Vector3(44.5, 6, -37)],
	[Vector3(32, 6, -44), Vector3(18, 12, -44)],
	[Vector3(25, 6, 40), Vector3(25, 12, 26)],
]


func _run() -> void:
	if change_scene_to_file("res://whispering_forks_trial.tscn") != OK:
		quit(1)
		return
	await scene_changed
	session = current_scene
	await _ticks(4)
	var reached := _survey([["Drift", "Pin"], ["Tray", "Lug"]], STAIRS,
			[Vector3(0, 12, -44), Vector3(0, 12, 0), Vector3(25, 12, 22), Vector3(-36, 6, -20)])
	var passage := true
	for i in 53:
		passage = passage and reached.has(_cell(Vector3(-24 + i * CELL, 0, 8)))
	_check(passage, "walk behind the spiral arch to the first pearl")
	var burrowers := 0
	for guard in session.guards:
		if guard is Burrower:
			burrowers += 1
			_check(reached.has(_cell(guard.position)), "level approach to " + guard.name)
	_check(burrowers == 5, "five burrowing guards")
	_supplies(reached, [session.blaster, session.twin, session.rotary])
	await _exit_checks(reached, Vector3(25, 0.01, 67.15))
	print("Whispering Forks failures ", failures)
	quit(1 if failures else 0)


func _locked() -> void:
	_check(session.get_node("Courtyard/PearlCrown").open_amount == 0.0, "shell shut before the key")


func _running() -> void:
	var shell = session.get_node("Courtyard/PearlCrown")
	var time: float = shell.time
	_check(shell.open_amount > 0.0, "key raises the pearl")
	session._pause(true)
	await _ticks(12)
	_check(time == shell.time, "pause freezes the pearl")
	session._pause(false)
	await _ticks(110)
	_check(is_equal_approx(shell.open_amount, 1.0), "shell opens fully after resume")
	_check(shell.basis.z.dot(Vector3.FORWARD) > 0.999, "pearl faces the key on the return")
