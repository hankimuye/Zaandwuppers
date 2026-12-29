extends RefCounted
## One session-owned water supply per actor life. Queries run on physics ticks.
## Only the session supplies the actor, active station and accepted aim.
const CAPACITY := 12
const INTERVAL := 0.20
const REACH := 20.0
const Barrel := preload("res://levels/refill.gd")
const DIP_REACH := 1.48
const DIP_SECONDS := 0.22
const EYE := Vector3(0, 1.61, 0)
const MUZZLE := Vector3(0.19, -0.14, -0.58)
const SOLIDS := 1 | 2 | 4  # Architecture, practice targets, actors.

var water := CAPACITY
var dip := 0.0
var tip_local := MUZZLE
var submerged := false
var _actor: CharacterBody3D
var _round: int
var _life: int
var _last_action := 0
var _delay := 0.0


func _init(actor: CharacterBody3D, round_id: int, life_id: int) -> void:
	_actor = actor
	_round = round_id
	_life = life_id


func advance(delta: float) -> void:
	_delay = maxf(0.0, _delay - delta)


func _new_action(round_id: int, life_id: int, sequence: int) -> bool:
	if round_id != _round or life_id != _life or sequence <= _last_action:
		return false
	# Consume the number even on cooldown. A retry must never fire later.
	_last_action = sequence
	return true


func _ray(start: Vector3, end: Vector3) -> Dictionary:
	var query := PhysicsRayQueryParameters3D.create(start, end, SOLIDS, [_actor.get_rid()])
	query.hit_from_inside = true
	return _actor.get_world_3d().direct_space_state.intersect_ray(query)


func _valid_aim(aim: Basis) -> bool:
	return aim.is_finite() and is_equal_approx(aim.determinant(), 1.0) \
			and aim.is_equal_approx(aim.orthonormalized())


func fire(round_id: int, life_id: int, sequence: int, aim: Basis) -> Dictionary:
	if not _new_action(round_id, life_id, sequence) or _delay > 0.00001 or dip > 0.0:
		return {"status": "rejected"}
	if not _valid_aim(aim):
		return {"status": "rejected"}
	if water == 0:
		return {"status": "empty"}

	water -= 1
	_delay = INTERVAL
	var eye := _actor.global_position + EYE
	var muzzle := eye + aim * MUZZLE
	# Stop even when the barrel itself would extend through a wall.
	var hit := _ray(eye, muzzle)
	var point: Vector3
	if hit.is_empty():
		var limit := eye - aim.z * REACH
		var sight := _ray(eye, limit)
		point = sight.get("position", limit)
		# Cross the chosen surface by 2 mm to include an endpoint hit in Jolt.
		if not sight.is_empty():
			point += muzzle.direction_to(point) * 0.002
		hit = _ray(muzzle, point)
	return {
		"status": "shot", "point": hit.get("position", point),
		"collider": hit.get("collider"), "normal": hit.get("normal", Vector3.ZERO)
	}


func _water_contact(barrel: Barrel, aim: Basis) -> Vector3:
	# Only the visible water face is eligible. A ray striking a stave or lip fails.
	var eye := _actor.global_position + EYE
	var center := barrel.global_position + Vector3.UP * Barrel.WATER_Y
	if eye.distance_to(center) > DIP_REACH + Barrel.INNER_RADIUS or aim.z.y < 0.1 or not _valid_aim(aim):
		return Vector3.ZERO
	var hit := _ray(eye, eye - aim.z * DIP_REACH)
	if hit.get("collider") != barrel or hit.normal.y < 0.99:
		return Vector3.ZERO
	var local := barrel.to_local(hit.position)
	if absf(local.y - Barrel.WATER_Y) > 0.005:
		return Vector3.ZERO
	# Keep the whole nozzle inside the opening, slightly below the waterline.
	var tip: Vector3 = hit.position + aim.x * 0.07 + Vector3.DOWN * 0.045
	return aim.transposed() * (tip - eye) if barrel.contains_tip(tip) else Vector3.ZERO


func update_dip(delta: float, barrel: Barrel, aim: Basis) -> void:
	var contact := Vector3.ZERO
	if water < CAPACITY and _delay <= 0.00001:
		contact = _water_contact(barrel, aim)
	if contact != Vector3.ZERO:
		tip_local = contact
	dip = move_toward(dip, 0.0 if contact == Vector3.ZERO else 1.0, delta / DIP_SECONDS)
	submerged = dip == 1.0


func refill(round_id: int, life_id: int, sequence: int, barrel: Barrel, aim: Basis) -> bool:
	if not _new_action(round_id, life_id, sequence) or not submerged or water == CAPACITY:
		return false
	# Revalidate the actual tip and sight line on the press, including after movement.
	var tip := _actor.global_position + EYE + aim * tip_local
	if not barrel.contains_tip(tip) or _water_contact(barrel, aim) == Vector3.ZERO:
		return false
	water = CAPACITY
	submerged = false
	return true
