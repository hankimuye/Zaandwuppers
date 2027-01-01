extends SceneTree
## Hold a real sandball at known distances to isolate weapon reach and cover.
const Pistol := preload("res://player/water_pistol.gd")
const Projectile := preload("res://player/water_projectile.gd")
var ball := preload("res://campaign/sandball.gd").new()
var player := CharacterBody3D.new()
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
	print("PASS " if ok else "FAIL ", label)


func _place(distance: float) -> void:
	ball.launch(Pistol.EYE + Vector3.FORWARD * distance, Vector3.ZERO, RID())
	await physics_frame


func _shot(slot: int) -> Dictionary:
	var gun := Pistol.new(player, 1, 1)
	gun.collect_weapon(slot)
	return gun.fire(1, 1, 1, Basis.IDENTITY)


func _run() -> void:
	player.collision_layer = 4
	var body := CollisionShape3D.new()
	body.shape = CapsuleShape3D.new()
	body.shape.height = 1.8
	body.shape.radius = 0.34
	body.position.y = 0.90
	player.add_child(body)
	root.add_child(player)
	root.add_child(ball)
	await _place(11.0)
	_check(_shot(Pistol.STARTER).streams[0].collider == null,
			"interception does not extend pistol reach")
	for slot in [Pistol.BLASTER, Pistol.ROTARY]:
		var contact: Node = _shot(slot).streams[0].collider
		_check(contact != null and contact.get_parent() == ball, "slot %d reaches the ball at 11 m" % slot)

	await _place(3.0)
	var pair: Array = _shot(Pistol.TWIN).streams
	_check(pair.size() == 2 and pair[0].collider != null and pair[0].collider == pair[1].collider,
			"both barrel paths see the same ball before resolution")
	_check(ball.intercept(Pistol.EYE) and not ball.intercept(Pistol.EYE),
			"a second stream cannot stop a ball twice")

	# Put the sphere around the muzzle, where both clearance and flight would hit it.
	ball.launch(Pistol.EYE + Pistol.MUZZLE, Vector3.ZERO, RID())
	await physics_frame
	for slot in [Pistol.LAUNCHER, Pistol.ROCKET]:
		var water := Projectile.new()
		root.add_child(water)
		water.launch(_shot(slot), 1, player.get_rid())
		_check(not water.advance(1.0 / 60.0) and not ball._burst,
				"slot %d ignores the ball during launch and flight" % slot)
		water.queue_free()

	await _place(3.0)
	var wall := StaticBody3D.new()
	var box := CollisionShape3D.new()
	box.shape = BoxShape3D.new()
	box.shape.size = Vector3(0.40, 2.0, 0.1)
	wall.add_child(box)
	root.add_child(wall)
	for distance in [0.46, 1.4]:
		wall.position = Vector3(0.29, 1, -distance)
		await physics_frame
		_check(_shot(Pistol.STARTER).streams[0].collider == wall,
				"cover at %.2f m blocks the nozzle despite a clear crosshair" % distance)

	wall.position = Vector3(0, 1, -3.45)
	await physics_frame
	ball.hide()
	_check(_shot(Pistol.STARTER).streams[0].collider == wall and not ball.intercept(Pistol.EYE),
			"a cancelled throw leaves no invisible target")
	# A broad wall catches even a sideways jet. Check the actual points,
	# since knowing both jets struck the same object is insufficient.
	box.shape.size.x = 4.0
	for distance in [0.85, 5.9]:
		wall.position.z = -distance - box.shape.size.z / 2.0
		await physics_frame
		var centre: Vector3 = Pistol.EYE + Vector3.FORWARD * distance
		pair = _shot(Pistol.TWIN).streams
		_check(pair[0].collider == wall and pair[1].collider == wall
				and pair[0].point.distance_to(centre) < 0.002 and pair[1].point.distance_to(centre) < 0.002,
				"the two impacts meet at the crosshair at %.2f m" % distance)
	await _place(3.0)
	var damage := 0
	for tick in 90:
		damage += ball.advance(1.0 / 60.0, player)
		if ball._burst:
			break
	_check(ball._burst and damage == 25 and not ball.intercept(Pistol.EYE),
			"shooting an ordinary burst cannot reverse its damage")
	print("ZA-04J jet targets failures: ", failures)
	quit(0 if failures == 0 else 1)
