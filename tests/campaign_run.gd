@abstract
extends SceneTree
## Continuous live routes. Send only ordinary keyboard and mouse events to the session.
var game
var player: CharacterBody3D
var eyes: Camera3D
var ticks := 0
var fired := 0
var throws := 0
var distance := 0.0
var peak := 0
var last_sand := {}
var failed := false
var headshot_reserve := 4


func _initialize() -> void:
	_run.call_deferred()


func _key(code: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = down
	root.push_input(event)


func _click() -> void:
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		root.push_input(event)
	fired += 1


# The combat sweeps visit the original storeroom and its two route pearls.
# Optional detours are exercised separately in the exploration tests.
func _check_sweep(pearls := 2) -> void:
	var goal = game.objective
	var expected := {"kills": goal.totals().kills, "secrets": 1, "treasure": pearls}
	_check(goal.results() == expected, "all guards, the storeroom and route pearls")
	_check(goal.totals().treasure == 4, "four available pearls")
	_check(goal._found.has(goal.get_node("Storeroom/Bounds")), "original room discovered")
	for pearl in goal.get_node("Treasures").get_children().slice(0, pearls):
		_check(not pearl.visible, "collected " + str(pearl.name))


func _check(ok: bool, label: String) -> void:
	if not ok:
		failed = true
		print("FAIL ", label, " at ", player.position, " water ", game.pistol.available())
		quit(1)


func _wait(count: int) -> void:
	for i in count:
		await _observe_tick()
		_check(peak < 100 and not game.paused, "stay awake and active")


# Exposure trials can continue sampling until the first sleep frame.
func _observe_tick() -> void:
	var previous := player.position
	await physics_frame
	distance += previous.distance_to(player.position)
	ticks += 1
	peak = maxi(peak, int(game.drowsiness))
	for g in game.guards:
		if g.sand.visible and not last_sand.get(g, false):
			throws += 1
		last_sand[g] = g.sand.visible


func _turn(toward: Vector3, pitch: float) -> void:
	var yaw := atan2(-toward.x, -toward.z)
	var change := Vector2(angle_difference(player.rotation.y, yaw), pitch - eyes.rotation.x)
	var steps := maxi(1, ceili(change.length() * 21.0))
	for i in steps:
		var mouse := InputEventMouseMotion.new()
		var weight := smoothstep(0.0, steps, i + 1.0) - smoothstep(0.0, steps, i)
		mouse.screen_relative = -change * weight / game.SENSITIVITY
		root.push_input(mouse)
		await _wait(1)


func _aim(at: Vector3) -> void:
	var delta := at - eyes.global_position
	await _turn(delta, asin(delta.normalized().y))


func _pull(id: String) -> void:
	var lever = game.objective.get_node("Levers/" + id)
	_check(not lever.pulled, "find unused control " + id)
	await _aim(lever.to_global(lever.POST))
	_key(KEY_E, true)
	_key(KEY_E, false)
	await _wait(2)
	_check(lever.pulled, "activate " + id)


func _go(x: float, z: float, pitch := -0.045) -> void:
	var to := Vector3(x, player.position.y, z) - player.position
	await _turn(to, pitch)
	_key(KEY_SHIFT, true)
	_key(KEY_W, true)
	var heading := to.normalized()
	var goal := player.position + to
	for i in range(ceili(to.length() * 13) + 90):
		if (goal - player.position).dot(heading) < 0.45 or game.objective.complete:
			break
		await _wait(1)
	_key(KEY_W, false)
	_key(KEY_SHIFT, false)
	await _wait(8)
	var gap := Vector2(x - player.position.x, z - player.position.z)
	_check(gap.length() < 0.65 or game.objective.complete, "reach %.1f,%.1f" % [x, z])


# Estimate the eye line from the visible crouch and jump, without querying hit zones.
func _eyes_of(guard) -> Vector3:
	return guard.global_position.lerp(guard.splash_center(), 1.5)


func _refill(vat: Node3D) -> void:
	await _aim(vat.global_position + Vector3.UP * vat.water_y)
	await _wait(29)
	var before: int = game.pistol.water
	_key(KEY_E, true)
	_key(KEY_E, false)
	await _wait(22)
	_check(game.pistol.water > before, "dip and refill " + vat.name)
	print(vat.name, "  +", game.pistol.water - before, "  left ", vat.remaining)


func _duel(id: String, delay := 10) -> void:
	var guard = game.get_node("Encounter/Guards/" + id)
	await _aim(guard.splash_center())
	await _wait(delay)
	for i in 6:
		if guard.sleeping:
			break
		var high: bool = i > 0 or game.pistol.available() <= headshot_reserve
		var target: Vector3 = _eyes_of(guard) if high else guard.splash_center()
		if guard.species == "Drulepuul":
			target = guard.position + Vector3.UP * (0.81 if high else 0.23)
		await _aim(target)
		_click()
		await _wait(20)
	_check(guard.sleeping, "soak " + id + " at " + str(guard.position))
	print("%.1f s  " % (ticks / 60.0), id, "  water ", game.pistol.available(),
			"  drowsy ", game.drowsiness, " attacks ", throws)


func _jumper(id: String) -> void:
	var guard = game.get_node("Encounter/Guards/" + id)
	for i in 6:
		if guard.sleeping:
			break
		await _aim(guard.global_position + Vector3.UP * guard._look.head_height())
		_click()
		await _wait(16)
	_check(guard.sleeping, "soak " + id + " at " + str(guard.position))
	print("%.1f s  " % (ticks/60.0), id, "  water ", game.pistol.available(), " drowsy ", game.drowsiness)


func _vat(id: String) -> void:
	await _refill(game.get_node("Encounter/Vats/" + id))


@abstract func _run() -> void
