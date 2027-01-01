extends "mine_floor.gd"
const Moth := preload("res://campaign/kraolesketer.gd")
const STAIRS := [
	[Vector3(-34, 0, 13), Vector3(-34, 6, -1)],
	[Vector3(-25, 6, -11), Vector3(-39, 12, -11)],
	[Vector3(-18, 6, -36), Vector3(-32, 12, -36)],
	[Vector3(32, 0, -44), Vector3(18, 6, -44)],
	[Vector3(0, 0, -16), Vector3(0, 6, -30)],
]


func _run() -> void:
	if change_scene_to_file("res://stien_trial.tscn") != OK:
		quit(1)
		return
	await scene_changed
	session = current_scene
	await _ticks(4)
	var reached := _survey([["Drift", "Pin"], ["Tray", "Lug"]], STAIRS,
			[Vector3(-46, 12, -8), Vector3(-22, 6, -9), Vector3(2, 6, -39)])
	var passage := true
	for i in range(roundi(12.5 / CELL) + 1):
		passage = passage and reached.has(_cell(Vector3(-9, 0, -23 + i * CELL)))
	_check(passage, "walk under the stone to the cradle")
	var moths := 0
	for guard in session.guards:
		if guard is Moth:
			moths += 1
			var centre: Vector3 = guard._anchor.origin - Vector3.UP * 4.15
			var clear := reached.has(_cell(centre))
			for direction: Vector3 in DIRECTIONS:
				clear = clear and reached.has(_cell(centre + direction * Moth.RADIUS))
			_check(clear, "walking floor under the orbit of " + guard.name)
	_check(moths == 4, "four Kraolesketer patrols")
	_supplies(reached, [session.blaster, session.rotary, session.rocket])
	await _exit_checks(reached, Vector3(0, 0.01, -8.85))
	print("Ommelebommele Stien failures ", failures)
	quit(1 if failures else 0)


func _locked() -> void:
	var stone = session.get_node("Courtyard/Stone")
	_check(stone.time == 0.0 and stone.open_amount == 0.0, "tide stays still before the guardian falls")


func _running() -> void:
	var stone = session.get_node("Courtyard/Stone")
	var time: float = stone.time
	var opening: float = stone.open_amount
	_check(time > 0.0 and opening > 0.0 and opening < 1.0, "guardian defeat starts the rising tide")
	session._pause(true)
	await _ticks(12)
	_check(time == stone.time and opening == stone.open_amount, "pause freezes the tide")
	session._pause(false)
	await _ticks(75)
	_check(is_equal_approx(stone.open_amount, 1.0), "tide reaches full height after resume")
