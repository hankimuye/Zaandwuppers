extends "guard_trial.gd"
## Freeze the initial pose to isolate the water paths. The trial still resolves
## the nozzle, each stream, projectile flight and the resulting hits in Jolt.
const Trial := preload("res://inkel_trial.tscn")
const Guard := preload("res://campaign/inkel.gd")
const Zone := Guard.Zones.Zone
const Pistol := preload("res://player/water_pistol.gd")
const Projectile := preload("res://player/water_projectile.gd")
var actor: Guard
var calls := 0


func _start(slot := Pistol.STARTER) -> void:
	await _load_trial(Trial, 1)
	actor = game.guards[0]
	calls = 0
	actor.splashed.connect(func(_at: Vector3): calls += 1)
	game.pistol.collect_weapon(slot)
	game.view.equip(slot)


func _stand(offset: Vector3) -> void:
	game.player.global_position = actor.global_position + offset + Vector3.UP * 0.01
	game.pistol.advance(1.2)


func _jets() -> void:
	await _start()
	var eye: Vector3 = game.eyes.global_position
	_check(_trace(eye, actor.head_center()) == Zone.SHELL
			and _trace(eye, actor.splash_center()) == Zone.SHELL,
			"the physical shell covers both head and body from the front")
	_shoot(actor.head_center())
	_check(actor._soak == 0 and calls == 1 and game.pistol.water == 11
			and game.overlay._message == "Deflected!", "a blocked pistol jet spends water and alerts")
	_stand(Vector3.LEFT * 4)
	eye = game.eyes.global_position
	_check(_trace(eye, actor.splash_center()) == Zone.BODY
			and _trace(eye, actor.head_center()) == Zone.HEAD, "two distinct exposed flank targets")
	_shoot(actor.splash_center())
	_check(actor._soak == 1 and game.overlay._message.contains("Body hit"), "one point on the flank")
	_stand(Vector3.RIGHT * 4)
	_shoot(actor.head_center())
	_check(actor._soak == 3 and game.overlay._message.contains("Headshot"), "two points on the head")
	game.double_left = 5.0
	_stand(Vector3.BACK * 4)
	_shoot(actor.shell_center())
	_check(actor._soak == 3 and game.overlay._message == "Deflected!",
			"a boosted shot still glances off without erasing previous soak")
	_stand(Vector3.RIGHT * 4)
	_shoot(actor.head_center())
	_check(actor._soak == 7 and game.pistol.water == 7, "double damage multiplies the head hit once")


func _twin() -> void:
	await _start(Pistol.TWIN)
	_stand(Vector3.BACK * 4)
	_shoot(actor.head_center())
	_check(actor._soak == 0 and calls == 1 and game.pistol.water == 9
			and game.overlay._message == "Deflected!", "two blocked streams make one alarm")
	# Swap the blocked barrel, then double the second shot. Only one stream
	# reaches the head each time, so 4 + 8 is exactly the Medium threshold.
	for side in [1, -1]:
		_stand(Vector3.BACK.rotated(Vector3.UP, deg_to_rad(side * 60)) * 3.5)
		var eye: Vector3 = game.eyes.global_position
		var aim := Basis.looking_at(actor.head_center() - eye)
		var zones := []
		for barrel in [-1, 1]:
			var stream: Dictionary = game.pistol._stream(eye, aim, Pistol.WEAPONS[Pistol.TWIN].reach, barrel)
			if stream.collider == actor._zones:
				zones.append(actor._zones.zone(stream.shape))
		var expected := [Zone.SHELL, Zone.HEAD] if side > 0 else [Zone.HEAD, Zone.SHELL]
		_check(zones == expected, "the two barrels straddle the rim at %d degrees" % (60 * side))
		if side < 0:
			game.double_left = 5.0
		_shoot(actor.head_center())
		if side > 0:
			_check(actor._soak == 4 and calls == 2 and game.overlay._message.contains("Headshot"),
					"only the exposed head stream adds soak in a split burst")
		else:
			_check(actor.sleeping and actor._soak == 12 and calls == 3 and game.pistol.water == 3,
					"the reversed boosted split adds eight, spending three units")
	await _step(3)
	_check(game.objective.results().kills == 1, "one sleep counted for the finishing burst")


func _impact(at: Vector3) -> Projectile:
	_shoot(at)
	if game.projectiles.get_child_count() == 1:
		var projectile: Projectile = game.projectiles.get_child(0)
		for i in 90:
			if projectile.advance(TICK):
				game._splash(projectile)
				return projectile
	_check(false, "expected impact near " + str(at))
	return null


func _projectiles(slot: int) -> void:
	var rocket := slot == Pistol.ROCKET
	var label := "rocket" if rocket else "bomb"
	await _start(slot)
	game.double_left = 5.0
	var shot := _impact(actor.shell_center())
	if not shot:
		return
	var shape := shot.direct_shape(actor)
	_check(shape >= 0 and actor._zones.zone(shape) == Zone.SHELL
			and shot.power_at(actor, actor.splash_center()) == (12 if rocket else 8),
			"boosted %s reaches the front plate in flight" % label)
	_check(actor._soak == 0 and calls == 1 and game.overlay._message.contains("Deflected"),
			"direct boosted %s has no splash through the shell" % label)

	await _start(slot)
	_stand(Vector3.LEFT * 7.0)
	shot = _impact(actor.head_center())
	if not shot:
		return
	shape = shot.direct_shape(actor)
	_check(shape >= 0 and actor._zones.zone(shape) == Zone.HEAD
			and actor._soak == (6 if rocket else 4) and calls == 1,
			"%s from the flank hits once without a head bonus" % label)

	for side in [1, -1]:
		await _start(slot)
		_stand(Vector3.LEFT * 6.0)
		shot = _impact(actor.position + Vector3.BACK * (side * 1.65))
		if not shot:
			continue
		var power := shot.power_at(actor, actor.splash_center())
		_check(shot.point.y < 0.01 and (shot.point.z - actor.position.z) * side > 1.0
				and power == (3 if rocket else 2),
				"%s hits the floor in the middle splash band %s" % [label, "in front" if side > 0 else "behind"])
		if side > 0:
			_check(actor._soak == 0 and calls == 1 and game.overlay._message.contains("Deflected"),
					"the shell screens a %s burst in front" % label)
		else:
			_check(actor._soak == power and calls == 1, "a %s burst behind reaches the body" % label)


func _nearby_guard() -> void:
	await _start(Pistol.ROCKET)
	var front = game.guards[2]
	front.position = actor.position + Vector3.BACK * 1.94
	await physics_frame
	var shot := _impact(front.splash_center())
	if not shot:
		return
	_check(shot.direct_shape(front) >= 0 and shot.power_at(actor, actor.splash_center()) > 0,
			"the front Korrel catches a rocket inside splash range")
	_check(front.sleeping and actor._soak == 0 and calls == 1,
			"another water target cannot hide the shield from the burst")


func _run() -> void:
	await _jets()
	await _twin()
	await _projectiles(Pistol.LAUNCHER)
	await _projectiles(Pistol.ROCKET)
	await _nearby_guard()
	game.free()
	print("Inkel water %d/%d" % [checks - failures, checks])
	quit(1 if failures else 0)
