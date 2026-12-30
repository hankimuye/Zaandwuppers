extends "guard_trial.gd"
## Stage the same pistol hit between the market counters from either side.
const Trial := preload("res://sun_gate_trial.tscn")
enum Route { EAST, WEST, DIRECT }


func _block(at: Vector3, height: float) -> void:
	var box := StaticBody3D.new()
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1, height, 1)
	collider.shape = shape
	box.add_child(collider)
	box.position = at + Vector3.UP * height * 0.5
	game.add_child(box)


func _market(x: float, route: Route, blocked: Array[Route], label: String,
		screen := false) -> void:
	await _load_trial(Trial, 1)
	var caller = game.watch.get_node("WestYard")
	var helper = game.watch.get_node("MarketBend")
	var start: Vector3 = helper.position
	var targets := {Route.DIRECT: start.move_toward(caller.position, 4.5)}
	for point in helper.flank_posts:
		var side := Route.EAST if point.x > start.x else Route.WEST
		targets[side] = Vector3(point.x, start.y, point.y)
	var expected: Vector3 = targets[route]
	game.player.position = Vector3(x, 0.001, 19.8)
	for side in blocked:
		var post: Vector3 = targets[side]
		if screen:
			# Tall screens beyond the posts leave both approaches open.
			_block(post.lerp(game.player.position, 0.2), 3.0)
		else:
			# A low box on the approach obstructs the capsule but leaves sight lines open.
			_block(start.lerp(post, 0.5), 0.55)
	await physics_frame
	_shoot(caller.splash_center())
	await _step(36)
	_check(game.pistol.water == 11 and caller.alarm_left > 0 and helper.alarm_left > 0,
			label + " alerts both guards with one shot")
	var motion: Vector3 = (helper.position - start).slide(Vector3.UP)
	_check(motion.length() > 2.5 and motion.normalized().dot(start.direction_to(expected)) > 0.999,
			label + " starts along the clear approach")
	if blocked.is_empty() and route == Route.EAST:
		var stopped: Vector3 = helper.position
		var memory: float = helper.alarm_left
		game._pause(true)
		await _step(15)
		_check(helper.position == stopped and helper.alarm_left == memory, "pause freezes a flank")
		game._pause(false)
	var reached := false
	var first := -1
	var second := -1
	for tick in 300:
		await _step()
		reached = reached or helper.position.distance_to(expected) < 0.1
		if first < 0 and caller.sand.visible:
			first = tick
		if helper.sand.visible:
			second = tick
			break
	_check(reached and second >= 0, label + " reaches its destination and throws")
	if route != Route.DIRECT:
		_check(first >= 0 and second - first >= 30 and second - first <= 78,
				label + " leaves time for a second dodge from a cold start")
	# Leave the market so the helper can settle back into its normal beat.
	game.player.position = Vector3(0, 0.001, 49)
	await _step(340)
	var home: Vector3 = helper.position
	await _step(60)
	_check(helper.alarm_left == 0.0 and is_equal_approx(home.x, start.x)
			and home.z >= start.z - 0.01 and home.z <= start.z + helper.beat.y + 0.01
			and home.distance_to(helper.position) > 0.1, label + " resumes its original patrol")


func _run() -> void:
	await _market(-26, Route.EAST, [], "East flank")
	await _market(-26.9, Route.WEST, [], "West flank")
	await _market(-26, Route.WEST, [Route.EAST], "Blocked east flank")
	await _market(-26, Route.DIRECT, [Route.EAST, Route.WEST], "Both approaches blocked")
	await _market(-26, Route.DIRECT, [Route.EAST, Route.WEST], "Both firing lines blocked", true)
	game.free()
	print("Flank posts %d/%d" % [checks - failures, checks])
	quit(1 if failures else 0)
