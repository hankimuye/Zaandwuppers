extends "campaign_run.gd"
## West uses only the pistol. East takes the blaster. Pass "single" after
## difficulty to skip topping up at the stairs and on the gallery.
## Pass "drink" on the west route to take the gallery recovery detour.
var single_refill := false
var drink := false
var refills := 0
var used := 0
var blaster_shots := 0
var climbers := {}
var lower: Array[Node3D] = []


func _observe_tick() -> void:
	var before: int = game.pistol.available()
	await super()
	var spent: int = before - game.pistol.available()
	if spent > 0:
		used += spent
		blaster_shots += int(game.pistol.slot == game.pistol.BLASTER)
	for guard in lower:
		if guard.position.y >= 4.95:
			climbers[guard.name] = true


func _refill(vat: Node3D) -> void:
	if game.pistol.water == game.pistol.capacity or (single_refill and refills > 0):
		return
	await super(vat)
	refills += 1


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
	# Conserve the last six units and use the blaster's range on the east approach.
	var careful: bool = game.pistol.available() <= 6 or game.pistol.slot == 2
	for i in 210:
		if guard.sleeping:
			break
		var high: bool = game.difficulty > 0 or careful or guard.winding_up
		var to: Vector3 = (_eyes_of(guard) if high else guard.splash_center()) - eyes.global_position
		var change := Vector2(angle_difference(player.rotation.y, atan2(-to.x, -to.z)),
				asin(to.normalized().y) - eyes.rotation.x)
		var mouse := InputEventMouseMotion.new()
		mouse.screen_relative = -(change * 0.62).limit_length(0.095) / game.SENSITIVITY
		root.push_input(mouse)
		if change.length() < 0.026 and game.pistol.ready_to_fire() \
				and game.pistol.available() >= game.pistol.shot_cost() \
				and to.length() < (19.9 if game.pistol.slot == 2 else 9.95):
			_click()
		await _wait(1)
	_check(guard.sleeping, "soak " + id + " at " + str(guard.position))
	print("%.1f s  " % (ticks / 60.0), id, "  water ", game.pistol.available(),
			"  drowsy ", game.drowsiness, " throws ", throws)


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
	if game.difficulty == 2:
		# Take the outer loop behind the watchtowers for the large drink.
		await _go(27, -42)
		await _go(27, -50)
		await _go(11, -50)
		await _go(0, -46)
		_check(not game.supplies.get_node("Drink60").visible, "collect the drink behind the sun")
		await _go(11, -50)
		await _go(27, -50)
		await _go(27, -34)
	else:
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
	# Sweep the extra east-side patrols before taking the high bridge.
	if game.difficulty > 0:
		await _go(32.5, -5)
		if game.difficulty == 2:
			await _fight("Lancer", 0)
		await _go(33, 5)
		await _fight("Turner", 0)
		if game.difficulty == 2:
			# The East squad follows the alarm up the side lane.
			await _go(35, -1.5)
			await _fight("EastStalls", 0)
			await _fight("FiringLane", 0)
		await _go(33, -10)
		await _go(27, -12.15)
		await _vat("Small")


func _east_pearl() -> void:
	if not game.watch.get_node("FiringLane").sleeping:
		await _go(14.5, 23)
		await _go(15, 17)
		await _fight("FiringLane", 0, true)
	await _go(16, 25)
	await _go(25, 25)
	if not game.watch.get_node("EastStalls").sleeping:
		await _fight("EastStalls", 0, true)
	await _go(32, 26)
	await _go(36, 32)
	await _fight("Pearl", 0, true)
	await _go(46, 37)
	_check(game.objective.results().treasure == 3, "collect the east pearl")
	await _go(31, 32.5)
	await _go(0, 32.5)


func _west(full: bool) -> void:
	if not full and game.difficulty == 2:
		# Take the coral shell through the lane behind the west awnings.
		await _go(-2, 32.5)
		await _go(-42, 32.5)
		_check(game.shield == 2, "take the coral shell for the market")
		await _go(-32, 32.5)
		await _go(-32, 26)
	else:
		await _go(-2, 26, 0.055)
	if not game.watch.get_node("SunCourt").sleeping:
		await _fight("SunCourt")
	if full and game.difficulty == 2:
		# Catch the chamber guard before it can trail us into the market.
		await _go(-1, 21)
		await _fight("Keeper", 0)
		await _go(-2, 26)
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
	if not full and game.difficulty == 2:
		await _fight("Dyer", 0)
	await _fight("MarketBend")
	if full and game.difficulty > 0:
		await _fight("Dyer", 0)
	await _go(-27, -6)
	await _fight("WestStairs")
	if game.difficulty == 2:
		await _fight("Mint", 0)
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
		if drink:
			await _go(-28, -36)
			_check(not game.supplies.get_node("Drink40").visible, "recover on the gallery")
		await _go(-12, -33)
		await _fight("SunDial")


func _east() -> void:
	await _go(0, 35)
	await _go(2.5, 26)
	_check(game.pistol.slot == 2, "collect the optional blaster")
	if not game.watch.get_node("SunCourt").sleeping:
		await _fight("SunCourt")
	await _go(24, 25)
	await _fight("EastStalls")
	await _go(33, 23)
	await _go(33, 8)
	if game.difficulty == 2:
		await _fight("Turner", 0)
	await _go(33, -4)
	await _fight("EastStairs")
	if game.difficulty == 2:
		await _fight("Lancer", 0)
	await _go(27, -12.15)
	await _refill(game.get_node("Encounter/Vats/Small"))


func _east_stairs(full: bool) -> void:
	await _go(29, -15)
	await _go(29, -32, 0.20)
	if full:
		await _go(30, -39.5)
		_check(game.objective.results().treasure == 2, "pearl at the edge of the gallery")
		await _go(29, -32)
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
	_check(game.objective.has_first and not game.objective.exit_ready, "gold key on the run")
	await _go(-1.4, -22)
	await _go(-1.4, 11)
	await _go(0, 17)
	await _blue()
	await _go(0, 40)


func _blue() -> void:
	await _go(0, 14)
	await _go(0, 7.5)
	_check(game.objective.has_key and game.objective.exit_ready, "walk under the bridge for blue B")
	await _go(0, 21)


func _cellar() -> void:
	await _go(-11, 32.5)
	for face in [Vector3.BACK, Vector3.FORWARD]:
		await _turn(face, -0.02)
		_key(KEY_C, true)
		_key(KEY_W, true)
		await _wait(88)
		_key(KEY_C, false)
		await _wait(4)
		_check(player.crawling, "stay low inside the tunnel")
		for i in 115:
			if (player.position.z - 36.0) * face.z > 3.2:
				break
			await _wait(1)
		_key(KEY_W, false)
		await _wait(10)
		_check(not player.crawling, "enough room to stand")
	await _go(0, 32.5)


func _combat(route: String) -> void:
	var full := route == "full"
	await _go(3.5, 41, 0.045)
	_check(game.shield == 1, "take the entrance shell")
	await _fight("Welcome", 0 if game.difficulty == 2 else 114)
	_check(game.shield == 0 and peak == 0, "absorb the opening throw")
	if game.difficulty == 2:
		# Deal with the second veteran before turning our back to open a crate.
		await _go(-1.5, 37)
		await _fight("SunCourt", 0)
	if full or game.difficulty > 0:
		await _open_crate()
	# Top off the pistol at the gate before committing to either staircase.
	await _go(-2.34, 41.1)
	await _refill(game.station)
	if route == "east":
		await _east()
	else:
		await _west(full)
	if route != "west":
		await _east_stairs(full)
	_check(player.position.y > 4.95, "climb gallery")
	await _go(0, -33, -0.055)
	_check(game.objective.has_first and not game.objective.exit_ready, "gold opens only door A")
	await _go(-2, -34.95)
	await _refill(game.get_node("Encounter/Vats/GalleryBarrel"))
	await _go(0, -28, 0.12)
	await _wait(35)
	await _go(0, -14 if full else -16)
	await _fight("Crossing", 62)
	await _go(0, 10, 0.09)
	await _go(0, 22, -0.29)
	_check(player.position.y < 0.1, "drop to the entrance court")
	await _blue()
	if full:
		await _east_pearl()
		await _cellar()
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
	var post_before: Vector3 = partner.position
	_click()
	await _wait(20)
	_check(first.alarm_left > 0 and partner.alarm_left > 0 and not partner.winding_up
			and partner.position.distance_to(post_before) > 1.0,
			"partner takes a flank outside its usual reach while the first guard prepares")
	_check(game.get_node("Encounter/Guards/WestYard").alarm_left == 0, "local alarm only")
	_check(not first.sleeping, "the first pistol hit leaves the guard active")
	await _aim(_eyes_of(first))
	_click()
	await _wait(26)
	_check(not first.sleeping and first._soak == 3, "a body and head leave the veteran in play")
	await _aim(_eyes_of(first))
	_click()
	await _wait(26)
	_check(first.sleeping and game.pistol.water == game.pistol.capacity - 3, "second headshot finishes the Medium veteran")
	await _aim(partner.splash_center())
	await _wait(58)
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
	_check(cue._mode == cue.FILLED and game.pistol.water == game.pistol.capacity, "refill three units")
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
	single_refill = "single" in args
	var route: String = "west" if args.is_empty() else args[0]
	drink = "drink" in args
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
	for guard in game.guards:
		if guard.position.y < 0.1:
			lower.append(guard)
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
		var expected := 9 if game.difficulty == 2 else 7
		_check(game.objective.results() == {"kills": expected, "secrets": 0, "treasure": 0}, "direct score")
	if single_refill:
		_check(refills == 1, "one recharge at the entrance")
	_check(used == fired + blaster_shots * (game.pistol.shot_cost() - 1), "each shot paid once")
	print("RESOURCES ", used, " spent, refills ", refills, ", blaster shots ", blaster_shots, ", ",
			"exit ", game.drowsiness, " climbers ", climbers.keys())
	print("RESULT ", route, " %.1f s, %.1f m, " % [ticks / 60.0, distance],
			fired, " shots, ", throws, " throws, peak ", peak, " water ", game.pistol.available(),
			" score ", game.objective.results(), "/", game.objective.totals())
	await _wait(140)
	quit(1 if failed else 0)
