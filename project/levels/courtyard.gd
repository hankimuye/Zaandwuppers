@tool
extends StaticBody3D
## A small, mode-independent practice yard. All dimensions in metres.
@export var level_id := &"courtyard"
@export var revision := 3
const Crate := preload("res://levels/wooden_crate.gd")
const STONE := preload("res://levels/stone.gdshader")
const SAND := Color("e2ad76")
const FLOOR := Color("dbbe97")
const CREAM := Color("f3d09d")
const CLAY := Color("b76b42")
const TEAL := Color("137581")
const DEEP := Color("164353")
const GOLD := Color("ffaa2b")
const CORAL := Color("de5439")
const TIMBER := Color("884532")

var _materials := {}
var crates: Array[Crate] = []
# Neutral ground connections in local coordinates. Consecutive pairs mark the
# foot and crest of the same continuous slope used for player collision.
var stairs := PackedVector3Array()
const Gallery := preload("res://levels/buried_gallery.gd")
var lower_route: Gallery


func _lower_floor(bounds: Rect2, path: Array, hall: Rect2, style: Gallery.Style,
		thickness := 0.5, sea: ShaderMaterial = null) -> void:
	lower_route = Gallery.new(path, style)
	lower_route.lay(self, bounds, hall, thickness, sea)


func _stairway(foot: Vector3, rise: Vector3) -> void:
	stairs.append(foot)
	stairs.append(foot + rise)


func _ready() -> void:
	_walls()
	_upper_bounds()
	_gallery()
	_stairs()
	_details()


func _material(tint: Color) -> Material:
	if not _materials.has(tint):
		if tint == SAND or tint == FLOOR:
			var stone := ShaderMaterial.new()
			stone.shader = STONE
			stone.set_shader_parameter("tint", tint)
			stone.set_shader_parameter("paving", tint == FLOOR)
			_materials[tint] = stone
		else:
			var paint := StandardMaterial3D.new()
			paint.albedo_color = tint
			paint.roughness = 1.0
			_materials[tint] = paint
	return _materials[tint]


func _collision(at: Vector3, shape: Shape3D) -> void:
	var node := CollisionShape3D.new()
	node.position = at
	node.shape = shape
	add_child(node)


func _block(at: Vector3, size: Vector3, tint: Color, solid := false) -> MeshInstance3D:
	var box := BoxMesh.new()
	box.size = size
	box.material = _material(tint)
	var visual := MeshInstance3D.new()
	visual.position = at
	visual.mesh = box
	add_child(visual)
	if solid:
		var shape := BoxShape3D.new()
		shape.size = size
		_collision(at, shape)
	return visual


func _walls() -> void:
	_block(Vector3(0, -0.25, 0), Vector3(23, 0.5, 21), FLOOR, true)
	for side in [-1.0, 1.0]:
		var x: float = side * 11.4
		var z: float = side * 10.4
		_block(Vector3(x, 2.7, 0), Vector3(0.8, 5.4, 20), SAND, true)
		_block(Vector3(x, 5.36, 0), Vector3(1, 0.22, 20), CREAM)
		_block(Vector3(x, 5.05, 0), Vector3(0.85, 0.22, 20), TEAL)
		var height := 6.4 if z < 0 else 4.2
		if z < 0:
			_block(Vector3(0, height/2, z), Vector3(23.6, height, 0.8), SAND, true)
		else:
			# The gate fills the opening between these two wall sections.
			for edge in [-1, 1]:
				_block(Vector3(edge * 6.6, height/2, z), Vector3(10.4, height, 0.8), SAND, true)
			_block(Vector3(0, 3.6, z), Vector3(2.8, 1.2, 0.8), SAND, true)
			_block(Vector3(0, -0.25, 11.25), Vector3(3.6, 0.5, 1.5), FLOOR, true)
			_block(Vector3(0, 1.5, 11.95), Vector3(3.6, 3.0, 0.2), SAND, true)
			for edge in [-1, 1]:
				_block(Vector3(edge * 1.6, 1.5, 11.4), Vector3(0.4, 3.0, 1.2), SAND, true)
		_block(Vector3(0, height, z), Vector3(23.8, 0.22, 1.04), CREAM)
		_block(Vector3(0, height - 0.32, z), Vector3(23.6, 0.18, 0.86), TEAL)
		for i in range(-5, 6):
			_block(Vector3(i*2, height + 0.43, z), Vector3(1.1, 0.68, 0.78), SAND)
			if absi(i) < 5:
				_block(Vector3(x, 5.78, i*2), Vector3(0.8, 0.68, 1.1), SAND)


func _upper_bounds() -> void:
	# A jump from the gallery can clear the battlements. Leave shots and the gate clear.
	var bounds := StaticBody3D.new()
	bounds.collision_layer = 32
	bounds.collision_mask = 0
	add_child(bounds)
	for side in [-1, 1]:
		for axis: Vector3 in [Vector3.RIGHT, Vector3.BACK]:
			var box := BoxShape3D.new()
			box.size = Vector3(0.8, 9, 22) if axis.x else Vector3(24, 9, 0.8)
			var shape := CollisionShape3D.new()
			shape.shape = box
			shape.position = Vector3.UP * 7.5 + side * axis * (11.4 if axis.x else 10.4)
			bounds.add_child(shape)


func _gallery() -> void:
	# The upper L-shaped walk shares a floor with the storeroom ceiling.
	_block(Vector3(0, 2.8, -7), Vector3(22, 0.4, 6), FLOOR, true)
	_block(Vector3(9, 2.8, 0.5), Vector3(4, 0.4, 9), FLOOR, true)
	for side in [-1.0, 1.0]:
		_block(Vector3(side * 4.3, 1.3, -7), Vector3(0.4, 2.6, 6), SAND, true)
		_block(Vector3(side * 2.85, 1.3, -4.5), Vector3(2.5, 2.6, 1), SAND, true)
		_block(Vector3(side * 1.8, 1.05, -3.97), Vector3(0.4, 2.1, 0.12), CREAM)
	# A standing player fits under the lintel, a jumping player hits it.
	_block(Vector3(0, 2.35, -4.5), Vector3(3.2, 0.5, 1), CLAY, true)
	_block(Vector3(0, 2.42, -3.94), Vector3(4.3, 0.48, 0.18), TIMBER)
	_block(Vector3(0, 2.82, -3.97), Vector3(9, 0.2, 0.12), TEAL)
	for z in [-3.6, 0.5, 4.6]:
		_block(Vector3(7.43, 1.3, z), Vector3(0.72, 2.6, 0.72), SAND, true)
		for y in [0.19, 2.4]:
			_block(Vector3(7.43, y, z), Vector3(0.87, 0.36, 0.87), CREAM)
	_block(Vector3(7.05, 2.79, 0.5), Vector3(0.24, 0.3, 9), TIMBER)
	_block(Vector3(0, 3.37, -4.28), Vector3(8.9, 0.74, 0.55), SAND, true)
	_block(Vector3(0, 3.77, -4.28), Vector3(9.12, 0.1, 0.65), CREAM)
	_block(Vector3(7.28, 3.37, -0.95), Vector3(0.55, 0.74, 6.1), SAND, true)
	_block(Vector3(7.28, 3.77, -0.95), Vector3(0.65, 0.1, 6.22), CREAM)


func _stairs() -> void:
	# One continuous wedge for the motor, sixteen shallow visual treads.
	var wedge := ConvexPolygonShape3D.new()
	var points := PackedVector3Array()
	for x in [-8.3, -4.5]:
		points.append(Vector3(x, 0, 2))
		points.append(Vector3(x, 0, -4))
		points.append(Vector3(x, 3, -4))
	wedge.points = points
	_collision(Vector3.ZERO, wedge)
	for i in 16:
		var y := (i + 1) * 0.1875
		var z := 2.0 - (i + 0.5) * 0.375
		var riser := y - 0.07
		_block(Vector3(-6.4, riser/2, z), Vector3(3.8, riser, 0.375), SAND)
		_block(Vector3(-6.4, y - 0.035, z + 0.0125), Vector3(3.84, 0.07, 0.4), CREAM)
		_block(Vector3(-8.04, y, z), Vector3(0.24, 0.022, 0.37), TEAL)


func _details() -> void:
	# Accents are visual only. Large props share the same box for art and collision.
	_tower()
	_gate(-9.96, 1)
	for side in [-1, 1]:
		_banner(Vector3(side * 2.92, 2.26, -3.88), 0.84, TEAL)
		_banner(Vector3(side * 5.85, 6.04, -9.93), 1.2, CORAL)
		_block(Vector3(side * 2.86, 0.23, -3.975), Vector3(2.42, 0.46, 0.09), CLAY)
		_block(Vector3(side * 10.96, 0.32, 0), Vector3(0.1, 0.64, 20), CLAY)
		_block(Vector3(side * 11.16, 5.86, 2), Vector3(0.13, 1.3, 0.13), TIMBER)
		_block(Vector3(side * 11.16, 6.53, 2), Vector3(0.2, 0.2, 0.2), GOLD)
		_pennants(Vector3(side * 11.16, 6.38, 2.0), Vector3(side * 1.9, 7.9, -9.56))
		_block(Vector3(side * 7.78, 2.15, 9.83), Vector3(0.86, 4.3, 0.34), CLAY, true)
		_block(Vector3(side * 7.78, 4.3, 9.83), Vector3(1.05, 0.24, 0.56), CREAM)
		_banner(Vector3(side * 4.45, 3.84, 9.92), 1.36, CORAL, -1)
	_crate(&"YardTall", Vector3(4.9, 0, -0.5), 1.45)
	_crate(&"YardLow", Vector3(3.7, 0, 0.04), 0.78)
	_crate(&"Stairs", Vector3(-3.31, 0, 1.46), 0.78)
	_crate(&"StoreroomWest", Vector3(-3.16, 0, -8.97), 1.32)
	_crate(&"StoreroomEast", Vector3(3.28, 0, -8.99), 1.16)
	_crate(&"Gallery", Vector3(9.7, 3, 3.8), 0.9)


func _tower() -> void:
	_block(Vector3(0, 5.9, -11.2), Vector3(4.8, 5.8, 3.3), SAND, true)
	_block(Vector3(0, 8.45, -11.2), Vector3(5.04, 0.27, 3.6), TEAL)
	_block(Vector3(0, 8.77, -11.2), Vector3(5.38, 0.36, 3.9), CREAM)
	for i in [-1, 0, 1]:
		_block(Vector3(i * 2, 9.3, -9.79), Vector3(1.02, 0.78, 0.9), SAND)
	_banner(Vector3(0, 8.23, -9.42), 1.9, TEAL)
	_block(Vector3(0, 10.2, -10.6), Vector3(0.08, 3.74, 0.08), TIMBER)
	_triangle(Vector3(0, 11.96, -10.6), Vector3(2.28, 11.4, -10.45),
			Vector3(0, 10.9, -10.6), CORAL)
	for x in [-1.77, 1.77]:
		_block(Vector3(x, 7.14, -9.52), Vector3(0.32, 1.1, 0.08), DEEP)
		_block(Vector3(x, 6.53, -9.39), Vector3(0.58, 0.11, 0.33), CREAM)


func _triangle(a: Vector3, b: Vector3, c: Vector3, tint: Color) -> void:
	var cloth := _material(tint) as StandardMaterial3D
	var triangle := ImmediateMesh.new()
	triangle.surface_begin(Mesh.PRIMITIVE_TRIANGLES, cloth)
	triangle.surface_set_normal((c - a).cross(b - a).normalized())
	triangle.surface_add_vertex(a)
	triangle.surface_add_vertex(b)
	triangle.surface_add_vertex(c)
	triangle.surface_set_normal((b - a).cross(c - a).normalized())
	triangle.surface_add_vertex(c)
	triangle.surface_add_vertex(b)
	triangle.surface_add_vertex(a)
	triangle.surface_end()
	var visual := MeshInstance3D.new()
	visual.mesh = triangle
	add_child(visual)


func _banner(top: Vector3, width: float, color: Color, facing := 1) -> void:
	var center := top + Vector3.DOWN * width * 0.71
	_block(center, Vector3(width, width * 1.42, 0.04), color)
	_block(top, Vector3(width * 1.28, 0.08, 0.08), TIMBER)
	var hem := top + Vector3.DOWN * width * 1.42
	_triangle(hem + Vector3.LEFT * width/2, hem + Vector3.RIGHT * width/2,
			hem + Vector3.DOWN * width * 0.34, color)
	for side in [-1, 1]:
		_block(center + Vector3(side * width * 0.439, 0, facing * 0.025),
				Vector3(width * 0.028, width * 1.42, 0.015), GOLD)
	for i in 2:
		var patch := _block(center + Vector3(0, 0, facing * (0.033 + 0.012*i)),
				Vector3(width * 0.39, width * 0.39, 0.018), GOLD if i == 0 else CREAM)
		patch.rotation.z = PI/4 * i


func _pennants(a: Vector3, b: Vector3) -> void:
	var prev := a
	var palette := [CORAL, GOLD, TEAL, CREAM]
	for i in 12:
		var t := (i + 1) / 12.0
		var next := a.lerp(b, t) + Vector3.DOWN * (4.8 * t * (1.0 - t))
		var rope := _block((prev + next) / 2, Vector3(0.038, 0.038, prev.distance_to(next)), TIMBER)
		rope.look_at(next)
		_triangle(prev.lerp(next, 0.14), prev.lerp(next, 0.86),
				(prev + next) / 2 + Vector3(0.12, -0.86, 0.04), palette[i % 4])
		prev = next


func _gate(z: float, facing: int) -> void:
	# Painted onto a closed wall. Leave the walking space in front clear.
	for i in range(-4, 5):
		var h := 2.34 - (i*i) * 0.032
		_block(Vector3(i * 0.28, h/2, z), Vector3(0.272, h, 0.1), TEAL if i % 2 else DEEP)
	for h in [0.42, 1.55]:
		_block(Vector3(0, h, z + facing * 0.07), Vector3(2.64, 0.12, 0.1), TIMBER)
	for s in [-1, 1]:
		_block(Vector3(s * 1.37, 0.93, z), Vector3(0.2, 1.86, 0.24), CLAY)
		_block(Vector3(s * 0.17, 1.04, z + facing * 0.11), Vector3(0.11, 0.2, 0.12), GOLD)
	for i in range(-5, 6):
		var angle := i * 0.143
		var p := Vector3(sin(angle) * 2.0, 0.4 + cos(angle) * 2.0, z)
		_block(p, Vector3(0.282, 0.31, 0.34), CREAM if i == 0 else CLAY).rotation.z = -angle


func _crate(id: StringName, base: Vector3, size: float) -> void:
	var crate := Crate.new()
	crate.name = id
	crate.position = base
	crate.setup(size)
	add_child(crate)
	crates.append(crate)
