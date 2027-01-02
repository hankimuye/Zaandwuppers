extends "sun_gate.gd"
## Stage at the two banks, then use real inputs and Jolt. Disable opponents
## for timing measurements. The separate campaign route retains combat.


func _key(code: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = down
	root.push_input(event)


func _hold(code: Key, ticks: int) -> void:
	_key(code, true)
	await _ticks(ticks)
	_key(code, false)


func _bank(level: String, start: Vector3, yaw: float) -> void:
	change_scene_to_file("res://%s_trial.tscn" % level)
	await scene_changed
	session = current_scene
	session.guards.clear()
	session.player.position = start
	session.player.velocity = Vector3.ZERO
	session.player.rotation.y = yaw
	session.eyes.rotation.x = 0.0
	await _ticks(3)


func _vault() -> void:
	await _bank("reed_locks", Vector3(40, 0.01, 27), 0.0)
	var player = session.player
	var pistol = session.pistol
	pistol.water = 0
	pistol.pack = 3
	await _ticks(60)
	_check(not player.swimming and pistol.water == 0, "no refill on the bank")
	_key(KEY_W, true)
	await _ticks(90)
	_check(player.swimming and not player.underwater and pistol.water in range(1, 13),
			"wading into the lock starts a gradual refill before diving")
	_key(KEY_C, true)
	await _ticks(105)
	_key(KEY_W, false)
	await _ticks(18)
	_key(KEY_C, false)
	_check(player.underwater and not player.crawling and player.air < 12,
			"diving spends air without shrinking the capsule")
	_check(pistol.water == 24 and pistol.pack == 3 and session.overlay._remaining == 24,
			"automatic refill caps the tank and preserves the pack")
	await _hold(KEY_D, 265)
	var score: Dictionary = session.objective.results()
	_check(player.position.x > 60 and player.underwater and player.air > 4,
			"swim through the arch with air to return")
	_check(score.treasure == 2 and score.secrets == 1 and session.objective.totals().secrets == 2,
			"both pearls and the submerged secret register")
	_key(KEY_A, true)
	await _ticks(130)
	_key(KEY_SPACE, true)
	await _ticks(194)
	_key(KEY_A, false)
	_check(player.swimming and not player.underwater and session.drowsiness == 0,
			"surface in open water before running out of breath")
	await _hold(KEY_W, 227)
	_key(KEY_SPACE, false)
	_check(player.position.z < 4 and player.is_on_floor() and not player.swimming
			and player.air == 12 and session.objective.results() == score, "walk out on the opposite bank")


func _key_route() -> void:
	await _bank("shell_breakwater", Vector3(46, 0.01, 40.5), PI)
	var player = session.player
	await _hold(KEY_W, 104)
	await _ticks(60)
	_check(player.swimming and not player.underwater and not session.objective.has_key,
			"float outside the shell without taking the key")
	await _hold(KEY_C, 73)
	await _hold(KEY_W, 87)
	_check(player.underwater and session.objective.has_key and not session.objective.exit_ready,
			"reach the submerged key while the exit stays locked")
	await _hold(KEY_E, 2)
	_check(player.underwater and session.objective.get_node("Levers/Pearl").pulled
			and session.objective.exit_ready, "use the submerged lever during the dive")
	await _hold(KEY_S, 91)
	await _hold(KEY_SPACE, 78)
	_check(session.gate.is_open() and not player.underwater and player.air > 0
			and session.drowsiness == 0, "the dive opens the exit in one breath")
	await _hold(KEY_D, 134)
	_check(player.position.x < 39 and player.is_on_floor(), "return via the west stairs")


func _air_limit() -> void:
	await _bank("shell_breakwater", Vector3(46, -1.54, 48), PI)
	var player = session.player
	var pistol = session.pistol
	pistol.water = 0
	await _hold(KEY_C, 46)
	var air: float = player.air
	var water: int = pistol.water
	_check(air > 11 and air < 12 and water == 9, "twelve units per second and air starts at eye depth")
	session._pause(true)
	await _ticks(80)
	_check(player.air == air and pistol.water == water, "pause freezes both meters")
	session._pause(false)
	await _ticks(671)
	_check(player.air > 0 and player.air < 0.3 and session.drowsiness == 0, "twelve seconds of air")
	await _ticks(68)
	_check(player.air == 0 and session.drowsiness > 20 and session.drowsiness < 30,
			"low air leads to drowsiness at 25 percent per second")
	await _hold(KEY_SPACE, 82)
	var sleepy: float = session.drowsiness
	await _ticks(180)
	_check(not player.underwater and player.air == 12 and sleepy == session.drowsiness
			and sleepy < 60, "surfacing stops the penalty and replenishes air")
	await _hold(KEY_C, 1000)
	_check(session.drowsiness == 100 and player.underwater, "staying submerged ends the attempt")
	_key(KEY_R, true)
	await scene_changed
	_key(KEY_R, false)
	await _ticks(2)
	_check(current_scene.player.air == 12 and not current_scene.player.swimming
			and current_scene.drowsiness == 0, "retry starts dry and awake")


func _run() -> void:
	await _vault()
	await _key_route()
	await _air_limit()
	print("Swimming failures ", failures)
	quit(1 if failures else 0)
