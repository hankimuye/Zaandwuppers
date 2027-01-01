extends SceneTree
## Exercise the same physical shot path for both players without networking.
const Pistol := preload("res://player/water_pistol.gd")
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
	print("PASS " if ok else "FAIL ", label)


func _actor(z: float) -> CharacterBody3D:
	var actor := CharacterBody3D.new()
	actor.collision_layer = 4
	actor.position.z = z
	var capsule := CapsuleShape3D.new()
	capsule.height = 1.8
	capsule.radius = 0.34
	var shape := CollisionShape3D.new()
	shape.position.y = 0.9
	shape.shape = capsule
	actor.add_child(shape)
	root.add_child(actor)
	return actor


func _exercise(shooter: CharacterBody3D, target: CharacterBody3D, wall: StaticBody3D) -> void:
	shooter.look_at(target.position)
	var aim := shooter.global_basis
	var pistol := Pistol.new(shooter, 1, 1)
	var full := pistol.water
	wall.position = Vector3(3, 1, 6)
	await physics_frame
	var shot := pistol.fire(1, 1, 1, aim)
	_check(shot.status == "shot" and shot.streams[0].collider == target and pistol.water == full - 1,
			"clear shot hits the other actor once")

	# Wait out the cooldown so only the sequence check can stop this repeat.
	pistol.advance(0.25)
	var repeat := pistol.fire(1, 1, 1, aim)
	_check(repeat.status == "rejected" and not repeat.has("streams") and pistol.water == full - 1,
			"duplicate after cooldown produces no hit or cost")

	# The edge is 9 cm to the right of the sight line. First it lies between
	# the player and muzzle, then between the muzzle and the visible target.
	var eye := shooter.position + Vector3.UP * 1.61
	var ray := PhysicsRayQueryParameters3D.create(eye, target.position + Vector3.UP * 1.61,
			1 | 4, [shooter.get_rid()])
	for i in 2:
		var distance := 0.46 if i == 0 else 1.4
		wall.position = shooter.position + aim * Vector3(0.29, 1, -distance)
		await physics_frame
		var sight := shooter.get_world_3d().direct_space_state.intersect_ray(ray)
		pistol.advance(0.25)
		var blocked := pistol.fire(1, 1, i + 2, aim)
		_check(sight.get("collider") == target and blocked.status == "shot"
				and blocked.streams[0].collider == wall and pistol.water == full - i - 2,
				"visible target protected by cover at %s m" % distance)


func _split_cover(shooter: CharacterBody3D, target: CharacterBody3D, wall: StaticBody3D) -> void:
	var pistol := Pistol.new(shooter, 1, 1)
	pistol.collect_weapon(Pistol.TWIN)
	shooter.position = Vector3(0, 0, 4)
	target.position = Vector3(0, 0, -0.5)
	shooter.look_at(target.position)
	# The right nozzle is behind the corner, the left has a clear centre line.
	wall.position = Vector3(0.35, 1, 3.55)
	await physics_frame
	var split := pistol.fire(1, 1, 1, shooter.global_basis)
	_check(split.streams.size() == 2 and split.streams[0].collider == target
			and split.streams[1].collider == wall and pistol.water == 9,
			"an obstructed right barrel leaves only the left stream on target")
	pistol.advance(0.7)
	var duplicate := pistol.fire(1, 1, 1, shooter.global_basis)
	_check(duplicate.status == "rejected" and pistol.water == 9,
			"a repeated double shot cannot spend or hit twice")
	wall.position = Vector3(0.0, 1, 2.0)
	wall.scale.x = 6.0
	await physics_frame
	var blocked := pistol.fire(1, 1, 2, shooter.global_basis)
	_check(blocked.streams[0].collider == wall and blocked.streams[1].collider == wall
			and pistol.water == 6, "a full wall stops both jets for a single water charge")


func _run() -> void:
	var yard := preload("res://levels/courtyard.tscn").instantiate()
	root.add_child(yard)
	var a := _actor(4.0)
	var b := _actor(-2.0)
	var wall := StaticBody3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(0.4, 2.0, 0.1)
	var shape := CollisionShape3D.new()
	shape.shape = box
	wall.add_child(shape)
	root.add_child(wall)
	await physics_frame
	await _exercise(a, b, wall)
	await _exercise(b, a, wall)
	await _split_cover(a, b, wall)
	print("ZA-03B cover failures: ", failures)
	quit(0 if failures == 0 else 1)
