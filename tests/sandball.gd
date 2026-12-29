extends SceneTree
## Fire the same sandball every four seconds against real Jolt geometry.
var ball := preload("res://campaign/sandball.gd").new()
var player := CharacterBody3D.new()
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
	print("PASS " if ok else "FAIL ", label)


func _box(center: Vector3, size: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = size
	body.position = center
	body.add_child(shape)
	root.add_child(body)
	return body


func _shot(x: float, z := 7.0) -> int:
	player.position = Vector3(x, 0, z)
	await physics_frame
	ball.launch(Vector3(0, 1.35, 0), Vector3(0, 0.08, 7), RID())
	var damage := 0
	for tick in 240:
		damage += ball.advance(1.0 / 60.0, player)
	return damage


func _run() -> void:
	_box(Vector3(0, -0.5, 4), Vector3(10, 1, 12))
	var shape := CollisionShape3D.new()
	shape.shape = CapsuleShape3D.new()
	shape.shape.radius = 0.34
	shape.shape.height = 1.8
	shape.position.y = 0.9
	player.collision_layer = 4
	player.add_child(shape)
	root.add_child(player)
	root.add_child(ball)

	_check(await _shot(0.6) == 25, "floor impact at 0.6 m deals 25 once")
	_check(await _shot(1.2) == 10, "floor impact at 1.2 m deals 10 once")
	_check(await _shot(1.9) == 0, "outside 1.8 m the burst deals no damage")

	var wall := _box(Vector3(0, -0.5, 3.5), Vector3(6, 4, 0.1))
	_check(await _shot(0.0) == 25 and ball.position.z > 6.5,
			"lob clears a 1.5 m wall and hits the player")
	wall.position = Vector3(0, 2, 6)
	_check(await _shot(0.0) == 0 and absf(ball.position.z - 5.95) < 0.02,
			"tall wall stops the ball and blocks nearby splash behind it")
	_check(await _shot(1.2, 5.6) == 10, "the same impact still splashes the exposed side")
	print("ZA-04I sandball failures: ", failures)
	quit(0 if failures == 0 else 1)
