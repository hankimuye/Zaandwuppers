extends RefCounted
## Per-sentry orders in a routed encounter. Only observations enter this
## object. It never has a reference to the player.
signal crossing(entry: Vector3, exit: Vector3, sighting: Vector3)

const Passages := preload("res://campaign/guard_passages.gd")
const Hunt := preload("res://campaign/guard_hunt.gd")
const Lane := preload("res://campaign/guard_lane.gd")
enum Task { LOCAL, FOLLOW, COVER, LISTEN }
var task := Task.LOCAL
var _routes: Passages
var _path := PackedVector3Array()
var _next := 0
var _retry := 0.0
var _stall := 0.0
var _attempts := 0
var _wait := 0.0
var _side := 1.0
var _entry := Vector3.ZERO
var _call_left := 0.0


func _init(routes: Passages) -> void:
	_routes = routes


func _assign(job: Task, route: PackedVector3Array) -> void:
	task = job
	_path = route
	_next = 0
	_wait = 0.0
	_stall = 0.0
	_attempts = 0


func cover(post: Vector3, seconds: float) -> void:
	_assign(Task.COVER, PackedVector3Array([post]))
	_wait = seconds


func listen(route: PackedVector3Array) -> void:
	_assign(Task.LISTEN, route)


func _follow(actor: CharacterBody3D, start: Vector3, hunt: Hunt, seen: bool, motion: Vector3) -> void:
	_retry = 0.4
	if seen and _call_left <= 0.0 and hunt.mode > 0:
		var entry := _routes.approaching(hunt.last_seen, motion)
		if entry.is_finite():
			crossing.emit(entry, _routes.far_end(entry), hunt.last_seen)
			_call_left = 3.0
	var end := _routes.landing(start, hunt.last_seen)
	if absf(end.y - start.y) < 1.8 or (end.y - start.y) * motion.y < -0.5:
		return
	var route := _routes.path(actor, start, end)
	# Commit to one flight at a time. Reconsider the route on solid
	# ground, where a new report or a sighting can change the next leg.
	for i in range(1, route.size()):
		if absf(route[i].y - route[i-1].y) < 1.0:
			continue
		if start.distance_to(route[i-1]) > 25.0:
			return
		var entry := route[i-1]
		if not _routes.clear(actor, entry, route[i]) or not _routes.reserve(actor, entry, route[i]):
			return
		_entry = entry
		_assign(Task.FOLLOW, route.slice(0, i+1))
		if seen:
			crossing.emit(route[i-1], route[i], hunt.last_seen)
		return


func _finish() -> void:
	if task == Task.FOLLOW:
		_routes.release(_entry)
	task = Task.LOCAL
	_retry = 0.35


## Run only between throws. A real hit, nearby contact or an expired
## report can redirect an investigator. Finish a committed stair first.
func advance(actor: CharacterBody3D, lane: Lane, hunt: Hunt, seen: bool, motion: Vector3, delta: float) -> bool:
	_retry -= delta
	_call_left -= delta
	var at := actor.global_position
	if task == Task.LISTEN and (not hunt.active() or hunt.committed):
		_finish()
	if task == Task.COVER:
		_wait -= delta
		if _wait <= 0 or (seen and at.distance_to(hunt.last_seen) < 4.0):
			_finish()
	if task == Task.LOCAL and hunt.committed and _retry <= 0.0:
		_follow(actor, at, hunt, seen, motion)
	if task == Task.LOCAL:
		return false
	while _next < _path.size() and at.distance_to(_path[_next]) < 0.36:
		_next += 1
		_stall = 0.0
		_attempts = 0
	if _next == _path.size():
		actor.velocity = Vector3.ZERO
		if task == Task.COVER and not seen:
			return true
		_finish()
		return false
	var direction := (_path[_next] - at).slide(Vector3.UP).normalized()
	# Step around a shoulder instead of continuously pushing into a teammate.
	if _stall > 0.28:
		direction = (direction * 0.25 + direction.cross(Vector3.UP) * _side).normalized()
	var pace: float = Hunt.PACE[hunt.mode]
	# Check level approaches as well as sound investigations. Only the
	# committed incline itself may change height under the actor.
	var on_flight := task == Task.FOLLOW and _next == _path.size() - 1
	if not on_flight and not lane.supported(actor, direction * pace * delta, 0.28):
		_finish()
		return false
	actor.velocity = direction * pace + Vector3.DOWN * 1.0
	actor.move_and_slide()
	var travelled := actor.global_position - at
	if travelled.dot(direction) < pace * delta * 0.15 or _stall > 0.28:
		_stall += delta
	else:
		_stall = 0.0
	if _stall > 0.6:
		_side *= -1
		_stall = 0.0
		if task != Task.FOLLOW or _next < _path.size() - 1:
			_finish()
		else:
			_attempts += 1
			# A blocked landing must not lock out other hunters forever.
			# Walk back down the flight before releasing it.
			if _attempts >= 3 and _path[_next] != _entry:
				_assign(Task.FOLLOW, PackedVector3Array([_entry]))
	return true
