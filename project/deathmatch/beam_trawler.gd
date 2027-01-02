extends StaticBody3D
## A moored boomkorkotter. Local X runs aft to forward, Y up from the
## waterline. The whole boat scales uniformly so the twin derricks, bridge
## and hull keep the proportions of the supplied 41.05 × 9 m drawing.
const Shipyard := preload("trawler_mesh.gd")
const LENGTH := 41.05
# Station at the rail, half beam, sheer height, rake from the waterline.
const STATIONS := [
	Vector4(-20.525, 3.16, 3.22, -0.44), Vector4(-20.25, 3.83, 3.19, -0.37),
	Vector4(-19.33, 4.26, 3.05, -0.23), Vector4(-16, 4.46, 2.85, 0),
	Vector4(-9, 4.5, 2.64, 0), Vector4(-2, 4.5, 2.45, 0),
	Vector4(3, 4.49, 2.55, 0.13), Vector4(6, 4.47, 2.81, 0.28),
	Vector4(9, 4.38, 3.18, 0.53), Vector4(12, 4.12, 3.68, 0.86),
	Vector4(14.5, 3.69, 4.18, 1.21), Vector4(16.6, 3.04, 4.63, 1.65),
	Vector4(18.35, 2.18, 5.0, 2.08), Vector4(19.72, 1.12, 5.29, 2.38),
	Vector4(20.525, 0.065, 5.48, 2.56)]
const BRIDGE := [
	Vector4(-14.7, 2.5, -5.15, 3.0), Vector4(-14.7, 5.32, -5.15, 3.0),
	Vector4(-14.85, 5.78, -4.74, 3.36), Vector4(-15.53, 7.64, -3.76, 3.97)]
const GANTRY := Vector3(6.7, 2.55, 2.65)
const CROWN := Vector3(5.15, 15.25, 1.35)


func build(green: bool, moored: bool, length: float) -> void:
	var ratio := length / LENGTH
	var sections := []
	for s: Vector4 in STATIONS:
		# Four vertices on each side, from the keel to the cap rail.
		var water := Vector3(s.x - s.w, 0, s.y * 0.92)
		var keel := Vector3(water.x * 0.946, -2.94, s.y * 0.59)
		sections.append([keel, Vector3(water.x * 0.99, -1.78, s.y * 0.86),
				water, Vector3(s.x, s.z, s.y)])
	if moored:
		# Separate spans preserve the sag amidships and the flared bow.
		# Share the offsets with the renderer even on dedicated servers.
		for i in sections.size() - 1:
			_solid(sections[i] + sections[i+1], ratio)
		var house := []
		for row: Vector4 in BRIDGE:
			house.append(Vector3(row.x, row.y, row.w))
			house.append(Vector3(row.z, row.y, row.w))
		_solid(house, ratio)
		for side in [-1, 1]:
			var leg := []
			for end: Vector3 in [GANTRY, CROWN]:
				for dx in [-0.29, 0.29]:
					for dz in [-0.29, 0.29]:
						leg.append(Vector3(end.x + dx, end.y, (end.z + dz) * side))
			_solid(leg, ratio, false)
	if DisplayServer.get_name() != "headless":
		var ship := MeshInstance3D.new()
		ship.mesh = Shipyard.new().build(sections, BRIDGE, GANTRY, CROWN, green, moored)
		ship.scale = Vector3.ONE * ratio
		add_child(ship)


func _solid(vertices: Array, ratio: float, mirror := true) -> void:
	var points := PackedVector3Array()
	for point: Vector3 in vertices:
		points.append(point * ratio)
		if mirror:
			points.append(point * ratio * Vector3(1, 1, -1))
	var shape := ConvexPolygonShape3D.new()
	shape.points = points
	var collider := CollisionShape3D.new()
	collider.shape = shape
	add_child(collider)
