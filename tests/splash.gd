extends SceneTree
## Use real courtyard collisions to compare straight shots, lobbed shots and cover.
var failures := 0
var session
var left
var right
var between: Vector3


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
	left = session.korrels[0]
	right = session.korrels[1]
	between = left.global_position.lerp(right.global_position, 0.5)
	await _ticks(4)


func _equip(slot := 4) -> void:
	session.pistol.collect_weapon(slot)
	session.view.equip(slot)


func _wall(at: Vector3, size: Vector3) -> void:
	var wall := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	wall.add_child(shape)
	wall.position = at
	session.add_child(wall)
	await _ticks(2)


func _fire(aim: Vector3) -> void:
	session.eyes.look_at(aim)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	root.push_input(click)
	click.pressed = false
	root.push_input(click)


func _run() -> void:
	await _start()
	await _wall(Vector3(0, 0.735, 4.2), Vector3(4, 1.47, 0.12))
	_fire(left.global_position + Vector3.UP * 0.60)
	await _ticks(14)
	_check(session.pistol.water == 11 and left._soak == 0, "low cover stops the straight stream")
	_equip()
	_fire(between)
	await _ticks(18)
	var bomb = session.projectiles.get_child(0)
	_check(bomb.point.y > 1.47 and left._soak == 0, "the bomb passes above the same cover")
	await _ticks(26)
	_check(bomb.point.y < 0.01 and left.sleeping and right.sleeping,
			"a floor burst soaks both Korrels beyond the wall")
	var powers := []
	for distance in [0.7, 1.5, 2.4, 2.9]:
		powers.append(bomb.power_at(left, bomb.point + Vector3.UP * distance))
	_check(powers == [4, 2, 1, 0], "splash weakens in steps and ends beyond 2.8 metres")
	await _ticks(30)
	_check(session.projectiles.get_child_count() == 0, "the splash retires after the spray fades")

	await _start()
	_equip()
	await _wall(Vector3(0, 1.45, 1.62), Vector3(4, 2.9, 0.03))
	_fire(between)
	await _ticks(39)
	bomb = session.projectiles.get_child(0)
	_check(bomb.point.z > 1.62 and bomb.point.z < 1.65, "a thin wall catches a fast bomb")
	_check(bomb.point.distance_to(left.splash_center()) < 2.15 and left._soak == 0
			and right._soak == 0, "the wall screens both nearby guards")
	await _ticks(28)
	await _wall(Vector3(0, 1.4, 7.24), Vector3(2, 2.8, 0.03))
	_fire(between)
	await _ticks(2)
	_check(session.projectiles.get_child(0).point.z > 7.24 and session.pistol.water == 4,
			"cover between eye and nozzle catches the shot immediately")

	await _start()
	_equip()
	await _wall(between + Vector3.UP * 1.2, Vector3(0.05, 2.4, 1.95))
	session.double_left = 0.15
	_fire(left.global_position + Vector3.UP * 1.23)
	await _ticks(42)
	bomb = session.projectiles.get_child(0)
	_check(session.double_left == 0 and bomb.point.y > 0.9 and left._soak == 8,
			"a direct head contact keeps the launch boost without a head bonus or second hit")
	_check(right._soak == 0 and session.objective.results().kills == 1,
			"a divider protects the neighbour while the direct hit scores once")

	await _start()
	_equip()
	right.position = between + Vector3.RIGHT * 2.4
	await _ticks(2)
	_fire(between)
	await _ticks(45)
	_check(left.sleeping and right._soak == 1 and not right.sleeping
			and session.objective.results().kills == 1 and session.overlay._message.contains("damp"),
			"an outer splash leaves the second guard damp and able to attack")

	await _start()
	_equip()
	var disc = session.targets.get_node("Yard")
	session.player.position = Vector3(2.42, 0.01, 6.4)
	await _ticks(3)
	_fire(disc.to_global(disc.CENTRE))
	await _ticks(4)
	session.double_left = 15.0
	await _ticks(40)
	_check(disc.last_power == 4 and session.objective.results().kills == 0,
			"collecting a boost in flight cannot strengthen a shot at a practice disc")
	await _rocket_flight()
	print("Projectile splash failures: ", failures)
	quit(0 if failures == 0 else 1)


func _rocket_flight() -> void:
	await _start()
	_equip(6)
	await _wall(Vector3(0, 0.735, 4.2), Vector3(4, 1.47, 0.12))
	_fire(left.global_position + Vector3.UP * 0.60)
	await _ticks(16)
	var rocket = session.projectiles.get_child(0)
	_check(rocket.point.z > 4.2 and rocket.point.y < 1.47 and left._soak == 0,
			"the rocket strikes the low wall that the bomb cleared")

	await _start()
	_equip(6)
	var gallery = session.targets.get_node("Gallery")
	_fire(gallery.to_global(gallery.CENTRE))
	await _ticks(4)
	rocket = session.projectiles.get_child(0)
	var p0: Vector3 = rocket.point
	await _ticks(8)
	var p1: Vector3 = rocket.point
	await _ticks(8)
	var p2: Vector3 = rocket.point
	_check(is_equal_approx(p1.distance_to(p0), 2.4) and (p1 - p0).is_equal_approx(p2 - p1),
			"the rocket climbs straight at 18 m/s without drop")
	_check(gallery.last_power == 0, "the sight line does not award an instant hit")
	session.double_left = 15.0
	await _ticks(32)
	_check(gallery.last_power == 6 and session.objective.results().kills == 0,
			"the rocket reaches the crosshair without taking a later boost")

	await _start()
	_equip(6)
	session.double_left = 0.15
	_fire(right.global_position + Vector3.UP * 1.12)
	await _ticks(26)
	rocket = session.projectiles.get_child(0)
	_check(session.double_left == 0 and rocket.point.y > 0.90 and right._soak == 12,
			"one boosted rocket hit survives boost expiry without stacking a head bonus")
	_check(left._soak == 6 and session.objective.results().kills == 2,
			"the neighbour takes one boosted splash")
	var powers := []
	for distance in [0.7, 2.0, 3.3, 3.7]:
		powers.append(rocket.power_at(left, rocket.point + Vector3.BACK * distance))
	_check(powers == [12, 6, 2, 0], "the three rocket bands double once and end at 3.6 m")

	await _start()
	_equip(6)
	_fire(left.global_position + Vector3.UP * 0.60)
	await _ticks(4)
	await _wall(Vector3(0, 1.45, 1.62), Vector3(4, 2.9, 0.03))
	await _ticks(23)
	rocket = session.projectiles.get_child(0)
	_check(rocket.point.z > 1.62 and rocket.point.z < 1.65,
			"a thin wall inserted during flight catches the rocket")
	_check(left._soak == 0 and right._soak == 0 and session.objective.results().kills == 0,
			"the splash cannot pass through that wall")
	await _ticks(40)
	await _wall(Vector3(0, 1.4, 7.24), Vector3(2, 2.8, 0.03))
	_fire(between)
	await _ticks(2)
	_check(session.projectiles.get_child(0).point.z > 7.24 and session.pistol.water == 0,
			"near cover stops a rocket before it leaves the nozzle")

	await _start()
	_equip(6)
	_fire(session.eyes.global_position + Vector3(0, 16, -2))
	await _ticks(145)
	_check(session.projectiles.get_child_count() == 1, "an upward miss keeps flying")
	await _ticks(10)
	_check(session.projectiles.get_child_count() == 0 and session.objective.results().kills == 0,
			"the rocket expires after 2.5 seconds without a burst")
