extends SceneTree
## Input only. The automated route never sets a transform, a weapon or a score.
## Add "woman" to exercise the other portrait and sleeve through the same route.
var game
var walk
var player: CharacterBody3D
var eyes: Camera3D
var ticks := 0
var failed := false


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	if ok:
		print("PASS ", label, " at %.1f s" % (ticks / 60.0))
	else:
		failed = true
		print("FAIL ", label, " at ", player.position, " t=", ticks)
		quit(1)


func _key(code: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = down
	root.push_input(event)


func _tap(code: Key) -> void:
	_key(code, true)
	_key(code, false)


func _click() -> void:
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		root.push_input(event)


func _wait(count: int) -> void:
	for i in count:
		await physics_frame
		ticks += 1


func _turn(direction: Vector3, pitch: float) -> void:
	var yaw := atan2(-direction.x, -direction.z)
	var change := Vector2(angle_difference(player.rotation.y, yaw), pitch - eyes.rotation.x)
	var steps := maxi(1, ceili(change.length() * 26.0))
	for i in steps:
		var event := InputEventMouseMotion.new()
		var weight := smoothstep(0.0, steps, i + 1.0) - smoothstep(0.0, steps, i)
		event.screen_relative = -change * weight / walk.SENSITIVITY
		root.push_input(event)
		await _wait(1)


func _aim(at: Vector3) -> void:
	var direction := at - eyes.global_position
	await _turn(direction, asin(direction.normalized().y))


func _go(x: float, z: float, pitch := -0.035, jump := false) -> void:
	var goal := Vector3(x, player.position.y, z)
	var heading := player.position.direction_to(goal)
	await _turn(heading, pitch)
	_key(KEY_SHIFT, true)
	_key(KEY_W, true)
	var jumped := false
	for i in 430:
		if (goal - player.position).dot(heading) < 0.45:
			break
		if jump and not jumped and player.position.z < 9.05:
			_tap(KEY_SPACE)
			jumped = true
		await _wait(1)
	_key(KEY_W, false)
	_key(KEY_SHIFT, false)
	await _wait(8)
	_check(Vector2(player.position.x - x, player.position.z - z).length() < 0.65, "reach %.1f,%.1f" % [x, z])


func _cross(mode: int, miss: bool) -> void:
	var x := float(mode - 1) * 11.0
	if x != 0:
		await _go(x, 23)
	await _go(x, 14, -0.21 if mode == 2 else -0.06)
	_check(game.bridge == -1, "no selection on approach")
	if miss:
		_key(KEY_SHIFT, true)
		_key(KEY_W, true)
		await _wait(112)
		_key(KEY_SHIFT, false)
		_key(KEY_W, false)
		_check(game.bridge == -1 and player.position.z > 20, "miss returns to the Urk bank")
		await _go(x, 14, -0.21)
	if mode == 2:
		await _wait(34)
	await _go(x, -2, -0.26 if mode == 2 else -0.04, mode == 2)
	_check(game.bridge == -1, "selection waits for land")
	await _aim(Vector3(-1, 4.4, 44))
	await _wait(48)
	await _aim(Vector3(-23, 7.0, 24))
	await _wait(36)
	await _go(x, -9, 0.06)
	_check(game.bridge == mode and walk.overlay.difficulty == mode, "bridge sets the run")
	if x != 0:
		await _go(0, -23, 0.15)


func _court() -> void:
	await _go(0, -33, 0.23)
	await _wait(27)
	await _go(0, -39.4, 0.07)
	_check(not walk.gate.is_open(), "door waits for use")
	await _wait(22)
	_tap(KEY_E)
	await _wait(65)
	_check(walk.gate.is_open(), "open castle door")
	await _go(0, -47.8, 0.10)
	await _wait(65)
	for target in ["Yard", "Centre", "Gallery"]:
		var disc = walk.targets.get_node(target)
		await _aim(disc.position + Vector3.UP * 1.61)
		_click()
		await _wait(21)
		_check(disc.last_power == 1, "hit " + target)
	await _go(-3.3, -48.9, -0.23)
	await _turn(Vector3.FORWARD, -0.23)
	await _wait(47)
	_check(not walk.pistol.submerged and walk.pistol.water == 9, "approach with room in the tank")
	await _aim(walk.station.position + Vector3.UP * walk.station.water_y)
	await _wait(47)
	_check(walk.pistol.submerged, "dip")
	_tap(KEY_E)
	await _wait(52)
	_check(walk.pistol.water == 12 and walk.guards.is_empty(), "enemy-free practice and refill")
	await _go(-8.5, -57, 0.12)
	await _go(-16.5, -64, 0.21)
	await _turn(Vector3.FORWARD, 0.06)
	await _wait(45)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var mode := ["easy", "medium", "hard"].find(args[0]) if args.size() else 2
	if mode < 0 or change_scene_to_file("res://island_run.tscn") != OK:
		quit(1)
		return
	await scene_changed
	game = current_scene
	# Do not read a player checkpoint or assume their adventure is new.
	game.adventures[mode] = Crypto.new().generate_random_bytes(16).hex_encode()
	walk = game.session
	player = walk.player
	eyes = walk.eyes
	await _wait(95)
	_check(walk.guards.is_empty() and game.bridge == -1, "peaceful start")
	var original = walk.hero
	_check(original.id == &"fisherman" and walk.overlay._choices.size() == 2,
			"both characters available before crossing")
	if args.has("woman"):
		var nozzle: Vector3 = walk.view.nozzle(0)
		_tap(KEY_ESCAPE)
		_tap(KEY_V)
		_check(walk.paused and walk.hero == original, "pause blocks changes")
		_tap(KEY_ESCAPE)
		_tap(KEY_V)
		_check(walk.hero.id == &"urker_woman" and walk.overlay.hero == walk.hero
				and walk.hero.portrait != original.portrait, "choose the woman")
		_check(walk.view._cuff.material_override.albedo_color.is_equal_approx(walk.hero.cuff)
				and walk.view.nozzle(0).is_equal_approx(nozzle)
				and walk.pistol.slot == 1 and walk.pistol.water == 12, "new cuff, same grip and water")
		_tap(KEY_V)
		_check(walk.hero == original, "cycle back to the fisherman")
		_tap(KEY_V)
	var chosen = walk.hero
	await _cross(mode, args.has("miss"))
	_tap(KEY_V)
	_check(walk.hero == chosen and walk.overlay._choices.is_empty(),
			"finish bridge with chosen portrait")
	await _court()
	_key(KEY_SHIFT, true)
	_key(KEY_W, true)
	for i in 170:
		await _wait(1)
		if game.current > 0:
			break
	_key(KEY_W, false)
	_key(KEY_SHIFT, false)
	player = game.session.player
	_check(game.current == 1 and game.session.watch.difficulty == mode, "Sun Gate inherits the bridge")
	_check(game.session.hero == chosen and game.session.overlay.hero == chosen
			and game.session.view._sleeve.material_override.albedo_color.is_equal_approx(chosen.sleeve),
			"Sun Gate inherits character and sleeve")
	await _wait(110)
	if args.has("woman"):
		_tap(KEY_ESCAPE)
		_tap(KEY_H)
		await _wait(8)
		_tap(KEY_V)
		_check(game.current == 0 and game.bridge == mode and game.session.hero == chosen
				and game.session.overlay._choices.is_empty(), "return to the hall keeps the character")
	quit(1 if failed else 0)
