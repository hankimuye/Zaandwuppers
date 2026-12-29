extends SceneTree
## Standalone Jolt checks for the marked patch and its one damage instant.
var storm := preload("res://campaign/sandstorm.gd").new()
var player := CharacterBody3D.new()
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
	print("PASS " if ok else "FAIL ", label)


func _box(center: Vector3, size: Vector3) -> void:
	var wall := StaticBody3D.new()
	var collider := CollisionShape3D.new()
	collider.shape = BoxShape3D.new()
	collider.shape.size = size
	wall.add_child(collider)
	wall.position = center
	root.add_child(wall)


func _strike(feet: Vector3) -> int:
	# Mark in mid-jump, then stand at the supplied location on eruption.
	storm.launch(Vector3(0, 1.7, -6), Vector3.UP * 0.82, RID())
	player.position = feet
	var damage := 0
	for tick in 109:
		damage += storm.advance(1.0 / 60.0, player)
	return damage


func _run() -> void:
	_box(Vector3(0, -0.5, 0), Vector3(12, 1, 12))
	root.add_child(player)
	root.add_child(storm)
	await physics_frame
	_check(_strike(Vector3(2.25, 0, 0)) == 35 and absf(storm.position.y) < 0.01,
			"the ring stays grounded and its outer boundary is included")
	_check(_strike(Vector3(2.26, 0, 0)) == 0, "a step beyond the boundary clears the storm")
	player.position = Vector3.ZERO
	var late_damage := 0
	for tick in 75:
		late_damage += storm.advance(1.0 / 60.0, player)
	_check(late_damage == 0 and not storm.visible, "returning during the fading swirl is safe")
	_check(_strike(Vector3.UP * 0.85) == 35, "jumping in place stays inside the funnel")
	_check(_strike(Vector3.UP * 3.0) == 0, "the gallery above the mark is safe")

	_box(Vector3(1, 1.5, 0), Vector3(0.1, 3, 5))
	await physics_frame
	_check(_strike(Vector3(1.5, 0, 0)) == 0, "a wall screens the far side inside the radius")
	_check(_strike(Vector3(-1.5, 0, 0)) == 35, "the exposed side still takes one hit")
	print("ZA-04I.2 sandstorm failures: ", failures)
	quit(0 if failures == 0 else 1)
