extends "mine_floor.gd"
const STAIRS := [
	[Vector3(15, 12, 14), Vector3(15, 18, 28)],
	[Vector3(-4, 6, 9), Vector3(10, 12, 9)],
	[Vector3(42, 6, -14), Vector3(42, 12, 0)],
	[Vector3(0, 0, -16), Vector3(0, 6, -30)],
	[Vector3(24, 0, -16), Vector3(24, 6, -30)],
	[Vector3(-16, 0, 34), Vector3(-16, 6, 20)],
]


func _run() -> void:
	if change_scene_to_file("res://chalk_shaft_trial.tscn") != OK:
		quit(1)
		return
	await scene_changed
	session = current_scene
	await _ticks(4)
	var reached := _survey([["Yoke", "Pin"], ["Brass", "Bolt"]], STAIRS,
			[Vector3(0, 18, 42), Vector3(-19, 18, -15), Vector3(27, 12, 6),
			Vector3(0, 6, -39), Vector3(-27, 6, -14)])
	_supplies(reached, [session.blaster, session.twin])
	await _exit_checks(reached, Vector3(32, 0.01, 47.15))
	print("Chalk Shaft failures ", failures)
	quit(1 if failures else 0)


var hoist
var skip: Vector3
var weight: Vector3


func _locked() -> void:
	hoist = session.get_node("Courtyard/Hoist")
	skip = hoist.loads[0].position
	weight = hoist.loads[1].position
	_check(hoist.time == 0.0, "locked winding engine")


func _running() -> void:
	var lift: float = hoist.loads[0].position.y - skip.y
	var rotation_z: float = hoist.wheel.rotation.z
	_check(lift > 0.2 and rotation_z < 0 and is_equal_approx(lift,weight.y-hoist.loads[1].position.y),
			"key starts the wheel and the loads move in opposite directions")
	session._pause(true)
	await _ticks(12)
	_check(hoist.wheel.rotation.z == rotation_z, "hoist pauses with the fight")
	session._pause(false)
