@tool
extends "res://levels/shaft_timbers.gd"
## A dry causeway between two tidal channels. No campaign or encounter state.
const TAR := Color("23383a")
const HEMP := Color("ba9164")
const ROOF := Color("237a73")
const OXIDE := Color("ae4926")


func _ready() -> void:
	_paving()
	_materials[FLOOR].set_shader_parameter("tint", Color("ccb995"))
	_materials[FLOOR].set_shader_parameter("court_half_extent", Vector2(7, 19))
	_materials[SAND].set_shader_parameter("tint", Color("d4bf96"))
	_block(Vector3(0, -0.5, -2), Vector3(14, 1, 34), FLOOR, true)
	_return_gate()
	_lock()
	_boathouse()
	# Keep jumpers on the quay without blocking high shots over the coping.
	var bounds := StaticBody3D.new()
	bounds.collision_layer = 32
	bounds.collision_mask = 0
	add_child(bounds)
	_curb(bounds, -1, -19, 15)
	_curb(bounds, 1, -19, -6)
	_curb(bounds, 1, -2, 15)
	_jump_limit(bounds, Vector3(7.18, 8, -4), Vector3(0.36, 8, 4))
	for side in [-1, 1]:
		for z in [-7, 2]:
			_capstan(Vector3(side * 5.5, 0, z))
		_banks(side)
	_marsh()
	_batch(BoxMesh.new(), _trim)
	_batch(_drum(0.5), _bands)


func _curb(bounds: StaticBody3D, side: int, start: float, end: float) -> void:
	var mid := Vector3(side * 7.18, 0, (start + end) / 2)
	_block(mid, Vector3(0.36, 0.62, end - start), SAND, true)
	_slat(mid + Vector3.UP * 0.33, Vector3(0.38, 0.08, end - start), TAR)
	_jump_limit(bounds, mid + Vector3.UP * 6, Vector3(0.36, 12, end - start))


func _jump_limit(bounds: StaticBody3D, at: Vector3, size: Vector3) -> void:
	var wall := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	wall.shape = shape
	wall.position = at
	bounds.add_child(wall)


func _return_gate() -> void:
	$ExitGate.position = Vector3(0, 0, 15)
	_block(Vector3(0, 7.5, 15.5), Vector3(16, 9, 1), SAND, true)
	_block(Vector3(0, -0.25, 15.8), Vector3(3.6, 0.5, 1.6), FLOOR, true)
	_block(Vector3(0, 1.5, 16.7), Vector3(3.6, 3, 0.2), TAR, true)
	for side in [-1, 1]:
		_block(Vector3(side * 4.7, 1.5, 15.5), Vector3(6.6, 3, 1), SAND, true)
		_block(Vector3(side * 1.6, 1.5, 16.3), Vector3(0.4, 3, 0.6), TAR, true)
		_slat(Vector3(side * 4.73, 0.37, 15), Vector3(6.54, 0.74, 0.38), TAR)
		_slat(Vector3(side * 2.45, 1.7, 15), Vector3(0.54, 3.4, 0.74), ROOF)
		_banner(Vector3(5.1 * side, 6.7, 14.8), 2.2, TEAL, -1)
		_beacon(Vector3(side * 8.6, 8.4, 17.68), 2.77)
	_arch(Vector3(0, 3.4, 15), 2.45, 0.73)
	_slat(Vector3(0, 7.3, 15), Vector3(16.6, 0.56, 1.1), ROOF)
	_slat(Vector3(0, 7.64, 15), Vector3(16.6, 0.14, 1.2), BRASS)
	for i in range(-4, 5):
		var opening := Vector3(i * 1.48, 9.35, 15)
		_slat(opening, Vector3(0.49, 2.2, 0.12), TAR)
		_slat(opening + Vector3.DOWN * 1.12, Vector3(0.78, 0.18, 0.52), BRASS)
		_slat(opening + Vector3.UP * 3, Vector3(0.94, 1, 1.28), OXIDE)
		_slat(opening + Vector3.UP * 3.58, Vector3(1.05, 0.17, 1.48), GLAZE)
	_slat(Vector3(0, 11.63, 15.36), Vector3(16.6, 0.68, 1.92), ROOF)


func _boathouse() -> void:
	# Return walls hide the pearl from either long approach. A copper eave is
	# visible over the reeds from the other bank.
	_block(Vector3(8.25, -0.5, -4), Vector3(2.5, 1, 4), FLOOR, true)
	_block(Vector3(9.8, 2, -4), Vector3(0.6, 4, 5), SAND, true)
	for side in [-1, 1]:
		_block(Vector3(8.25, 2, -4 + side * 2.25), Vector3(2.5, 4, 0.5), SAND, true)
		_slat(Vector3(7.23, 1.95, -4 + side * 2.25), Vector3(0.5, 3.9, 0.51), OAK)
		for y in [0.35, 3.4]:
			_slat(Vector3(7.23, y, -4 + side * 2.25), Vector3(0.56, 0.29, 0.56), BRASS)
		_slat(Vector3(8.45, 4.46, -4 + side * 1.43), Vector3(3.76, 0.23, 3.12), ROOF, 0, side * 0.36)
	_block(Vector3(8.42, 3.9, -4), Vector3(3, 0.45, 5.34), OAK, true)
	_slat(Vector3(8.45, 5.05, -4), Vector3(3.95, 0.19, 0.27), BRASS)
	for i in range(-4, 5):
		_slat(Vector3(8.45, 4.1 + (4 - absi(i)) * 0.09, -4 + i * 0.43),
				Vector3(3.25, 0.3 + (4 - absi(i)) * 0.18, 0.44), OAK)
		_slat(Vector3(9.48, 1.9, -4 + i * 0.43), Vector3(0.08, 3.8, 0.405), TAR)


func _capstan(at: Vector3) -> void:
	var hull := CylinderShape3D.new()
	hull.radius = 0.8
	hull.height = 2.2
	_collision(at + Vector3.UP * 1.1, hull)
	_ring(at + Vector3.UP * 1.1, 1.28, 2.18, OIL)
	for i in 16:
		var a := i * TAU / 16
		var out := Vector3.BACK.rotated(Vector3.UP, a)
		_slat(at + Vector3.UP * 1.1 + out * 0.66, Vector3(0.255, 1.92, 0.1),
				OAK.lightened((i * 3 % 5) * 0.034), 0, 0, a)
		_slat(at + Vector3.UP * 1.94 + out * 0.778, Vector3(0.085, 0.085, 0.065), BRASS, PI/4, 0, a)
	for band in [[0.17, 1.6, 0.34, TAR], [0.36, 1.57, 0.06, BRASS], [1.94, 1.57, 0.31, TAR],
			[2.12, 1.6, 0.1, BRASS], [2.18, 1.46, 0.04, ROOF]]:
		_ring(at + Vector3.UP * band[0], band[1], band[2], band[3])
	for i in 5:
		_ring(at + Vector3.UP * (0.53 + 0.121 * i), 1.54 - (i % 3) * 0.027, 0.11, HEMP)


func _lock() -> void:
	_block(Vector3(0, 5, -20.5), Vector3(17, 12, 1.5), OIL, true)
	var wall := BoxShape3D.new()
	wall.size = Vector3(15, 12, 0.75)
	_collision(Vector3(0, 6, -19.375), wall)
	for side in [-1, 1]:
		for j in 10:
			var x: float = side * (0.32 + j * 0.6)
			_slat(Vector3(x, 4.9, -19.62), Vector3(0.58, 9.8, 0.44), PINE.darkened((3 * j % 4) * 0.074))
			for y in [0.6, 4.6, 8.6]:
				_slat(Vector3(x, y, -19.05), Vector3(0.135, 0.135, 0.09), BRASS, PI/4)
		for y in [2.6, 6.6]:
			_slat(Vector3(side * 3, y, -19.29), Vector3(6.81, 0.44, 0.24), OIL, side * 0.59)
		for y in [0.6, 4.6, 8.6]:
			_slat(Vector3(side * 3, y, -19.26), Vector3(6, 0.48, 0.34), TAR)
			_slat(Vector3(side * 3, y + 0.28, -19.25), Vector3(6, 0.08, 0.38), BRASS)
		_slat(Vector3(side * 0.22, 4.6, -19.33), Vector3(0.38, 9.2, 0.48), TAR)
		_beacon(Vector3(side * 8.8, 10.6, -22.27), 3.5)
	_slat(Vector3(0, 9.34, -19.4), Vector3(15, 0.74, 1.3), ROOF)
	_slat(Vector3(0, 9.76, -19.4), Vector3(15, 0.14, 1.5), BRASS)
	_helm(Vector3(0, 4.6, -18.91))


func _helm(at: Vector3) -> void:
	for i in 36:
		var a := TAU * i / 36
		var out := Vector3.RIGHT.rotated(Vector3.BACK, a)
		_slat(at + out * 2.36, Vector3(0.31, 0.45, 0.36), BRASS, a)
		_slat(at + out * 2.36 + Vector3.BACK * 0.17, Vector3(0.15, 0.43, 0.074), ROOF, a)
		if i % 3 == 0:
			_slat(at + out * 1.53, Vector3(3.05, 0.22, 0.27), BRASS, a)
			_slat(at + out * 3.02, Vector3(0.4, 0.34, 0.34), COPPER, a)
			_slat(at + out * 2.36 + Vector3.BACK * 0.24, Vector3(0.13, 0.13, 0.09), GLAZE, a + PI/4)
	for hub in [[1.63, 0.5, TAR], [1.38, 0.63, BRASS], [1.18, 0.71, ROOF], [0.57, 0.82, GILT]]:
		var basis := Basis(Vector3.RIGHT, PI / 2).scaled_local(Vector3(hub[0], hub[1], hub[0]))
		_bands.append([Transform3D(basis, at), hub[2]])


func _beacon(top: Vector3, radius: float) -> void:
	var drum := CylinderMesh.new()
	drum.radial_segments = 24
	drum.height = top.y + 1
	drum.top_radius = radius
	drum.bottom_radius = radius * 1.12
	var tower := MeshInstance3D.new()
	tower.mesh = drum
	tower.material_override = _material(SAND)
	tower.position = top - Vector3.UP * drum.height / 2
	add_child(tower)
	for band in [[-0.8, 2.08, 0.57, ROOF], [-0.31, 2.2, 0.42, TAR], [-0.04, 2.28, 0.18, BRASS],
			[0.39, 1.51, 0.77, COPPER], [1.32, 1.31, 1.18, INK], [2.08, 1.77, 0.26, BRASS]]:
		_ring(top + Vector3.UP * band[0], band[1] * radius, band[2], band[3])
	for j in 12:
		var a := TAU * j / 12
		var out := Vector3.BACK.rotated(Vector3.UP, a)
		_slat(top + out * radius * 0.66 + Vector3.UP * 1.36, Vector3(0.16, 1.2, 0.31), BRASS, 0, 0, a)
		_slat(top + out * radius * 1.027 - Vector3.UP * 3, Vector3(0.42, 2.45, 0.19), TAR, 0, 0, a)
	var roof := CylinderMesh.new()
	roof.top_radius = 0.16
	roof.bottom_radius = radius * 0.93
	roof.height = radius * 1.27
	roof.radial_segments = 12
	var cone := MeshInstance3D.new()
	cone.mesh = roof
	cone.position = top + Vector3.UP * (2.2 + roof.height / 2)
	cone.material_override = _material(ROOF)
	add_child(cone)
	var finial := top + Vector3.UP * (2.2 + roof.height)
	_ring(finial, 0.39, 0.78, BRASS)
	_ring(finial + Vector3.UP * 1.45, 0.11, 3.1, TAR)
	_triangle(finial + Vector3.UP * 2.9, finial + Vector3.UP * 1.55, finial + Vector3(3.6, 2.5, 0.8), OXIDE)


func _banks(side: int) -> void:
	# Planked shoulders sit flush with the broad limestone fighting lane.
	for i in 68:
		var mid := Vector3(side * 5.85, -0.02, 14.75 - i * 0.5)
		_slat(mid, Vector3(2.3, 0.06, 0.488), OAK.lightened(0.06 + 0.024 * (i * 3 % 7)))
		for nail in [-1, 1]:
			_slat(mid + Vector3(nail * 0.95, 0.032, 0), Vector3(0.068, 0.012, 0.068), IRON, 0, 0, PI/4)
	for strip in [[4.64, 0.12, TAR], [4.53, 0.075, BRASS], [4.28, 0.18, ROOF]]:
		_slat(Vector3(side * strip[0], 0, -2), Vector3(strip[1], 0.016, 34), strip[2])
	# Festoon the two banks with heavy hawsers, keeping the flight lane open.
	var previous := Vector3(side * 9.5, 9.8, -18)
	for z in [-11, -1, 8, 15]:
		var height := 4.68 if z == -11 or z == 8 else 3.36
		var post := Vector3(side * 8.83, height, z)
		_ring(post - Vector3.UP * ((height + 1)/2), 0.49, height + 1, OIL)
		for y in [-0.86, -0.67, -0.48, -0.29]:
			_ring(post + Vector3.UP * y, 0.59, 0.15, HEMP)
		_ring(post, 0.57, 0.32, ROOF)
		_ring(post + Vector3.UP * 0.19, 0.62, 0.08, BRASS)
		var knot := post - Vector3.UP * 0.61
		if side > 0 and z == -1:
			_hawser(previous, Vector3(8.83, 3.52, -6.5), 1.03)
		else:
			_hawser(previous, knot, 1.65)
		previous = knot
	_beacon(Vector3(side * 22, 7.3, -28), 2.67)
	_beacon(Vector3(side * 39, 9.5, 23), 3.14)
	_block(Vector3(side * 18, 0.54, -32), Vector3(42, 3.5, 3), SAND)
	_slat(Vector3(side * 18, 2.39, -32), Vector3(42, 0.24, 3.3), ROOF)
	for i in 13:
		var pier := Vector3(side * (5 + i * 2.64), 1.25, -30.5)
		_slat(pier, Vector3(0.85, 3.24, 0.9), TAR)
		_slat(pier + Vector3.UP * 1.62, Vector3(1.05, 0.28, 1.2), BRASS)


func _hawser(a: Vector3, b: Vector3, sag: float) -> void:
	var previous := a
	for i in range(1, 13):
		var t := i / 12.0
		var point := a.lerp(b, t) + Vector3.DOWN * (4 * sag * t * (1 - t))
		_beam(previous, point, 0.11, 0.11, OIL)
		previous = point


func _marsh() -> void:
	var water := PlaneMesh.new()
	water.size = Vector2(4200, 4200)
	var tidal := ShaderMaterial.new()
	tidal.shader = preload("res://levels/lock_water.gdshader")
	water.material = tidal
	var pool := MeshInstance3D.new()
	pool.mesh = water
	pool.position.y = -0.38
	pool.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(pool)
	# Group blades in one double-sided mesh. Leave gaps along the near bank
	# to see the water and keep the side approach to the boathouse clear.
	var rng := RandomNumberGenerator.new()
	rng.seed = 2058
	var leaves := SurfaceTool.new()
	leaves.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side in [-1, 1]:
		for i in 185:
			var z := rng.randf_range(-18, 15)
			var x := rng.randf_range(7.63, 10.77)
			if side > 0 and z > -7 and z < -1:
				continue
			var height := rng.randf_range(1.32, 2.86) * (0.78 + 0.31 * sin(z * 0.92 + side))
			var root := Vector3(x * side, -0.5, z)
			if rng.randf() < 0.42:
				var tip := root + Vector3(rng.randf_range(-0.25, 0.25), height + 0.34, 0.17)
				_beam(root, tip, 0.038, 0.038, Color("7c813b"))
				_beam(tip.lerp(root, 0.16), tip, 0.108, 0.105, Color("743317"))
			for j in 14:
				_blade(leaves, root, rng, height)
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	leaves.set_material(mat)
	var rushes := MeshInstance3D.new()
	rushes.mesh = leaves.commit()
	add_child(rushes)


func _blade(leaves: SurfaceTool, root: Vector3, rng: RandomNumberGenerator, height: float) -> void:
	var out := EAST.rotated(Vector3.UP, rng.randf() * TAU)
	var edge := out.cross(Vector3.UP) * rng.randf_range(0.038, 0.096)
	var rise := Vector3.UP * rng.randf_range(0.47, 1.0) * height
	var bend := out * rng.randf_range(0.28, 0.97)
	var base := root + out * 0.09
	var middle := base + rise * 0.61 + bend * 0.28
	var tip := base + rise + bend
	var hue := Color("327351").lerp(Color("bec651"), rng.randf())
	leaves.set_normal((out + Vector3.UP).normalized())
	for point in [base - edge, base + edge, middle - edge,
			middle - edge, base + edge, middle + edge, middle - edge, middle + edge, tip]:
		leaves.set_color(hue.darkened(0.54).lerp(hue.lightened(0.16), (point.y - base.y) / rise.y))
		leaves.add_vertex(point)
