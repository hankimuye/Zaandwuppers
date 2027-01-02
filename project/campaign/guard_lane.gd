extends RefCounted
## Patrol posts, temporary assists and safe combat movement on one storey.
const MAX_RUN := 4.5
const MAX_FLANK := 10.0
const SEPARATION := 3.0
var ground_y: float
var _start: Vector3
var _end: Vector3
var _outbound := true
# Temporary relief run. Retrace the same line before resuming the two original posts.
var _detour: Array[Vector3] = []
var _hold_post := false
var _support := PhysicsRayQueryParameters3D.new()


func _init(origin: Vector3, span: Vector2) -> void:
	ground_y = origin.y
	_start = origin
	_end = origin + Vector3(span.x, 0, span.y)
	_support.collision_mask = 1


func assist(at: Vector3, caller: Vector3) -> void:
	var offset := (caller - at).slide(Vector3.UP)
	if assisting() or offset.length() <= SEPARATION:
		return
	_detour = [at, at + offset.limit_length(minf(MAX_RUN, offset.length() - SEPARATION))]


# Check the whole approach once when choosing a firing post. A later obstruction
# can still cut the run short in sweep(), just like an ordinary relief run.
func can_reach(actor: CharacterBody3D, post: Vector3, limit := MAX_FLANK) -> bool:
	var motion := post - actor.global_position
	if motion.length() > limit or actor.test_move(actor.global_transform, motion):
		return false
	var steps := maxi(1, ceili(motion.length() / 0.4))
	for i in range(1, steps + 1):
		if not supported(actor, motion * (float(i) / steps), 0.0):
			return false
	return true


func take_post(at: Vector3, post: Vector3) -> void:
	_detour = [at, post]
	_hold_post = true


func assisting() -> bool:
	return not _detour.is_empty()


func returning() -> bool:
	return _detour.size() == 1


func release() -> void:
	_detour.clear()
	_hold_post = false


func toward(at: Vector3) -> Vector3:
	if assisting():
		return (_detour.back() - at).slide(Vector3.UP)
	return ((_end if _outbound else _start) - at).slide(Vector3.UP)


func turn() -> void:
	_hold_post = false
	if assisting():
		_detour.pop_back()
		return
	_outbound = not _outbound


# At takeoff aim for the farther post. Do not reverse in midair.
func launch(at: Vector3, distance: float) -> Vector3:
	_hold_post = false
	if not assisting():
		_outbound = at.distance_squared_to(_end) > at.distance_squared_to(_start)
	return toward(at).limit_length(distance)


func walk(actor: CharacterBody3D, distance: float) -> Vector3:
	var offset := toward(actor.global_position)
	if offset.length() < 0.025:
		if not _hold_post:
			turn()
		return Vector3.ZERO
	var requested := offset.limit_length(distance)
	var moved := sweep(actor, requested)
	if moved.dot(requested) < 0.95 * requested.length_squared():
		turn()
	return moved


# Require level ground at the leading edge before sweeping a body forward.
func supported(actor: CharacterBody3D, motion: Vector3, margin: float) -> bool:
	var start := actor.global_position
	var foot := Vector3(start.x, ground_y, start.z)
	var ahead := foot + motion + motion.normalized() * margin
	_support.from = ahead + Vector3.UP * 0.1
	_support.to = ahead - Vector3.UP * 0.1
	var hit := actor.get_world_3d().direct_space_state.intersect_ray(_support)
	return not hit.is_empty() and hit.normal.y >= 0.99 and absf(hit.position.y - foot.y) <= 0.02


func sweep(actor: CharacterBody3D, motion: Vector3) -> Vector3:
	if motion.is_zero_approx() or not supported(actor, motion, 0.28):
		return Vector3.ZERO
	var start := actor.global_position
	var foot := Vector3(start.x, ground_y, start.z)
	# Don't clear a low obstacle with the lifted capsule and then land inside it.
	if start.y > foot.y + 0.001 and actor.test_move(Transform3D(actor.global_basis, foot), motion):
		return Vector3.ZERO
	actor.move_and_collide(motion)
	return (actor.global_position - start).slide(Vector3.UP)
