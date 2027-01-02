extends "campaign_run.gd"
## Fight the two copper crests from outside their normal reach with one tank.


func _track(guard, count: int, high := false) -> void:
	for tick in count:
		var target: Vector3 = _eyes_of(guard) if high else guard.splash_center()
		var to := target - eyes.global_position
		var change := Vector2(angle_difference(player.rotation.y, atan2(-to.x, -to.z)),
				asin(to.normalized().y) - eyes.rotation.x)
		var event := InputEventMouseMotion.new()
		event.screen_relative = -(change * 0.32).limit_length(0.065) / game.SENSITIVITY
		root.push_input(event)
		await _wait(1)


func _body(guard) -> void:
	var before: int = guard._soak
	_click()
	await _wait(4)
	_check(guard._soak == before + 1, "one point on the body of " + guard.name)


# Shoot as soon as the pistol recovers. Stand still after the third headshot.
func _precision(front, rear) -> void:
	await _track(front, 11, true)
	var start := ticks
	var post: Vector3 = rear.position
	for i in 3:
		_click()
		await _track(front, 1, true)
		_check(front._soak == 2 * (i + 1), "two points per headshot")
		if i < 2:
			await _track(front, 11, true)
	_check(front.sleeping and throws == 0, "first veteran falls before releasing sand")
	var elapsed := ticks - start - 1
	await _track(rear, 90)
	_check(rear.sand.visible and rear.position.z - post.z > 2.8,
			"partner completes its approach and throws after the caller falls")
	await _track(rear, 90)
	_check(peak >= 12 and game.pistol.water == game.pistol.capacity - 3, "holding position costs drowsiness")
	print("RESULT precision ", elapsed, " ticks between first and last shot, ", fired,
			" shots, enemy throws ", throws, ", peak ", peak)
	quit(1 if failed else 0)


func _release(guard, look_at) -> int:
	for i in 120:
		if guard.sand.visible:
			return ticks
		await _track(look_at, 1)
	_check(false, "throw from " + guard.name)
	return ticks


func _run() -> void:
	game = load("res://sun_gate_trial.tscn").instantiate()
	root.add_child(game)
	player = game.player
	eyes = game.eyes
	var front = game.guards[0]
	var rear = game.guards[1]
	await _wait(51)
	await _go(-0.6, 45.7)
	await _track(front, 40)
	_check(not front.winding_up and not rear.winding_up and throws == 0, "outside both patrols")
	if "precision" in OS.get_cmdline_user_args():
		await _precision(front, rear)
		return
	var post: Vector3 = rear.position
	await _body(front)
	_check(rear.alarm_left > 0 and rear._soak == 0, "paid hit summons an untouched partner")
	await _track(front, 39)
	await _body(front)
	var first := await _release(front, front)
	_check(rear.position.z - post.z > 3.5 and not rear.sand.visible,
			"the helper moves out while the first guard throws")
	await _track(front, 5)
	_key(KEY_D, true)
	await _track(front, 24)
	_key(KEY_D, false)
	await _track(front, 9)
	await _body(front)
	var second := await _release(rear, front)
	_check(second - first >= 42 and second - first <= 76 and peak == 0,
			"the follow-up comes after the sidestep")
	var stop := "stop" in OS.get_cmdline_user_args()
	await _track(front, 8)
	if not stop:
		_key(KEY_A, true)
	await _track(front, 24)
	_key(KEY_A, false)
	await _track(front, 9)
	await _body(front)
	await _track(front, 33)
	await _body(front)
	_check(front.sleeping and not rear.sleeping, "five body hits on the first veteran")
	print("Volley  ", second - first, " ticks apart, peak ", peak, " stop ", stop)
	_check(peak == (12 if stop else 0), "the second pinch punishes stopping after one dodge")
	if stop:
		await _track(rear, 36)
		print("RESULT stop ", ticks, " ticks, ", fired, " shots, enemy throws ", throws, ", peak ", peak)
		quit(1 if failed else 0)
		return
	await _track(rear, 39)
	_key(KEY_W, true)
	for frame in 178:
		if player.global_position.distance_to(rear.global_position) < 6.4:
			break
		await _track(rear, 1)
	_key(KEY_W, false)
	await _track(rear, 12)
	for i in 5:
		await _aim(rear.splash_center())
		await _body(rear)
		if i == 3:
			_key(KEY_D, true)
		await _track(rear, 27)
		if i == 3:
			_key(KEY_D, false)
	await _wait(46)
	_check(rear.sleeping and game.pistol.water == game.pistol.capacity - 10 and game.objective.results().kills == 2,
			"two veterans cost ten units of water")
	print("RESULT pair ", ticks, " ticks, ", fired, " shots, enemy throws ", throws, ", peak ", peak)
	quit(1 if failed else 0)
