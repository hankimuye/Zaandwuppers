extends Node3D
## One authoritative round. No input devices, transport, cameras or saves.
const Arena := preload("res://deathmatch/arena.gd")
const Fighter := preload("res://deathmatch/fighter.gd")
const Body := preload("res://deathmatch/fighter.tscn")
const PICKUP_DELAY := 12.0
signal shot(peer: int, slot: int, strength: int, streams: Array, hit: int)
signal filled(peer: int)
signal announcement(text: String)

var arena: Arena
var epoch: int
var tick := 0
var fighters: Dictionary[int, Fighter] = {}
var unavailable := {}
var result := ""


func join(peer: int, nickname: String, hero: int) -> void:
	if fighters.size() >= 8 or fighters.has(peer):
		return
	var actor: Fighter = Body.instantiate()
	actor.peer = peer
	actor.nickname = nickname
	actor.hero = hero
	# Peer IDs are random. Reserve a distinct colour for each current player.
	var occupied := {}
	for rival in fighters.values():
		occupied[rival.colour] = true
	actor.colour = peer % 8
	while occupied.has(actor.colour):
		actor.colour = (actor.colour + 1) % 8
	fighters[peer] = actor
	add_child(actor)


func depart(peer: int) -> void:
	if fighters.has(peer):
		fighters[peer].free()
		fighters.erase(peer)


func _valid(actor: Fighter, life: int, viewed: int, angle: Vector2) -> bool:
	return actor != null and result.is_empty() and actor.soak < Fighter.SOAK \
			and actor.life == life and viewed >= actor.born and viewed <= tick \
			and tick - viewed <= 36 and Fighter.valid_aim(angle)


func move_input(peer: int, life: int, viewed: int, axis: Vector2, angle: Vector2, flags: int) -> void:
	var actor: Fighter = fighters.get(peer)
	if not _valid(actor, life, viewed, angle) or viewed < actor.seen or not axis.is_finite():
		return
	actor.axis = axis.clamp(Vector2(-1, -1), Vector2.ONE).limit_length()
	actor.aim = angle
	actor.flags = flags & (Fighter.RUN | Fighter.CROUCH | Fighter.REPEAT)
	actor.seen = viewed


func action(peer: int, life: int, viewed: int, number: int, code: int, angle: Vector2) -> void:
	var actor: Fighter = fighters.get(peer)
	if not _valid(actor, life, viewed, angle) or number <= actor.last_order:
		return
	if actor.orders.size() >= 6 or code not in [Fighter.FIRE, Fighter.USE, Fighter.JUMP] + Fighter.SLOTS:
		return
	actor.last_order = number
	actor.orders.append({"action": code, "aim": angle, "viewed": viewed})


func _spawn(actor: Fighter) -> void:
	var best := -INF
	var point := Vector3.ZERO
	for start: Vector3 in arena.starts:
		var nearest := 100.0
		var exposed := false
		for rival in fighters.values():
			if rival.soak == Fighter.SOAK:
				continue
			nearest = minf(nearest, start.distance_to(rival.position))
			var sight := PhysicsRayQueryParameters3D.create(rival._eyes.global_position,
					start + Vector3.UP * 1.4, 1)
			if get_world_3d().direct_space_state.intersect_ray(sight).is_empty():
				exposed = true
		# Prefer a screened start. Never put two capsules on the same spot.
		var rating := nearest - (150.0 if exposed else 0.0)
		if nearest > 2.0 and rating > best:
			point = start
			best = rating
	if best > -INF:
		actor.spawn(point, epoch, tick, arena.spawn_yaw(point))


func _pickup(actor: Fighter) -> void:
	for slot: int in arena.pickups:
		if unavailable.has(slot) or actor.gun.owns(slot):
			continue
		if actor.position.distance_squared_to(arena.pickups[slot]) <= 1.25:
			actor.gun.collect_weapon(slot)
			unavailable[slot] = PICKUP_DELAY


func _fire(actor: Fighter, viewed: int, aim: Basis) -> void:
	actor.payment += 1
	var burst := actor.gun.fire(epoch, actor.life, actor.payment, aim)
	if burst.status != "shot":
		return
	actor.protection = 0.0
	var traces := []
	var hit := 0
	for stream in burst.streams:
		traces.append({"point": stream.point, "normal": stream.normal})
		var target := stream.collider as Fighter
		if not target or target.soak >= Fighter.SOAK or target.protection > 0.0 or target.born > viewed:
			continue
		hit = target.peer
		target.receive_soak(burst.strength)
		if target.soak == Fighter.SOAK:
			actor.score += 1
			announcement.emit("%s soaked %s" % [actor.nickname, target.nickname])
	shot.emit(actor.peer, actor.gun.slot, burst.strength, traces, hit)


func _orders(actor: Fighter) -> void:
	var fired := false
	for order in actor.orders:
		var aim := Fighter.basis_for(order.aim)
		match order.action:
			Fighter.FIRE:
				_fire(actor, order.viewed, aim)
				fired = true
			Fighter.USE:
				actor.payment += 1
				if actor.gun.refill(epoch, actor.life, actor.payment, aim) > 0:
					filled.emit(actor.peer)
			Fighter.JUMP:
				pass # The movement pass already consumed this edge.
			_:
				actor.payment += 1
				actor.gun.select_weapon(epoch, actor.life, actor.payment, order.action)
	actor.orders.clear()
	if not fired and actor.flags & Fighter.REPEAT and actor.gun.slot == actor.gun.ROTARY \
			and actor.gun.ready_to_fire():
		_fire(actor, actor.seen, Fighter.basis_for(actor.aim))


func step(delta: float) -> void:
	if not result.is_empty():
		return
	tick += 1
	for slot in unavailable.keys():
		unavailable[slot] -= delta
		if unavailable[slot] <= 0.0:
			unavailable.erase(slot)
	# Resolve every movement before testing either local or remote fire.
	for actor in fighters.values():
		if actor.soak == Fighter.SOAK:
			actor.respawn = maxf(0.0, actor.respawn - delta)
			if actor.respawn == 0.0:
				_spawn(actor)
		else:
			actor.walk(delta, tick)
			_pickup(actor)
	for actor in fighters.values():
		if actor.soak < Fighter.SOAK:
			_orders(actor)


func finish() -> void:
	if not result.is_empty():
		return
	var high := -1
	for actor in fighters.values():
		if actor.score > high:
			high = actor.score
			result = "%s wins" % actor.nickname
		elif actor.score == high:
			result = "Draw"


func snapshot() -> Dictionary:
	var players := {}
	for actor in fighters.values():
		players[actor.peer] = actor.state()
	return players
