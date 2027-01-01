extends SceneTree
## Hold a real movement key through the first attack in an isolated seven-metre lane.
const Yard := preload("res://kiln_trial.tscn")
const Watch := preload("res://campaign/korrel_watch.gd")
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _key(key: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = key
	event.physical_keycode = key
	event.pressed = down
	root.push_input(event)


func _check(ok: bool, what: String) -> void:
	if not ok:
		failures += 1
	print("PASS " if ok else "FAIL ", what)


func _attempt(light: bool, movement: String, mode := Watch.Difficulty.MEDIUM) -> Dictionary:
	var scene := Yard.instantiate()
	scene.difficulty = mode
	root.add_child(scene)
	var guard = scene.guards[int(light)]
	scene.guards[int(not light)].soak(20)
	guard.position = Vector3(0, 0, 4)
	if light:
		# Reset the posts too so both projectiles start on the same seven-metre course.
		guard._lane = Watch.Sentry.Lane.new(guard.global_position, Vector2.ZERO)
	var shot = guard.sand
	var launched := -1
	var arrived := -1
	var start := Vector3.ZERO
	var yaw := 0.0
	var landing := Vector3.ZERO
	for tick in 312:
		if tick == 158 and movement != "still":
			_key(KEY_D, true)
			if movement == "sprint":
				_key(KEY_SHIFT, true)
		await physics_frame
		if launched < 0 and shot.visible:
			launched = tick
			start = shot.global_position
			yaw = guard.rotation.y
			if movement == "reverse":
				_key(KEY_D, false)
				_key(KEY_A, true)
		elif tick == launched + 1 and launched >= 0 and not light and movement == "reverse":
			_check(absf(angle_difference(guard.rotation.y, yaw)) < 0.01,
					"follow through on the same heading")
		elif launched >= 0 and arrived < 0 and (not shot.visible or (not light and shot._burst)):
			arrived = tick
			landing = shot.global_position
		if arrived >= 0 and tick > arrived + 6:
			break
	for key in [KEY_A, KEY_D, KEY_SHIFT]:
		_key(key, false)
	var result := {"power": scene.drowsiness, "land": landing, "start": start,
			"ticks": arrived - launched, "release": launched}
	var label := "%s %s %s  %d ticks, +%d%%" % [guard.species, Watch.Difficulty.keys()[mode],
			movement, result.ticks, result.power]
	_check(launched > 0 and arrived > launched, label)
	scene.free()
	await physics_frame
	return result


func _run() -> void:
	var flick := await _attempt(true, "still")
	var lob := await _attempt(false, "still")
	_check(flick.power == 12 and lob.power == 30 and flick.ticks < lob.ticks,
			"a quicker light pinch and a heavier lob")
	var dodge := await _attempt(true, "walk")
	var steady := await _attempt(false, "walk")
	var reverse := await _attempt(false, "reverse")
	_check(dodge.power == 0 and steady.power == 10 and reverse.power == 0,
			"steady strafe evades the pinch, change direction to beat the lead")
	_check(steady.start.is_equal_approx(reverse.start) and steady.land.is_equal_approx(reverse.land),
			"reversing after release does not steer the lob")
	var track := await _attempt(true, "walk", Watch.Difficulty.HARD)
	var feint := await _attempt(true, "reverse", Watch.Difficulty.HARD)
	_check(track.power == 12 and feint.power == 0,
			"Hard Korrel anticipates a steady strafe, but misses a reversal")
	var easy := await _attempt(false, "walk", Watch.Difficulty.EASY)
	var hard := await _attempt(false, "walk", Watch.Difficulty.HARD)
	var run := await _attempt(false, "sprint")
	_check(easy.power == 0 and hard.power > 0 and run.power == 0,
			"no lead on Easy, steady walk punished on Hard, bounded lead on Medium")
	print("Attack variation failures ", failures)
	quit(1 if failures else 0)
