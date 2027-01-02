extends RefCounted
## Shared by one encounter. Points are feet positions. A flight is traversable
## in either direction and predicts a landing even if sight is lost halfway.
var link_landings := false
var _graph := AStar3D.new()
var _ids := {}
var _leaders := {}
var _flights: Array[Vector3] = []
var _crossings := {}


# Keep one leader on a flight. Others retain their firing angles rather
# than falling into a queue or charging down into the ascending group.
func reserve(actor: CharacterBody3D, entry: Vector3, exit: Vector3) -> bool:
	for landing in [entry, exit]:
		var leader: CharacterBody3D = _leaders.get(landing)
		if is_instance_valid(leader) and leader.collision_layer != 0:
			return false
		# A flight can end on a moving deck. Check both ends at the
		# moment of commitment, including when descending to a lower floor.
		if not _floor(actor, landing):
			return false
	_leaders[entry] = actor
	return true


func release(entry: Vector3) -> void:
	_leaders.erase(entry)


func _point(at: Vector3) -> int:
	if not _ids.has(at):
		var id := _graph.get_available_point_id()
		_graph.add_point(id, at)
		_ids[at] = id
	return _ids[at]


func connect_walk(points: Array[Vector3]) -> void:
	for i in range(1, points.size()):
		_graph.connect_points(_point(points[i-1]), _point(points[i]))


func stairs(bottom: Vector3, top: Vector3) -> void:
	_flights.append(bottom)
	_flights.append(top)
	connect_walk([bottom, top])


func crossing(a: Vector3, b: Vector3) -> void:
	connect_walk([a, b])
	_crossings[a] = b
	_crossings[b] = a


# Only call across a passage when a runner is actually seen entering it.
func approaching(seen: Vector3, motion: Vector3) -> Vector3:
	for entry: Vector3 in _crossings:
		if seen.distance_squared_to(entry) < 16.0 and entry.direction_to(_crossings[entry]).dot(motion) > 2.0:
			return entry
	return Vector3.INF


func far_end(entry: Vector3) -> Vector3:
	return _crossings[entry]


func _anchor(actor: CharacterBody3D, at: Vector3) -> int:
	var best := -1
	var distance := 16.0 * 16.0
	for point: Vector3 in _ids:
		if absf(point.y - at.y) > 0.4:
			continue
		var d := point.distance_squared_to(at)
		if d < distance and clear(actor, at, point):
			best = _ids[point]
			distance = d
	return best


func clear(actor: CharacterBody3D, a: Vector3, b: Vector3) -> bool:
	if a.is_equal_approx(b):
		return true
	var lift := Vector3.UP * 0.76
	var ray := PhysicsRayQueryParameters3D.create(a + lift, b + lift, 1 | 2)
	ray.hit_from_inside = true
	return actor.get_world_3d().direct_space_state.intersect_ray(ray).is_empty()


func _floor(actor: CharacterBody3D, at: Vector3) -> bool:
	var ray := PhysicsRayQueryParameters3D.create(at + Vector3.UP * 0.1, at - Vector3.UP * 0.1, 1)
	var hit := actor.get_world_3d().direct_space_state.intersect_ray(ray)
	return not hit.is_empty() and hit.normal.y > 0.99 and absf(hit.position.y - at.y) < 0.02


# Link nearby flights across a common landing once, on the first physics
# query. A clear sightline across a shaft does not make it walkable.
func _link_walks(actor: CharacterBody3D) -> void:
	link_landings = false
	var points := _ids.keys()
	for i in points.size():
		var a: Vector3 = points[i]
		for j in i:
			var b: Vector3 = points[j]
			if absf(a.y - b.y) > 0.1 or a.distance_squared_to(b) > 25.0 * 25.0:
				continue
			if _graph.are_points_connected(_ids[a], _ids[b]) or not clear(actor, a, b):
				continue
			var steps := ceili(a.distance_to(b) / 0.75)
			var supported := true
			for k in range(steps + 1):
				if not _floor(actor, a.lerp(b, float(k) / steps)):
					supported = false
					break
			if supported:
				connect_walk([a, b])


func path(actor: CharacterBody3D, start: Vector3, end: Vector3) -> PackedVector3Array:
	if link_landings:
		_link_walks(actor)
	var a := _anchor(actor, start)
	var b := _anchor(actor, end)
	if a == -1 or b == -1:
		return PackedVector3Array()
	return _graph.get_point_path(a, b)


## An observation along an incline suggests the other end. A sighting
## through the space underneath the suspended stair must not count.
func landing(start: Vector3, seen: Vector3) -> Vector3:
	for i in range(0, _flights.size(), 2):
		var a := _flights[i]
		var b := _flights[i+1]
		var nearest := Geometry3D.get_closest_point_to_segment(seen, a, b)
		if absf(nearest.y - seen.y) <= 0.6 and nearest.distance_to(seen) < 3.8:
			if absf(a.y - start.y) < 0.4 and seen.y > a.y + 0.65:
				return b
			if absf(b.y - start.y) < 0.4 and seen.y < b.y - 0.65:
				return a
	return seen


## Gunfire can bend around a corner, within a distance budget. Validate
## each leg against current solids so a shut passage stops a report.
func audible(actor: CharacterBody3D, start: Vector3, source: Vector3, radius: float) -> PackedVector3Array:
	if start.distance_to(source) > radius:
		return PackedVector3Array()
	if clear(actor, start, source):
		return PackedVector3Array([source])
	var via := path(actor, start, source)
	if via.is_empty():
		# A short turn between two open streets needs no authored waypoint.
		# Check both legs at the instant of the shot, including doors and crates.
		if absf(source.x - start.x) + absf(source.z - start.z) <= radius:
			for corner: Vector3 in [Vector3(start.x, start.y, source.z), Vector3(source.x, start.y, start.z)]:
				if clear(actor, start, corner) and clear(actor, corner, source) and _floor(actor, corner):
					return PackedVector3Array([corner, source])
		return via
	via.append(source)
	for point in via:
		radius -= start.distance_to(point)
		if radius < 0.0 or not clear(actor, start, point):
			return PackedVector3Array()
		start = point
	return via
