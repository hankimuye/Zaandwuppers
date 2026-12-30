@tool
extends Node3D
## Scenery only. Moulds sit below sight lines in the four fenced cuts.
## The hearths and crane towers stand outside the sea rails.
const IRON := Color("1e3240")
const REEF := Color("167570")
const DARK := Color("3b2020")
const SOOT := Color("281d20")
const GILT := Color("f6ae45")
const COPPER := Color("ba6429")
const BRICK := Color("b44826")
const LIME := Color("ffd692")
const HOT := Color("ff6900")
const CROSS := Basis(Vector3(0, 1, 0), Vector3(-1, 0, 0), Vector3(0, 0, 1))
var _blocks := []
var _rings := []
var _flow := []
var _wells := []
var _frame := Transform3D.IDENTITY


func _ready() -> void:
	_bed(-18.5, -34, -2, 2)
	_bed(-18.5, 10, 34, 1)
	_bed(18.5, -34, -16, 1)
	_bed(18.5, -4, 34, 2)
	for side in [-1, 1]:
		var deck := 6 if side == 1 else 0
		_frame = Transform3D(Basis(Vector3.UP, PI if side == 1 else 0),
				Vector3(side * 61, deck, 16 if side == 1 else -13))
		_crane()
		_frame.origin.z = 2 if side == 1 else -1
		_furnace(24)
		_frame.origin.z = -23 if side == 1 else 22
		_furnace(17)
	_batch(_blocks, BoxMesh.new())
	_batch(_rings, _cylinder())
	_batch(_flow, BoxMesh.new(), true)
	_batch(_wells, _cylinder(), true)


func _cylinder() -> CylinderMesh:
	var mesh := CylinderMesh.new()
	mesh.height = 1.0
	mesh.radial_segments = 24
	mesh.rings = 0
	return mesh


func _batch(parts: Array, mesh: PrimitiveMesh, liquid := false) -> void:
	if liquid:
		var flow := ShaderMaterial.new()
		flow.shader = preload("res://levels/foundry_furnaces.gdshader")
		mesh.material = flow
	else:
		var paint := StandardMaterial3D.new()
		paint.vertex_color_use_as_albedo = true
		paint.roughness = 0.79
		mesh.material = paint
	var data := MultiMesh.new()
	data.mesh = mesh
	data.transform_format = MultiMesh.TRANSFORM_3D
	data.use_colors = true
	data.instance_count = parts.size()
	for i in parts.size():
		data.set_instance_transform(i, parts[i][0])
		data.set_instance_color(i, parts[i][1])
	var view := MultiMeshInstance3D.new()
	view.multimesh = data
	if liquid:
		view.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(view)
	parts.clear()


func _box(at: Vector3, size: Vector3, paint: Color, axis := Basis.IDENTITY) -> void:
	var target := _flow if paint == HOT else _blocks
	target.append([_frame * Transform3D(axis.scaled_local(size), at), paint])


func _drum(at: Vector3, width: float, height: float, paint: Color, axis := Basis.IDENTITY) -> void:
	var target := _wells if paint == HOT else _rings
	var size := Vector3(width, height, width)
	target.append([_frame * Transform3D(axis.scaled_local(size), at), paint])


func _beam(a: Vector3, b: Vector3, width: float, paint: Color) -> void:
	var basis := Basis.looking_at(b - a, Vector3.BACK)
	_box((a + b) / 2, Vector3(width, width, a.distance_to(b)), paint, basis)


# The bronze enters from a low spillway and fills the annulus around
# the stepped core. Empty space between the wells shows the sea below.
func _bed(x: float, near_z: float, far_z: float, count: int) -> void:
	var span := (far_z - near_z) / count
	for i in count:
		var z := near_z + (i + 0.5) * span
		_frame = Transform3D(Basis(Vector3.UP, PI if i else 0), Vector3(x, 0, z))
		var radius := minf(6.7, span * 0.404)
		var d := radius * 2.0
		for row in [[-1.16, 1.04, 1.53, DARK], [-0.43, 1.05, 0.29, COPPER],
				[-0.11, 1.0, 0.44, IRON], [0.12, 0.96, 0.17, GILT],
				[0.22, 0.92, 0.23, SOOT], [0.33, 0.87, 0.13, HOT],
				[0.42, 0.59, 0.15, DARK], [0.51, 0.54, 0.13, COPPER],
				[0.61, 0.50, 0.16, REEF], [0.71, 0.45, 0.08, GILT],
				[0.83, 0.34, 0.22, IRON], [0.96, 0.30, 0.10, COPPER],
				[1.02, 0.26, 0.06, HOT], [1.11, 0.15, 0.15, IRON]]:
			_drum(Vector3.UP * row[0], row[1] * d, row[2], row[3])
		for j in 24:
			var axis := Basis(Vector3.UP, TAU * j / 24)
			var at := axis.z * radius * 0.98
			_box(at - Vector3.UP * 0.09, Vector3(0.52, 1.17, 0.78), IRON, axis)
			_box(at + Vector3.UP * 0.51, Vector3(0.28, 0.09, 0.28), GILT, axis)
			_box(axis.z * radius * 0.39 + Vector3.UP * 0.46,
					Vector3(0.31, 0.4, radius * 0.15), COPPER, axis)
		# Two opposed chutes sit on masonry and drain towards the centre.
		for s in [-1, 1]:
			var end := radius * 0.75
			var mid := (end + 8.67) * 0.5
			_box(Vector3(7.5*s, -0.6, 0), Vector3(2.69, 2.2, 3.64), BRICK)
			_box(Vector3(7.5*s, -0.07, 0), Vector3(2.81, 0.25, 3.91), COPPER)
			_box(Vector3(8.44*s, 0.93, 0), Vector3(0.44, 0.46, 2.45), IRON)
			_box(Vector3(8.18*s, 0.83, 0), Vector3(0.25, 0.21, 1.28), HOT)
			_box(Vector3(7.5*s, 0.54, 0), Vector3(2.79, 0.20, 3.75), IRON)
			_box(Vector3(mid*s, 0.69, 0), Vector3(8.67-end, 0.18, 1.33), HOT)
			_box(Vector3(end*s, 0.39, 0), Vector3(0.21, 0.76, 1.30), HOT)
			for edge in [-0.83, 0.83]:
				_box(Vector3(mid*s, 0.64, edge), Vector3(8.80-end, 0.74, 0.31), IRON)
				_box(Vector3(mid*s, 1.04, edge), Vector3(8.88-end, 0.10, 0.34), COPPER)


# The local +X face looks inwards from either shore. Two bank heights
# share the same design with the foundation buried to the waterline.
func _furnace(height: int) -> void:
	_box(Vector3(0, -0.5, 0), Vector3(7.5, 17.0, 13.8), DARK)
	for row in 11:
		for col in 8:
			var z := (col - 3.5) * 1.68 + (row % 2 - 0.5) * 0.84
			var tint := BRICK.lightened((row + 3 * col) % 5 * 0.032)
			_box(Vector3(3.71, 0.34 + 0.72*row, z), Vector3(0.35, 0.68, 1.64), tint)
	for y in [-0.25, 6.38, 8.11]:
		_box(Vector3.UP * y, Vector3(8.08, 0.41, 14.56), IRON)
		_box(Vector3.UP * (y+0.29), Vector3(8.21, 0.14, 14.67), COPPER)
	for s in [-1, 1]:
		var mouth := Vector3(4.05, 2.9, s*3.4)
		_box(mouth - Vector3.UP*1.35, Vector3(0.51, 2.91, 4.65), SOOT)
		_drum(mouth, 4.65, 0.49, SOOT, CROSS)
		_box(mouth + Vector3(0.27,-1.34,0), Vector3(0.08, 2.94, 4.05), HOT)
		_drum(mouth + Vector3.RIGHT*0.25, 4.04, 0.10, HOT, CROSS)
		for j in range(-5, 6):
			var axis := Basis(Vector3.RIGHT, PI*j/11)
			var color := LIME if j % 3 == 0 else COPPER
			_box(mouth + 2.65*axis.y, Vector3(0.79, 0.94, 0.69), color, axis)
		for j in range(-3, 4):
			var h := 4.75 - j*j*0.091
			_box(mouth + Vector3(0.41, 0.5*h-2.90, 0.54*j), Vector3(0.18, h, 0.20), IRON)
		_box(mouth + Vector3(0.52, -0.27, 0), Vector3(0.25, 0.29, 4.36), IRON)
		_box(mouth + Vector3(0.09, 4.35, 0), Vector3(0.2, 0.64, 5.34), SOOT)
		for j in range(-5, 6):
			_box(mouth + Vector3(0.20, 4.35, j*0.46), Vector3(0.08, 0.41, 0.21), HOT)
		# Stepped jambs frame the grating. Return the masonry around both ends.
		for j in [-1, 1]:
			var edge := mouth + Vector3(0, -1.44, 2.64*j)
			_box(edge, Vector3(0.79, 2.96, 0.87), COPPER)
			for offset in [-1.40, 0.99]:
				_box(edge + Vector3.UP*offset, Vector3(0.92, 0.29, 1.08), IRON)
		for j in 3:
			var end := Vector3(-2.87 + j * 2.81, 3.13, s * 6.96)
			_box(end, Vector3(2.02, 6.20, 0.17), BRICK)
			_box(end, Vector3(0.74, 6.20, 0.31), COPPER)
	var stack := Vector3.UP * 8.45
	_drum(stack + Vector3.UP*0.9, 7.72, 1.82, REEF)
	_drum(stack + Vector3.UP*1.85, 7.99, 0.24, GILT)
	for i in 5:
		var length := (height - 10.4) / 5.0
		var base := Vector3.UP * (10.4 + i * length)
		var width := 6.1 - i * 0.48
		_drum(base + Vector3.UP*length*0.5, width, length, BRICK)
		_drum(base, width + 0.53, 0.39, IRON)
		_drum(base + Vector3.UP*0.26, width + 0.37, 0.13, COPPER)
	for i in 12:
		var frame := Basis(Vector3.UP, TAU * i / 12)
		var pin := Vector3.UP * 9.32 + frame.z * 3.85
		_box(pin, Vector3(0.43, 1.98, 0.26), IRON, frame)
		_box(pin + frame.z * 0.16, Vector3(0.17, 1.08, 0.16), GILT, frame)
	var cap := Vector3.UP * height
	_drum(cap, 5.02, 0.84, REEF)
	_drum(cap + Vector3.UP*0.63, 5.45, 0.73, IRON)
	_drum(cap + Vector3.UP*1.01, 5.65, 0.16, GILT)
	_drum(cap + Vector3.UP*1.12, 4.94, 0.10, SOOT)


func _crane() -> void:
	_drum(Vector3.UP * 5, 5.76, 27, REEF)
	for y in [0, 2.3, 11.6, 17.5, 20.9]:
		_drum(Vector3.UP * y, 6.67, 0.72, IRON)
		_drum(Vector3.UP * (y+0.49), 6.54, 0.19, GILT)
	_drum(Vector3.UP * 19, 5.4, 4.3, COPPER)
	_drum(Vector3.UP * 25, 1.75, 12, IRON)
	var head := Vector3.UP * 30.5
	_drum(head, 2.81, 0.61, GILT)
	for s in [-1, 1]:
		var base := Vector3(0, 20, s * 1.54)
		_beam(head, base + Vector3(42,0,0), 0.18, IRON)
		_beam(head, base + Vector3(22,0,0), 0.16, COPPER)
		_beam(head, base - Vector3(9,0,0), 0.23, IRON)
		for h in [-1.4, 1.4]:
			_box(base + Vector3(17, h, 0), Vector3(54, 0.48, 0.51), IRON)
		for i in 16:
			var a := base + Vector3(-10 + 3.35*i, -1.37 if i%2 else 1.37, 0)
			var b := base + Vector3(-10 + 3.35*(i+1), 1.37 if i%2 else -1.37, 0)
			_beam(a, b, 0.37, COPPER)
			_box(a, Vector3(0.62, 0.62, 0.62), GILT)
	for x in [-9.0, 42.5]:
		_box(Vector3(x, 20, 0), Vector3(2.3, 3.4, 4.1), REEF)
		_box(Vector3(x, 18.33, 0), Vector3(2.48, 0.31, 4.35), GILT)
	_box(Vector3(-9, 16.4, 0), Vector3(3.7, 3.5, 4.3), IRON)
	# Band the suspended ladle and hang it from its two side trunnions.
	var bowl := Vector3(42.5, 15, 0)
	for ring in [[-1.30, 3.4, 0.39, IRON], [-0.87, 4.01, 0.55, COPPER],
			[-0.16, 4.57, 1.14, REEF], [0.58, 4.82, 0.36, IRON],
			[0.91, 5.02, 0.32, GILT], [1.08, 4.58, 0.13, HOT]]:
		_drum(bowl + Vector3.UP*ring[0], ring[1], ring[2], ring[3])
	for i in 16:
		var frame := Basis(Vector3.UP, TAU * i / 16)
		_box(bowl + frame.z * 2.28, Vector3(0.28, 1.39, 0.19), IRON, frame)
		_box(bowl + frame.z * 2.44, Vector3(0.19, 0.19, 0.16), GILT, frame)
	_drum(bowl + Vector3.DOWN * 1.51, 2.71, 0.17, GILT)
	_drum(bowl + Vector3.DOWN * 1.63, 2.20, 0.17, IRON)
	for s in [-1, 1]:
		_beam(bowl + Vector3(0, 0, 2.63*s), bowl + Vector3(0, 4, 1.85*s), 0.24, IRON)
		var axle := Basis(Vector3.RIGHT, PI/2)
		_drum(bowl + Vector3(0, 0, 2.42*s), 1.14, 0.65, COPPER, axle)
		_drum(bowl + Vector3(0, 0, 2.78*s), 0.71, 0.14, GILT, axle)
