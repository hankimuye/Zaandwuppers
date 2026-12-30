extends "mine_floor.gd"
const Roller := preload("res://campaign/beddezeiker.gd")
const STAIRS := [
	[Vector3(-31, 0, 22), Vector3(-31, 6, 8)],
	[Vector3(-38, 6, -12), Vector3(-38, 12, -26)],
	[Vector3(18, 0, 29), Vector3(32, 6, 29)],
	[Vector3(22, 6, 4), Vector3(22, 12, -10)],
	[Vector3(0, 6, -12), Vector3(0, 12, -26)],
]


func _run() -> void:
	if change_scene_to_file("res://rattleworks_trial.tscn") != OK:
		quit(1)
		return
	await scene_changed
	session = current_scene
	await _ticks(4)
	var reached := _survey([["Drift", "Pin"], ["Brass", "Bolt"]], STAIRS,
			[Vector3(-32, 6, -4), Vector3(0, 6, 6), Vector3(40, 6, 18), Vector3(24, 12, -16)])
	var passage := true
	for i in 25:
		passage = passage and reached.has(_cell(Vector3(-26 - i * CELL, 0, -4)))
	_check(passage, "flat entrance through the side of the split drum")
	var rollers := 0
	for guard in session.guards:
		if guard is Roller:
			rollers += 1
			_check(reached.has(_cell(guard.position)), "level approach to " + guard.name)
	_check(rollers == 6, "six rolling guards")
	_supplies(reached, [session.blaster, session.twin, session.launcher])
	await _exit_checks(reached, Vector3(-26, 0.01, 47.15))
	print("Rattleworks failures ", failures)
	quit(1 if failures else 0)


func _locked() -> void:
	_check(session.get_node("Courtyard/Trommels").time == 0.0, "screens stationary before the key")


func _running() -> void:
	var drive = session.get_node("Courtyard/Trommels")
	var angle: float = drive.rotors[0].rotation.z
	_check(angle > 0.1 and is_equal_approx(angle, -drive.rotors[1].rotation.z),
			"key starts both screens in opposite directions")
	session._pause(true)
	await _ticks(12)
	_check(angle == drive.rotors[0].rotation.z, "screen rotation stops with the fight")
	session._pause(false)
