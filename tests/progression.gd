extends SceneTree
## Cross the actual exit gate and compare the two ways to enter the next yard.
var failures := 0
var session


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
	print("PASS " if ok else "FAIL ", label)


func _ticks(count: int) -> void:
	for i in count:
		await physics_frame


func _key(code: Key, down: bool) -> void:
	var key := InputEventKey.new()
	key.keycode = code
	key.physical_keycode = code
	key.pressed = down
	root.push_input(key)


func _tap(code: Key) -> void:
	_key(code, true)
	_key(code, false)
	await _ticks(3)
	session = current_scene.session


func _finish() -> void:
	session.player.position = Vector3(0, 3.01, -7)
	await _ticks(70)
	session.player.position = Vector3(0, 0.01, 8)
	_key(KEY_S, true)
	await _ticks(52)
	_key(KEY_S, false)
	if not session.objective.complete:
		_check(false, "the gallery key must let the player cross the gate")
		quit(1)


func _fresh() -> bool:
	var gun = session.pistol
	for slot in range(2, 7):
		if gun.owns(slot):
			return false
	return gun.slot == 1 and gun.water == 12 and gun.pack == 0 and session.shield == 0 \
			and session.drowsiness == 0 and session.double_left == 0 and not session.objective.has_key


func _carried() -> bool:
	var gun = session.pistol
	return gun.slot == 6 and gun.owns(3) and gun.owns(6) and not gun.owns(2) \
			and gun.water == 6 and gun.pack == 3 and session.shield == 2 and session.drowsiness == 50


func _run() -> void:
	change_scene_to_file("res://progression_trial.tscn")
	await scene_changed
	session = current_scene.session
	await _ticks(4)
	var first: int = session.get_instance_id()
	_check(_fresh() and session.get_node("Courtyard").level_id == &"courtyard", "start with a full pistol")
	await _tap(KEY_ENTER)
	await _tap(KEY_P)
	_check(session.get_instance_id() == first, "neither choice skips an unfinished level")

	session.guards[0].soak(2)
	session.player.position = Vector3(-2, 0.01, -7)
	session.pistol.collect_weapon(6)
	session.pistol.collect_weapon(3)
	await _tap(KEY_6)
	session.pistol.water = 2
	session.pistol.pack = 3
	session.shield = 2
	session.drowsiness = 80
	session.double_left = 12
	await _finish()
	_check(session.objective.results() == {"kills": 1, "secrets": 1, "treasure": 1}
			and session.double_left > 0, "first scorecard retains the three independent results")
	await _tap(KEY_ENTER)
	_check(session.get_node("Courtyard").level_id == &"courtyard_corner" and _carried(),
			"keep guns, launcher selection, reserve and shell, with a water floor and drowsiness cap")
	var hud = session.overlay
	_check(hud._slot == 6 and hud.has_weapon(3) and hud._remaining == 6 and hud._pack == 3
			and hud._shield == 2 and hud._drowsiness == 50 and hud._double == 0,
			"the HUD opens with the new entry values")
	_check(session.view._rocket.is_visible_in_tree() and not session.view._starter.visible
			and not session.twin.visible and not session.rocket.visible and session.blaster.visible,
			"the held rocket is visible and only owned weapon pickups are absent")
	_check(not session.objective.has_key and session.double_left == 0 and hud._results.is_empty()
			and session.objective.results() == {"kills": 0, "secrets": 0, "treasure": 0},
			"keys, double damage and results stay behind")

	session.pistol.collect_weapon(2)
	session.pistol.water = 1
	session.pistol.pack = 0
	session.shield = 0
	session.station.take_water(3)
	session.drowsiness = 100
	await _tap(KEY_ENTER)
	_check(session.drowsiness == 100, "falling asleep cannot advance the run")
	await _tap(KEY_R)
	_check(_carried() and session.station.remaining == 6 and session.blaster.visible,
			"retry restores the original entry, including the spent reserve and unclaimed blaster")
	session.guards[0].soak(2)
	session.pistol.water = 12
	await _ticks(2)
	await _tap(KEY_R)
	_check(_carried() and not session.guards[0].sleeping and session.objective.results().kills == 0,
			"retry after a kill cannot bank a refill or keep the kill")
	await _finish()
	await _tap(KEY_R)
	_check(_fresh() and session.get_node("Courtyard").level_id == &"courtyard_corner"
			and session.rocket.visible, "replaying a finished level starts that level fresh")
	await _finish()
	await _tap(KEY_ENTER)
	_check(_fresh() and session.get_node("Courtyard").level_id == &"courtyard", "a new run clears equipment")

	session.pistol.water = 9
	session.drowsiness = 20
	await _finish()
	await _tap(KEY_ENTER)
	_check(session.get_node("Courtyard").level_id == &"courtyard_corner" and session.pistol.water == 9
			and session.drowsiness == 20, "zero optional scores advance and in-range supplies stay unchanged")
	await _finish()
	await _tap(KEY_ENTER)
	session.pistol.collect_weapon(4)
	session.pistol.water = 4
	session.shield = 1
	session.drowsiness = 70
	await _finish()
	await _tap(KEY_P)
	_check(_fresh() and session.get_node("Courtyard").level_id == &"courtyard_corner"
			and session.launcher.visible, "P chooses fresh equipment for the same second level")
	print("ZA-04N progression failures: ", failures)
	quit(0 if failures == 0 else 1)
