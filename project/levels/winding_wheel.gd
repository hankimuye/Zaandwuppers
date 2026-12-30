@tool
extends RefCounted
## A twin-flanged winding drum on two trestles. The headframe occupies the
## same 20 x 8 m footprint at every height. All dimensions below are metres.
const AXLE := Vector3(0, 22, 0)
const RADIUS := 8.36
const TEAL := Color("15818a")
const DEEP := Color("143b45")
const COPPER := Color("bc5526")
const BRASS := Color("ec9e48")
const EDGE := Color("ffce79")
const PINE := Color("563828")
const IRON := Color("252e34")
const ROPE := Color("875333")
const CHALK := Color("efe6c8")
var _box := BoxMesh.new().get_mesh_arrays()
var _surface := SurfaceTool.new()
var _enamel := StandardMaterial3D.new()
var _shell := PackedVector3Array()


# Use the same clock as the exit gate. The rope travels one drum radius per
# radian, so the two loads exchange height without slipping or stretching.
class Drive extends Node3D:
	var wheel: MeshInstance3D
	var loads: Array[MeshInstance3D] = []
	var cables: Array[MeshInstance3D] = []
	var time := 0.0

	func advance(delta: float) -> void:
		time += delta
		var travel := 2.45 * cos(time * 0.64)
		wheel.rotation.z = (travel - 2.45) / RADIUS
		for i in 2:
			var top := 11.1 + (2 * i - 1) * travel
			loads[i].position.y = top
			var length := AXLE.y - top - 2.2
			cables[i].position.y = AXLE.y - length / 2.0
			cables[i].scale.y = length


func build(host: Node3D) -> void:
	_foundation(host)
	_trestles(host)
	var drive := Drive.new()
	drive.name = &"Hoist"
	host.add_child(drive)
	_enamel.vertex_color_use_as_albedo = true
	_enamel.vertex_color_is_srgb = true
	_enamel.roughness = 0.47
	_begin()
	for side in [-1, 1]:
		_flange(side)
	# Staves between the flanges carry a pair of steel ropes.
	_band(8.13, 8.29, 0, 4.4, ROPE, true)
	# The drum and rims occupy the same space at any angle. Leave the
	# openings between spokes clear rather than filling the whole wheel.
	var shell := ConcavePolygonShape3D.new()
	shell.set_faces(_shell)
	host._collision(AXLE, shell)
	for z in [-0.73, 0.73]:
		_band(8.29, 8.42, z, 0.16, IRON)
	_disk(0.0, 1.24, 6.8, IRON)
	drive.wheel = _finish(drive, AXLE)
	for s in [-1, 1]:
		_begin()
		for z in [-0.73, 0.73]:
			_beam(Vector3(0, 0, z), Vector3(0.15, 1, 0.15), IRON)
		var offset := Vector3(s * RADIUS, 0, 0)
		drive.cables.append(_finish(drive, offset))
		_begin()
		_skip(s == -1)
		drive.loads.append(_finish(drive, offset))
	drive.advance(0.0)
	host.get_node("ExitGate").unlocked_tick.connect(drive.advance)


func _foundation(host: Node3D) -> void:
	var base: MeshInstance3D = host._block(Vector3(0, 3, 0), Vector3(20, 6, 8), DEEP, true)
	# Inset the panels within the solid plinth so trim stays flush with cover.
	base.scale = Vector3(0.98, 1, 0.94)
	for y in [0.24, 5.76]:
		host._slat(Vector3.UP * y, Vector3(20, 0.46, 8), IRON)
		host._slat(Vector3.UP * (0.54 if y < 1.0 else 5.46), Vector3(19.95, 0.12, 7.98), BRASS)
	for x in [-9.55, -4.15, 4.15, 9.55]:
		host._slat(Vector3(x, 3, 0), Vector3(0.62, 5.3, 7.88), TEAL)
		for y in [1.01, 4.99]:
			host._slat(Vector3(x, y, 0), Vector3(0.32, 0.32, 7.97), BRASS, PI / 4)
	for s in [-1, 1]:
		# Sloping louvres admitting air to the winch house.
		for x in [-6.85, 6.85]:
			var vent := Vector3(x, 3, s * 3.79)
			host._slat(vent, Vector3(3.84, 3.87, 0.09), IRON)
			for i in range(-4, 5):
				host._slat(vent + Vector3(0, 0.394 * i, s * 0.08),
						Vector3(3.64, 0.28, 0.11), COPPER, 0, -s * 0.39)
			for edge in [-1, 1]:
				host._slat(vent + Vector3(1.84 * edge, 0, s * 0.094), Vector3(0.12, 3.9, 0.1), BRASS)
		host._slat(Vector3(0, 3, s * 3.82), Vector3(7.7, 0.32, 0.11), TEAL, 0.55 * s)
		host._slat(Vector3(0, 3, s * 3.89), Vector3(2.82, 2.82, 0.08), COPPER, PI / 4)
		host._slat(Vector3(0, 3, s * 3.95), Vector3(2.36, 2.36, 0.05), BRASS, PI / 4)
		for i in range(-3, 4):
			host._slat(Vector3(s * 9.86, 3, i), Vector3(0.13, 4.6, 0.76), TEAL)
		for y in [1.04, 4.96]:
			host._slat(Vector3(s * 9.94, y, 0), Vector3(0.1, 0.27, 7.64), COPPER)


func _trestles(host: Node3D) -> void:
	for s in [-1, 1]:
		# Keep each bearing outside the turning rim.
		var z: float = 3.48 * s
		for x in [-5.35, 5.35]:
			var foot := Vector3(x, 6, z)
			var rod := Vector3(-x, AXLE.y - 6, 0) * 0.928
			var roll := atan2(x, rod.y)
			var size := Vector3(1.01, rod.length(), 0.64)
			host._slat(foot + rod/2, size, PINE, roll)
			var shape := BoxShape3D.new()
			shape.size = size
			var brace := CollisionShape3D.new()
			brace.position = foot + rod/2
			brace.rotation.z = roll
			brace.shape = shape
			host.add_child(brace)
			for t in [0.04, 0.31, 0.57, 0.84]:
				host._slat(foot + rod * t, Vector3(1.14, 0.64, 0.74), TEAL, roll)
				host._slat(foot + rod * t, Vector3(1.17, 0.13, 0.78), BRASS, roll)
			host._slat(foot + Vector3.UP * 0.36, Vector3(1.76, 0.72, 1.0), IRON)
			var lamp := Vector3(x * 1.28, 7.23, s * 3.25)
			host._ring(lamp, 0.57, 2.46, IRON)
			host._block(lamp + Vector3.UP * 1.1, Vector3(0.81, 1.24, 0.81), Color("fff1a7"))
			for y in [0.52, 1.7]:
				host._ring(lamp + Vector3.UP * y, 1.19, 0.21, BRASS)
			host._ring(lamp + Vector3.UP * 1.89, 0.59, 0.21, DEEP)
		for i in 3:
			var y := 10.96 + 4.24 * i
			host._slat(Vector3(0, y, z), Vector3(8.12 - 2.77 * i, 0.71, 0.62), PINE)
			host._slat(Vector3(0, y, z), Vector3(7.9 - 2.77 * i, 0.19, 0.658), COPPER)
		for angle in [-0.48, 0.48]:
			host._slat(Vector3(0, 8.46, z + angle * 0.33), Vector3(9.8, 0.44, 0.29), PINE, angle)
		host._slat(Vector3(0, 20.86, z), Vector3(2.46, 1.17, 0.58), TEAL)
		host._slat(Vector3(0, 20.55, z), Vector3(2.68, 0.2, 0.74), BRASS)


# The wheel is a single mesh. Turn the stepped annular mouldings around
# the axle and stamp spokes, gussets and bolt heads onto both faces.
func _flange(s: int) -> void:
	var z := s * 2.44
	_band(7.32, 8.61, z, 0.79, DEEP, true)
	_band(7.44, 8.5, z + s * 0.42, 0.16, TEAL)
	_band(8.36, 8.65, z + s * 0.49, 0.21, COPPER)
	_band(8.46, 8.58, z + s * 0.6, 0.06, EDGE)
	_band(7.29, 7.53, z + s * 0.45, 0.16, BRASS)
	_band(4.85, 5.16, z + s * 0.11, 0.18, COPPER)
	_band(4.95, 5.09, z + s * 0.24, 0.09, EDGE)
	for i in 64:
		var angle := TAU * i / 64
		_beam(Vector3(0, 8.81, z), Vector3(0.52, 0.57, 0.7), COPPER, angle)
		_beam(Vector3(0, 9.04, z), Vector3(0.5, 0.12, 0.73), BRASS, angle)
		_beam(Vector3(0, 7.94, z + s * 0.54), Vector3(0.19, 0.19, 0.15), EDGE, angle, PI/4)
	for i in 12:
		var a := TAU * i / 12
		_beam(Vector3(0, 4.45, z), Vector3(0.54, 6.02, 0.56), DEEP, a)
		_beam(Vector3(0, 4.68, z + s * 0.28), Vector3(0.27, 5.78, 0.21), TEAL, a)
		_beam(Vector3(0, 5.07, z + s * 0.39), Vector3(0.079, 4.34, 0.064), BRASS, a)
		for side in [-1, 1]:
			_beam(Vector3(side * 0.58, 6.64, z), Vector3(0.24, 2.28, 0.36), TEAL, a, -side * 0.51)
		_beam(Vector3(0, 5.02, z + s * 0.43), Vector3(0.45, 0.45, 0.12), BRASS, a, PI/4)
		_beam(Vector3(0, 1.48, z + s * 0.74), Vector3(0.28, 0.28, 0.2), EDGE, a, PI/4)
	for row in [[0, 2.15, 0.95, COPPER], [0.49, 2.05, 0.19, BRASS], [0.62, 1.89, 0.15, DEEP],
			[0.75, 1.14, 0.23, TEAL], [0.96, 0.89, 0.3, BRASS], [1.18, 0.64, 0.19, COPPER]]:
		_disk(z + s * row[0], row[1], row[2], row[3])


func _skip(loaded: bool) -> void:
	_beam(Vector3.ZERO, Vector3(2.67, 1.84, 2.4), TEAL if loaded else IRON)
	for y in [-0.89, 0.82]:
		_beam(Vector3.UP * y, Vector3(2.85, 0.24, 2.58), BRASS)
	for x in [-1.12, 1.12]:
		_beam(Vector3.RIGHT * x, Vector3(0.19, 1.89, 2.53), COPPER)
		for z in [-0.73, 0.73]:
			_beam(Vector3(x/2, 1.5, z), Vector3(0.13, 1.88, 0.14), IRON, 0, signf(x) * 0.69)
	if loaded:
		for i in 6:
			_beam(Vector3((i % 3 - 1) * 0.77, 1.0, 0.54 * cos(i * PI)),
					Vector3(0.91, 0.69, 0.93), CHALK, 0, i * 0.78)
	else:
		for y in [-0.5, 0, 0.5]:
			_beam(Vector3.UP * y, Vector3(2.69, 0.28, 2.48), DEEP)


func _begin() -> void:
	_surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	_surface.set_smooth_group(-1)
	_surface.set_material(_enamel)


func _finish(parent: Node3D, at: Vector3) -> MeshInstance3D:
	_surface.generate_normals()
	_surface.index()
	var part := MeshInstance3D.new()
	part.mesh = _surface.commit()
	part.position = at
	parent.add_child(part)
	_surface.clear()
	return part


func _band(inner: float, outer: float, z: float, depth: float, tint: Color, solid := false) -> void:
	_surface.set_color(tint)
	var profile := [Vector3(inner, 0, z - depth/2), Vector3(outer, 0, z - depth/2),
			Vector3(outer, 0, z + depth/2), Vector3(inner, 0, z + depth/2)]
	for i in 72:
		var a := Basis(Vector3.BACK, TAU * i / 72)
		var b := Basis(Vector3.BACK, TAU * (i + 1) / 72)
		for edge in 4:
			var p: Vector3 = profile[edge]
			var q: Vector3 = profile[(edge + 1) % 4]
			for point in [a*p, a*q, b*q, a*p, b*q, b*p]:
				_surface.add_vertex(point)
				if solid:
					_shell.append(point)


func _disk(z: float, radius: float, width: float, tint: Color) -> void:
	var drum := CylinderMesh.new()
	drum.top_radius = radius
	drum.bottom_radius = radius
	drum.height = width
	drum.rings = 0
	_stamp(drum.get_mesh_arrays(), Basis(Vector3.RIGHT, PI/2), Vector3.BACK * z, tint)


func _beam(at: Vector3, size: Vector3, tint: Color, roll := 0.0, lean := 0.0) -> void:
	var frame := Basis(Vector3.BACK, roll)
	_stamp(_box, frame * Basis(Vector3.BACK, lean) * Basis.from_scale(size), frame * at, tint)


func _stamp(arrays: Array, frame: Basis, at: Vector3, tint: Color) -> void:
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	_surface.set_color(tint)
	for index in arrays[Mesh.ARRAY_INDEX]:
		_surface.add_vertex(at + frame * vertices[index])
