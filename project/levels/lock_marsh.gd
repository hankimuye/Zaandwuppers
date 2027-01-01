@tool
extends Node3D
## Decorative shores only. The level owns all traversable surfaces and boundaries.
const TIDE := -0.38
const TAR := Color("23383a")
const WOOD := Color("885437")
const BRASS := Color("da9131")
const LINEN := Color("ffedc1")
const TEAL := Color("237a73")
const OXIDE := Color("ae4926")
var _rng := RandomNumberGenerator.new()
var _clump: ArrayMesh
var _plants: Array[Transform3D] = []
var _paint := StandardMaterial3D.new()


func _ready() -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2(4200, 4200)
	var tide := ShaderMaterial.new()
	tide.shader = preload("res://levels/lock_water.gdshader")
	tide.set_shader_parameter("sea_cut", Vector4(34, 4, 54, 26))
	plane.material = tide
	_place(plane, Vector3.UP * TIDE)
	_rng.seed = 2131
	_paint.vertex_color_use_as_albedo = true
	_paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	_clump = _cattails()
	# Leave the centre of the west basin clear around the hidden pier.
	_bank(-54, -40, -34, -40, 2.2)
	_bank(-34, -39, -34, -26, 2.0)
	_bank(-34, -10, -34, -2, 1.5)
	_bank(-53, -2, -35, -2, 1.8)
	_bank(-52, -38, -52, -3, 2.1)
	_bank(-58, -65, -58, 60, 2.0, 2.3)
	_group()
	# Two sheltered pools along the low route, with open windows onto the water.
	_bank(18, -26, 37, -26, 2.0)
	_bank(18, -25, 18, -13, 1.6)
	_bank(37, -24, 37, -13, 2.0)
	_bank(20, -13, 36, -13, 1.8)
	_bank(44, 5, 53, 5, 1.2)
	_bank(35, 6, 35, 24, 1.2)
	_bank(44, 25, 53, 25, 1.2)
	_bank(58, -65, 58, 60, 2.0, 2.3)
	_group()
	_bank(-53, -64, 55, -64, 2.2, 2.6)
	for side in [-1, 1]:
		_bank(side * 14, 60, side * 55, 60, 2.1, 2.4)
		_bank(side * 13, 61, side * 13, 78, 1.9)
	_group()
	_mill(Vector3(89, 0, -26), -1.12, 0.63, TEAL)
	_mill(Vector3(-103, 0, 17), 1.64, -0.46, OXIDE)


func _place(mesh: Mesh, at: Vector3, yaw := 0.0) -> void:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.position = at
	part.rotation.y = yaw
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(part)


func _bank(x: int, z: int, end_x: int, end_z: int, width: float, spacing := 1.15) -> void:
	var start := Vector3(x, TIDE - 0.13, z)
	var span := Vector3(end_x - x, 0, end_z - z)
	var across := span.normalized().cross(Vector3.UP)
	var count := ceili(span.length() / spacing)
	for i in count:
		var t := (i + _rng.randf()) / count
		var variation := sin(t * span.length() * 0.73 + x)
		var height := _rng.randf_range(0.65, 1.12) + variation * 0.22
		var at := start + span * t + across * width * _rng.randf_range(-0.41, 0.41)
		var spin := Basis(Vector3.UP, _rng.randf() * TAU)
		_plants.append(Transform3D(spin.scaled_local(Vector3(1, height, 1)), at))


func _group() -> void:
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = _clump
	batch.instance_count = _plants.size()
	for i in _plants.size():
		batch.set_instance_transform(i, _plants[i])
	var bank := MultiMeshInstance3D.new()
	bank.multimesh = batch
	bank.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(bank)
	_plants.clear()


func _surface() -> SurfaceTool:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_material(_paint)
	tool.set_smooth_group(-1)
	return tool


func _quad(tool: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, tint: Color) -> void:
	tool.set_color(tint)
	for point in [a, b, c, a, c, d]:
		tool.add_vertex(point)


func _cattails() -> ArrayMesh:
	# A handful of folded shoots around each stem. Keep the roots shaded.
	var tool := _surface()
	for i in 5:
		var root := Vector3.RIGHT.rotated(Vector3.UP, i * 2.4) * sqrt(i) * 0.44
		var height := _rng.randf_range(1.58, 2.72)
		for j in 9:
			var out := Vector3.RIGHT.rotated(Vector3.UP, i + 2.4 * j)
			var edge := out.cross(Vector3.UP) * _rng.randf_range(0.046, 0.092)
			var rise := Vector3.UP * _rng.randf_range(0.54, 1.0) * height
			var bend := out * _rng.randf_range(0.35, 1.06)
			var base := root + out * 0.07
			var middle := base + rise * 0.61 + bend * 0.28
			var tip := base + rise + bend
			var leaf := Color("23664d").lerp(Color("bec651"), _rng.randf())
			tool.set_normal((out + Vector3.UP).normalized())
			for p in [base - edge, base + edge, middle - edge,
					middle - edge, base + edge, middle + edge, middle - edge, middle + edge, tip]:
				tool.set_color(leaf.darkened(0.52).lerp(leaf.lightened(0.12), (p.y - base.y) / rise.y))
				tool.add_vertex(p)
		if i % 2 == 0:
			var stalk := Vector3(0.12 * i - 0.17, height + 0.47, 0.13)
			for k in 5:
				var a := Vector3.RIGHT.rotated(Vector3.UP, k * TAU / 5)
				var b := a.rotated(Vector3.UP, TAU / 5)
				tool.set_normal((a + b).normalized())
				for ring in [[0, 0.83, 0.026, 0.022, Color("7c813b")],
						[0.83, 0.98, 0.078, 0.071, Color("76391b")],
						[0.98, 1.0, 0.071, 0.009, Color("a05823")]]:
					var low: Vector3 = root + stalk * ring[0]
					var high: Vector3 = root + stalk * ring[1]
					_quad(tool, low + a * ring[2], high + a * ring[3],
							high + b * ring[3], low + b * ring[2], ring[4])
	return tool.commit()


func _drum(tool: SurfaceTool, y: float, r: float, top: float, rim: float, tint: Color) -> void:
	for i in 8:
		var a := Vector3.BACK.rotated(Vector3.UP, (i - 0.5) * PI / 4)
		var b := a.rotated(Vector3.UP, PI / 4)
		_quad(tool, a * r + Vector3.UP * y, a * rim + Vector3.UP * top,
				b * rim + Vector3.UP * top, b * r + Vector3.UP * y, tint)


func _mill(at: Vector3, yaw: float, turn: float, accent: Color) -> void:
	# Octagonal smock, flared skirting and four partly reefed canvas sails.
	var tool := _surface()
	_drum(tool, -0.8, 6.4, 1.4, 6.4, TAR)
	_drum(tool, 1.4, 6.4, 1.8, 5.2, WOOD)
	_drum(tool, 1.8, 5.2, 7.6, 4.8, LINEN)
	_drum(tool, 7.6, 5.4, 8.3, 5.4, accent)
	_drum(tool, 8.3, 5.4, 19.8, 3.2, WOOD)
	_drum(tool, 19.8, 3.4, 20.3, 3.8, BRASS)
	_drum(tool, 20.3, 3.8, 22.7, 3.7, accent)
	_drum(tool, 22.7, 4.0, 24.9, 2.2, TAR)
	_drum(tool, 24.9, 2.2, 25.7, 0.04, TAR)
	for i in 8:
		var out := Vector3.BACK.rotated(Vector3.UP, i * PI / 4)
		var edge := out.cross(Vector3.UP)
		var rib := out.rotated(Vector3.UP, PI / 8)
		var foot := rib * 5.44 + Vector3.UP * 8.3
		var head := rib * 3.24 + Vector3.UP * 19.8
		_quad(tool, foot - edge * 0.13, foot + edge * 0.13,
				head + edge * 0.13, head - edge * 0.13, TAR)
		for h in [4.6, 11.7, 16.4]:
			var radius: float = 4.7 if h < 7 else (5.4 - 0.191 * (h - 8.3)) * 0.924
			var window: Vector3 = out * radius + Vector3.UP * h
			for band in [[0.59, 0.94, LINEN], [0.42, 0.76, TAR]]:
				var right: Vector3 = edge * band[0]
				var up: Vector3 = (Vector3.UP - out * (0.069 if h < 7 else 0.191)) * band[1]
				_quad(tool, window - right - up, window + right - up,
						window + right + up, window - right + up, band[2])
				window += out * 0.05
	var hub := Vector3(0, 21.3, 4.6)
	for i in 4:
		var along := Vector3.UP.rotated(Vector3.BACK, turn + PI / 2 * i)
		var side := along.cross(Vector3.BACK)
		var start := hub + along * 4.6
		var end := hub + along * 14.8
		_quad(tool, hub - side * 0.33, end - side * 0.24, end + side * 0.24, hub + side * 0.33, TAR)
		var hem := side * 2.45
		_quad(tool, start + side * 1.92, end + side * 1.92, end + hem, start + hem, OXIDE)
		for panel in 4:
			var bottom := start.lerp(end, panel / 4.0) + side * 0.23
			var top := bottom + along * 2.55
			_quad(tool, bottom, top, top + side * 1.69, bottom + side * 1.69, LINEN.darkened(0.08 * (panel % 2)))
		for rib in 10:
			var batten := start.lerp(end, rib / 10.0) + Vector3.BACK * 0.06
			var tip := batten - side * 0.92
			_quad(tool, tip, tip + along * 0.16, batten + along * 0.16, batten, WOOD)
		_quad(tool, start - side * 0.92, end - side * 0.92, end - side * 0.80, start - side * 0.80, TAR)
	for i in 12:
		var a := Vector3.UP.rotated(Vector3.BACK, i * TAU / 12)
		var b := a.rotated(Vector3.BACK, TAU / 12)
		var cap := hub + Vector3.BACK * 0.71
		_quad(tool, hub + a - Vector3.BACK * 1.36, hub + b - Vector3.BACK * 1.36, cap + b, cap + a, TAR)
		_quad(tool, cap + a, cap + b, cap + b * 0.17, cap + a * 0.17, BRASS)
	tool.generate_normals()
	_place(tool.commit(), at, yaw)
	_bank(roundi(at.x) - 9, roundi(at.z), roundi(at.x) + 9, roundi(at.z), 12)
	_group()
