extends "mine_floor.gd"
const Moth := preload("res://campaign/kraolesketer.gd")
const STAIRS := [
	[Vector3(-22, 0, 30), Vector3(-36, 6, 30)],
	[Vector3(-46, 6, 8), Vector3(-46, 12, -6)],
	[Vector3(-21, 6, -40), Vector3(-35, 12, -40)],
	[Vector3(46, 0, -24), Vector3(46, 6, -38)],
]


func _run() -> void:
	if change_scene_to_file("res://lantern_vault_trial.tscn") != OK:
		quit(1)
		return
	await scene_changed
	session = current_scene
	await _ticks(4)
	var reached := _survey([["Drift", "Pin"], ["Tray", "Lug"]], STAIRS,
			[Vector3(0, 6, -40), Vector3(0, 6, 0), Vector3(27, 6, -46)])
	var passage := true
	for i in 29:
		passage = passage and reached.has(_cell(Vector3(-24, 0, -40 - i * CELL)))
	_check(passage, "walk under the dark lamp to the hidden pearl")
	var moths := 0
	for guard in session.guards:
		if guard is Moth:
			moths += 1
			var centre: Vector3 = guard._anchor.origin - Vector3.UP * 4.15
			var clear := reached.has(_cell(centre))
			for direction: Vector3 in DIRECTIONS:
				clear = clear and reached.has(_cell(centre + direction * Moth.RADIUS))
			_check(clear, "walking floor under the orbit of " + guard.name)
	_check(moths == 4, "four lantern patrols")
	_supplies(reached, [session.blaster, session.twin, session.rocket])
	await _exit_checks(reached, Vector3(0, 0.01, 21.15))
	print("Lantern Vault failures ", failures)
	quit(1 if failures else 0)


func _locked() -> void:
	var beacon = session.get_node("Courtyard/Beacon")
	_check(beacon.time == 0.0 and beacon.open_amount == 0.0, "beacon stays shut before the lamps")


func _running() -> void:
	var beacon = session.get_node("Courtyard/Beacon")
	var time: float = beacon.time
	var opening: float = beacon.open_amount
	_check(time > 0.0 and opening > 0.0 and opening < 1.0, "both lamps start opening the shutters")
	session._pause(true)
	await _ticks(12)
	_check(time == beacon.time and opening == beacon.open_amount, "pause freezes the beacon")
	session._pause(false)
	await _ticks(75)
	_check(is_equal_approx(beacon.open_amount, 1.0), "shutters open fully after resume")
