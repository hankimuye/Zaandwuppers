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


func _check(ok: bool, label: String) -> void:
	if not ok:
		failed = true
		print("FAIL ", label, " at ", player.position, " water ", game.pistol.available())
		quit(1)


func _wait(count: int) -> void:
	for i in count:
		var previous := player.position
		await physics_frame
		distance += previous.distance_to(player.position)
		ticks += 1
		peak = maxi(peak, int(game.drowsiness))
		for g in game.guards:
			if g.sand.visible and not last_sand.get(g, false):
				throws += 1
			last_sand[g] = g.sand.visible
		_check(peak < 100 and not game.paused, "stay awake and active")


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


func _fight(id: String, delay := 12, sidestep := false) -> void:
	var guard = game.get_node("Encounter/Guards/" + id)
	await _aim(guard.splash_center())
	if sidestep:
		# In the last street, move across the flight path as the pinch leaves the hand.
		for frame in 116:
			if guard.sand.visible:
				break
			await _wait(1)
		_key(KEY_D, true)
		await _wait(22)
		_key(KEY_D, false)
		await _wait(5)
	else:
		await _wait(delay)
	# Start at the chest. Aim for the eyes in the wind-up or after two hits.
	# Conserve a half tank and use the blaster's range on the east approach.
	var careful: bool = game.pistol.available() <= 6 or game.pistol.slot == 2
	for i in 5:
		if guard.sleeping:
			break
		var high: bool = careful or i >= 2 or (i == 1 and guard.winding_up)
		await _aim(_eyes_of(guard) if high else guard.splash_center())
		_click()
		await _wait(22)
	_check(guard.sleeping, "soak " + id + " at " + str(guard.position))
	print("%.1f s  " % (ticks / 60.0), id, "  water ", game.pistol.available(),
			"  drowsy ", game.drowsiness, " throws ", throws)


func _refill(vat: Node3D) -> void:
	await _aim(vat.global_position + Vector3.UP * vat.water_y)
	await _wait(29)
	var before: int = game.pistol.water
	_key(KEY_E, true)
	_key(KEY_E, false)
	await _wait(22)
	_check(game.pistol.water > before, "dip and refill " + vat.name)
	print(vat.name, "  +", game.pistol.water - before, "  left ", vat.remaining)


func _open_crate() -> void:
	var crate = game.get_node("Courtyard/YardTall")
	await _aim(crate.splash_center())
	for i in 6:
		_click()
		await _wait(16)
	_check(crate.broken, "break supply crate")
	await _go(4.35, 36)
	_check(game.pistol.pack == 6, "pick up reserve")
	await _go(4.35, 33)


func _west_store() -> void:
	await _go(-28, -36)
	_check(peak > 0 and game.drowsiness < peak, "recover after a sand hit")
	await _go(-35.5, -33.5)
	await _fight("WestTower")
	await _go(-42, -33.5)
	await _go(-47, -32)
	var score: Dictionary = game.objective.results()
	_check(score.secrets == 1 and score.treasure == 1, "discover the room and west pearl")
	await _go(-42, -33.5)
	await _go(0, -33.5)
	await _fight("Arcade")
	await _go(1, -18.1)
	await _refill(game.get_node("Encounter/Vats/Large"))


func _rear_loop() -> void:
	await _go(0, -34)
	# Step into the gap between arcade pillars to see both ends of this patrol.
	await _go(20, -34)
	await _go(20, -38)
	await _fight("RearCourt")
	await _go(20, -34)
	await _go(34, -34)
	await _fight("Quay")
	await _go(41, -35)
	await _go(43, -44)
	_check(game.pistol.pack == 6, "collect the second pack")
	await _go(41, -34)
	await _go(34, -27)
	await _go(34, -18)
	await _fight("EastStairs")


func _east_pearl() -> void:
	await _go(14.5, 23)
	await _go(15, 17)
	await _fight("FiringLane", 0, true)
	await _go(16, 25)
	await _go(25, 25)
	await _fight("EastStalls", 0, true)
	await _go(32, 26)
	await _go(36, 32)
	await _fight("Pearl", 0, true)
	await _go(46, 37)
	_check(game.objective.results().treasure == 2, "collect the east pearl")
	await _go(31, 32.5)
	await _go(0, 32.5)


func _west(full: bool) -> void:
	await _go(-2, 26, 0.055)
	await _fight("SunCourt")
	await _go(-24, 26)
	await _go(-25, 22)
	await _fight("WestYard")
	await _go(-25, 10)
	if full:
		# Let a throw land before testing the gallery drink.
		for i in 310:
			if game.drowsiness > 0:
				break
			await _wait(1)
	await _fight("MarketBend")
	await _go(-27, -6)
	await _fight("WestStairs")
	await _go(-32, -11)
	await _refill(game.get_node("Encounter/Vats/Medium"))
	await _go(-29, -15)
	await _go(-29, -32, 0.30)
	await _aim(Vector3(0, 13.4, -39.7))
	await _wait(35)
	if full:
		await _west_store()
		await _rear_loop()
	else:
		await _go(-12, -33)
		await _fight("SunDial")


func _east() -> void:
	await _go(0, 35)
	await _go(2.5, 26)
	_check(game.pistol.slot == 2, "collect the optional blaster")
	await _fight("SunCourt")
	await _go(24, 25)
	await _fight("EastStalls")
	await _go(33, 23)
	await _go(33, 8)
	await _go(33, -4)
	await _fight("EastStairs")
	await _go(27, -12.15)
	await _refill(game.get_node("Encounter/Vats/Small"))


func _east_stairs() -> void:
	await _go(29, -15)
	await _go(29, -32, 0.20)
	await _go(19, -32)
	await _fight("Bridge")
	await _go(2, -33)
	await _fight("SunDial")


# A runner can slip past every guard without firing, refilling or jumping.
func _rush() -> void:
	await _go(-2, 26)
	await _go(-24, 26)
	await _go(-25.3, 10)
	await _go(-25.3, -5)
	await _go(-29, -15)
	await _go(-29, -32, 0.3)
	await _go(0, -32)
	await _go(0, -33)
	_check(game.objective.has_key, "collect key on the run")
	await _go(-1.4, -22)
	await _go(-1.4, 11)
	await _go(-1.4, 22)
	await _go(0, 40)


func _combat(route: String) -> void:
	var full := route == "full"
	await _go(3.5, 41, 0.045)
	_check(game.shield == 1, "take the entrance shell")
	await _fight("Welcome", 114)
	_check(game.shield == 0 and peak == 0, "absorb the opening throw")
	if full:
		await _open_crate()
	# Top off the pistol at the gate before committing to either staircase.
	await _go(-2.34, 41.1)
	await _refill(game.station)
	if route == "east":
		await _east()
	else:
		await _west(full)
	if route != "west":
		await _east_stairs()
	_check(player.position.y > 4.95, "climb gallery")
	await _go(0, -33, -0.055)
	_check(game.objective.has_key, "collect key")
	await _go(-2, -34.95)
	await _refill(game.get_node("Encounter/Vats/GalleryBarrel"))
	await _go(0, -28, 0.12)
	await _wait(35)
	await _go(0, -14 if full else -16)
	await _fight("Crossing", 62)
	await _go(0, 10, 0.09)
	await _go(0, 22, -0.29)
	_check(player.position.y < 0.1, "drop to the entrance court")
	if full:
		await _east_pearl()
	await _go(0, 40, 0.32)


func _press(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	for down in [true, false]:
		event.pressed = down
		root.push_input(event)


# Stop outside both normal notice ranges. Only the paid shot alerts this pair.
func _watch_demo() -> void:
	var first = game.get_node("Encounter/Guards/Welcome")
	var partner = game.get_node("Encounter/Guards/SunCourt")
	var start: Vector3 = first.position
	await _wait(90)
	_check(start.distance_to(first.position) > 1.0, "walk the beat")
	await _go(-0.6, 45.7)
	await _aim(first.splash_center())
	_check(not first.winding_up and not partner.winding_up and throws == 0,
			"patrol before the shot")
	_click()
	await _wait(20)
	_check(first.alarm_left > 0 and partner.alarm_left > 0 and partner.winding_up,
			"partner reacts outside its usual reach")
	_check(game.get_node("Encounter/Guards/WestYard").alarm_left == 0, "local alarm only")
	_check(not first.sleeping, "the first pistol hit leaves the guard active")
	await _aim(_eyes_of(first))
	_click()
	await _wait(26)
	_check(first.sleeping and game.pistol.water == 10, "body and head finish the Medium guard")
	await _aim(partner.splash_center())
	await _wait(84)
	_check(partner.sand.visible, "partner actually throws")
	await _go(-3.5, 42.1, -0.18)
	await _turn(Vector3.FORWARD, -0.25)
	await _wait(90)
	var cue = game.overlay._refill
	_check(cue._mode == cue.DIP and not game.pistol.submerged, "show the dipping motion")
	await _aim(game.station.position + Vector3.UP * game.station.water_y)
	await _wait(76)
	_check(cue._mode == cue.PRESS and game.pistol.submerged, "show E only in the water")
	_press(KEY_E)
	await _wait(22)
	_check(cue._mode == cue.FILLED and game.pistol.water == 12, "refill both units")
	await _wait(58)
	await _turn(Vector3.FORWARD, -0.02)
	await _wait(38)
	_check(partner.alarm_left <= 0, "alarm expires")
	_press(KEY_ESCAPE)
	var post: Vector3 = partner.position
	for key in [KEY_LEFT, KEY_RIGHT, KEY_RIGHT, KEY_LEFT]:
		for frame in 45:
			await physics_frame
		_press(key)
		_check(game.paused and partner.position == post, "pause freezes patrol")
		_check(game.overlay.difficulty == 1 and game.watch.difficulty == 1, "read-only difficulty")
	_check(game.watch.difficulty == 1, "keep Medium")
	for frame in 35:
		await physics_frame
	_press(KEY_ESCAPE)
	await _wait(30)
	print("PASS patrol, shared alarm, live throw, visual refill and pause controls")
	quit(1 if failed else 0)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var route: String = "west" if args.is_empty() else args[0]
	# A fixture can choose the initial encounter before it enters the tree.
	# The actual campaign gets that value only from the crossed bridge.
	game = load("res://sun_gate_trial.tscn").instantiate()
	if args.size() > 1:
		var mode := ["easy", "medium", "hard"].find(args[1])
		if mode < 0:
			game.free()
			quit(1)
			return
		game.difficulty = mode
		print("Difficulty ", args[1])
	root.add_child(game)
	player = game.player
	eyes = game.eyes
	_check(game.watch.difficulty == game.difficulty, "initial difficulty")
	if route == "watch":
		await _watch_demo()
		return
	_check(route in ["west", "east", "full", "rush"], "unknown route")
	await _wait(38)
	if route == "rush":
		await _rush()
	else:
		await _combat(route)
	await _go(0, 55)
	_check(game.objective.complete and throws > 0, "finish under fire")
	if route != "east":
		_check(not game.pistol.owns(2), "finish with only the starter")
	if route == "full":
		_check(game.objective.results() == game.objective.totals(), "perfect score")
	elif route == "rush":
		_check(fired == 0 and game.objective.results() == {"kills": 0, "secrets": 0, "treasure": 0},
				"objective only")
	else:
		_check(game.objective.results() == {"kills": 7, "secrets": 0, "treasure": 0}, "direct score")
	print("RESULT ", route, " %.1f s, %.1f m, " % [ticks / 60.0, distance],
			fired, " shots, ", throws, " throws, peak ", peak, " water ", game.pistol.available(),
			" score ", game.objective.results(), "/", game.objective.totals())
	await _wait(140)
	quit(1 if failed else 0)
