@tool
extends "res://levels/lock_fittings.gd"
## Two limestone aprons on a breakwater. A high arch and two sea passages
## through the piers connect the courts, so either flank can be approached.
const PEARL := Color("dfcaa8")
const LAGOON := Color("176f78")


func _ready() -> void:
	_paving()
	_materials[FLOOR].set_shader_parameter("tint", Color("c4b498"))
	_materials[FLOOR].set_shader_parameter("court_half_extent", Vector2(9, 23))
	_materials[SAND].set_shader_parameter("tint", Color("e1b580"))
	_rock_block(-9, 9, -23, 17, 1, FLOOR, -1)
	_sea()
	_archway()
	_shrine()
	_gateway()
	_crate(&"Tackle", Vector3(7.9, 0, 4), 1.48)
	_crate(&"Cargo", Vector3(-7.9, 0, -12), 1.42)
	_capstan(Vector3(-7.97, 0, 2))
	_capstan(Vector3(7.97, 0, -15.5))
	for z in [5, -13]:
		_inlay(z)
	_batch(BoxMesh.new(), _trim)
	_batch(_drum(0.5), _bands)


func _sea() -> void:
	var sheet := PlaneMesh.new()
	sheet.size = Vector2(900, 900)
	var water := ShaderMaterial.new()
	water.shader = preload("res://levels/lock_water.gdshader")
	sheet.material = water
	var ocean := MeshInstance3D.new()
	ocean.mesh = sheet
	ocean.position.y = -0.5
	ocean.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ocean)
	var bounds := StaticBody3D.new()
	bounds.collision_layer = 32
	bounds.collision_mask = 0
	add_child(bounds)
	for s in [-1, 1]:
		_guardrail(Vector3(9 * s, 0, -23), Vector3(9 * s, 0, 17), ROOF)
		_jump_limit(bounds, Vector3(9.14 * s, 6, -3), Vector3(0.24, 12, 41))
		_slat(Vector3(8.7 * s, 0, -3), Vector3(0.51, 0.02, 40), TAR)
		_slat(Vector3(8.4 * s, 0, -3), Vector3(0.08, 0.02, 40), BRASS)
		_beacon(Vector3(23 * s, 7 + s * 2, -34), 2.85)
		_beacon(Vector3(37 * s, 8, 24), 2.44)
		_block(Vector3(s * 36, 0.48, -34), Vector3(26, 3.2, 4), SAND)
		_slat(Vector3(s * 36, 2.1, -34), Vector3(27, 0.34, 4.4), ROOF)
		for j in 10:
			var p := Vector3((23 + j * 2.84) * s, 0, -32)
			_slat(p, Vector3(0.75, 4.6, 0.95), TAR)
			_slat(p + Vector3.UP * 2.35, Vector3(0.88, 0.22, 1.16), GILT)
		var post := Vector3(s * 10.1, 2.64, -22)
		for z in [-22, -13, -4, 5, 14]:
			var knot := Vector3(s * 10.1, 2.64 if z != -4 else 4.86, z)
			if z > -22:
				_hawser(post, knot, 1.27)
			post = knot
			_ring(knot - Vector3.UP * 3.1, 0.39, 7.0, OAK)
			_ring(knot, 0.54, 0.31, HEMP)
			_ring(knot + Vector3.UP * 0.4, 0.61, 0.18, GILT)


func _inlay(z: float) -> void:
	# Two bands of laid tesserae encircle each open floor.
	var center := Vector3(0, 0, z)
	for j in 80:
		var a := TAU * j / 80
		var ray := Vector3.BACK.rotated(Vector3.UP, a)
		_slat(center + ray * 4.92, Vector3(0.38, 0.017, 0.21), LAGOON if j % 4 else COPPER, 0, 0, a)
		_slat(center + ray * 4.75, Vector3(0.365, 0.017, 0.06), BRASS, 0, 0, a)
		if j % 5 == 0:
			_slat(center + ray * 4.48, Vector3(0.24, 0.017, 0.24), LAGOON, 0, 0, a + PI/4)


func _archway() -> void:
	for s in [-1, 1]:
		var x: float = 5.34 * s
		_wall(x, -4, 3.12, 2.82, 7.96, ROOF)
		_block(Vector3(7.95 * s, 3.84, -4), Vector3(2.16, 0.42, 3.42), ROOF, true)
		_slat(Vector3(7.95 * s, 4.09, -4), Vector3(2.26, 0.09, 3.6), GILT)
		_block(Vector3(8.97 * s, 1.84, -4), Vector3(0.24, 3.68, 3.42), SAND, true)
		for side in [-1, 1]:
			var face := Vector3(x, 0, -4 + 1.46 * side)
			_slat(face + Vector3.UP * 1.65, Vector3(2.55, 3.25, 0.27), TAR)
			_slat(face + Vector3.UP * 1.79, Vector3(2.21, 2.8, 0.32), ROOF)
			for i in range(-2, 3):
				_slat(face + Vector3(i * 0.41, 1.8, 0), Vector3(0.18, 2.27, 0.4), INK)
			_banner(face + Vector3(0, 6.96, side * 0.13), 1.68, OXIDE, side)
		for y in [0.3, 3.4, 7.72]:
			_slat(Vector3(x, y, -4), Vector3(3.43, 0.29, 3.57), INK)
			_slat(Vector3(x, y + 0.19, -4), Vector3(3.48, 0.1, 3.6), GILT)
		_ring(Vector3(x, 8.44, -4), 1.94, 1.0, ROOF)
		_ring(Vector3(x, 9, -4), 2.14, 0.18, GILT)
		_ring(Vector3(x, 10.91, -4), 0.12, 3.74, TAR)
		_triangle(Vector3(x, 12.73, -4), Vector3(x + 2.98, 12.31, -3.4),
				Vector3(x, 11.46, -4), OXIDE)
	# Voussoirs follow the opening on both faces. Shots still fit through the crown.
	var stone := BoxShape3D.new()
	stone.size = Vector3(0.59, 0.94, 2.17)
	for i in range(-12, 13):
		var a := PI * i / 25
		var radial := Vector3(sin(a), cos(a), 0)
		var p := Vector3(0, 3.4, -4) + radial * 4.17
		var block := CollisionShape3D.new()
		block.shape = stone
		block.position = p
		block.rotation.z = -a
		add_child(block)
		_slat(p, stone.size, GLAZE if i % 2 else OXIDE, -a)
		_slat(p + radial * 0.62, Vector3(0.64, 0.27, 2.39), ROOF, -a)
		_slat(p + radial * 0.8, Vector3(0.65, 0.12, 2.47), BRASS, -a)


func _gateway() -> void:
	$ExitGate.position.z = 17
	_rock_block(-2, 2, 17, 19, 1, FLOOR, -1)
	_rock_block(-2, 2, 19, 20, 4, TAR)
	_rock_block(-10, 10, 17, 18, 7, SAND, 3)
	_arch(Vector3(0, 3.27, 17), 2.38, 0.7)
	for s in [-1, 1]:
		_block(Vector3(5.2 * s, 1.5, 17.5), Vector3(7.6, 3, 1), SAND, true)
		_block(Vector3(1.7 * s, 1.5, 18.5), Vector3(0.6, 3, 1), TAR, true)
		_slat(Vector3(s * 5.96, 0.38, 17), Vector3(7.62, 0.76, 0.38), INK)
		_banner(Vector3(4.54 * s, 6.12, 16.83), 1.88, ROOF, -1)
		_beacon(Vector3(s * 11, 9.2, 20), 3.01)
	_slat(Vector3(0, 6.86, 17), Vector3(20, 0.34, 1.29), ROOF)
	_slat(Vector3(0, 7.1, 17), Vector3(20, 0.16, 1.38), GILT)
	for i in range(-5, 6):
		_slat(Vector3(i * 1.64, 8.51, 16.94), Vector3(0.54, 1.8, 0.14), INK)
		_slat(Vector3(i * 1.64, 10.46, 17.42), Vector3(1, 0.95, 1.31), SAND)
	_slat(Vector3(0, 9.98, 17.42), Vector3(20, 0.34, 1.54), ROOF)


func _shrine() -> void:
	_wall(0, -23.64, 19.8, 1.28, 8.35, ROOF)
	_block(Vector3(0, 3.78, -22.86), Vector3(10.47, 7.56, 0.33), INK, true)
	for s in [-1, 1]:
		_beacon(Vector3(9 * s, 9, -26.4), 2.77)
		_banner(Vector3(6.7 * s, 6.46, -22.92), 1.61, OXIDE)
		_slat(Vector3(5.22 * s, 4.04, -22.93), Vector3(0.21, 7.12, 0.29), GILT)
		_slat(Vector3(2.76 * s, 1.52, -22.48), Vector3(0.39, 0.16, 0.62), BRASS)
		_lantern(Vector3(2.76 * s, 1.84, -22.25))
	_slat(Vector3(0, 0.53, -22.9), Vector3(10.65, 0.21, 0.37), GILT)
	# Thirteen flutes radiate from a shared hinge. The raised portions reach
	# further than the grooves, giving the lip its scalloped silhouette.
	var relief := SurfaceTool.new()
	relief.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in 25:
		var t := row / 24.0
		for k in 131:
			var a := (k - 65) * 0.019
			var rib := 0.5 - 0.5 * cos(k * TAU / 10)
			var r := 0.18 + t * (6.06 - 1.69 * a * a + rib * 0.245)
			var depth := (0.07 + sin(t * PI) * 0.37 + 0.22 * rib * t) * (1.0 - 0.46 * a * a)
			var point := Vector3(sin(a) * r * 1.18, cos(a) * r, depth)
			var shade := COPPER.lerp(PEARL, rib * 0.66 + t * 0.32)
			shade = shade.darkened(0.05 + 0.049 * sin(t * 43.0 + rib))
			if row == 23 or row == 6:
				shade = GILT
			relief.set_color(shade)
			relief.add_vertex(point)
			if row > 0 and k > 0:
				var n := row * 131 + k
				for corner in [n - 132, n - 1, n, n - 132, n, n - 131]:
					relief.add_index(corner)
	relief.generate_normals()
	var finish := StandardMaterial3D.new()
	finish.vertex_color_use_as_albedo = true
	finish.roughness = 0.37
	relief.set_material(finish)
	var carving := MeshInstance3D.new()
	carving.mesh = relief.commit()
	carving.position = Vector3(0, 0.8, -22.69)
	add_child(carving)
