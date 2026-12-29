extends SceneTree
## Drive the water gun through normal input and inspect confirmed soak.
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


func _shoot(at: Vector3) -> void:
	session.eyes.look_at(at)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	root.push_input(click)
	click.pressed = false
	root.push_input(click)
	await _ticks(2)


func _restart() -> void:
	var retry := InputEventKey.new()
	retry.physical_keycode = KEY_R
	retry.pressed = true
	root.push_input(retry)
	await scene_changed
	session = current_scene
	retry.pressed = false
	root.push_input(retry)


func _run() -> void:
	change_scene_to_file("res://main.tscn")
	await scene_changed
	session = current_scene
	await _ticks(4)
	var left: Node3D = session.korrels[0]
	var right: Node3D = session.korrels[1]
	var head := left.global_position + Vector3.UP * 1.10
	var wall := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.0, 0.6, 0.12)
	shape.shape = box
	wall.add_child(shape)
	wall.position = session.eyes.global_position.lerp(head, 0.5)
	root.add_child(wall)
	await _ticks(2)
	await _shoot(head)
	_check(left._soak == 0 and session.pistol.water == 11, "solid cover protects a head")
	wall.queue_free()
	await _ticks(13)
	await _shoot(left.global_position + Vector3(-0.15, 1.64, 0))
	_check(left._soak == 0 and session.pistol.water == 10, "the grass tuft is outside the head")
	await _ticks(13)
	await _shoot(left.global_position + Vector3.UP * 0.50)
	_check(left._soak == 1 and not left.sleeping and session.pistol.water == 9
			and session.overlay._message.contains("Body"), "a body shot wets and costs one unit")
	await _ticks(13)
	await _shoot(right.global_position + Vector3.UP * 1.10)
	_check(right._soak == 2 and right.sleeping and session.pistol.water == 8
			and session.overlay._message.contains("Headshot") and session.objective.results().kills == 1,
			"a headshot doubles soak for the same cost and scores one kill")

	await _restart()
	# At full crouch the head is below the usual standing head height.
	await _ticks(136)
	left = session.korrels[0]
	right = session.korrels[1]
	var crouched: bool = left.winding_up
	await _shoot(left.global_position + Vector3.UP * 0.73)
	_check(crouched and left.sleeping and left._soak == 2 and session.pistol.water == 11,
			"the head follows the crouch during a throw warning")

	var start: Vector3 = session.player.position
	session.player.position = session.supplies.get_node("Double").global_position - Vector3.UP * 0.73
	await _ticks(3)
	session.player.position = start
	await _ticks(13)
	await _shoot(right.global_position + Vector3.UP * 1.10)
	_check(right._soak == 4 and session.pistol.water == 10 and session.objective.results().kills == 2,
			"the double-damage pickup doubles headshot soak once without extra cost or kills")

	await _restart()
	await _ticks(177)
	left = session.korrels[0]
	var airborne := left.global_position.y > 0.80
	await _shoot(left.global_position + Vector3.UP * 1.09)
	_check(airborne and left.sleeping and left._soak == 2 and session.objective.results().kills == 1,
			"the head follows an airborne Korrel")
	await _ticks(16)
	await _shoot(left.global_position + Vector3.UP * 0.5)
	_check(left._soak == 2 and session.objective.results().kills == 1 and session.overlay._message == "Miss",
			"a sleeping heap cannot absorb water or score again")

	await _restart()
	await _ticks(130)
	left = session.korrels[0]
	right = session.korrels[1]
	session.player.position = session.twin.global_position - Vector3.UP * 0.89
	await _ticks(3)
	await _shoot(left.global_position.lerp(right.global_position, 0.5) + Vector3.UP * 0.69)
	_check(left._soak == 4 and right._soak == 2 and session.pistol.water == 9
			and session.objective.results().kills == 2 and session.overlay._message.contains("Head + body"),
			"the double barrel resolves a crouching head and a standing body separately")
	print("Hit zone failures: ", failures)
	quit(0 if failures == 0 else 1)
