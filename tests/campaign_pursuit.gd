extends "guard_trial.gd"
## Staged sightings on the actual campaign geometry. Advance only the test sentries.
const Campaign := preload("res://campaign/island_run.gd")
const Sentry := preload("res://campaign/patrolling_korrel.gd")
const Task := preload("res://campaign/korrel_pursuit.gd").Task
const Watch := preload("res://campaign/korrel_watch.gd")
const Difficulty := Watch.Difficulty
# Count dry stairways independently so losing a route cannot silently shrink the test.
const FLIGHTS := [4, 4, 6, 7, 8, 8, 7, 8, 6, 7, 9, 9, 9, 7, 10, 5, 8, 6, 8, 6]
var traversals := 0


func _prepare(slot: int, mode: int) -> void:
	await _load_trial(Campaign.LEVELS[slot], mode)
	var count := 0
	var routed := 0
	for guard in game.guards:
		if guard is Sentry:
			count += 1
			if guard.pursuit and guard.pursuit._routes == game.watch.routes:
				routed += 1
		# Preserve scenery, gates and crates. Keep unrelated bodies off this flight.
		guard.collision_layer = 0
		guard._zones.collision_layer = 0
	_check(count > 0 and count == routed, "%s routes %d/%d sentries" % [game.name, routed, count])
	game.guards.clear()
	game.watch._guards.clear()


func _post(at: Vector3) -> Sentry:
	var guard := Sentry.new()
	guard.position = at
	guard.notice_range = 10.0
	game.watch.add_child(guard)
	var setting: Dictionary = Watch.SETTINGS[game.difficulty]
	guard.configure(setting.speed, setting.vision, setting.reach, setting.memory, setting.rest)
	guard.hunt.mode = game.difficulty
	game.watch.route_guard(guard)
	game.watch._guards.append(guard)
	game.guards.append(guard)
	return guard


func _cross(a: Vector3, b: Vector3) -> void:
	var guard := _post(a)
	var sighting := a.lerp(b, 0.3)
	guard.hunt.spotted(sighting)
	# Prevent the player from being seen again during this drill.
	game.player.position = a.lerp(b, 0.5) + Vector3.DOWN * 30
	await physics_frame
	var moving := false
	var continuous := true
	var quiet := true
	var limit := ceili(a.distance_to(b) / (guard.hunt.PACE[game.difficulty] * TICK)) + 60
	for i in limit:
		var at := guard.position
		guard.advance(TICK, game.player)
		continuous = continuous and guard.position.distance_to(at) < 0.14
		quiet = quiet and not guard.sand.visible
		if guard.pursuit.task == Task.FOLLOW:
			moving = true
		elif moving:
			break
	var landed := guard.position.distance_to(b) < 0.6 and absf(guard._floor - b.y) < 0.02
	var released: bool = guard.pursuit.task == Task.LOCAL and game.watch.routes._leaders.is_empty()
	_check(moving and continuous and landed and released and quiet and guard.hunt.last_seen == sighting,
			"%s from %s to %s, finish %s" % [game.name, a, b, guard.position])
	traversals += 1
	_dismiss(guard)


func _dismiss(guard: Sentry) -> void:
	# A failed check must not leave the next trial with a stale reservation.
	guard.pursuit._finish()
	game.guards.erase(guard)
	game.watch._guards.erase(guard)
	guard.free()


func _causeway() -> void:
	# The lower landing of the centre flight sits on the moving causeway.
	var deck = game.get_node("Courtyard/Causeway")
	for phase in ["closed", "rising"]:
		var lookout := _post(Vector3(0, 6, 1))
		lookout.hunt.spotted(Vector3(0, 4.2, 5.8))
		game.player.position = Vector3(0, -30, 8)
		await physics_frame
		lookout.advance(TICK, game.player)
		_check(lookout.pursuit.task == Task.LOCAL and game.watch.routes._leaders.is_empty(),
				"Crown Reef: no descent with causeway " + phase)
		_dismiss(lookout)
		deck.advance(deck.SECONDS * 0.5)
	await physics_frame


func _sun_gate(mode: int) -> void:
	await _prepare(1, mode)
	var lead := _post(Vector3(29, 0, -15))
	var helper := _post(Vector3(20, 5, -32))
	game.player.position = Vector3(29, 1.82, -21)
	await physics_frame
	lead.advance(TICK, game.player)
	_check(lead.hunt.committed and lead.pursuit.task == Task.FOLLOW, "witness takes east stair")
	var respond := mode != Difficulty.EASY
	_check((helper.pursuit.task == Task.COVER) == respond and not helper.hunt.committed,
			"gallery interception on Medium and Hard only")
	# After a hidden turn, the helper should still head for the last reported landing.
	game.player.position = Vector3(0, 0, 45)
	if respond:
		var start := helper.position
		var report := helper.hunt.last_seen
		for i in 60:
			helper.advance(TICK, game.player)
		_check(helper.position.x > start.x + 2.0 and helper.hunt.last_seen == report
				and not helper.sand.visible, "helper cuts across the gallery without a blind throw")
	# Fire away from both guards to isolate the sound from a jet near miss.
	var listener := _post(Vector3(0, 0, 32))
	var second := _post(Vector3(0, 0, 29))
	await physics_frame
	game.pistol.collect_weapon(2)
	game.pistol.water = 0
	_shoot(Vector3(0, 4, 52))
	_check(not listener.hunt.active(), "empty blaster stays quiet")
	game.pistol.water = game.pistol.capacity
	_shoot(Vector3(0, 4, 52))
	_check((listener.pursuit.task == Task.LISTEN) == respond and not listener.hunt.committed
			and not second.hunt.active(), "13 m shot draws one investigator on Medium and Hard only")


func _sheltered_entry() -> void:
	await _prepare(1, Difficulty.HARD)
	var guard := _post(Vector3(9, 0, 32))
	var source := Vector3(0, 0, 39.5)
	game.player.position = source
	await physics_frame
	var routes = game.watch.routes
	# Direct distance 11.7 m. The two open legs total 16.5 m.
	_check(not routes.clear(guard, guard.position, source)
			and routes.audible(guard, guard.position, source, 12.0).is_empty(),
			"Sun Gate: a report must travel round the wall")
	game.pistol.collect_weapon(2)
	_shoot(Vector3(0, 4, 51))
	_check(guard.pursuit.task == Task.LISTEN and guard.hunt.last_seen == source,
			"blaster draws a guard from around the corner")
	game.player.position = Vector3(0, -30, 32)
	await physics_frame
	for i in 210:
		guard.advance(TICK, game.player)
		if guard.pursuit.task == Task.LOCAL:
			break
	_check(guard.position.distance_to(source) < 1 and not guard.hunt.committed and not guard.sand.visible,
			"investigator reaches the shot without tracking the hidden player")


func _run() -> void:
	for slot in Campaign.LEVELS:
		await _prepare(slot, Difficulty.HARD)
		if slot == 15:
			await _causeway()
		var flights: Array[Vector3] = game.watch.routes._flights
		_check(flights.size() == 2 * FLIGHTS[slot - 1], "%s has %d flights" % [game.name, flights.size() / 2])
		for i in range(0, flights.size(), 2):
			await _cross(flights[i], flights[i+1])
			await _cross(flights[i+1], flights[i])
	for mode in 3:
		await _sun_gate(mode)
	await _sheltered_entry()
	game.free()
	print("Campaign pursuit ", traversals, " traversals, ", checks, " checks, ", failures, " failures")
	quit(1 if failures else 0)
