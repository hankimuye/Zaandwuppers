extends SceneTree
## Each role runs in a separate process. See dm_network.sh.
const Session := preload("res://deathmatch/session.tscn")
const Outfit := preload("res://deathmatch/outfit.gd")
# Long pink hair with orange oilskins, and green plaits with yellow bibs.
const HOST_OUTFIT := 2 | (1 << 3) | (5 << 9) | (1 << 12) | (2 << 13) | (6 << 15)
const GUEST_OUTFIT := 4 | (3 << 3) | (6 << 9) | (3 << 13) | (7 << 15)
const FIRING_LINE := Vector3(0, 0.01, 9)
var game
var role: String
var stop_at: int


func _initialize() -> void:
	_start.call_deferred()


func _start() -> void:
	var args := OS.get_cmdline_user_args()
	role = args[0]
	stop_at = Time.get_ticks_msec() + 45000
	var options := {"mode": "host" if role == "host" else "join", "port": int(args[1]),
			"seconds": 18, "map": 0, "limit": 2, "address": "127.0.0.1",
			# Clients start with the opposite preference to test server authority.
			"auto_recharge": role in ["host", "standalone"],
			"nickname": "Grubbelt" if role == "host" else "Naatjen", "hero": int(role != "host")}
	if role in ["host", "guest"]:
		options.outfit = HOST_OUTFIT if role == "host" else GUEST_OUTFIT
	elif role == "replacement":
		# A malformed outfit must be refused without consuming the vacant seat.
		var probe := Session.instantiate()
		options.outfit = 4095
		probe.configure(options)
		root.add_child(probe)
		while probe.error.is_empty() and not probe.view:
			await physics_frame
		var refused := "Invalid outfit" in str(probe.error)
		probe.free()
		if not refused:
			_finish(false)
			return
		options.erase("outfit")
	game = Session.instantiate()
	game.configure(options)
	root.add_child(game)
	current_scene = game
	if role == "overflow":
		while game.error.is_empty() and not game.view:
			await physics_frame
		_finish("full" in game.error)
		return
	while not game.players.has(game.local_id):
		await physics_frame
	if role == "host":
		await _host()
	elif role == "guest":
		await _guest()
	elif role == "replacement":
		_finish(game.map_index == 1 and game.players.size() == 2 and game.players.has(1)
				and _auto_mode() and _outfits(game.local_id, Outfit.defaults(1)))
	elif role == "standalone":
		while game.players.size() != 2:
			await physics_frame
		# A dedicated server has no avatar of its own.
		print("PAIR")
		await create_timer(2.0).timeout
		_finish(game.arena.level_id == &"westhaven" and not game.players.has(1) and game.settings.limit == 2
				and not game.settings.auto_recharge and not game.arena.vats.is_empty() and game.arena.drops.is_empty()
				and game.remaining > 0 and game.remaining <= 60)


func _auto_mode(first_drop_visible := true) -> bool:
	return game.settings.auto_recharge and game.arena.vats.is_empty() and game.arena.drops.size() == 4 \
			and game.view._drops[game.Battle.DROP_ID].visible == first_drop_visible


func _outfits(guest: int, expected := GUEST_OUTFIT) -> bool:
	var remote: int = guest if game.local_id == 1 else 1
	return (game.players[1].outfit == HOST_OUTFIT and game.players[guest].outfit == expected
			and game.view._actors[remote]._body.outfit == game.players[remote].outfit)


func _host() -> void:
	while game.players.size() != 2:
		await physics_frame
	var guest: int = game.players.keys().filter(func(id): return id != 1)[0]
	var host = game.battle.fighters[1]
	var visitor = game.battle.fighters[guest]
	# Stage only positions. The guest runs, picks up the
	# blaster and shoots using ordinary input over the socket.
	host.position = Vector3(0, 0.01, 5)
	visitor.position = Vector3(0, 0.01, 17)
	print("DUEL")
	while host.life < 2:
		await physics_frame
	if visitor.score != 1 or visitor.gun.water != 18 or not _outfits(guest):
		_finish(false)
		return
	game._pause()
	while host.protection > 0.0:
		await physics_frame
	# Refill without a use event, then face the same target with both launchers.
	visitor.position = game.arena.drops[0]
	await physics_frame
	if visitor.gun.water != 24 or not game.battle.unavailable.has(game.battle.DROP_ID):
		_finish(false)
		return
	host.position = Vector3(0, 0.01, 1.5)
	for slot in [4, 6]:
		visitor.position = game.arena.pickups[slot]
		await physics_frame
		visitor.position = FIRING_LINE
		var expected := 4 if slot == 4 else 5
		while game.result.is_empty() and (host.soak < expected or not visitor.gun.ready_to_fire()):
			await physics_frame
		if host.soak != expected or visitor.gun.slot != slot:
			_finish(false)
			return
	if visitor.score != 2 or visitor.gun.water != 4:
		_finish(false)
		return
	while game.result.is_empty():
		await physics_frame
	if game.result != "Naatjen wins":
		_finish(false)
		return
	while game.epoch < 2 or game.players.is_empty():
		await physics_frame
	if game.map_index != 1 or game.players[1].score != 0 or not game._panel.visible or not _outfits(guest):
		_finish(false)
		return
	game._resume()
	while game.players.has(guest):
		await physics_frame
	print("VACANCY")
	while game.players.size() != 2:
		await physics_frame
	while game.players.size() == 2:
		await physics_frame
	_finish(true)


func _aim(angle: Vector2) -> void:
	var motion := InputEventMouseMotion.new()
	motion.screen_relative = (game._input_state.aim - angle) / 0.002
	root.push_input(motion)


func _fire() -> void:
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		root.push_input(event)


func _guest() -> void:
	var id: int = game.local_id
	while game.players[id].pos.distance_to(Vector3(0, 0, 17)) > 0.1:
		await physics_frame
	_aim(Vector2(0, -0.035))
	var key := InputEventKey.new()
	key.physical_keycode = KEY_W
	key.pressed = true
	root.push_input(key)
	while game.players[id].slot != 2:
		await physics_frame
	key.pressed = false
	root.push_input(key)
	while game.players[1].protection > 0:
		await physics_frame
	for i in 2:
		_fire()
		await create_timer(0.5).timeout
	while game.players[1].life < 2:
		await physics_frame
	if game.players[id].score != 1 or game.players[id].water != 18 or not _outfits(id):
		_finish(false)
		return
	print("SCORE")
	_aim(Vector2.ZERO)
	for slot in [4, 6]:
		while game.players[id].slot != slot or game.players[id].pos.distance_to(FIRING_LINE) > 0.1:
			await physics_frame
		if not _auto_mode(false) or game.players[id].water != (24 if slot == 4 else 16):
			_finish(false)
			return
		_fire()
		# Confirm a visible flight starts and ends, separately from the soak snapshot.
		while game.view._flights.is_empty() and game.result.is_empty():
			await physics_frame
		if game.view._flights.size() != 1:
			_finish(false)
			return
		while not game.view._flights.is_empty() and game.result.is_empty():
			await physics_frame
		var expected := 4 if slot == 4 else 5
		while game.players[1].soak < expected and game.result.is_empty():
			await physics_frame
		if not game.result.is_empty() or game.players[1].soak != expected:
			_finish(false)
			return
	if game.players[id].score != 2 or game.players[id].water != 4:
		_finish(false)
		return
	print("LAUNCHERS")
	while game.result.is_empty():
		await physics_frame
	if game.result != "Naatjen wins":
		_finish(false)
		return
	while game.epoch < 2 or not game.players.has(id):
		await physics_frame
	_finish(game.map_index == 1 and game.players[id].score == 0 and game.players[id].slot == 1
			and game.view._flights.is_empty() and _auto_mode() and _outfits(id))


func _physics_process(_delta: float) -> bool:
	if stop_at > 0 and (Time.get_ticks_msec() >= stop_at or
			(game and role != "overflow" and not game.error.is_empty())):
		_finish(false)
	return false


func _finish(ok: bool) -> void:
	print("PASS " if ok else "FAIL ", role)
	if not ok and game:
		print(game.epoch, " ", game.result, " ", game.players)
	quit(0 if ok else 1)
