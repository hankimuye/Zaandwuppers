extends SceneTree
## Check six-point crate soaking and the moment a broken crate stops screening hits.
const Crate := preload("res://levels/wooden_crate.gd")
const FACE := Vector3(4.9, 0.72, 0.225)
var failures := 0
var session


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
	print("PASS " if ok else "FAIL ", label)


func _ticks(count: int) -> void:
	for i in count:
		await physics_frame


func _start() -> void:
	change_scene_to_file("res://main.tscn")
	await scene_changed
	session = current_scene
	session.player.position = Vector3(4.9, 0.01, 4.66)
	await _ticks(4)


func _cover(x := 4.9) -> CollisionObject3D:
	var query := PhysicsRayQueryParameters3D.create(Vector3(x, 0.55, 1.6), Vector3(x, 0.55, -2.4), 1)
	var hit := root.world_3d.direct_space_state.intersect_ray(query)
	return hit.get("collider")


func _fire(aim: Vector3) -> void:
	session.eyes.look_at(aim)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	root.push_input(click)
	click.pressed = false
	root.push_input(click)


func _press(code: Key) -> void:
	var key := InputEventKey.new()
	key.physical_keycode = code
	key.pressed = true
	root.push_input(key)
	key.pressed = false
	root.push_input(key)
	await _ticks(5)


func _jets() -> void:
	await _start()
	var crate := _cover()
	var neighbour := _cover(3.7)
	_check(crate is Crate and neighbour is Crate and crate != neighbour, "both crates begin as separate cover")
	for i in 5:
		_fire(FACE)
		await _ticks(14)
	_check(crate.soak_points == 5 and not crate.broken and _cover() == crate,
			"five starter shots leave the damp crate solid")
	root.focus_exited.emit()
	await _ticks(12)
	_check(session.paused and crate.soak_points == 5 and session.pistol.water == 7,
			"pause preserves the five points and remaining water")
	await _press(KEY_ESCAPE)
	_fire(FACE)
	await _ticks(4)
	_check(crate.broken and _cover() == null and session.pistol.water == 6
			and neighbour.soak_points == 0, "the sixth jet clears only the struck crate")

	await _start()
	crate = _cover()
	session.player.position.z = 2.86
	session.pistol.collect_weapon(3)
	await _ticks(3)
	_fire(FACE)
	await _ticks(40)
	_check(crate.soak_points == 4 and session.pistol.water == 9, "both barrels add their two points")
	session.pistol.collect_weapon(2)
	_fire(FACE)
	await _ticks(3)
	_check(crate.broken and session.pistol.water == 7, "the blaster adds the final two points")

	await _start()
	crate = _cover()
	session.double_left = 15.0
	session.pistol.collect_weapon(5)
	_fire(FACE)
	await _ticks(10)
	_check(crate.soak_points == 2 and session.pistol.water == 11,
			"double damage turns one rotary jet into two points for one water")


func _launchers() -> void:
	await _start()
	var crate := _cover()
	session.pistol.collect_weapon(4)
	_fire(Vector3(4.9, -0.5, -0.5))
	await _ticks(32)
	_check(crate.soak_points == 4 and _cover() == crate, "a bomb adds four points once on contact")
	await _ticks(24)
	await _press(KEY_1)
	for i in 2:
		_fire(FACE)
		await _ticks(14)
	_check(crate.broken and session.pistol.water == 6, "two starter jets finish the bomb's work")

	await _start()
	crate = _cover()
	session.pistol.collect_weapon(6)
	_fire(Vector3(4.9, 0, 1.67))
	await _ticks(17)
	_check(crate.soak_points == 3 and _cover() == crate, "a nearby paving burst adds three points")

	await _start()
	crate = _cover()
	var neighbour := _cover(3.7)
	var guard = session.guards[0]
	guard.position = Vector3(4.9, 0, -1.93)
	session.pistol.collect_weapon(6)
	await _ticks(3)
	_fire(FACE + Vector3.RIGHT * 0.5)
	await _ticks(3)
	_check(session.pistol.water == 6 and _cover() == crate, "one rocket spends six water before impact")
	await _ticks(15)
	_check(crate.broken and crate.soak_points == 6 and _cover() == null and _cover(3.7) == neighbour,
			"a direct rocket clears the crate while the boards are in flight")
	_check(guard._soak == 0 and session.objective.results() == {"kills": 0, "secrets": 0, "treasure": 0},
			"the breaking crate screens its own blast and awards no score")
	await _ticks(75)
	_check(not crate.visible and _cover() == null, "the boards disappear and the lane stays clear")
	_fire(guard.global_position + Vector3.UP * 0.6)
	await _ticks(26)
	_check(guard.sleeping and session.objective.results().kills == 1,
			"the next rocket reaches the exposed opponent")

	await _press(KEY_R)
	session = current_scene
	var restored := _cover()
	_check(restored is Crate and restored.soak_points == 0 and not restored.broken and restored.visible
			and session.pistol.water == 12, "retry restores dry cover and water")


func _run() -> void:
	await _jets()
	await _launchers()
	print("Crate failures: ", failures)
	quit(0 if failures == 0 else 1)
