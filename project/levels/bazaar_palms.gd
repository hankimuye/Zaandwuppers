@tool
extends RefCounted
## Reuse one pair of date palms, rotating the planting inside each square bed.
const HEIGHT := 1.06
var _pair: ArrayMesh


func build(market: Node3D, at: Vector3, yaw: float) -> void:
	market._block(at + Vector3.UP * HEIGHT/2, Vector3(3, HEIGHT, 3), market.SAND, true)
	market._slat(at + Vector3.UP * 0.1, Vector3(3.02, 0.2, 3.02), Color("9b633e"))
	market._slat(at + Vector3.UP * 0.82, Vector3(3.02, 0.09, 3.02), market.VERDIGRIS)
	market._slat(at + Vector3.UP * 0.98, Vector3(3.05, 0.18, 3.05), market.SALT)
	market._slat(at + Vector3.UP * 1.07, Vector3(2.53, 0.045, 2.53), Color("755136"))
	if not _pair:
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		tool.set_smooth_group(-1)
		_palm(tool, Vector3(-0.46, 0, -0.22), Vector3(-0.85, 5.8, -0.41), 1.0)
		_palm(tool, Vector3(0.52, 0, 0.23), Vector3(0.72, 3.6, 0.38), 0.71)
		_grass(tool)
		var paint := StandardMaterial3D.new()
		paint.vertex_color_use_as_albedo = true
		paint.cull_mode = BaseMaterial3D.CULL_DISABLED
		paint.roughness = 1.0
		tool.set_material(paint)
		tool.generate_normals()
		_pair = tool.commit()
	var trees := MeshInstance3D.new()
	trees.mesh = _pair
	trees.position = at + Vector3.UP * HEIGHT
	trees.rotation.y = yaw
	market.add_child(trees)


func _triangle(tool: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	tool.add_vertex(a)
	tool.add_vertex(b)
	tool.add_vertex(c)


func _palm(tool: SurfaceTool, root: Vector3, rise: Vector3, size: float) -> void:
	# Overlapping bark rings turn gradually as the trunk bends towards the light.
	var prev := PackedVector3Array()
	var rings := ceili(rise.y * 2.6)
	for i in range(rings + 1):
		var t := float(i) / rings
		var centre := root + rise * t + Vector3.RIGHT * (rise.x * 0.32 * sin(PI*t))
		var radius := size * (0.21 + 0.095 * pow(2*t - 1, 4))
		var ring := PackedVector3Array()
		for j in 8:
			var axis := Vector3.RIGHT.rotated(Vector3.UP, j * TAU/8 + i * 0.34)
			ring.append(centre + axis * radius)
		if i > 0:
			for j in 8:
				var k := (j+1) % 8
				var tint := Color("98653a").darkened(0.07 * ((j + i*3) % 4))
				tool.set_color(tint)
				_triangle(tool, prev[j], prev[k], ring[j])
				tool.set_color(tint.lightened(0.13))
				_triangle(tool, ring[j], prev[k], ring[k])
		prev = ring
	for i in 14:
		var out := Vector3.RIGHT.rotated(Vector3.UP, i * 2.4 + size)
		var lift := i / 13.0
		var tint := Color("3d6b3b").lerp(Color("91ac45"), lift).darkened(0.06 * (i % 3))
		_frond(tool, root + rise, out, size, lift, tint)


func _frond(tool: SurfaceTool, crown: Vector3, out: Vector3, size: float, lift: float, tint: Color) -> void:
	# Outer leaves hang below the crown. Younger leaves follow a steeper arc.
	var across := out.cross(Vector3.UP)
	var a := crown
	for i in 10:
		var t := (i+1) / 10.0
		var length := 2.8 - 1.5 * lift * lift
		var height := t * (1.8 + 2.2 * lift) - t*t * (3.31 - lift)
		var b := crown + size * (out * length * t + Vector3.UP * height)
		var width := size * (0.045 + 0.39 * sin(PI * (t - 0.05)))
		for side in [-1.0, 1.0]:
			# Paired, folded leaflets with small gaps at the outer edges.
			var tip: Vector3 = width * (across * side + out * 0.77 + Vector3.DOWN * (0.58 + 0.14 * (i%3)))
			tool.set_color(tint.darkened(0.19 * (1.0 - t) + 0.05 * (i%2)))
			_triangle(tool, a, b, a + tip)
			_triangle(tool, a + tip, b, a.lerp(b, 0.76) + tip)
		a = b


func _grass(tool: SurfaceTool) -> void:
	for i in 9:
		var root := Vector3.RIGHT.rotated(Vector3.UP, i * TAU/9) * 0.93
		for j in 10:
			var out := Vector3.RIGHT.rotated(Vector3.UP, j * 2.4 + i)
			var span := out.cross(Vector3.UP) * 0.051
			var tip := root + out * (0.14 + j * 0.024) + Vector3.UP * (0.25 + (j*5+i)%7 * 0.05)
			tool.set_color(Color("779237").lightened(0.07 * (j%4)))
			_triangle(tool, root + span, root - span, tip)
