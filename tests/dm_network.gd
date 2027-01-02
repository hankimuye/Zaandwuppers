extends SceneTree
## Each role runs in a separate process. See dm_network.sh.
const Session := preload("res://deathmatch/session.tscn")
var game
var role: String
var stop_at: int


func _initialize() -> void:
	_start.call_deferred()


func _start() -> void:
	var args := OS.get_cmdline_user_args()
	role = args[0]
	stop_at = Time.get_ticks_msec() + 45000
	game = Session.instantiate()
	game.configure({"mode": "host" if role == "host" else "join", "port": int(args[1]),
			"seconds": 18, "map": 0, "limit": 2, "address": "127.0.0.1",
			"nickname": "Grubbelt" if role == "host" else "Naatjen", "hero": int(role != "host")})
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
		_finish(game.map_index == 1 and game.players.size() == 2 and game.players.has(1))
	elif role == "standalone":
		while game.players.size() != 2:
			await physics_frame
		# A dedicated server has no avatar of its own.
		print("PAIR")
		await create_timer(2.0).timeout
		_finish(game.map_index == 1 and not game.players.has(1) and game.settings.limit == 2
				and game.remaining > 0 and game.remaining <= 60)


func _host() -> void:
	while game.players.size() != 2:
		await physics_frame
	var guest: int = game.players.keys().filter(func(id): return id != 1)[0]
	var host = game.battle.fighters[1]
	var visitor = game.battle.fighters[guest]
	# Stage only the starting positions. The guest runs, picks up the
	# blaster and shoots using ordinary input over the socket.
	host.position = Vector3(0, 0.01, 5)
	visitor.position = Vector3(0, 0.01, 17)
	print("DUEL")
	while host.life < 2:
		await physics_frame
	if visitor.score != 1 or visitor.gun.water != 18:
		_finish(false)
		return
	game._pause()
	while game.result.is_empty():
		await physics_frame
	if game.result != "Naatjen wins":
		_finish(false)
		return
	while game.epoch < 2 or game.players.is_empty():
		await physics_frame
	if game.map_index != 1 or game.players[1].score != 0 or not game._panel.visible:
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


func _guest() -> void:
	var id: int = game.local_id
	while game.players[id].pos.distance_to(Vector3(0, 0, 17)) > 0.1:
		await physics_frame
	var motion := InputEventMouseMotion.new()
	motion.screen_relative = (game._input_state.aim - Vector2(0, -0.035)) / 0.002
	root.push_input(motion)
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
		for down in [true, false]:
			var event := InputEventMouseButton.new()
			event.button_index = MOUSE_BUTTON_LEFT
			event.pressed = down
			root.push_input(event)
		await create_timer(0.5).timeout
	while game.players[1].life < 2:
		await physics_frame
	if game.players[id].score != 1 or game.players[id].water != 18:
		_finish(false)
		return
	print("SCORE")
	while game.result.is_empty():
		await physics_frame
	if game.result != "Naatjen wins":
		_finish(false)
		return
	while game.epoch < 2 or not game.players.has(id):
		await physics_frame
	_finish(game.map_index == 1 and game.players[id].score == 0 and game.players[id].slot == 1)


func _physics_process(_delta: float) -> bool:
	if stop_at > 0 and (Time.get_ticks_msec() >= stop_at or
			(role != "overflow" and not game.error.is_empty())):
		_finish(false)
	return false


func _finish(ok: bool) -> void:
	print("PASS " if ok else "FAIL ", role)
	if not ok:
		print(game.epoch, " ", game.result, " ", game.players)
	quit(0 if ok else 1)
