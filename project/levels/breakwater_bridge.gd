@tool
extends Node3D
## Two ten-metre bascules. The exit clock drives both leaves, their physical
## surfaces, the falls and the weights. The local X axis crosses the water.
const SECONDS := 2.40
const RAISED := 1.24
const AXLE := Vector3(0, 12.0, 0)
const PIN := Vector3(8.65, 0.21, 0)
const RADIUS := 1.04
const TEAL := Color("177471")
const IRON := Color("203842")
const OAK := Color("99502c")
const BRASS := Color("e49931")
const LIGHT := Color("ffdb88")
const STONE := Color("e1be94")
const CORAL := Color("ba492a")

var open_amount := 0.0
var _time := 0.0
var _leaves: Array[StaticBody3D] = []
var _wheels: Array[Node3D] = []
var _weights: Array[Node3D] = []
var _lines: Array[Node3D] = []
var _wound := 0.0
var _tool := SurfaceTool.new()
var _cube := BoxMesh.new().get_mesh_arrays()
var _paint := StandardMaterial3D.new()
@onready var _stops := StaticBody3D.new()
@onready var _jump_stops := StaticBody3D.new()
@onready var _road := StaticBody3D.new()


func _ready() -> void:
	_paint.vertex_color_use_as_albedo = true
	_paint.vertex_color_is_srgb = true
	_paint.roughness = 0.92
	_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	_tool.set_smooth_group(-1)
	var deck := _deck()
	var tower := _tower()
	var wheel := _wheel()
	for i in 6:
		_box(Vector3(0, i * 0.21 - 0.52, 0), Vector3(0.88, 0.2, 0.34),
				BRASS if i % 3 == 0 else TEAL)
	var weight := _bake()
	_box(Vector3.ZERO, Vector3(0.105, 1, 0.105), IRON)
	var rope := _bake()

	_road.collision_layer = 0
	var masonry := StaticBody3D.new()
	var limits := StaticBody3D.new()
	limits.collision_layer = 32
	_jump_stops.collision_layer = 32
	for body in [_stops, limits, _jump_stops, _road, masonry]:
		body.collision_mask = 0
		add_child(body)
	_solid(_road, Vector3(0, -0.24, 0), Vector3(20, 0.48, 12))
	for end in [-1, 1]:
		var pier := Node3D.new()
		pier.position.x = end * 10
		pier.rotation.y = PI if end == 1 else 0.0
		add_child(pier)
		var leaf := StaticBody3D.new()
		leaf.collision_mask = 0
		pier.add_child(leaf)
		_place(leaf, deck)
		_solid(leaf, Vector3(5, -0.24, 0), Vector3(10, 0.48, 12))
		_leaves.append(leaf)
		# The sea edges always stop jumps. Close the shores separately
		# until the moving boards have settled on the level road.
		_solid(limits, Vector3(0, 17, end * 6), Vector3(20.3, 36, 0.2))
		_solid(_road, Vector3(0, 0.57, end * 6), Vector3(20, 1.14, 0.22))
		_solid(_stops, Vector3(end * 10, 0.62, 0), Vector3(0.24, 1.24, 12.2))
		_solid(_jump_stops, Vector3(end * 10, 17, 0), Vector3(0.24, 36, 12.2))
		for s in [-1, 1]:
			var hoist := Node3D.new()
			hoist.position.z = 6.32 * s
			pier.add_child(hoist)
			_place(hoist, tower).position.z = s * 1.44
			var pulley := _place(hoist, wheel)
			pulley.position = AXLE
			_wheels.append(pulley)
			_weights.append(_place(hoist, weight))
			_lines.append(_place(hoist, rope))
			_lines.append(_place(hoist, rope))
			_solid(masonry, pier.position + Vector3(0, 5.3, 7.76 * s), Vector3(2.6, 14, 2.2))
	var start := PIN.rotated(Vector3.BACK, RAISED)
	_wound = _length(start, _tangent(start))
	advance(0.0)


func _solid(body: StaticBody3D, at: Vector3, size: Vector3) -> void:
	var box := BoxShape3D.new()
	box.size = size
	var shape := CollisionShape3D.new()
	shape.position = at
	shape.shape = box
	body.add_child(shape)


func advance(delta: float) -> void:
	if open_amount == 1.0:
		return
	_time = minf(SECONDS, _time + delta)
	open_amount = smoothstep(0.0, SECONDS, _time)
	var angle := RAISED * (1.0 - open_amount)
	var pin := PIN.rotated(Vector3.BACK, angle)
	var tangent := _tangent(pin)
	# Count the changing wrap over the pulley as well as the straight run.
	var paid := _length(pin, tangent) - _wound
	for leaf in _leaves:
		leaf.rotation.z = angle
	for i in _wheels.size():
		_wheels[i].rotation.z = -paid / RADIUS
		_weights[i].position = Vector3(-RADIUS, 0.45 + paid, 0)
		_rope(_lines[i * 2], pin, tangent)
		_rope(_lines[i * 2 + 1], AXLE + Vector3.LEFT * RADIUS, _weights[i].position)
	if open_amount == 1.0:
		_road.collision_layer = 1
		_stops.collision_layer = 0
		_jump_stops.collision_layer = 0
		for leaf in _leaves:
			leaf.collision_layer = 0


func _tangent(pin: Vector3) -> Vector3:
	var d := pin - AXLE
	var angle := atan2(d.y, d.x) + acos(RADIUS / d.length())
	return AXLE + Vector3(cos(angle), sin(angle), 0) * RADIUS


func _length(pin: Vector3, tangent: Vector3) -> float:
	var d := tangent - AXLE
	return pin.distance_to(tangent) + RADIUS * (PI - atan2(d.y, d.x))


func _rope(line: Node3D, a: Vector3, b: Vector3) -> void:
	line.position = (a + b) / 2
	line.rotation.z = atan2(a.x - b.x, b.y - a.y)
	line.scale.y = a.distance_to(b)


# Bake repeated fittings once and instance one mesh per moving assembly.
func _place(parent: Node3D, mesh: ArrayMesh) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	parent.add_child(part)
	return part


func _box(at: Vector3, size: Vector3, color: Color, axis := Basis.IDENTITY) -> void:
	_stamp(_cube, at, axis.scaled_local(size), color)


func _drum(y: float, base: float, top: float, h: float, color: Color) -> void:
	var cylinder := CylinderMesh.new()
	cylinder.radial_segments = 12
	cylinder.rings = 0
	cylinder.bottom_radius = base
	cylinder.top_radius = top
	cylinder.height = h
	_stamp(cylinder.get_mesh_arrays(), Vector3.UP * y, Basis.IDENTITY, color)


func _stamp(arrays: Array, at: Vector3, frame: Basis, color: Color) -> void:
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	_tool.set_color(color)
	for i in arrays[Mesh.ARRAY_INDEX]:
		_tool.add_vertex(at + frame * vertices[i])


func _bake() -> ArrayMesh:
	_tool.set_material(_paint)
	_tool.generate_normals()
	_tool.index()
	var result := _tool.commit()
	_tool.clear()
	_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	_tool.set_smooth_group(-1)
	return result


func _deck() -> ArrayMesh:
	_box(Vector3(5, -0.31, 0), Vector3(10, 0.34, 12), IRON)
	for j in 25:
		var x := 0.2 + 0.4 * j
		_box(Vector3(x, -0.08, 0), Vector3(0.387, 0.16, 11.96), OAK.lightened((j * 3 % 7) * 0.025))
		for s in [-1, 1]:
			_box(Vector3(x, 0.012, s * 5.32), Vector3(0.09, 0.024, 0.09), LIGHT)
	for s in [-1, 1]:
		for z in [3.95, 4.36]:
			_box(Vector3(5, 0.012, s * z), Vector3(10, 0.024, 0.068), BRASS)
		_box(Vector3(5, 0.011, s * 4.16), Vector3(10, 0.022, 0.3), TEAL)
		for j in 12:
			_box(Vector3(0.42 + j * 0.83, 0.03, s * 4.16), Vector3(0.13, 0.027, 0.13),
					LIGHT, Basis(Vector3.UP, PI/4))
		for h in [0.19, 1.04, 1.18]:
			_box(Vector3(5, h, s * 5.92), Vector3(10, 0.14, 0.24), BRASS if h > 1.1 else TEAL)
		for j in 6:
			_box(Vector3(0.18 + j * 1.92, 0.51, s * 5.92), Vector3(0.23, 1.34, 0.26), IRON)
			if j < 5:
				_box(Vector3(1.14 + j * 1.92, 0.6, s * 5.92), Vector3(1.96, 0.14, 0.19),
						OAK, Basis(Vector3.BACK, (j % 2 - 0.5) * 0.82))
		_box(PIN + Vector3.BACK * (s * 6.03), Vector3(0.4, 0.48, 0.79), BRASS)
		_box(Vector3(5, -0.49, s * 4.23), Vector3(10, 0.42, 0.56), TEAL)
		_box(Vector3(5, -0.53 + 0.02 * s, 0), Vector3(12.55, 0.22, 0.32), OAK,
				Basis(Vector3.UP, s * 0.69))
		_box(Vector3(5 + s * 4.8, -0.54, 0), Vector3(0.32, 0.24, 11.99), BRASS)
	# A bronze compass rose inlaid in both leaves.
	var hub := Vector3(5, 0.024, 0)
	for i in 48:
		var frame := Basis(Vector3.UP, TAU * i / 48)
		_box(hub + frame.z * 2.34, Vector3(0.31, 0.018, 0.11), BRASS, frame)
		if i % 3 == 0:
			var length := 1.34 if i % 6 else 2.13
			_box(hub + frame.z * (length + 0.34) / 2, Vector3(0.18, 0.02, length - 0.34),
					TEAL if i % 6 else LIGHT, frame)
	_box(hub, Vector3(0.91, 0.036, 0.91), BRASS, Basis(Vector3.UP, PI/4))
	_box(hub, Vector3(0.55, 0.048, 0.55), IRON, Basis(Vector3.UP, PI/4))
	_box(hub, Vector3(0.23, 0.058, 0.23), LIGHT, Basis(Vector3.UP, PI/4))
	return _bake()


func _tower() -> ArrayMesh:
	_drum(4.5, 1.50, 1.14, 13.8, STONE)
	for y in [0.48, 1.28, 8.90, 10.1]:
		_drum(y, 1.48, 1.48, 0.57, IRON)
		_drum(y + 0.34, 1.52, 1.52, 0.11, BRASS)
	for j in 8:
		var side := Basis(Vector3.UP, PI * j / 4)
		_box(side.z * 1.31 + Vector3.UP * 5.07, Vector3(0.54, 6.79, 0.31), TEAL, side)
		for i in 5:
			_box(side.z * 1.49 + Vector3.UP * (2.64 + 1.24*i), Vector3(0.27, 0.27, 0.08),
					LIGHT, side * Basis(Vector3.BACK, PI/4))
	_drum(11.9, 1.22, 1.22, 1.9, CORAL)
	_drum(13.13, 1.37, 1.74, 0.65, IRON)
	_drum(13.54, 1.78, 1.78, 0.2, BRASS)
	_drum(14.58, 0.95, 0.95, 2, LIGHT)
	for i in 12:
		var side := Basis(Vector3.UP, PI * i / 6)
		_box(side.z * 0.98 + Vector3.UP * 14.54, Vector3(0.11, 1.9, 0.16), IRON, side)
	_drum(15.6, 1.36, 1.36, 0.3, CORAL)
	_drum(16.7, 1.52, 0.14, 2.02, TEAL)
	_drum(17.91, 0.25, 0.07, 0.73, BRASS)
	return _bake()


func _wheel() -> ArrayMesh:
	for j in 24:
		var arm := Basis(Vector3.BACK, TAU * j / 24)
		_box(arm.y * 0.96, Vector3(0.27, 0.24, 0.34), IRON, arm)
		_box(arm.y * 0.92, Vector3(0.24, 0.17, 0.41), BRASS, arm)
		if j % 3 == 0:
			_box(arm.y * 0.46, Vector3(0.11, 0.90, 0.33), LIGHT, arm)
	_box(Vector3.ZERO, Vector3(0.53, 0.53, 0.75), TEAL, Basis(Vector3.BACK, PI/4))
	_box(Vector3.ZERO, Vector3(0.29, 0.29, 0.84), BRASS)
	return _bake()
