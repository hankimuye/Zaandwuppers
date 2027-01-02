extends RefCounted
## One refillable supply and an optional reserve per actor life.
## The first visible water surface determines the source for this dip.
const CAPACITY := 12
const LARGE_CAPACITY := 2 * CAPACITY
const PACK_CAPACITY := 6
const STARTER := 1
const BLASTER := 2
const TWIN := 3
const LAUNCHER := 4
const ROTARY := 5
const ROCKET := 6
const RIFLE := 7
const RIFLE_INTERVAL := 2.2
const RIFLE_RECOVERY := 0.32
const ROCKET_SPEED := 18.0
const PROJECTILE_LIFE := 2.5
const ROTARY_INTERVAL := 8.0 / 60.0
const ROTOR_RADIUS := 0.057
const HALF_GAP := 0.064
const DIP_SCALE := 1.15
const MULTI_DIP := Vector3(-0.46, 0.58, 0.0)
# Soak per hit is independent of the amount of water spent.
const WEAPONS := {
	STARTER: {"strength": 1, "cost": 1, "reach": 10.0, "interval": 0.20},
	BLASTER: {"strength": 2, "cost": 2, "reach": 20.0, "interval": 20.0 / 60.0},
	TWIN: {"strength": 2, "cost": 3, "reach": 6.0, "interval": 0.65},
	LAUNCHER: {"strength": 4, "cost": 4, "interval": 0.85},
	ROTARY: {"strength": 1, "cost": 1, "reach": 14.0, "interval": ROTARY_INTERVAL},
	ROCKET: {"strength": 6, "cost": 6, "interval": 1.10},
	RIFLE: {"strength": 5, "cost": 3, "reach": 120.0, "interval": RIFLE_INTERVAL},
}
const Barrel := preload("res://levels/refill.gd")
const DIP_REACH := 1.48
const DIP_SECONDS := 0.22
const EYE := Vector3(0, 1.61, 0)
const MUZZLE := Vector3(0.19, -0.14, -0.58)
const SOLIDS := 1 | 2 | 4  # Architecture, practice targets, actors.
const JET_TARGET := 16
const JET_MASK := SOLIDS | JET_TARGET

const SWIM_REFILL_SECONDS := 2.0
var capacity: int
var _strong_blaster: bool
var eye_offset := EYE
var _inflow := 0.0
var water: int
var pack := 0
var slot := STARTER
var _owned := {STARTER: true}
var dip := 0.0
var tip_local := MUZZLE
var submerged := false
var source: Barrel
var _actor: CharacterBody3D
var _round: int
var _life: int
var _last_action := 0
var _delay := 0.0
var _rifle_time := 0.0


func _init(actor: CharacterBody3D, round_id: int, life_id: int,
		large_tank := false, strong_blaster := false) -> void:
	_actor = actor
	_round = round_id
	_life = life_id
	capacity = LARGE_CAPACITY if large_tank else CAPACITY
	water = capacity
	_strong_blaster = strong_blaster


func strength() -> int:
	return 3 if slot == BLASTER and _strong_blaster else WEAPONS[slot].strength


func shot_cost() -> int:
	if slot == BLASTER and _strong_blaster:
		return 3
	# Keep heavy weapon shots proportional to the tank.
	var cost: int = WEAPONS[slot].cost
	if capacity == LARGE_CAPACITY and slot in [LAUNCHER, ROCKET, RIFLE]:
		return cost * 2
	return cost


func advance(delta: float) -> void:
	_delay = maxf(0.0, _delay - delta)
	_rifle_time = maxf(0.0, _rifle_time - delta)


## The pressure chamber cycles independently of water in the shared tank.
## Swapping out is possible after recoil. Swapping back never skips the cycle.
func rifle_reload() -> float:
	return _rifle_time if _rifle_time > 0.00001 else 0.0


## Swimming fills the shared tank only. Preserve the reserve and firing delay.
func swim_refill(delta: float, swimming: bool) -> int:
	if not swimming or water == capacity:
		_inflow = 0.0
		return 0
	_inflow += delta * capacity / SWIM_REFILL_SECONDS
	var amount := mini(floori(_inflow + 0.00001), capacity - water)
	water += amount
	_inflow = 0.0 if water == capacity else maxf(0.0, _inflow - amount)
	return amount


func ready_to_fire() -> bool:
	return _delay <= 0.00001 and dip == 0.0 and (slot != RIFLE or rifle_reload() == 0.0)


func _new_action(round_id: int, life_id: int, sequence: int) -> bool:
	if round_id != _round or life_id != _life or sequence <= _last_action:
		return false
	# Consume the number even on cooldown. A retry must never fire later.
	_last_action = sequence
	return true


func _ray(start: Vector3, end: Vector3, mask := SOLIDS) -> Dictionary:
	var query := PhysicsRayQueryParameters3D.create(start, end, mask, [_actor.get_rid()])
	query.collide_with_areas = true
	query.hit_from_inside = true
	return _actor.get_world_3d().direct_space_state.intersect_ray(query)


func _valid_aim(aim: Basis) -> bool:
	return aim.is_finite() and is_equal_approx(aim.determinant(), 1.0) \
			and aim.is_equal_approx(aim.orthonormalized())


func owns(weapon: int) -> bool:
	return _owned.has(weapon)


func collect_pack() -> bool:
	if pack > 0:
		return false
	pack = PACK_CAPACITY
	return true


func available() -> int:
	return water + pack


func collect_weapon(weapon: int) -> void:
	if not WEAPONS.has(weapon) or owns(weapon):
		return
	_owned[weapon] = true
	if dip == 0.0:
		slot = weapon


func select_weapon(round_id: int, life_id: int, sequence: int, requested: int) -> bool:
	if not _new_action(round_id, life_id, sequence) or dip > 0.0:
		return false
	if not owns(requested):
		return false
	slot = requested
	return true


func fire(round_id: int, life_id: int, sequence: int, aim: Basis) -> Dictionary:
	if not _new_action(round_id, life_id, sequence) or not ready_to_fire():
		return {"status": "rejected"}
	if not _valid_aim(aim):
		return {"status": "rejected"}
	var weapon: Dictionary = WEAPONS[slot]
	var cost := shot_cost()
	if available() < cost:
		return {"status": "empty"}

	# Pay once for the whole shot, even when it spans both supplies.
	var extra := mini(pack, cost)
	pack -= extra
	water -= cost - extra
	if slot == RIFLE:
		_rifle_time = weapon.interval
		_delay = RIFLE_RECOVERY
	else:
		_delay = weapon.interval
	var eye := _actor.global_position + eye_offset
	if slot == LAUNCHER or slot == ROCKET:
		return _launch(eye, aim, strength())
	var streams: Array[Dictionary] = []
	if slot == TWIN:
		for side in [-1, 1]:
			streams.append(_stream(eye, aim, weapon.reach, side))
	else:
		streams.append(_stream(eye, aim, weapon.reach, 0))
	return {"status": "shot", "strength": strength(), "streams": streams}


func _launch(eye: Vector3, aim: Basis, strength: int) -> Dictionary:
	var muzzle := eye + aim * MUZZLE
	var blocked := _ray(eye, muzzle)
	var velocity: Vector3
	if slot == LAUNCHER:
		# Lift the lob and converge from the right-hand nozzle near seven metres.
		velocity = -aim.z * 10.0 + Vector3.UP * 6.8 - aim.x * 0.30
	else:
		# Sight once to converge at the crosshair. Only flight can score a hit.
		var limit := eye - aim.z * ROCKET_SPEED * PROJECTILE_LIFE
		var sight := _ray(eye, limit)
		var point: Vector3 = sight.get("position", limit)
		if blocked.is_empty() and (point - muzzle).dot(-aim.z) <= 0.0:
			# A surface closer than the muzzle must not turn a rocket backwards.
			blocked = sight
		velocity = muzzle.direction_to(point) * ROCKET_SPEED
	return {"status": "projectile", "slot": slot, "strength": strength, "muzzle": muzzle,
			"velocity": velocity, "blocked": blocked}


func _impact(hit: Dictionary, fallback: Vector3) -> Dictionary:
	return {"point": hit.get("position", fallback), "collider": hit.get("collider"),
			"shape": hit.get("shape", -1),
			"normal": hit.get("normal", Vector3.ZERO)}


func _stream(eye: Vector3, aim: Basis, reach: float, side: int) -> Dictionary:
	var muzzle := eye + aim * (MUZZLE + Vector3.RIGHT * (HALF_GAP * side))
	var blocked := _ray(eye, muzzle, JET_MASK)
	if not blocked.is_empty():
		return _impact(blocked, muzzle)

	# Barrel spacing changes the origin only. Both jets converge on the first
	# surface under the crosshair, or the same point at maximum range.
	var limit := eye - aim.z * reach
	var sight := _ray(eye, limit, JET_MASK)
	var point: Vector3 = sight.get("position", limit)
	var end := point
	if not sight.is_empty():
		# Cross the sighted surface by 2 mm for Jolt endpoint contacts.
		end += muzzle.direction_to(point) * 0.002
	return _impact(_ray(muzzle, end, JET_MASK), point)


## The upper tip sits on the normal muzzle axis each time the rotor locks.
static func rotary_tip(index: int) -> Vector3:
	return (Vector3.UP.rotated(Vector3.BACK, index * TAU / 3.0) - Vector3.UP) * ROTOR_RADIUS


func _tips_inside(barrel: Barrel, center: Vector3, aim: Basis) -> bool:
	if slot == ROTARY:
		var pose := aim * Basis.from_euler(MULTI_DIP)
		for i in 3:
			if not barrel.contains_tip(center + pose * rotary_tip(i) * DIP_SCALE):
				return false
		return true
	if slot != TWIN:
		return barrel.contains_tip(center)
	var offset := aim * Basis.from_euler(MULTI_DIP).x * (HALF_GAP * DIP_SCALE)
	return barrel.contains_tip(center - offset) and barrel.contains_tip(center + offset)


func _water_contact(aim: Basis) -> Dictionary:
	if aim.z.y < 0.1 or not _valid_aim(aim):
		return {}
	var eye := _actor.global_position + eye_offset
	var hit := _ray(eye, eye - aim.z * DIP_REACH)
	var barrel := hit.get("collider") as Barrel
	if barrel == null or hit.normal.y < 0.99:
		return {}
	if absf(barrel.to_local(hit.position).y - barrel.water_y) > 0.005:
		return {}
	var tip: Vector3 = hit.position + aim.x * 0.07 + Vector3.DOWN * 0.045
	if not _tips_inside(barrel, tip, aim):
		return {}
	return {"source": barrel, "tip": aim.transposed() * (tip - eye)}


func update_dip(delta: float, aim: Basis) -> void:
	var contact := {}
	if water < capacity and _delay <= 0.00001 and (slot != RIFLE or rifle_reload() == 0.0):
		contact = _water_contact(aim)
	var next := contact.get("source") as Barrel
	if next != null:
		if source != next:
			dip = 0.0
		tip_local = contact.tip
	source = next
	dip = move_toward(dip, 0.0 if source == null else 1.0, delta / DIP_SECONDS)
	submerged = dip == 1.0


func refill(round_id: int, life_id: int, sequence: int, aim: Basis) -> int:
	if not _new_action(round_id, life_id, sequence) or not submerged or source == null:
		return 0
	# A press cannot use the previous vat's dip to draw from a different one.
	var tip := _actor.global_position + eye_offset + aim * tip_local
	if _water_contact(aim).get("source") != source or not _tips_inside(source, tip, aim):
		return 0
	var amount := source.take_water(capacity - water)
	water += amount
	submerged = false
	return amount
