extends "guard_trial.gd"
## Staged sight, sound, interception and real body movement on the eight Nursery flights.
const Trial := preload("res://midnight_nursery_trial.tscn")
const Sentry := preload("res://campaign/patrolling_korrel.gd")
const Pursuit := preload("res://campaign/korrel_pursuit.gd")
const Task := Pursuit.Task
const WEST := Vector3(-23, 0, 35)
const TOP := Vector3(-23, 6, 19.1)


func _clear(mode: int) -> void:
	await _load_trial(Trial, mode)
	# Keep the real watch and remove unrelated targets from the drill.
	for g in game.guards:
		g.soak(1000)
	game.guards.clear()
	game.watch._guards.clear()
	game.player.position = Vector3(0, 0.01, 50)
	await physics_frame


func _post(at: Vector3) -> Sentry:
	var guard := Sentry.new()
	guard.position = at
	guard.notice_range = 10.5
	game.watch.add_child(guard)
	guard.configure(1.4, 1.0, 19, 5, 1.58)
	guard.hunt.mode = game.difficulty
	game.watch._guards.append(guard)
	game.guards.append(guard)
	game.watch.route_guard(guard)
	return guard


func _cross(a: Vector3, b: Vector3) -> void:
	var guard := _post(a)
	guard.hunt.spotted(a.lerp(b, 0.3))
	# Keep the player out of sight. A single observed point must suffice.
	game.player.position = Vector3(0, 0.01, 5)
	await physics_frame
	var continuous := true
	var landed := false
	for i in 300:
		var at := guard.position
		guard.advance(TICK, game.player)
		continuous = continuous and guard.position.distance_to(at) < 0.14
		if guard.pursuit.task == Task.LOCAL and guard.position.distance_to(b) < 0.6:
			landed = true
			break
	_check(landed and continuous and absf(guard._floor - b.y) < 0.02,
			"walk between %s and %s, finish %s" % [a, b, guard.position])
	_check(not guard.sand.visible, "no throw while crossing")
	guard.soak(100)
	game.guards.erase(guard)
	game.watch._guards.erase(guard)
	guard.free()


func _intercept(mode: int) -> void:
	await _clear(mode)
	var lead := _post(WEST + Vector3.BACK)
	var helper := _post(Vector3(-31, 6, 18.9))
	var reserve := _post(WEST + Vector3(2, 0, 1))
	await physics_frame
	game.player.position = Vector3(-23, 1.72, 30)
	await physics_frame
	lead.advance(TICK, game.player)
	reserve.advance(TICK, game.player)
	_check(lead.hunt.committed and lead.pursuit.task == Task.FOLLOW, "witness takes stair")
	_check(reserve.pursuit.task == Task.LOCAL, "second guard leaves stair clear")
	if mode == 0:
		_check(helper.pursuit.task == Task.LOCAL, "no interception call on Easy")
		return
	_check(helper.pursuit.task == Task.COVER and not helper.hunt.committed,
			"teammate moves to cover on a report alone")
	var last := helper.hunt.last_seen
	game.player.position = Vector3(0, 0.01, 5)
	await physics_frame
	var at := helper.position
	for i in 60:
		helper.advance(TICK, game.player)
	_check(at.distance_to(helper.position) > 2 and helper.position.distance_to(TOP) < at.distance_to(TOP),
			"helper cuts across the destination floor")
	_check(helper.hunt.last_seen == last and not helper.sand.visible, "hidden turn is unknown")
	game._pause(true)
	var frozen := lead.position
	await _step(12)
	_check(lead.position == frozen, "pause holds the chase")
	game._pause(false)
	lead.soak(100)
	for i in 35:
		reserve.advance(TICK, game.player)
	_check(reserve.pursuit.task == Task.FOLLOW, "sleep frees the flight")


func _blocked_flight() -> void:
	await _clear(2)
	var lead := _post(WEST)
	lead.hunt.spotted(WEST.lerp(TOP, 0.3))
	game.player.position = Vector3(0, 0.01, 5)
	# A crowd occupies the full width of the stair, without blocking sight.
	var crowd := StaticBody3D.new()
	crowd.collision_layer = 8
	crowd.position = WEST.lerp(TOP, 0.5)
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(9, 4, 1)
	collider.shape = shape
	crowd.add_child(collider)
	game.add_child(crowd)
	await physics_frame
	var high := 0.0
	for tick in 360:
		lead.advance(TICK, game.player)
		high = maxf(high, lead.position.y)
		if lead.pursuit.task == Task.LOCAL:
			break
	_check(high > 1.5 and lead.position.distance_to(WEST) < 0.6,
			"return to the foot when the stair is blocked")
	_check(game.watch.routes._leaders.is_empty(), "release the flight after retreating")


func _sound() -> void:
	await _clear(2)
	var guard := _post(Vector3(-8, 0, -36))
	var source := Vector3(0, 0, -33)
	var routes = game.watch.routes
	await physics_frame
	_check(not routes.clear(guard, guard.position, source), "toy hull screens the shooter")
	_check(routes.audible(guard, guard.position, source, 9.0).is_empty(), "sound pays for the detour")
	var path: PackedVector3Array = routes.audible(guard, guard.position, source, 20.0)
	_check(path.size() >= 3, "sound reaches around the hull")
	game.player.position = source
	game.pistol.collect_weapon(2)
	game.pistol.water = 0
	_shoot(source + Vector3(0, 3, 10))
	_check(not guard.hunt.active(), "empty trigger makes no report")
	game.pistol.water = 12
	_shoot(source + Vector3(0, 3, 10))
	_check(guard.pursuit.task == Task.LISTEN and guard.hunt.active() and not guard.hunt.committed,
			"paid blaster shot draws an investigator")
	game.player.position = Vector3(0, 0, 50)
	await physics_frame
	var start := guard.position
	for i in 65:
		guard.advance(TICK, game.player)
	_check(guard.position.distance_to(start) > 2 and guard.hunt.last_seen == source
			and not guard.sand.visible, "moves toward the noise without a blind throw")
	for i in 430:
		guard.advance(TICK, game.player)
	_check(not guard.hunt.active() and guard.pursuit.task == Task.LOCAL, "unconfirmed sound expires")
	var west := Vector3(-10, 12, 0)
	var east := Vector3(10, 12, 0)
	var rail = game.objective.rail
	var shut: PackedVector3Array = routes.path(guard, west, east)
	_check(shut.size() > 2 and not routes.clear(guard, west, east), "upper path detours via lower walk")
	_check(routes.audible(guard, west, east, 30).is_empty(), "raised rail stops a report")
	_check(not routes.approaching(west, Vector3.RIGHT * 6).is_finite(), "no interception across a gap")
	rail.lower(0.7)
	_check(routes.path(guard, west, east) == shut, "no shortcut before the planks meet")
	rail.lower(0.6)
	await physics_frame
	_check(routes.path(guard, west, east).size() == 2 and routes.clear(guard, west, east),
			"open bridge becomes a direct route")
	_check(not routes.audible(guard, west, east, 30).is_empty(), "open bridge carries a report")
	_check(not routes.approaching(west, Vector3.LEFT * 6).is_finite(), "running away from bridge")
	var caller := _post(Vector3(-13, 12, 0))
	var helper := _post(Vector3(15, 12, 1))
	await physics_frame
	caller.hunt.spotted(west)
	caller.pursuit.advance(caller, caller._lane, caller.hunt, true, Vector3.RIGHT * 6, TICK)
	_check(helper.pursuit.task == Task.COVER and helper.hunt.last_seen == west,
			"witnessed crossing calls a helper at the far end")


func _run() -> void:
	await _clear(2)
	var flights: Array[Vector3] = game.watch.routes._flights
	_check(flights.size() == 16, "six upper flights and two cellar stairs")
	for i in range(0, flights.size(), 2):
		await _cross(flights[i], flights[i+1])
		await _cross(flights[i+1], flights[i])
	for mode in 3:
		await _intercept(mode)
	await _blocked_flight()
	await _sound()
	print("Nursery hunt ", checks, " checks, ", failures, " failures")
	quit(1 if failures else 0)
