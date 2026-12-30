extends Node3D
## The folded outer edge, hollow underside, rivets and inset crown share one surface.
const FINISH := preload("res://campaign/bucket_enamel.gdshader")
const SIDES := 80
const STUDS := 16
const STUD_SIDES := 10

# Height, radius, ambient exposure, abrasion. Follow the sheet from inside to outside.
const PROFILE := [
	[0.28, 0.002, 0.11, 0.0], [0.22, 0.427, 0.12, 0.0],
	[0.092, 0.492, 0.18, 0.0], [0.053, 0.518, 0.27, 0.0],
	[0.009, 0.579, 0.38, 0.3], [-0.006, 0.602, 0.48, 0.8],
	[-0.003, 0.613, 0.87, 1.0], [0.006, 0.614, 1.0, 1.0],
	[0.013, 0.605, 1.0, 0.78], [0.019, 0.584, 0.95, 0.40],
	[0.044, 0.551, 0.95, 0.17], [0.077, 0.518, 0.81, 0.12],
	[0.091, 0.510, 0.62, 0.15], [0.094, 0.519, 0.79, 0.62],
	[0.102, 0.521, 0.96, 0.80], [0.114, 0.515, 0.94, 0.24],
	[0.163, 0.503, 0.98, 0.20], [0.174, 0.500, 1.0, 0.68],
	[0.179, 0.497, 1.0, 0.85], [0.180, 0.488, 0.83, 0.48],
	[0.177, 0.482, 0.68, 0.09],
]
const LID := [
	[0.438, 0.406, 0.82, 0.16], [0.450, 0.403, 0.62, 0.32],
	[0.453, 0.413, 0.81, 0.66], [0.458, 0.420, 0.93, 0.83],
	[0.471, 0.419, 1.0, 0.93], [0.481, 0.410, 1.0, 0.91],
	[0.482, 0.398, 0.95, 0.94], [0.476, 0.388, 0.85, 0.58],
	[0.449, 0.386, 0.51, 0.37], [0.444, 0.376, 0.73, 0.44],
	[0.445, 0.362, 0.92, 0.20], [0.446, 0.329, 0.92, 0.17],
	[0.441, 0.324, 0.73, 0.38], [0.443, 0.318, 0.76, 0.51],
	[0.447, 0.309, 0.94, 0.58], [0.449, 0.267, 0.99, 0.11],
	[0.452, 0.19, 1.0, 0.09], [0.449, 0.105, 0.98, 0.06],
	[0.448, 0.001, 1.0, 0.03],
]

static var _shared: ArrayMesh
var _material := ShaderMaterial.new()


func _ready() -> void:
	if not _shared:
		_shared = _form()
	var bucket := MeshInstance3D.new()
	bucket.mesh = _shared
	_material.shader = FINISH
	bucket.material_override = _material
	add_child(bucket)


func set_patina(paint: Color) -> void:
	_material.set_shader_parameter("enamel", paint)


static func _point(a: float, y: float, radius: float) -> Vector3:
	var x := sin(a)
	var z := cos(a)
	var flare := smoothstep(0.20, -0.005, y)
	var top := smoothstep(0.12, 0.48, y)
	# Two side folds and a high central scoop expose the brow and both eyes.
	var wave := -0.085 + 0.085 * z * z
	if z > 0:
		var peaks := 0.047 * exp(-31 * x * x) + 0.04 * exp(-95 * pow(absf(x) - 0.56, 2))
		wave += 0.038 * z + peaks
	wave += 0.013 * sin(8 * a + 0.65) + 0.006 * cos(17 * a)
	var wobble := (0.006 * cos(3 * a) + 0.004 * sin(8 * a) + 0.002 * cos(14 * a + 4 * y))
	var dent := 0.0
	if y > 0.18:
		# Tool marks return to the original wall just below the rolled rim.
		var p := Vector3(x * radius, y, z * radius)
		for centre in [Vector3(-0.10, 0.364, 0.429), Vector3(0.336, 0.277, 0.33),
				Vector3(-0.43, 0.306, -0.13), Vector3(0.126, 0.31, -0.425)]:
			var d := p.distance_squared_to(centre) * 105.0
			dent += 0.017 * exp(-d) - 0.046 * exp(-2.1 * d)
		dent *= smoothstep(0.18, 0.24, y) * smoothstep(0.455, 0.394, y)
	var r := radius * (1.0 + 2 * wobble + 0.027 * flare * sin(7 * a + 1.0)) + dent
	var h := y + flare * wave + wobble * minf(radius * 3, 1.0) * (0.72 + top * 0.23)
	return Vector3(x * r - 0.025 * top, h, z * r * (0.835 + 0.065 * top))


static func _form() -> ArrayMesh:
	var profile := PROFILE.duplicate()
	for i in 13:
		var y := 0.19 + i * 0.019
		profile.append([y, 0.482 - (y - 0.177) * 0.292, 0.90 if i == 0 else 1.0, 0.0])
	profile.append_array(LID)
	var mesh := SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ring in profile.size():
		var data: Array = profile[ring]
		mesh.set_uv(Vector2(data[2], data[3]))
		for i in SIDES:
			mesh.add_vertex(_point(TAU * i / SIDES, data[0], data[1]))
		if ring > 0:
			_join(mesh, (ring - 1) * SIDES, SIDES)
	# Close the crown and underside at the axis.
	for i in range(1, SIDES - 1):
		for n in [0, i, i + 1]:
			mesh.add_index(n)
		for n in [0, i + 1, i]:
			mesh.add_index((profile.size() - 1) * SIDES + n)
	# Use the underlying warped surface to place the fasteners.
	for stud in STUDS:
		var a := TAU * (stud + 0.42) / STUDS
		var at := _point(a, 0.136, 0.51)
		var outward := Vector3(sin(a), 0.25, cos(a)).normalized()
		var across := Vector3(cos(a), 0.0, -sin(a))
		var up := outward.cross(across)
		var base := profile.size() * SIDES + stud * (STUD_SIDES * 3 + 1)
		for j in 3:
			var r: float = [0.027, 0.025, 0.017][j]
			var lift: float = [-0.004, 0.006, 0.017][j]
			mesh.set_uv(Vector2([0.37, 0.67, 1.0][j], [0.18, 0.87, 0.98][j]))
			for k in STUD_SIDES:
				var t := k * TAU / STUD_SIDES
				mesh.add_vertex(at + lift * outward + r * (across * cos(t) + up * sin(t)))
			if j > 0:
				_join(mesh, base + (j - 1) * STUD_SIDES, STUD_SIDES)
		var cap := base + 3 * STUD_SIDES
		mesh.set_uv(Vector2(1.0, 0.52))
		mesh.add_vertex(at + outward * 0.020)
		for k in STUD_SIDES:
			mesh.add_index(cap - STUD_SIDES + k)
			mesh.add_index(cap)
			mesh.add_index(cap - STUD_SIDES + (k + 1) % STUD_SIDES)
	mesh.generate_normals()
	return mesh.commit()


static func _join(mesh: SurfaceTool, start: int, count: int) -> void:
	for i in count:
		var a := start + i
		var b := start + (i + 1) % count
		for n in [a, a + count, b, b, a + count, b + count]:
			mesh.add_index(n)
