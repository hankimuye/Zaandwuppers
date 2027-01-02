extends Node
## A listen server and a headless server run the same battle. Guests send
## controls and render confirmed states, never positions, hits or scores.
const Arena := preload("res://deathmatch/arena.gd")
const UrkArena := preload("res://deathmatch/urk_arena.gd")
const Havenkom := preload("res://deathmatch/havenkom.gd")
const DeBult := preload("res://deathmatch/de_bult.gd")
const Stien := preload("res://deathmatch/ommelebommelestien.gd")
const Kotter := preload("res://deathmatch/kotter.gd")
const Battle := preload("res://deathmatch/battle.gd")
const Snapshot := preload("res://deathmatch/snapshot.gd")
const Options := preload("res://deathmatch/server_options.gd")
const Outfit := preload("res://deathmatch/outfit.gd")
const LocalInput := preload("res://deathmatch/match_input.gd")
const MatchPanel := preload("res://deathmatch/match_panel.gd")
const PROTOCOL := "ZA-05I/1 tideworks:4 breakwater:4 ginkies:3 westhaven:5 havenkom:3 de_bult:3 ommelebommelestien:4 kotter:2"
const INTERMISSION_MS := 5000
const CONNECT_MS := 9000
var settings: Dictionary
var dedicated := false
var hosting := false
var local_id := 0
var epoch := 0
var map_index := 0
var deadline := 0
var battle: Battle
var arena: Arena
var view
var players := {}
var remaining := 0
var result := ""
var error := ""
var _peer := ENetMultiplayerPeer.new()
var _members := {}
var _pending := {}
var _timeout := 0
var _panel: MatchPanel
var _input_state := LocalInput.new()
var _frame := -1
var _number := 0
var _closed := false


func configure(options: Dictionary) -> void:
	settings = options.duplicate()
	settings.auto_recharge = options.get("auto_recharge", false)
	if settings.mode != "dedicated" and not settings.has("outfit"):
		settings.outfit = Outfit.defaults(settings.hero)


func _ready() -> void:
	dedicated = settings.mode == "dedicated"
	hosting = settings.mode != "join"
	if not dedicated:
		LocalInput.Controls.ensure_loaded()
		_panel = MatchPanel.new()
		add_child(_panel)
		_panel.resume.connect(_resume)
		_panel.leave.connect(_leave)
		_input_state.pressed.connect(_button)
		Input.joy_connection_changed.connect(_controller_changed)
		if hosting and not Outfit.valid(settings.outfit):
			_fail("Invalid outfit. Choose another outfit before hosting.")
			return
	# Clients only need a connection to the referee. Reserve a few admission
	# slots to give a full-server message without consuming a player place.
	multiplayer.server_relay = false
	if hosting:
		if _peer.create_server(settings.port, settings.limit + 4) != OK:
			_fail("Cannot listen on UDP port %d. Try another port." % settings.port)
			return
		multiplayer.peer_connected.connect(_incoming)
		multiplayer.peer_disconnected.connect(_depart)
		multiplayer.multiplayer_peer = _peer
		if not dedicated:
			local_id = 1
			_members[1] = _identity(settings.nickname, settings.hero, settings.outfit)
		_new_round(settings.map)
		print("DEATHMATCH READY port=%d players=%d seconds=%d dedicated=%s" %
				[settings.port, settings.limit, settings.seconds, dedicated])
	else:
		_panel.show_message("Connecting", "%s    ·    UDP %d" % [settings.address, settings.port])
		if _peer.create_client(settings.address, settings.port) != OK:
			_fail("Could not reach that address. Check the host name and port.")
			return
		multiplayer.connected_to_server.connect(_connected)
		multiplayer.connection_failed.connect(_fail.bind("Could not connect. Check the address and port."))
		multiplayer.server_disconnected.connect(_fail.bind("The host closed the match or the connection was lost."))
		multiplayer.multiplayer_peer = _peer
		_timeout = Time.get_ticks_msec() + CONNECT_MS


func _identity(requested: String, hero: int, outfit: int) -> Dictionary:
	var base := ""
	for letter in requested.left(16):
		if letter.is_valid_identifier() or letter.is_valid_int() or letter in [" ", "-", "."]:
			base += letter
		elif letter.unicode_at(0) >= 128 and letter.to_lower() != letter.to_upper():
			base += letter
	base = base.strip_edges()
	if base.is_empty():
		base = ["Grubbelt", "Naatjen"][hero]
	var used := {}
	for member in _members.values():
		used[member.name.to_lower()] = true
	var nickname := base
	var n := 2
	while used.has(nickname.to_lower()):
		nickname = "%s %d" % [base.left(14), n]
		n += 1
	return {"name": nickname, "hero": hero, "outfit": outfit}


func _incoming(id: int) -> void:
	_pending[id] = Time.get_ticks_msec() + CONNECT_MS


func _connected() -> void:
	local_id = multiplayer.get_unique_id()
	_request.rpc_id(1, PROTOCOL, settings.nickname, settings.hero, settings.outfit)


@rpc("any_peer", "call_remote", "reliable")
func _request(version: String, nickname: String, hero: int, outfit := -1) -> void:
	var id := multiplayer.get_remote_sender_id()
	if not hosting or not _pending.has(id) or _members.has(id):
		return
	var refusal := ""
	if version != PROTOCOL or hero not in [0, 1]:
		refusal = "Incompatible game or arena version. Use the same build as the host."
	elif not Outfit.valid(outfit):
		refusal = "Invalid outfit. Choose another outfit before joining."
	elif _members.size() >= settings.limit:
		refusal = "The match is full. Try again when someone leaves."
	if not refusal.is_empty():
		_refused.rpc_id(id, refusal)
		_pending[id] = Time.get_ticks_msec() + 1000
		return
	_pending.erase(id)
	_members[id] = _identity(nickname, hero, outfit)
	var member: Dictionary = _members[id]
	battle.join(id, member.name, member.hero, member.outfit)
	if deadline == 0:
		deadline = Time.get_ticks_msec() + settings.seconds * 1000
	_begin.rpc_id(id, epoch, map_index, settings.limit, settings.auto_recharge, battle.flights())
	_announce("%s joined" % member.name)
	print("DEATHMATCH JOIN ", id, " players=", _members.size())


@rpc("authority", "call_remote", "reliable")
func _refused(reason: String) -> void:
	_fail(reason)


func _depart(id: int) -> void:
	_pending.erase(id)
	if not _members.has(id):
		return
	var nickname: String = _members[id].name
	_members.erase(id)
	battle.depart(id)
	# A second disconnect may already be queued in the same ENet poll.
	# Let the transport finish removing those peers before sending notices.
	if not _members.is_empty():
		_announce.call_deferred("%s left" % nickname)
	print("DEATHMATCH LEAVE ", id, " players=", _members.size())
	if _members.is_empty():
		_new_round(map_index)


func _new_round(index: int) -> void:
	epoch += 1
	if battle:
		battle.free()
	_build(index)
	battle = Battle.new()
	battle.epoch = epoch
	battle.arena = arena
	add_child(battle)
	battle.shot.connect(_send_shot)
	battle.launched.connect(_send_launch)
	battle.burst.connect(_send_burst)
	battle.filled.connect(_send_fill)
	battle.announcement.connect(_announce)
	for id: int in _members:
		var member: Dictionary = _members[id]
		battle.join(id, member.name, member.hero, member.outfit)
		if id != 1:
			_begin.rpc_id(id, epoch, map_index, settings.limit, settings.auto_recharge, battle.flights())
	deadline = 0 if _members.is_empty() else Time.get_ticks_msec() + settings.seconds * 1000
	print("DEATHMATCH MAP ", Options.MAPS[index], " round=", epoch)


@rpc("authority", "call_remote", "reliable")
func _begin(round_id: int, index: int, limit: int, automatic: bool, flights: Array) -> void:
	if round_id <= epoch or _closed:
		return
	epoch = round_id
	settings.limit = limit
	settings.auto_recharge = automatic
	_timeout = 0
	_build(index)
	for flight: Array in flights:
		view.launch.callv(flight)


func _build(index: int) -> void:
	var first_view := not is_instance_valid(view)
	map_index = index
	_frame = -1
	result = ""
	players = {}
	_input_state.clear()
	if arena:
		arena.free()
	match index:
		4: arena = Havenkom.new()
		5: arena = DeBult.new()
		6: arena = Stien.new()
		7: arena = Kotter.new()
		2, 3: arena = UrkArena.new()
		_: arena = Arena.new()
	arena.variant = index
	arena.auto_recharge = settings.auto_recharge
	add_child(arena)
	if not dedicated:
		if view:
			view.free()
		view = load("res://deathmatch/view.gd").new()
		add_child(view)
		view.setup(local_id, arena.pickups, arena.drops, arena.bonuses)
		if first_view:
			_resume()


func _physics_process(delta: float) -> void:
	if _closed:
		return
	var now := Time.get_ticks_msec()
	if _timeout and now >= _timeout:
		_fail("No reply. Check the host’s LAN address and UDP port.")
		return
	if hosting:
		for id in _pending.keys():
			if now >= _pending[id]:
				_pending.erase(id)
				_peer.disconnect_peer(id)
		if not deadline:
			return
		if now >= deadline:
			if result.is_empty():
				battle.finish()
				deadline = now + INTERMISSION_MS
				_publish(0)
				print("DEATHMATCH RESULT ", result)
			else:
				_new_round((map_index + 1) % Options.MAPS.size())
			return
		if not result.is_empty():
			if Engine.get_physics_frames() % 12 == 0:
				_publish(0)
			return
	if not dedicated and _playing():
		var axis := _input_state.movement(delta)
		var flags := _input_state.flags()
		view.look(_input_state.aim)
		var life: int = players[local_id].life
		if hosting:
			battle.move_input(1, life, _frame, axis, _input_state.aim, flags)
		elif Engine.get_physics_frames() % 2 == 0:
			_motion.rpc_id(1, epoch, life, _frame, axis, _input_state.aim, flags)
	if hosting:
		battle.step(delta)
		if battle.tick % 3 == 1:
			_publish(ceili((deadline - now) / 1000.0))


func _publish(seconds: int) -> void:
	var data := battle.snapshot()
	var missing := battle.unavailable.keys()
	var packet := Snapshot.encode(data)
	for id: int in _members:
		if id != 1:
			_snapshot.rpc_id(id, epoch, battle.tick, packet, missing, seconds, battle.result)
	_present(battle.tick, data, missing, seconds, battle.result)


@rpc("authority", "call_remote", "unreliable_ordered", 1)
func _snapshot(round_id: int, tick: int, packet: PackedByteArray, missing: Array, seconds: int, end: String) -> void:
	if round_id != epoch or tick < _frame or _closed:
		return
	_present(tick, Snapshot.decode(packet), missing, seconds, end)


func _present(tick: int, data: Dictionary, missing: Array, seconds: int, end: String) -> void:
	_frame = tick
	remaining = seconds
	result = end
	if not dedicated and data.has(local_id):
		var me: Dictionary = data[local_id]
		if not players.has(local_id) or players[local_id].life != me.life:
			_input_state.clear()
			_input_state.aim = me.aim
		_input_state.sync_scope(me, end.is_empty() and me.soak < Battle.Fighter.SOAK)
		view.display(data, missing, Options.MAPS[map_index], seconds, end, settings.limit)
		view.set_zoom(_input_state.zoomed())
		view.look(_input_state.aim)
	players = data


func _playing() -> bool:
	return not _panel.visible and result.is_empty() and players.has(local_id) \
			and players[local_id].soak < Battle.Fighter.SOAK


func _button(code: int, angle: Vector2) -> void:
	_number += 1
	var life: int = players[local_id].life
	if hosting:
		battle.action(1, life, _frame, _number, code, angle)
	else:
		_order.rpc_id(1, epoch, life, _frame, _number, code, angle)


@rpc("any_peer", "call_remote", "unreliable_ordered", 1)
func _motion(round_id: int, life: int, tick: int, axis: Vector2, angle: Vector2, flags: int) -> void:
	if hosting and round_id == epoch:
		battle.move_input(multiplayer.get_remote_sender_id(), life, tick, axis, angle, flags)


@rpc("any_peer", "call_remote", "reliable")
func _order(round_id: int, life: int, tick: int, number: int, code: int, angle: Vector2) -> void:
	if hosting and round_id == epoch:
		battle.action(multiplayer.get_remote_sender_id(), life, tick, number, code, angle)


func _send_shot(id: int, slot: int, strength: int, streams: Array, hit: int) -> void:
	for peer: int in _members:
		if peer != 1:
			_show_shot.rpc_id(peer, epoch, id, slot, strength, streams, hit)
	_show_shot(epoch, id, slot, strength, streams, hit)


@rpc("authority", "call_remote", "unreliable")
func _show_shot(round_id: int, id: int, slot: int, strength: int, streams: Array, hit: int) -> void:
	if view and round_id == epoch:
		view.shot(id, slot, strength, streams, hit)


# Slow projectiles need ordered launch and contact events even if a snapshot
# is lost. A late join receives the active trajectories once in _begin.
func _send_launch(serial: int, slot: int, origin: Vector3, velocity: Vector3) -> void:
	for peer: int in _members:
		if peer != 1:
			_show_launch.rpc_id(peer, epoch, serial, slot, origin, velocity)
	_show_launch(epoch, serial, slot, origin, velocity)


@rpc("authority", "call_remote", "reliable")
func _show_launch(round_id: int, serial: int, slot: int, origin: Vector3, velocity: Vector3) -> void:
	if view and round_id == epoch:
		view.launch(serial, slot, origin, velocity)


func _send_burst(serial: int, point: Vector3, normal: Vector3, shooter: int, hits: Array) -> void:
	for peer: int in _members:
		if peer != 1:
			_show_burst.rpc_id(peer, epoch, serial, point, normal, shooter, hits)
	_show_burst(epoch, serial, point, normal, shooter, hits)


@rpc("authority", "call_remote", "reliable")
func _show_burst(round_id: int, serial: int, point: Vector3, normal: Vector3, shooter: int, hits: Array) -> void:
	if view and round_id == epoch:
		view.burst(serial, point, normal, shooter, hits)


func _send_fill(id: int) -> void:
	for peer: int in _members:
		if peer != 1:
			_show_fill.rpc_id(peer, epoch, id)
	_show_fill(epoch, id)


@rpc("authority", "call_remote", "reliable")
func _show_fill(round_id: int, id: int) -> void:
	if view and round_id == epoch:
		view.filled(id)


func _announce(text: String) -> void:
	if _closed:
		return
	for peer: int in _members:
		if peer != 1:
			_notice.rpc_id(peer, epoch, text)
	_notice(epoch, text)


@rpc("authority", "call_remote", "reliable")
func _notice(round_id: int, text: String) -> void:
	if view and round_id == epoch:
		view.notice(text)


func _input(event: InputEvent) -> void:
	if dedicated or event.is_echo():
		return
	if event.is_action_pressed(&"pause") or LocalInput.Controls.menu_key(event) == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		if _closed or not view:
			_leave()
		elif _panel.visible:
			_resume()
		else:
			_pause()
		return
	if _panel.visible:
		if LocalInput.Controls.menu_key(event) == KEY_M:
			_leave()
		return
	if _playing():
		_input_state.accept(event, players[local_id])
		view.set_zoom(_input_state.zoomed())
		view.look(_input_state.aim)


func _controller_changed(_device: int, connected: bool) -> void:
	if not connected and LocalInput.Controls.controller:
		_pause()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready():
		_pause()


func _pause() -> void:
	if dedicated or not view or _closed:
		return
	_input_state.clear()
	view.set_zoom(false)
	if _playing():
		var life: int = players[local_id].life
		if hosting:
			battle.move_input(1, life, _frame, Vector2.ZERO, _input_state.aim, 0)
		else:
			_motion.rpc_id(1, epoch, life, _frame, Vector2.ZERO, _input_state.aim, 0)
	var detail := "Recharge Auto  ·  Run through drops" if settings.auto_recharge else \
			"Recharge On  ·  Dip and press %s at barrels" % LocalInput.Controls.keycap(&"use")
	detail += "      /      The round continues."
	if hosting:
		var addresses := []
		for ip in IP.get_local_addresses():
			if ip.is_valid_ip_address() and "." in ip and not ip.begins_with("127."):
				addresses.append(ip)
		detail += "\nHost    %s    ·    UDP %d" % [", ".join(addresses.slice(0, 3)), settings.port]
	_panel.show_message("Deathmatch", detail, true, hosting)


func _resume() -> void:
	_panel.hide()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _fail(reason: String) -> void:
	if _closed:
		return
	error = reason
	print("DEATHMATCH ERROR ", reason)
	_shutdown()
	if dedicated:
		get_tree().quit(1)
	else:
		_panel.show_message("Connection closed", reason)


func _shutdown() -> void:
	if _closed:
		return
	_closed = true
	_input_state.clear()
	if multiplayer.multiplayer_peer == _peer:
		_peer.close()
		multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()


func _leave() -> void:
	_shutdown()
	get_tree().change_scene_to_file("res://title/menu.tscn")


func _exit_tree() -> void:
	_shutdown()
