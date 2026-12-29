extends SceneTree
## Give each run its own campaign before the hall first reads from disk.
const Trial := preload("res://gateway_trial.tscn")
const Store := preload("res://campaign/slot_store.gd")

class ShortWriter extends Store:
	func _stage(path: String, bytes: PackedByteArray) -> String:
		return super._stage(path, bytes.slice(0, 17))

var id := Crypto.new().generate_random_bytes(16).hex_encode()
var base := Store.ROOT + id + "/"
var failures := 0
var trial
var session


func _initialize() -> void:
	if DirAccess.dir_exists_absolute(base):
		quit(1)
		return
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
	session = trial.session


func _finish() -> void:
	session.player.position = Vector3(0, 3.01, -7)
	await _ticks(58)
	session.player.position = Vector3(0, 0.01, 9.5)
	_key(KEY_S, true)
	await _ticks(24)
	_key(KEY_S, false)
	if not session.objective.complete:
		_check(false, "gallery key and gate must finish level %d" % trial.current)
		quit(1)


func _fresh() -> bool:
	for slot in range(2, 7):
		if session.pistol.owns(slot):
			return false
	return session.pistol.slot == 1 and session.pistol.water == 12 and session.pistol.pack == 0 \
			and session.shield == 0 and session.drowsiness == 0 and not session.objective.has_key


func _carried() -> bool:
	return session.pistol.slot == 6 and session.pistol.pack == 3 and session.shield == 2 \
			and not session.pistol.owns(4) and not session.objective.has_key


func _doors() -> Array[bool]:
	var open: Array[bool] = []
	for child in trial.get_node("GatewayHall").get_children():
		if child.has_method("is_open"):
			open.append(child.is_open())
	return open


func _launch() -> void:
	if trial:
		trial.free()
	session = null
	trial = Trial.instantiate()
	trial.save.id = id
	root.add_child(trial)
	await _ticks(3)


func _run() -> void:
	await _launch()
	var route = trial.route
	_check(trial.session == null and route.completed == 0 and route.unlocked(1)
			and not route.unlocked(2) and not route.unlocked(3) and not route.unlocked(4),
			"only the Sand Kingdom is available at the start")
	await _tap(KEY_4)
	await _tap(KEY_UP)
	await _tap(KEY_ENTER)
	_check(trial.current == 1 and not trial.replay and _fresh(), "locked worlds and future levels cannot skip 1-1")
	await _tap(KEY_ENTER)
	_check(trial.current == 1 and route.completed == 0, "Enter alone cannot finish an objective")
	session.pistol.collect_weapon(6)
	session.pistol.pack = 3
	session.shield = 2
	await _finish()
	_check(session.overlay.saved and trial.save.generation == 1, "save before leaving the first scorecard")
	await _launch()
	route = trial.route
	_check(route.completed == 1 and trial.get_node("GatewayHall").selected == 2,
			"reopening the trial selects the next required entrance")
	await _tap(KEY_ENTER)
	_check(trial.current == 2 and route.completed == 1 and _carried(), "1-2 receives the equipment from 1-1")
	session.pistol.pack = 0
	session.drowsiness = 100
	await _tap(KEY_R)
	_check(trial.current == 2 and route.completed == 1 and _carried() and session.drowsiness == 0,
			"retry restores the entry without advancing")
	session.pistol.collect_weapon(4)
	await _tap(KEY_ESCAPE)
	await _tap(KEY_H)
	_check(session == null and route.completed == 1, "leaving through pause cannot credit an unfinished level")
	await _tap(KEY_ENTER)
	_check(trial.current == 2 and _carried(), "returning from the hall discards unfinished pickups")
	trial.save.store = ShortWriter.new()
	await _finish()
	_check(not session.overlay.saved and session.overlay.save_error == "SAVE_STAGE_VERIFY"
			and route.completed == 1 and Store.new().read_save(id).generation == 1,
			"a truncated write preserves the previous checkpoint")
	await _tap(KEY_R)
	await _tap(KEY_ENTER)
	await _tap(KEY_H)
	_check(session != null and session.objective.complete and trial.current == 2 and route.completed == 1,
			"save failure keeps the results frozen through replay, advance and hall inputs")
	trial.save.store = Store.new()
	await _tap(KEY_T)
	await _tap(KEY_T)
	_check(session.overlay.saved and session.overlay.save_error.is_empty()
			and route.completed == 2 and Store.new().read_save(id).generation == 2,
			"retry commits the frozen result exactly once")
	await _tap(KEY_R)
	_check(trial.current == 2 and trial.replay and _fresh(), "R on a scorecard replays that level fresh")
	session.pistol.collect_weapon(4)
	await _finish()
	await _tap(KEY_ENTER)
	_check(session == null and route.completed == 2 and Store.new().read_save(id).generation == 2,
			"replay returns to the hall without another write")
	await _tap(KEY_ENTER)
	_check(trial.current == 3 and not trial.replay and _carried(), "1-3 keeps the original gear despite replay pickups")
	await _finish()
	await _tap(KEY_ENTER)
	for guard in session.guards:
		guard.soak(16)
	session.player.position = Vector3(-2, 0.01, -7)
	await _ticks(3)
	session.player.position = Vector3(2, 0.01, -8.2)
	await _ticks(3)
	await _finish()
	_check(session.objective.results() == session.objective.totals() and route.completed == 4
			and not route.unlocked(2), "perfect 1-4 still leaves the next gateway locked")
	await _tap(KEY_H)
	_check(session == null, "H returns to the hall from a scorecard")
	await _tap(KEY_ENTER)
	_check(trial.current == 5 and not trial.replay and _carried(), "resume from the hall starts 1-5 with gear")
	await _finish()
	_check(session.objective.results() == {"kills": 0, "secrets": 0, "treasure": 0}
			and route.completed == 5 and route.unlocked(2) and not route.unlocked(3),
			"1-5 opens just the second gateway even with all optional scores at zero")
	await _tap(KEY_ENTER)
	_check(session == null, "finishing a world leads back to the hall")
	_check(_doors() == [true, false, false, false], "the new door starts closed beside the completed world")
	await _ticks(65)
	_check(_doors() == [true, true, false, false], "the Labyrinth actually opens and both later doors stay shut")
	await _launch()
	route = trial.route
	_check(route.completed == 5 and trial.get_node("GatewayHall").selected == 6
			and _doors() == [true, true, false, false] and trial.save.gear == null,
			"reopening after 1-5 restores the second gateway and a fresh entrance")
	await _tap(KEY_1)
	for i in 4:
		await _tap(KEY_DOWN)
	await _tap(KEY_UP)
	await _tap(KEY_ENTER)
	_check(trial.current == 2 and trial.replay and _fresh(), "the first world still offers a fresh replay of 1-2")
	session.pistol.collect_weapon(4)
	await _finish()
	await _tap(KEY_ENTER)
	_check(session == null and route.completed == 5 and not route.unlocked(3), "replaying 1-2 leaves 2-1 pending")

	for world in range(2, 5):
		await _tap(KEY_ENTER)
		_check(trial.current == (world - 1) * 5 + 1 and _fresh() and not trial.replay,
				"world %d starts with a fresh pistol" % world)
		session.pistol.collect_weapon(6)
		var ordered := true
		for number in range(1, 6):
			var expected := (world - 1) * 5 + number
			await _finish()
			ordered = ordered and trial.current == expected and route.completed == expected \
					and route.unlocked(world + 1) == (world < 4 and number == 5)
			await _tap(KEY_ENTER)
		_check(ordered and session == null, "world %d credits all five exits in order and returns to the hall" % world)
	_check(route.completed == 20 and not route.unlocked(5), "4-5 ends the trial without a fifth world")
	_check(_doors() == [true, true, true, true], "the final hall keeps all four worlds available for replay")
	await _launch()
	_check(trial.route.completed == 20 and trial.save.generation == 20
			and _doors() == [true, true, true, true], "reopening after 4-5 retains every replay")
	var a := base + Store.SLOTS[0]
	var b := base + Store.SLOTS[1]
	var last := FileAccess.get_file_as_bytes(b)
	_write(b, last.slice(0, 7))
	await _launch()
	_check(trial.get_node("GatewayHall").recovered and trial.route.completed == 19,
			"the hall reports recovery and points to the last playable entrance")
	_write(a, last.slice(0, 7))
	await _launch()
	await _tap(KEY_ENTER)
	_check(trial.session == null and trial.get_node("GatewayHall").load_error == "SAVE_DAMAGED"
			and FileAccess.get_file_as_bytes(a) == last.slice(0, 7)
			and FileAccess.get_file_as_bytes(b) == last.slice(0, 7), "two damaged saves cannot start a new run")
	_write(b, last)
	await _tap(KEY_T)
	_check(trial.route.completed == 20 and trial.get_node("GatewayHall").load_error.is_empty(),
			"retry loading after restoring a copy")
	DirAccess.remove_absolute(a)
	DirAccess.remove_absolute(b)
	DirAccess.remove_absolute(base)
	print("ZA-04P gateway failures: ", failures)
	quit(0 if failures == 0 else 1)


func _write(path: String, contents: PackedByteArray) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_buffer(contents)
	file.close()
