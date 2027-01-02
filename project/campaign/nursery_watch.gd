extends "res://campaign/korrel_watch.gd"
## Only the Nursery pilot uses the passages. Geometry and pickups are
## independent of the solo watch. All assignments belong to this attempt.
const Routes := preload("res://campaign/guard_passages.gd")
const Pursuit := preload("res://campaign/korrel_pursuit.gd")
var routes := Routes.new()
var _posts := {}


func _ready() -> void:
	super()
	for s in [-1, 1]:
		var front := Vector3(23 * s, 0, 35)
		var rear := Vector3(31 * s, 0, -35)
		var sheet := Vector3(23 * s, 6, 19.1)
		var foot := Vector3(21 * s, 6, 19.1)
		var back := Vector3(31 * s, 6, -19)
		var top := Vector3(21 * s, 12, 3)
		routes.stairs(front, sheet)
		routes.stairs(foot, top)
		routes.stairs(rear, back)
		routes.connect_walk([front, Vector3(29 * s, 0, 38), Vector3(39 * s, 0, 38),
				Vector3(39 * s, 0, 15), Vector3(36 * s, 0, 8), Vector3(35 * s, 0, -18),
				Vector3(39 * s, 0, -32), Vector3(38 * s, 0, -39), rear])
		routes.connect_walk([front, Vector3(21 * s, 0, 38), Vector3(11 * s, 0, 38), Vector3(0, 0, 40)])
		routes.connect_walk([rear, Vector3(21 * s, 0, -36), Vector3(10 * s, 0, -34),
				Vector3(9 * s, 0, -32)])
		routes.connect_walk([Vector3(10 * s, 0, -34), Vector3(9 * s, 0, -44)])
		routes.connect_walk([sheet, foot, Vector3(14 * s, 6, 19), Vector3(14 * s, 6, 4),
				Vector3(11 * s, 6, -12), Vector3(20 * s, 6, -12), Vector3(26 * s, 6, -16), back])
		routes.connect_walk([sheet, Vector3(29 * s, 6, 18), Vector3(27 * s, 6, 10),
				Vector3(26 * s, 6, -11), Vector3(26 * s, 6, -16)])
		routes.connect_walk([top, Vector3(19 * s, 12, 0), Vector3(10 * s, 12, 0)])
		routes.connect_walk([Vector3(19 * s, 12, 0), Vector3(19 * s, 12, -12),
				Vector3(26 * s, 12, -13), Vector3(32 * s, 12, -12), Vector3(32 * s, 12, 1), top])
	routes.crossing(Vector3(-11, 6, -12), Vector3(11, 6, -12))
	# Both sides of the hull offer a route around the toy ship.
	for z in [-32, -44]:
		routes.crossing(Vector3(-9, 0, z), Vector3(9, 0, z))
		routes.connect_walk([Vector3(-9, 0, z), Vector3(0, 0, z), Vector3(9, 0, z)])
	get_node("../Objective/Rail").lowered.connect(_open_rail)
	noise.connect(_noise)
	for guard in _guards:
		route_guard(guard)


func route_guard(guard: Sentry) -> void:
	guard.pursuit = Pursuit.new(routes)
	guard.pursuit.crossing.connect(_cover.bind(guard))
	guard.floor_snap_length = 0.2
	guard.floor_constant_speed = true


func _open_rail() -> void:
	routes.crossing(Vector3(-10, 12, 0), Vector3(10, 12, 0))


# Ask one guard already on the destination floor to cover a shoulder of
# the landing. The call travels up the stairs and stops at closed geometry.
func _cover(entry: Vector3, exit: Vector3, sighting: Vector3, caller: Sentry) -> void:
	if difficulty == Difficulty.EASY:
		return
	var current: Sentry = _posts.get(exit)
	if current and not current.sleeping and current.pursuit.task == Pursuit.Task.COVER:
		return
	var here := caller.global_position
	if not routes.clear(caller, here, entry) or not routes.clear(caller, entry, exit):
		return
	var best: Sentry
	var post := Vector3.ZERO
	var budget := (34.0 if difficulty == Difficulty.MEDIUM else 39.0) - here.distance_to(entry) - entry.distance_to(exit)
	for other in _guards:
		if other == caller or other.sleeping or other.pursuit.task != Pursuit.Task.LOCAL:
			continue
		var at := other.global_position
		var gap := at.distance_to(exit)
		if absf(at.y - exit.y) > 0.1 or gap >= budget or not routes.clear(other, at, exit):
			continue
		var side := (exit - entry).cross(Vector3.UP).normalized()
		if side.dot(at - exit) < 0:
			side = -side
		var shoulder := exit + side * 2.45
		if other.can_cover(shoulder):
			post = shoulder
			budget = gap
			best = other
	if best:
		best.hunt.heard(sighting)
		best.pursuit.cover(post, 3.0 if difficulty == Difficulty.MEDIUM else 4.0)
		_posts[exit] = best


# Reports of a loud discharge or impact do not identify a moving player.
# Route one free sentry around a corner. Never relay an investigation.
func _noise(source: Vector3, radius: float) -> void:
	var listener: Sentry
	var route := PackedVector3Array()
	var budget: float = radius * [0.65, 1.0, 1.25][difficulty]
	for guard in _guards:
		if guard.sleeping or guard.hunt.active() or guard.pursuit.task != Pursuit.Task.LOCAL:
			continue
		var at := guard.global_position
		if absf(at.y - source.y) > 1.75:
			continue
		var point := Vector3(source.x, at.y, source.z)
		var steps := routes.audible(guard, at, point, budget)
		if steps.is_empty():
			continue
		var distance := 0.0
		for p in steps:
			distance += p.distance_to(at)
			at = p
		listener = guard
		route = steps
		budget = distance
	if listener:
		listener.hunt.heard(route[-1])
		listener.pursuit.listen(route)
