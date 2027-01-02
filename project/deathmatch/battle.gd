extends Node3D
## One authoritative round. No input devices, transport, cameras or saves.
const Arena := preload("res://deathmatch/arena.gd")
const Fighter := preload("res://deathmatch/fighter.gd")
const Outfit := preload("res://deathmatch/outfit.gd")
const Body := preload("res://deathmatch/fighter.tscn")
const Projectile := preload("res://player/water_projectile.gd")
const PICKUP_DELAY := 12.0
const DROP_ID := 100
const DROP_DELAY := 8.0
const SHIELD_ID := Arena.SHIELD_ID
const POWER_ID := Arena.POWER_ID
const SHIELD_DELAY := 25.0
const POWER_DELAY := 35.0
const SHIELD_POINTS := 2
const DOUBLE_SECONDS := 10.0
signal shot(peer: int, slot: int, strength: int, streams: Array, hit: int)
signal launched(serial: int, slot: int, origin: Vector3, velocity: Vector3)
signal burst(serial: int, point: Vector3, normal: Vector3, shooter: int, hits: Array)
signal filled(peer: int)
signal announcement(text: String)

var arena: Arena
var epoch: int
var tick := 0
var fighters: Dictionary[int, Fighter] = {}
var unavailable := {}
var result := ""
var _serial := 0
var _flights: Dictionary[int, Flight] = {}


class Flight extends Projectile:
	var serial: int
	var shooter: int
	var viewed: int
	var slot: int

	func state() -> Array:
		return [serial, slot, point, _velocity]

	func surface_normal() -> Vector3:
		# Jolt returns a zero normal if the ray starts inside a moving body.
		# Reserve zero on the wire for silent expiry.
		return _contact.normal if _contact.normal != Vector3.ZERO else -_velocity.normalized()


func join(peer: int, nickname: String, hero: int, outfit := -1) -> void:
	if fighters.size() >= 8 or fighters.has(peer):
		return
	var actor: Fighter = Body.instantiate()
	actor.peer = peer
	actor.nickname = nickname
	actor.hero = hero
	actor.outfit = Outfit.defaults(hero) if outfit == -1 else outfit
	# Peer IDs are random. Reserve a distinct colour for each current player.
	var occupied := {}
	for rival in fighters.values():
		occupied[rival.colour] = true
	actor.colour = peer % 8
	while occupied.has(actor.colour):
		actor.colour = (actor.colour + 1) % 8
	fighters[peer] = actor
	add_child(actor)
	if arena:
		actor.bind_water(arena)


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
	actor.flags = flags & (Fighter.RUN | Fighter.CROUCH | Fighter.REPEAT | Fighter.RISE)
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
	for id: int in arena.bonuses:
		if unavailable.has(id) or actor.position.distance_squared_to(arena.bonuses[id]) > 1.25:
			continue
		if id == SHIELD_ID and actor.shield < SHIELD_POINTS:
			actor.shield = SHIELD_POINTS
			unavailable[id] = SHIELD_DELAY
		elif id == POWER_ID and actor.double_time == 0.0:
			actor.double_time = DOUBLE_SECONDS
			unavailable[id] = POWER_DELAY
	for slot: int in arena.pickups:
		if unavailable.has(slot) or actor.position.distance_squared_to(arena.pickups[slot]) > 1.25:
			continue
		unavailable[slot] = PICKUP_DELAY
		if actor.gun.owns(slot):
			# A duplicate is water for the shared tank. Keep the equipped gun.
			_fill(actor)
		else:
			actor.gun.collect_weapon(slot)
	if not arena.auto_recharge or actor.gun.water == actor.gun.capacity:
		return
	for i in arena.drops.size():
		var id := DROP_ID + i
		if not unavailable.has(id) and actor.position.distance_squared_to(arena.drops[i]) <= 1.25:
			unavailable[id] = DROP_DELAY
			_fill(actor)
			return


func _fill(actor: Fighter) -> void:
	actor.gun.water = actor.gun.capacity
	filled.emit(actor.peer)


func _hit(actor: Fighter, target: Fighter, viewed: int, power: int) -> bool:
	if not target or target == actor or target.soak >= Fighter.SOAK or power <= 0 \
			or target.protection > 0.0 or target.born > viewed:
		return false
	target.receive_soak(power)
	if target.soak == Fighter.SOAK:
		actor.score += 1
		announcement.emit("%s soaked %s" % [actor.nickname, target.nickname])
	return true


func _fire(actor: Fighter, viewed: int, aim: Basis) -> void:
	actor.payment += 1
	var fired := actor.gun.fire(epoch, actor.life, actor.payment, aim)
	if fired.status not in ["shot", "projectile"]:
		return
	actor.protection = 0.0
	# Determine damage on the firing tick, even if a bomb lands after expiry.
	var multiplier := 2 if actor.double_time > 0 else 1
	var strength: int = fired.strength * multiplier
	if fired.status == "projectile":
		var flight := Flight.new()
		_serial += 1
		flight.serial = _serial
		flight.shooter = actor.peer
		flight.viewed = viewed
		flight.slot = fired.slot
		_flights[flight.serial] = flight
		add_child(flight)
		flight.launch(fired, multiplier, actor.get_rid(), false)
		shot.emit(actor.peer, fired.slot, strength, [], 0)
		launched.emit(flight.serial, fired.slot, fired.muzzle, fired.velocity)
		return
	var traces := []
	var hit := 0
	for stream in fired.streams:
		traces.append({"point": stream.point, "normal": stream.normal})
		var target := stream.collider as Fighter
		if _hit(actor, target, viewed, strength):
			hit = target.peer
	shot.emit(actor.peer, actor.gun.slot, strength, traces, hit)


## A guest joining mid-flight starts at the current position and velocity.
func flights() -> Array:
	var active := []
	for flight in _flights.values():
		active.append(flight.state())
	return active


func _end(flight: Flight, normal := Vector3.ZERO, hits := []) -> void:
	_flights.erase(flight.serial)
	burst.emit(flight.serial, flight.point, normal, flight.shooter, hits)
	flight.queue_free()


func _advance_flights(delta: float) -> void:
	for flight in _flights.values():
		var actor: Fighter = fighters.get(flight.shooter)
		if not actor or actor.soak == Fighter.SOAK or actor.born > flight.viewed:
			_end(flight)
		elif flight.advance(delta):
			var hits := []
			for target in fighters.values():
				if target == actor:
					continue
				var center: Vector3 = target.global_position + Vector3.UP * target.half_height()
				if _hit(actor, target, flight.viewed, flight.power_at(target, center)):
					hits.append(target.peer)
			if flight.can_lift(actor.global_position):
				actor.boost_jump(flight.point, flight.rocket)
			_end(flight, flight.surface_normal(), hits)
		elif flight.is_queued_for_deletion():
			_end(flight)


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
			if actor.soak < Fighter.SOAK:
				_pickup(actor)
	for actor in fighters.values():
		if actor.soak < Fighter.SOAK:
			_orders(actor)
	_advance_flights(delta)


func finish() -> void:
	if not result.is_empty():
		return
	for flight in _flights.values():
		_end(flight)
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
