extends SceneTree
## Input only. The automated route never sets a transform, a weapon or a score.
var game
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
		event.screen_relative = -change * weight / game.SENSITIVITY
		root.push_input(event)
		await _wait(1)


func _aim(at: Vector3) -> void:
	var direction := at - eyes.global_position
	await _turn(direction, asin(direction.normalized().y))


func _go(x: float, z: float, pitch := -0.035) -> void:
	var goal := Vector3(x, player.position.y, z)
	var heading := player.position.direction_to(goal)
	await _turn(heading, pitch)
	_key(KEY_SHIFT, true)
	_key(KEY_W, true)
	for i in 430:
		if game.objective.complete or (goal - player.position).dot(heading) < 0.45:
			break
		await _wait(1)
	_key(KEY_W, false)
	_key(KEY_SHIFT, false)
	await _wait(8)
	var gap := Vector2(player.position.x - x, player.position.z - z).length()
	_check(game.objective.complete or gap < 0.65, "reach %.1f,%.1f" % [x, z])


func _scout(scout) -> void:
	await _go(0, 7.2, -0.20)
	for i in 65:
		if scout.winding_up:
			break
		await _wait(1)
	_check(scout.winding_up, "scout commits to a direction")
	await _aim(scout.splash_center())
	var lane: Vector3 = scout.sand.direction
	var end: Vector3 = player.position + lane * scout.sand.RUN_ON
	await _wait(14)
	_key(KEY_A, true)
	await _wait(30)
	_key(KEY_A, false)
	_check(scout.sand.direction == lane, "sidestep does not redirect the rush")
	# Follow the committed movement and watch it stagger before firing.
	var start := ticks
	await _aim(end + Vector3.UP * 0.45)
	await _wait(maxi(0, 77 - (ticks - start)))
	_check(scout._recover > 0 and game.drowsiness == 0, "evade the rush")
	await _aim(scout.position + Vector3.UP * 0.22)
	_click()
	await _wait(16)
	_check(scout._soak == 1 and not scout.sleeping, "one body hit")
	_click()
	await _wait(16)
	_check(scout._soak == 2 and not scout.sleeping, "two body hits leave the scout awake")
	_click()
	await _wait(30)
	_check(scout.sleeping and game.pistol.water == 9, "third body hit puts scout to sleep")


func _warning(guard) -> void:
	for i in 220:
		if guard.winding_up:
			break
		await _wait(1)
	_check(guard.winding_up, "charge warning")
	await _aim(guard.position + Vector3.UP * 0.89)
	await _wait(3)
	_click()
	await _wait(15)
	_check(guard._soak == 2 and guard.sand.visible, "a bucket hit alone leaves the charge active")
	await _aim(guard.position + Vector3.UP * 0.25)
	_click()
	await _wait(5)
	_check(guard.sleeping and guard._soak == 3 and not guard.sand.visible, "body follow-up cancels the charge")


func _pair(route: String) -> void:
	var left = game.guards[1]
	var right = game.guards[2]
	var twin := route == "twin"
	await _go(2.1 if twin else 0.0, 0.8, -0.14)
	_check(game.pistol.owns(3) == twin, "weapon choice")
	if route == "alert":
		await _aim(left.position + Vector3.UP * 0.89)
		_check(right._engaged == 0, "partner is on patrol outside normal sight")
		_click()
		await _wait(23)
		_check(not left.sleeping and left._soak == 2 and right._alert_left > 0,
				"partner reacts to a distant hit before the first guard sleeps")
		await _aim(left.position + Vector3.UP * 0.89)
		_click()
		await _wait(6)
		_check(left.sleeping, "second bucket shot puts the first guard to sleep")
		await _aim(right.position + Vector3.UP * 0.6)
		await _warning(right)
	else:
		await _go(0, -1.2, -0.11)
		await _go(0, -3.1, -0.18)
		if twin:
			await _aim(left.splash_center() + Vector3.UP * 0.43)
			_click()
			await _wait(38)
			_check(game.pistol.water == 6 and left._soak == 8 and right._soak == 0,
					"one double-barrel shot puts only the first bucket to sleep")
			for i in 100:
				if right.winding_up:
					break
				await _wait(1)
			await _aim(right.splash_center() + Vector3.UP * 0.43)
			_click()
			await _wait(5)
			_check(right._soak == 8, "the second bucket needs a separate shot")
		else:
			await _warning(left)
			await _warning(right)
	_check(left.sleeping and right.sleeping and game.pistol.water == (3 if twin else 5),
			"both asleep on budget")
	await _wait(37)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or args[0] not in ["twin", "pistol", "alert"]:
		print("Expected pistol, alert or twin")
		quit(1)
		return
	var twin := args[0] == "twin"
	game = load("res://drulepuul_trial.tscn").instantiate()
	root.add_child(game)
	player = game.player
	eyes = game.eyes
	await _wait(60)
	await _scout(game.guards[0])
	await _pair(args[0])
	await _go(-5.6, -5)
	await _go(-5.6, -9)
	await _go(-8, -9, -0.30)
	await _go(0, -10.4, -0.08)
	await _go(8, -9, -0.12)
	await _go(0, -4)
	await _go(0, 15)
	_check(game.objective.complete and game.objective.results() == game.objective.totals(), "full score")
	_check(game.pistol.owns(3) == twin and game.drowsiness == 0, "finish unhurt with chosen gear")
	print("RESULT ", args[0], " water ", game.pistol.water, " score ", game.objective.results())
	await _wait(110)
	quit(1 if failed else 0)
