extends "sun_gate.gd"
## Staged drops in the live courtyard. The floor, Jolt, player and session are real.
const Water := preload("res://levels/swim_volume.gd")
const FEET := Vector3(0, 0, 7.6)
var platform := StaticBody3D.new()


func _stage(height: float) -> void:
	platform.position = FEET + Vector3.UP * (height - 0.1)
	platform.collision_layer = 1
	session.player.position = FEET + Vector3.UP * (height + 0.01)
	session.player.velocity = Vector3.ZERO
	session.drowsiness = 0.0
	session.shield = 2
	await _ticks(5)
	_check(session.player.is_on_floor() and absf(session.player.position.y - height) < 0.01,
			"standing at %.2f m" % height)


func _drop(height: float, cost: int, jump := false, pause_midair := false) -> void:
	await _stage(height)
	var player: CharacterBody3D = session.player
	var rest: Vector3 = session.view.nozzle(0)
	if jump:
		var key := InputEventKey.new()
		key.physical_keycode = KEY_SPACE
		key.pressed = true
		root.push_input(key)
		key.pressed = false
		root.push_input(key)
		await _ticks(10)
		_check(player.position.y > height + 0.5, "jump adds height above ledge")
	platform.collision_layer = 0
	await _ticks(10)
	if pause_midair:
		session._pause(true)
		var at := player.position
		await _ticks(15)
		_check(at == player.position and not player.is_on_floor(), "pause suspends descent")
		session._pause(false)
	_check(session.drowsiness == 0.0, "no penalty in flight")
	for i in 150:
		if player.is_on_floor():
			break
		await physics_frame
	_check(player.is_on_floor() and absf(player.position.y) < 0.01 and session.drowsiness == cost,
			"%.2f m drop gives %d drowsiness, got %.2f" % [height, cost, session.drowsiness])
	var shift: float = session.view.nozzle(0).y - player.position.y - (rest.y - height)
	_check(shift < -0.003 if cost else absf(shift) < 0.002, "hand dips only on a hard landing")
	await _ticks(30)
	_check(session.drowsiness == cost and session.shield == 2 and session.view._landing == 0,
			"one impact, shells intact, grip recovered")


func _pool() -> void:
	await _stage(12.0)
	var pool := Water.new()
	pool.setup(FEET + Vector3(-2, -1, -2), FEET + Vector3(2, 3, 2), false)
	session.get_node("Courtyard").add_child(pool)
	session.player.bind_water(session.get_node("Courtyard"))
	platform.collision_layer = 0
	await _ticks(110)
	_check(session.player.swimming and session.drowsiness == 0, "deep water breaks the fall")
	pool.position.x += 10.0
	await _ticks(50)
	_check(session.player.is_on_floor() and session.drowsiness == 0, "no stored impact after swimming")


func _vault_steps() -> void:
	change_scene_to_file("res://lantern_vault_trial.tscn")
	await scene_changed
	session = current_scene
	session.guards.clear()
	session.player.position = Vector3(0, 6.01, 2)
	await _ticks(5)
	session.drowsiness = 80.0
	var contacts: Array[int] = []
	var player: CharacterBody3D = session.player
	session._held = {&"run": true, &"move_back": true}
	for i in 145:
		if player.is_on_floor() and (contacts.is_empty() or roundi(player.position.y) != contacts.back()):
			contacts.append(roundi(player.position.y))
		if player.position.z >= 16:
			break
		await physics_frame
	session._held.clear()
	_check(contacts == [6, 4, 2, 0] and player.position.z >= 16, "touch all three Lantern Vault steps")
	_check(session.drowsiness == 80, "successive safe drops do not accumulate")


func _run() -> void:
	change_scene_to_file("res://main.tscn")
	await scene_changed
	session = current_scene
	session.guards.clear()
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2, 0.2, 2)
	collider.shape = shape
	platform.add_child(collider)
	session.add_child(platform)
	await _drop(1.0, 0)
	await _drop(2.0, 0, true)
	await _drop(2.2, 1)
	await _drop(4.0, 10, true)
	await _drop(6.0, 20, false, true)
	await _drop(12.0, 50)
	await _pool()
	await _stage(6.0)
	session.drowsiness = 80.0
	platform.collision_layer = 0
	await _ticks(80)
	_check(session.drowsiness == 100 and session.shield == 2 and not session.objective.complete,
			"a hard landing at the limit ends the attempt")
	await _vault_steps()
	print("Landing failures ", failures)
	quit(1 if failures else 0)
