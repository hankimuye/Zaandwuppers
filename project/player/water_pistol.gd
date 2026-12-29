extends RefCounted
## One session-owned water supply per actor life. Queries run on physics ticks.
## Only the session supplies the actor, active station and accepted aim.
const CAPACITY := 12
const INTERVAL := 0.20
const REACH := 20.0
const REFILL_DISTANCE := 2.05
const EYE := Vector3(0, 1.61, 0)
const MUZZLE := Vector3(0.19, -0.14, -0.58)
const SOLIDS := 1 | 2 | 4  # Architecture, practice targets, actors.

var water := CAPACITY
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


func fire(round_id: int, life_id: int, sequence: int, aim: Basis) -> Dictionary:
	if not _new_action(round_id, life_id, sequence) or _delay > 0.00001:
		return {"status": "rejected"}
	if not aim.is_finite() or not is_equal_approx(aim.determinant(), 1.0):
		return {"status": "rejected"}
	if not aim.is_equal_approx(aim.orthonormalized()):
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


func can_refill(station: StaticBody3D) -> bool:
	var eye := _actor.global_position + EYE
	var tank := station.global_position + Vector3.UP * 1.05
	if eye.distance_to(tank) > REFILL_DISTANCE:
		return false
	return _ray(eye, tank).get("collider") == station


func refill(round_id: int, life_id: int, sequence: int, station: StaticBody3D) -> bool:
	if not _new_action(round_id, life_id, sequence) or water == CAPACITY or not can_refill(station):
		return false
	water = CAPACITY
	return true
