extends SceneTree
## Place the player at boundaries for focused checks. island_walk covers the actual journey.
const Trial := preload("res://island_run.tscn")
const Store := preload("res://campaign/slot_store.gd")
const Pistol := preload("res://player/water_pistol.gd")
var game
var ids := []
var failures := 0


func _initialize() -> void:
	for i in 3:
		var id := Crypto.new().generate_random_bytes(16).hex_encode()
		if DirAccess.dir_exists_absolute(Store.ROOT + id):
			quit(1)
			return
		ids.append(id)
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
	print("PASS " if ok else "FAIL ", label)


func _ticks(count: int) -> void:
	for i in count:
		await physics_frame


func _key(code: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = down
	root.push_input(event)


func _tap(code: Key) -> void:
	_key(code, true)
	_key(code, false)
	await _ticks(4)


func _place(x: float, z: float, y := 0.0) -> void:
	game.session.player.position = Vector3(x, y + 0.01, z)
	game.session.player.velocity = Vector3.ZERO
	await _ticks(4)


func _launch(lane: int) -> void:
	if game:
		game.free()
	game = Trial.instantiate()
	game.adventures = ids
	root.add_child(game)
	await _ticks(4)
	var x := float(lane - 1) * 11
	await _place(x, -5.5)
	await _place(x, -6.4)


func _door(number: int) -> void:
	await _place(-16.5 + 11.0 * (number - 1), -77.0)
	_key(KEY_W, true)
	await _ticks(24)
	_key(KEY_W, false)
	await _ticks(3)


func _finish() -> void:
	_check(await preload("pull_controls.gd").engage(game.session), "operate the level controls")
	if game.session.objective.has_node("Passage"):
		await _ticks(56)
	for id in ["GalleryKey", "ExitKey"]:
		var key: Node3D = game.session.objective.get_node_or_null(id)
		if key:
			var at := key.global_position
			await _place(at.x, at.z, at.y - 1.15)
			await _ticks(56)
	if game.session.objective.exit_guard:
		await _ticks(18)
		var guardian = game.session.objective.exit_guard
		_check(guardian.awake and not game.session.gate.is_open(), "overlook guardian blocks the exit")
		guardian.soak(100)
		await _ticks(56)
	if game.session.objective.keyless:
		await _ticks(56)
	var gate: Node3D = game.session.gate
	var start := gate.to_global(Vector3(0, 0, 0.5))
	game.session.player.rotation.y = gate.rotation.y
	await _place(start.x, start.z, start.y)
	_key(KEY_W, true)
	await _ticks(22)
	_key(KEY_W, false)


func _check_bazaar(label: String) -> void:
	var stage = game.session
	_check(game.current == 2 and stage.get_node("Courtyard").level_id == &"bucket_bazaar"
			and stage.difficulty == 2 and stage.watch.difficulty == 2
			and stage.overlay.difficulty == 2, label + " on Hard")
	var scout = stage.get_node("Encounter/Guards/Scout")
	var toll = stage.get_node("Encounter/Guards/Toll")
	_check(scout.rest_adjustment < 0 and toll.rest_adjustment == 0
			and toll.recovery_seconds < 0.95, label + " with distinct rush and throw recovery")
	_check(stage.pistol.owns(Pistol.BLASTER) and stage.pistol.slot == Pistol.BLASTER
			and stage.pistol.water == 9 and stage.pistol.pack == Pistol.PACK_CAPACITY
			and stage.shield == 2 and stage.drowsiness == 23.0, label + " with Sun Gate gear")


func _check_steps(label: String) -> void:
	var stage = game.session
	_check(game.current == 3 and stage.get_node("Courtyard").level_id == &"kiln_steps"
			and stage.difficulty == 2 and stage.watch.difficulty == 2
			and stage.overlay.difficulty == 2 and stage.overlay.level_code == "1-3", label + " on Hard")
	_check(stage.pistol.owns(Pistol.BLASTER) and stage.pistol.owns(Pistol.TWIN)
			and stage.pistol.slot == Pistol.TWIN and stage.pistol.water == 6
			and stage.pistol.pack == 0 and stage.shield == 2 and stage.drowsiness == 50.0,
			label + " with Bazaar gear and entry limits")
	_check(not stage.pistol.owns(Pistol.LAUNCHER) and stage.launcher != null and stage.launcher.visible,
			label + " with the launcher available to collect")


func _check_pennant(label: String) -> void:
	var stage = game.session
	_check(game.current == 4 and stage.get_node("Courtyard").level_id == &"pennant_run"
			and stage.overlay.level_code == "1-4" and stage.overlay.difficulty == 2
			and stage.difficulty == 2 and stage.watch.difficulty == 2 and not game.route.unlocked(2),
			label + " on Hard with the second realm locked")
	_check(stage.guards[0].species == "Zaandwupper" and stage.guards[0].rest_adjustment < 0,
			label + " with shorter jumper recovery")
	_check(stage.pistol.owns(Pistol.BLASTER) and stage.pistol.owns(Pistol.TWIN)
			and stage.pistol.owns(Pistol.LAUNCHER) and stage.pistol.slot == Pistol.LAUNCHER
			and stage.pistol.water == 6 and stage.shield == 2 and stage.drowsiness == 50.0,
			label + " with Kiln Steps gear")
	_check(not stage.pistol.owns(Pistol.ROTARY) and stage.rotary != null and stage.rotary.visible,
			label + " with the rotary gun available to collect")


func _check_sandglass(label: String) -> void:
	var stage = game.session
	_check(game.current == 5 and stage.get_node("Courtyard").level_id == &"sandglass"
			and stage.overlay.level_code == "1-5" and stage.overlay.difficulty == 2
			and stage.difficulty == 2 and stage.watch.difficulty == 2 and not game.route.unlocked(2),
			label + " on Hard with the second realm locked")
	_check(stage.pistol.owns(Pistol.BLASTER) and stage.pistol.owns(Pistol.TWIN)
			and stage.pistol.owns(Pistol.LAUNCHER) and stage.pistol.owns(Pistol.ROTARY)
			and stage.pistol.slot == Pistol.ROTARY and stage.pistol.water == 6
			and stage.shield == 2 and stage.drowsiness == 50.0, label + " with Pennant Run gear")
	_check(not stage.pistol.owns(Pistol.ROCKET) and stage.rocket != null and stage.rocket.visible,
			label + " with the water-rocket launcher available to collect")


func _check_shaft(label: String) -> void:
	var stage = game.session
	_check(game.current == 6 and stage.get_node("Courtyard").level_id == &"chalk_shaft"
			and stage.overlay.level_code == "2-1" and stage.overlay.difficulty == 2
			and stage.difficulty == 2 and stage.watch.difficulty == 2, label + " on Hard")
	var scout = stage.get_node("Encounter/Guards/Scout")
	_check(scout.species == "Druul apien" and scout.rest_adjustment < 0,
			label + " with Hard recovery for the climber")
	var starter_only := true
	for weapon: int in Pistol.WEAPONS:
		if stage.pistol.owns(weapon) != (weapon == Pistol.STARTER):
			starter_only = false
	_check(starter_only and stage.pistol.slot == Pistol.STARTER and stage.pistol.water == Pistol.CAPACITY
			and stage.pistol.pack == 0 and stage.shield == 0 and stage.drowsiness == 0.0
			and stage.blaster.visible and stage.twin.visible, label + " with a fresh pistol and floor pickups")


func _check_rattleworks(label: String) -> void:
	var stage = game.session
	_check(game.current == 7 and stage.get_node("Courtyard").level_id == &"rattleworks"
			and stage.overlay.level_code == "2-2" and stage.overlay.difficulty == 2
			and stage.difficulty == 2 and stage.watch.difficulty == 2
			and game.route.completed == 6 and not game.replay and not game.route.unlocked(3),
			label + " on Hard with the third realm locked")
	var spindle = stage.get_node("Encounter/Guards/Spindle")
	_check(spindle.species == "Beddezeiker" and is_equal_approx(spindle._exposure, 0.80),
			label + " with Hard recovery for the first roller")
	_check(stage.pistol.owns(Pistol.BLASTER) and stage.pistol.slot == Pistol.BLASTER
			and stage.pistol.water == 8 and stage.drowsiness == 50.0 and not stage.blaster.visible,
			label + " with the Chalk Shaft blaster, water and capped drowsiness")
	_check(not stage.pistol.owns(Pistol.LAUNCHER) and stage.launcher.visible and stage.twin.visible,
			label + " with the launcher and double barrel still available")


func _check_forks(label: String) -> void:
	var stage = game.session
	_check(game.current == 8 and stage.get_node("Courtyard").level_id == &"whispering_forks"
			and stage.overlay.level_code == "2-3" and stage.overlay.difficulty == 2
			and stage.difficulty == 2 and stage.watch.difficulty == 2
			and game.route.completed == 7 and not game.replay and not game.route.unlocked(3),
			label + " on Hard with the third realm locked")
	var rasp = stage.get_node("Encounter/Guards/Rasp")
	_check(rasp.species == "Oorwurm" and is_equal_approx(rasp._speed, 12.5)
			and is_equal_approx(rasp._heave, 0.20), label + " with a Hard burrow and warning")
	_check(stage.pistol.owns(Pistol.BLASTER) and stage.pistol.owns(Pistol.LAUNCHER)
			and stage.pistol.slot == Pistol.LAUNCHER and stage.pistol.water == 6
			and stage.drowsiness == 50.0 and not stage.blaster.visible,
			label + " with Rattleworks gear and entry limits")
	_check(not stage.pistol.owns(Pistol.ROTARY) and stage.rotary.visible and stage.twin.visible,
			label + " with the rotary gun and double barrel still available")


func _check_vault(label: String) -> void:
	var stage = game.session
	_check(game.current == 9 and stage.get_node("Courtyard").level_id == &"lantern_vault"
			and stage.overlay.level_code == "2-4" and stage.overlay.difficulty == 2
			and stage.difficulty == 2 and stage.watch.difficulty == 2
			and game.route.completed == 8 and not game.replay and not game.route.unlocked(3),
			label + " on Hard with the third realm locked")
	var dawn = stage.get_node("Encounter/Guards/Dawn")
	_check(dawn.species == "Kraolesketer" and is_equal_approx(dawn._hold, 0.72)
			and is_equal_approx(dawn._dive.speed, 18.5), label + " with Hard hover and dive timing")
	_check(stage.pistol.owns(Pistol.BLASTER) and stage.pistol.owns(Pistol.LAUNCHER)
			and stage.pistol.owns(Pistol.ROTARY) and stage.pistol.slot == Pistol.ROTARY
			and stage.pistol.water == 10 and stage.drowsiness == 30.0 and not stage.blaster.visible,
			label + " with Whispering Forks gear")
	_check(not stage.pistol.owns(Pistol.ROCKET) and stage.rocket.visible and stage.twin.visible,
			label + " with the water-rocket launcher and double barrel still available")


func _check_stien(label: String) -> void:
	var stage = game.session
	_check(game.current == 10 and stage.get_node("Courtyard").level_id == &"stien"
			and stage.overlay.level_code == "2-5" and stage.overlay.difficulty == 2
			and stage.difficulty == 2 and stage.watch.difficulty == 2
			and game.route.completed == 9 and not game.replay and not game.route.unlocked(3),
			label + " on Hard with the third realm locked")
	_check(stage.pistol.owns(Pistol.BLASTER) and stage.pistol.owns(Pistol.LAUNCHER)
			and stage.pistol.owns(Pistol.ROTARY) and stage.pistol.owns(Pistol.ROCKET)
			and stage.pistol.slot == Pistol.ROCKET and stage.pistol.water == 8
			and stage.drowsiness == 36.0, label + " with Lantern Vault gear")


func _fresh_pistol(stage) -> bool:
	for weapon: int in Pistol.WEAPONS:
		if stage.pistol.owns(weapon) != (weapon == Pistol.STARTER):
			return false
	for pickup in stage._weapon_pickups:
		if not pickup.visible:
			return false
	return stage.pistol.slot == Pistol.STARTER and stage.pistol.water == stage.pistol.capacity \
			and stage.drowsiness == 0.0 and stage.pistol.pack == 0 and stage.shield == 0


func _check_reed_locks(label: String) -> void:
	var stage = game.session
	_check(game.current == 11 and stage.get_node("Courtyard").level_id == &"reed_locks"
			and stage.overlay.level_code == "3-1" and stage.overlay.difficulty == 2
			and stage.difficulty == 2 and stage.watch.difficulty == 2 and not game.replay
			and game.route.completed == 10 and game.route.unlocked(3) and not game.route.unlocked(4),
			label + " on Hard with the fourth realm locked")
	_check(game.save.gear == null and _fresh_pistol(stage) and stage.blaster.visible,
			label + " with a fresh pistol and blaster available")
	var skimmers: Array = stage.guards.filter(func(guard): return guard.species == "Mogge")
	_check(not skimmers.is_empty() and is_equal_approx(skimmers[0]._hold, 0.40)
			and is_equal_approx(skimmers[0]._nip.speed, 17.0), label + " with Hard Mogge timing")


func _check_breakwater(label: String) -> void:
	var stage = game.session
	_check(game.current == 12 and stage.get_node("Courtyard").level_id == &"shell_breakwater"
			and stage.overlay.level_code == "3-2" and stage.overlay.difficulty == 2
			and stage.difficulty == 2 and stage.watch.difficulty == 2 and not game.replay
			and game.route.completed == 11 and not game.route.unlocked(4),
			label + " on Hard with the fourth realm locked")
	var bearers: Array = stage.guards.filter(func(guard): return guard.species == "Inkeldekinkeldekoria")
	_check(not bearers.is_empty() and is_equal_approx(bearers[0]._hold, 0.48)
			and is_equal_approx(bearers[0]._exposure, 0.72), label + " with Hard shell timing")
	_check(stage.pistol.owns(Pistol.BLASTER) and stage.pistol.slot == Pistol.BLASTER
			and stage.pistol.water == 6 and stage.drowsiness == 50.0 and not stage.blaster.visible,
			label + " with the Reed Locks blaster and entry limits")
	_check(not stage.pistol.owns(Pistol.TWIN) and stage.twin.visible, label + " with the double barrel available")


func _check_foundry(label: String) -> void:
	var stage = game.session
	_check(game.current == 13 and stage.get_node("Courtyard").level_id == &"bell_foundry"
			and stage.overlay.level_code == "3-3" and stage.overlay.difficulty == 2
			and stage.difficulty == 2 and stage.watch.difficulty == 2 and not game.replay
			and game.route.completed == 12 and not game.route.unlocked(4),
			label + " on Hard with the fourth realm locked")
	var loggers: Array = stage.guards.filter(func(guard): return guard.species == "Ouwe logger")
	_check(not loggers.is_empty() and is_equal_approx(loggers[0]._hold, 0.58)
			and is_equal_approx(loggers[0]._exposure, 0.86), label + " with Hard slam timing")
	_check(stage.pistol.owns(Pistol.BLASTER) and stage.pistol.owns(Pistol.TWIN)
			and stage.pistol.slot == Pistol.TWIN and not stage.blaster.visible and not stage.twin.visible
			and stage.pistol.water == 9 and stage.drowsiness == 50.0,
			label + " with both guns, the dive refill and the drowsiness limit")
	_check(not stage.pistol.owns(Pistol.LAUNCHER) and stage.launcher.visible, label + " with the launcher available")


func _check_funnel(label: String) -> void:
	var stage = game.session
	_check(game.current == 14 and stage.get_node("Courtyard").level_id == &"funnel_court"
			and stage.overlay.level_code == "3-4" and stage.overlay.difficulty == 2
			and stage.difficulty == 2 and stage.watch.difficulty == 2 and not game.replay
			and game.route.completed == 13 and not game.route.unlocked(4),
			label + " on Hard with the fourth realm locked")
	var skippers: Array = stage.guards.filter(func(guard): return guard.species == "Zaandskipper")
	_check(not skippers.is_empty() and skippers[0].rest_adjustment < 0,
			label + " with shorter Hard storm recovery")
	_check(stage.pistol.owns(Pistol.BLASTER) and stage.pistol.owns(Pistol.TWIN)
			and stage.pistol.owns(Pistol.LAUNCHER) and stage.pistol.slot == Pistol.LAUNCHER
			and not stage.blaster.visible and not stage.twin.visible and not stage.launcher.visible
			and stage.pistol.water == 9 and stage.drowsiness == 32.0, label + " with Bell Foundry gear")
	_check(not stage.pistol.owns(Pistol.ROTARY) and stage.rotary.visible, label + " with the rotary available")


func _check_reef(label: String) -> void:
	var stage = game.session
	_check(game.current == 15 and stage.get_node("Courtyard").level_id == &"crown_reef"
			and stage.overlay.level_code == "3-5" and stage.overlay.difficulty == 2
			and stage.difficulty == 2 and stage.watch.difficulty == 2 and not game.replay
			and game.route.completed == 14 and not game.route.unlocked(4),
			label + " on Hard with the fourth realm locked")
	var bearers: Array = stage.guards.filter(func(guard): return guard.species == "Inkeldekinkeldekoria")
	var skippers: Array = stage.guards.filter(func(guard): return guard.species == "Zaandskipper")
	_check(not bearers.is_empty() and is_equal_approx(bearers[0]._exposure, 0.72)
			and not skippers.is_empty() and skippers[0].rest_adjustment < 0,
			label + " with Hard shell exposure and storm recovery")
	_check(stage.pistol.owns(Pistol.BLASTER) and stage.pistol.owns(Pistol.TWIN)
			and stage.pistol.owns(Pistol.LAUNCHER) and stage.pistol.owns(Pistol.ROTARY)
			and stage.pistol.slot == Pistol.ROTARY and not stage.rotary.visible
			and stage.pistol.water == 6 and stage.drowsiness == 50.0,
			label + " with the Funnel Court rotary and entry limits")
	_check(not stage.pistol.owns(Pistol.ROCKET) and stage.rocket.visible, label + " with the rocket available")


func _check_dreams(label: String) -> void:
	var stage = game.session
	_check(game.current == 16 and stage.get_node("Courtyard").level_id == &"quilt_gardens"
			and stage.overlay.level_code == "4-1" and stage.overlay.difficulty == 2
			and stage.difficulty == 2 and game.bridge == 2 and not game.replay
			and game.route.completed == 15 and game.route.unlocked(4), label + " on Hard")
	_check(game.save.gear == null and _fresh_pistol(stage), label + " with a fresh pistol")


func _check_nursery(label: String) -> void:
	var stage = game.session
	_check(game.current == 17 and stage.get_node("Courtyard").level_id == &"midnight_nursery"
			and stage.overlay.level_code == "4-2" and stage.overlay.difficulty == 2
			and stage.difficulty == 2 and stage.watch.difficulty == 2 and game.bridge == 2
			and game.route.completed == 16 and not game.replay, label + " on Hard")
	_check(stage.pistol.slot == Pistol.ROCKET and stage.pistol.owns(Pistol.ROCKET)
			and stage.pistol.capacity == 24 and stage.pistol.water == 18 and game.save.gear.water == 9
			and not stage.rocket.visible,
			label + " with Quilt Gardens rocket and water")
	_check(not stage.pistol.owns(Pistol.BLASTER) and stage.blaster.visible,
			label + " with the pressure blaster available")
	var goal = stage.objective
	_check(not goal.handle.pulled and goal.rail.travel == 0.0 and not goal.has_key
			and goal.get_node("GalleryKey").visible and not goal.exit_ready and not stage.gate.is_open(),
			label + " with reset lever, raised rail, unclaimed key and closed exit")


func _nursery() -> void:
	await _door(4)
	_check_nursery("enter Midnight Nursery after replay")
	var blaster: Vector3 = game.session.blaster.global_position
	await _place(blaster.x, blaster.z, blaster.y - 0.9)
	_check(game.session.pistol.slot == Pistol.BLASTER and not game.session.blaster.visible,
			"collect the Nursery pressure blaster before defeat")
	var goal = game.session.objective
	var key: Vector3 = goal.get_node("GalleryKey").global_position
	await _place(key.x, key.z, key.y - 1.15)
	_check(goal.has_key and not goal.exit_ready, "east bunk key alone leaves the gate shut")
	_check(await preload("pull_controls.gd").engage(game.session), "operate the west bunk lever after the key")
	await _ticks(74)
	_check(goal.rail.travel == 1.0 and game.session.gate.is_open() and not goal.complete,
			"fully lower the bed rail and open the exit without advancing the checkpoint")
	game.session.pistol.water = 1
	game.session.drowsiness = 100.0
	await _tap(KEY_R)
	_check_nursery("retry Midnight Nursery")
	await _launch(2)
	await _door(4)
	_check_nursery("resume Midnight Nursery from disk")
	await _place(blaster.x, blaster.z, blaster.y - 0.9)
	game.session.pistol.water = 17
	await _finish()
	_check(game.session.objective.complete and game.session.overlay.saved
			and game.session.overlay.gear_summary.contains("8/12") and game.save.gear.water == 8
			and game.session.overlay.next_level == "4-3" and game.route.completed == 17,
			"save Midnight Nursery and offer 4-3")
	await _replay(17, "Midnight Nursery")
	await _launch(2)
	await _door(4)
	_check(game.current == 18 and game.session.overlay.level_code == "4-3" and game.session.difficulty == 2
			and game.session.pistol.water == 8 and game.session.pistol.capacity == 12
			and game.route.completed == 17 and game.session.pistol.slot == Pistol.BLASTER
			and game.session.pistol.owns(Pistol.ROCKET), "resume 4-3 with both weapons after replay")


func _replay(slot: int, title: String) -> void:
	var saved: int = game.save.generation
	var code: String = game.session.overlay.level_code
	await _tap(KEY_R)
	var stage = game.session
	_check(game.replay and game.current == slot and stage.difficulty == 2 and _fresh_pistol(stage),
			"replay " + title + " with fresh gear on the original difficulty")
	await _finish()
	_check(game.replay and stage.objective.complete and not stage.overlay.saved
			and game.save.generation == saved, code + " replay leaves the checkpoint alone")
	await _tap(KEY_ENTER)


func _replay_mine(slot: int, title: String) -> void:
	await _replay(slot, title)
	if slot == 10:
		return
	await _door(3)
	_check(game.current == 0 and game.session.player.position.z > -77.8, title + " leaves the third door shut")
	await _door(2)


func _run() -> void:
	await _launch(2)
	_check(game.bridge == 2 and game.save.id == ids[2], "Hard uses its own checkpoint")
	await _place(-11, 19)
	await _place(-11, -6.5)
	_check(game.bridge == 2 and game.session.bridge == 2, "crossing another bridge cannot switch modes")
	for i in [2, 3, 4]:
		await _door(i)
		_check(game.current == 0 and game.session.player.position.z > -77.8, "locked door %d blocks walking" % i)
	await _door(1)
	_check(game.current == 1 and game.session.watch.difficulty == 2, "enter Sun Gate on Hard")
	await _tap(KEY_ESCAPE)
	await _tap(KEY_LEFT)
	await _tap(KEY_ESCAPE)
	game.session.drowsiness = 100.0
	await _tap(KEY_R)
	_check(game.session.watch.difficulty == 2 and game.session.drowsiness == 0, "pause and retry preserve Hard")
	# Non-default gear distinguishes a restored checkpoint from a fresh encounter.
	await _place(2.5, 26)  # Blaster
	await _place(43, -44)  # Waterpack
	await _place(-42, 32)  # Coral shield
	game.session.pistol.water = 9
	game.session.drowsiness = 23.0
	for slot in range(1, 6):
		await _finish()
		_check(game.session.objective.complete and game.session.overlay.saved and game.route.completed == slot
				and game.session.difficulty == 2, "save Hard 1-%d" % slot)
		if slot == 5:
			var score: Dictionary = game.session.objective.results()
			_check(score.kills == 0 and score.secrets == 0 and score.treasure == 0
					and game.route.unlocked(2) and not game.route.unlocked(3) and not game.route.unlocked(4),
					"Sandglass exit alone opens the Underground Labyrinth")
		await _tap(KEY_ENTER)
		if slot == 1:
			_check_bazaar("enter Bucket Bazaar")
			await _launch(2)
			await _door(1)
			_check_bazaar("resume Bucket Bazaar from disk")
			await _place(4.5, 45)  # Take the double barrel. Finish short of water and tired.
			game.session.pistol.pack = 0
			game.session.pistol.water = 4
			game.session.drowsiness = 62.0
		if slot == 2:
			_check_steps("enter Kiln Steps")
			await _launch(2)
			await _door(1)
			_check_steps("resume Kiln Steps from disk")
			await _place(6, 42)
			_check(game.session.pistol.slot == Pistol.LAUNCHER, "collect launcher before defeat")
			game.session.pistol.water = 1
			game.session.drowsiness = 100.0
			await _tap(KEY_R)
			_check_steps("retry Kiln Steps")
			await _place(6, 42)
		if slot == 3:
			_check_pennant("enter Pennant Run")
			await _launch(2)
			await _door(1)
			_check_pennant("resume Pennant Run from disk")
			await _place(-12, 43)
			_check(game.session.pistol.slot == Pistol.ROTARY, "collect rotary gun before defeat")
			game.session.pistol.water = 1
			game.session.shield = 0
			game.session.drowsiness = 100.0
			await _tap(KEY_R)
			_check_pennant("retry Pennant Run")
			await _place(-12, 43)
		if slot == 4:
			_check_sandglass("enter Sandglass")
			await _tap(KEY_ESCAPE)
			await _tap(KEY_H)
			await _door(2)
			_check(game.current == 0 and not game.route.unlocked(2)
					and game.session.player.position.z > -77.8, "1-4 leaves the second door shut")
			await _launch(2)
			await _door(1)
			_check_sandglass("resume Sandglass from disk")
			await _place(7, 44, 18)
			_check(game.session.pistol.slot == Pistol.ROCKET, "collect water-rocket launcher before defeat")
			game.session.pistol.water = 1
			game.session.shield = 0
			game.session.drowsiness = 100.0
			await _tap(KEY_R)
			_check_sandglass("retry Sandglass")
			await _place(7, 44, 18)
			_check(game.session.pistol.slot == Pistol.ROCKET, "reclaim launcher before the fifth exit")
	_check(game.current == 0 and game.session.guards.is_empty() and game.session.player.position.z < -42
			and game.session.overlay.difficulty == 2, "1-5 returns to the peaceful courtyard")
	await _door(3)
	_check(game.current == 0, "third realm still locked")
	await _door(2)
	_check_shaft("enter Chalk Shaft from the second hall")
	await _launch(0)
	_check(game.route.completed == 0 and game.save.id == ids[0], "Easy cannot inherit Hard progress")
	await _door(1)
	_check(game.current == 1 and game.session.guards[0].recovery_seconds > 2.0, "Easy configures a fresh encounter")
	await _launch(2)
	_check(game.route.completed == 5 and game.bridge == 2 and game.route.unlocked(2)
			and not game.route.unlocked(3) and not game.route.unlocked(4) and game.save.gear == null,
			"same bridge restores just the first two open realms on relaunch")
	await _door(2)
	_check_shaft("resume Chalk Shaft from disk")
	await _place(1, 42, 18)
	_check(game.session.pistol.slot == Pistol.BLASTER, "collect the shaft blaster before defeat")
	game.session.pistol.water = 1
	game.session.drowsiness = 100.0
	await _tap(KEY_R)
	_check_shaft("retry Chalk Shaft")
	await _place(1, 42, 18)
	game.session.pistol.water = 8
	game.session.drowsiness = 61.0
	await _finish()
	_check(game.session.objective.complete and game.session.overlay.saved
			and game.session.overlay.next_level == "2-2" and game.route.completed == 6
			and not game.route.unlocked(3), "Chalk Shaft saves 2-1 and offers 2-2")
	# Replay with a fresh pistol. Finishing again must not replace the first clear.
	var saved: int = game.save.generation
	await _tap(KEY_R)
	_check_shaft("replay Chalk Shaft")
	await _finish()
	_check(game.replay and game.session.objective.complete and not game.session.overlay.saved
			and game.save.generation == saved, "2-1 replay leaves the checkpoint alone")
	await _tap(KEY_ENTER)
	await _door(2)
	_check_rattleworks("enter Rattleworks after replay")
	await _launch(2)
	await _door(2)
	_check_rattleworks("resume Rattleworks from disk")
	await _place(-5, 43)
	_check(game.session.pistol.slot == Pistol.LAUNCHER, "collect the Rattleworks launcher before defeat")
	game.session.pistol.water = 1
	game.session.drowsiness = 100.0
	await _tap(KEY_R)
	_check_rattleworks("retry Rattleworks")
	await _place(-5, 43)
	game.session.pistol.water = 4
	game.session.drowsiness = 61.0
	await _finish()
	_check(game.session.objective.complete and game.session.overlay.saved
			and game.session.overlay.next_level == "2-3" and game.route.completed == 7
			and not game.route.unlocked(3), "Rattleworks saves 2-2 and offers 2-3")
	await _replay_mine(7, "Rattleworks")
	_check_forks("enter Whispering Forks after replay")
	await _launch(2)
	await _door(2)
	_check_forks("resume Whispering Forks from disk")
	await _place(4, 54)
	_check(game.session.pistol.slot == Pistol.ROTARY, "collect the Whispering Forks rotary gun before defeat")
	game.session.pistol.water = 1
	game.session.drowsiness = 100.0
	await _tap(KEY_R)
	_check_forks("retry Whispering Forks")
	await _place(4, 54)
	game.session.pistol.water = 10
	game.session.drowsiness = 30.0
	await _finish()
	_check(game.session.objective.complete and game.session.overlay.saved
			and game.session.overlay.next_level == "2-4" and game.route.completed == 8
			and not game.route.unlocked(3), "Whispering Forks saves 2-3 and offers 2-4")
	await _replay_mine(8, "Whispering Forks")
	_check_vault("enter Lantern Vault after replay")
	await _launch(2)
	await _door(2)
	_check_vault("resume Lantern Vault from disk")
	await _place(4, 51)
	_check(game.session.pistol.slot == Pistol.ROCKET, "collect the Lantern Vault rocket launcher before defeat")
	game.session.pistol.water = 1
	game.session.drowsiness = 100.0
	await _tap(KEY_R)
	_check_vault("retry Lantern Vault")
	await _place(4, 51)
	game.session.pistol.water = 8
	game.session.drowsiness = 36.0
	await _finish()
	_check(game.session.objective.complete and game.session.overlay.saved
			and game.session.overlay.next_level == "2-5" and game.route.completed == 9
			and not game.route.unlocked(3), "Lantern Vault saves 2-4 and offers 2-5")
	await _replay_mine(9, "Lantern Vault")
	_check_stien("enter Ommelebommele Stien after replay")
	await _tap(KEY_ESCAPE)
	_check(game.session.paused and game.session.overlay.difficulty == 2, "pause 2-5 on Hard")
	await _tap(KEY_H)
	await _door(3)
	_check(game.current == 0 and not game.route.unlocked(3)
			and game.session.player.position.z > -77.8, "leaving 2-5 unfinished keeps the third door shut")
	await _launch(2)
	await _door(2)
	_check_stien("resume Ommelebommele Stien from disk")
	game.session.pistol.water = 1
	game.session.drowsiness = 100.0
	await _tap(KEY_R)
	_check_stien("retry Ommelebommele Stien")
	await _finish()
	_check(game.session.objective.complete and game.session.overlay.saved and game.route.completed == 10
			and game.session.overlay.gateway_news == "Sunken World unlocked" and game.save.gear == null,
			"Ommelebommele Stien saves 2-5 at the world boundary")
	var stien_score: Dictionary = game.session.objective.results()
	_check(stien_score.kills == 1 and stien_score.secrets == 0 and stien_score.treasure == 0
			and game.route.unlocked(3) and not game.route.unlocked(4),
			"defeating the guardian and crossing the fifth exit opens the Sunken World")
	await _replay_mine(10, "Ommelebommele Stien")
	_check(game.current == 0 and game.session.guards.is_empty() and game.session.player.position.z < -42
			and game.session.overlay.difficulty == 2, "2-5 returns to the peaceful courtyard")
	await _door(4)
	_check(game.current == 0 and game.session.player.position.z > -77.8, "fourth hall stays shut")
	await _door(3)
	_check_reed_locks("enter Reed Locks from the third hall")
	await _launch(2)
	await _door(3)
	_check_reed_locks("resume Reed Locks from disk")
	var blaster: Vector3 = game.session.blaster.global_position
	await _place(blaster.x, blaster.z, blaster.y - 0.9)
	_check(game.session.pistol.slot == Pistol.BLASTER, "collect the Reed Locks blaster before defeat")
	game.session.pistol.water = 1
	game.session.drowsiness = 100.0
	await _tap(KEY_R)
	_check_reed_locks("retry Reed Locks")
	await _place(blaster.x, blaster.z, blaster.y - 0.9)
	game.session.pistol.water = 3
	game.session.drowsiness = 58.0
	await _finish()
	_check(game.session.objective.complete and game.session.overlay.saved
			and game.session.overlay.next_level == "3-2" and game.route.completed == 11
			and not game.route.unlocked(4), "Reed Locks saves 3-1 and offers 3-2")
	await _replay(11, "Reed Locks")
	await _door(4)
	_check(game.current == 0 and game.session.player.position.z > -77.8, "3-1 leaves the fourth door shut")
	await _door(3)
	_check_breakwater("enter Shell Breakwater after replay")
	await _launch(2)
	await _door(3)
	_check_breakwater("resume Shell Breakwater from disk")
	var twin: Vector3 = game.session.twin.global_position
	await _place(twin.x, twin.z, twin.y - 0.9)
	_check(game.session.pistol.slot == Pistol.TWIN, "collect the Shell Breakwater double barrel before defeat")
	game.session.pistol.water = 1
	game.session.drowsiness = 100.0
	await _tap(KEY_R)
	_check_breakwater("retry Shell Breakwater")
	await _place(twin.x, twin.z, twin.y - 0.9)
	game.session.pistol.water = 3
	game.session.drowsiness = 58.0
	await _finish()
	_check(game.session.objective.complete and game.session.overlay.saved
			and game.session.overlay.next_level == "3-3" and game.route.completed == 12
			and not game.route.unlocked(4), "Shell Breakwater saves 3-2 and offers 3-3")
	# The key staging in _finish holds the player underwater for 60 physics ticks.
	_check(game.session.pistol.water == 9 and game.save.gear.water == 9,
			"save the three carried units and six gained during the dive")
	await _replay(12, "Shell Breakwater")
	await _door(4)
	_check(game.current == 0 and game.session.player.position.z > -77.8, "3-2 leaves the fourth door shut")
	await _door(3)
	_check_foundry("enter Bell Foundry after replay")
	await _launch(2)
	await _door(3)
	_check_foundry("resume Bell Foundry from disk")
	var launcher: Vector3 = game.session.launcher.global_position
	await _place(launcher.x, launcher.z, launcher.y - 0.9)
	_check(game.session.pistol.slot == Pistol.LAUNCHER, "collect the Bell Foundry launcher before defeat")
	game.session.pistol.water = 1
	game.session.drowsiness = 100.0
	await _tap(KEY_R)
	_check_foundry("retry Bell Foundry")
	await _place(launcher.x, launcher.z, launcher.y - 0.9)
	game.session.pistol.water = 9
	game.session.drowsiness = 32.0
	await _finish()
	_check(game.session.objective.complete and game.session.overlay.saved
			and game.session.overlay.next_level == "3-4" and game.route.completed == 13
			and not game.route.unlocked(4), "Bell Foundry saves 3-3 and offers 3-4")
	await _replay(13, "Bell Foundry")
	await _door(4)
	_check(game.current == 0 and game.session.player.position.z > -77.8, "3-3 leaves the fourth door shut")
	await _door(3)
	_check_funnel("enter Funnel Court after replay")
	await _launch(2)
	await _door(3)
	_check_funnel("resume Funnel Court from disk")
	var rotary: Vector3 = game.session.rotary.global_position
	await _place(rotary.x, rotary.z, rotary.y - 0.9)
	_check(game.session.pistol.slot == Pistol.ROTARY, "collect the Funnel Court rotary before defeat")
	game.session.pistol.water = 1
	game.session.drowsiness = 100.0
	await _tap(KEY_R)
	_check_funnel("retry Funnel Court")
	await _place(rotary.x, rotary.z, rotary.y - 0.9)
	game.session.pistol.water = 3
	game.session.drowsiness = 58.0
	await _finish()
	_check(game.session.objective.complete and game.session.overlay.saved
			and game.session.overlay.next_level == "3-5" and game.route.completed == 14
			and not game.route.unlocked(4), "Funnel Court saves 3-4 and offers 3-5")
	await _replay(14, "Funnel Court")
	await _door(4)
	_check(game.current == 0 and game.session.player.position.z > -77.8, "3-4 leaves the fourth door shut")
	await _door(3)
	_check_reef("enter Crown Reef after replay")
	await _tap(KEY_ESCAPE)
	await _tap(KEY_H)
	await _door(4)
	_check(game.current == 0 and not game.route.unlocked(4) and game.session.player.position.z > -77.8,
			"leaving Crown Reef unfinished keeps the fourth door shut")
	await _launch(2)
	await _door(3)
	_check_reef("resume Crown Reef from disk")
	var rocket: Vector3 = game.session.rocket.global_position
	await _place(rocket.x, rocket.z, rocket.y - 0.9)
	_check(game.session.pistol.slot == Pistol.ROCKET, "collect the Crown Reef rocket before defeat")
	game.session.pistol.water = 1
	game.session.drowsiness = 100.0
	await _tap(KEY_R)
	_check_reef("retry Crown Reef")
	await _place(rocket.x, rocket.z, rocket.y - 0.9)
	await _finish()
	_check(game.session.objective.complete and game.session.overlay.saved and game.route.completed == 15
			and game.session.overlay.gateway_news == "Kingdom of Dreams unlocked" and game.save.gear == null,
			"Crown Reef saves 3-5 at the world boundary")
	var reef_score: Dictionary = game.session.objective.results()
	_check(reef_score.kills == 0 and reef_score.secrets == 0 and reef_score.treasure == 0
			and game.route.unlocked(4), "the fifth Sunken World exit alone opens the Kingdom of Dreams")
	await _replay(15, "Crown Reef")
	_check(game.current == 0 and game.session.guards.is_empty() and game.session.player.position.z < -42
			and game.session.overlay.difficulty == 2, "3-5 returns to the peaceful courtyard")
	await _door(4)
	_check_dreams("enter the Kingdom of Dreams from the fourth hall")
	await _launch(2)
	await _door(4)
	_check_dreams("resume 4-1 from disk")
	var loom_rocket: Vector3 = game.session.rocket.global_position
	await _place(loom_rocket.x, loom_rocket.z, loom_rocket.y - 0.9)
	_check(game.session.pistol.slot == Pistol.ROCKET, "collect the Quilt Gardens rocket")
	game.session.pistol.water = 9
	await _finish()
	_check(game.session.objective.complete and game.session.overlay.saved
			and game.session.overlay.next_level == "4-2" and game.route.completed == 16
			and game.session.overlay.gear_summary.contains("18/24") and game.save.gear.water == 9,
			"save Quilt Gardens after operating both switches and walking through the east gate")
	await _replay(16, "Quilt Gardens")
	await _nursery()
	game.free()
	for id in ids:
		var dir: String = Store.ROOT + id + "/"
		if DirAccess.dir_exists_absolute(dir):
			for file in Store.SLOTS:
				if FileAccess.file_exists(dir + file):
					DirAccess.remove_absolute(dir + file)
			DirAccess.remove_absolute(dir)
	print("Island progression failures: ", failures)
	quit(1 if failures else 0)
