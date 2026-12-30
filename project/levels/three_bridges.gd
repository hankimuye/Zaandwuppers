extends "res://levels/courtyard.gd"
## Walkable surfaces and art. Bridge choice and campaign state live in the session.
const NEAR_BANK := 20.0
const FAR_BANK := -6.0
const CENTRES := [-11.0, 0.0, 11.0]
const PAINT := [Color("079c65"), Color("e28819"), Color("d53a3c")]
const NAVY := Color("103749")
const IVORY := Color("fff3c9")
const PLANKS := [Color("c08245"), Color("de9955"), Color("e5a262"), Color("d48b49")]
var _parts := []


func _ready() -> void:
	var sea := _block(Vector3(0, -1.4, 0), Vector3(440, 0.04, 440), TEAL)
	var ripples := ShaderMaterial.new()
	ripples.shader = preload("res://levels/ijsselmeer.gdshader")
	sea.material_override = ripples
	sea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_block(Vector3(0, -1, 37), Vector3(54, 2, 34), Color("92c74c"), true)
	_block(Vector3(0, -1, -24), Vector3(56, 2, 36), Color("f2c06f"), true)
	_block(Vector3(0, -1, -61), Vector3(48, 2, 38), FLOOR, true)
	_paths()
	_edges()
	for index in 3:
		var x: float = CENTRES[index]
		if index == 2:
			_span(x, 8.4, NEAR_BANK, index)
			_span(x, FAR_BANK, 5.6, index)
			_break(x)
		else:
			_span(x, FAR_BANK, NEAR_BANK, index)
		_sign(index, x)
	_gardens()
	_range()
	_waterfront()
	_batch()


func _piece(at: Vector3, size: Vector3, tint: Color, yaw := 0.0, tilt := 0.0) -> void:
	var basis := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, tilt)
	_parts.append([Transform3D(basis.scaled_local(size), at), tint])


func _solid(at: Vector3, size: Vector3) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	_collision(at, shape)


func _batch() -> void:
	var mesh := BoxMesh.new()
	var paint := StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo = true
	mesh.material = paint
	var data := MultiMesh.new()
	data.mesh = mesh
	data.transform_format = MultiMesh.TRANSFORM_3D
	data.use_colors = true
	data.instance_count = _parts.size()
	for i in _parts.size():
		data.set_instance_transform(i, _parts[i][0])
		data.set_instance_color(i, _parts[i][1])
	var view := MultiMeshInstance3D.new()
	view.multimesh = data
	add_child(view)
	_parts.clear()


func _road(a: Vector3, b: Vector3, width: float, rise: float) -> void:
	var direction := (b - a).normalized()
	var angle := atan2(direction.x, direction.z)
	var pos := (a+b)/2 + Vector3.UP * rise
	for side in [-1, 1]:
		var edge: Vector3 = pos + Vector3(direction.z, 0, -direction.x) * side * width * 0.5
		_piece(edge, Vector3(0.31, 0.024, a.distance_to(b)), Color("c48947"), angle)
	var road := _block(pos, Vector3(width, 0.03, a.distance_to(b)), FLOOR)
	road.rotation.y = angle


func _paths() -> void:
	_road(Vector3(0, 0, 44), Vector3(0, 0, 20), 5.2, 0.009)
	_road(Vector3(0, 0, -6), Vector3(0, 0, -42), 5.2, 0.009)
	for side in [-1, 1]:
		_road(Vector3(side * 11, 0, 25), Vector3(side * 11, 0, 20), 5.1, 0.004)
		_road(Vector3(0, 0, 36), Vector3(side * 11.7, 0, 22.7), 5.0, 0.018)
		_road(Vector3(side * 11, 0, -6), Vector3(side * 11, 0, -11), 5.1, 0.004)
		_road(Vector3(side * 11.6, 0, -8.4), Vector3(0, 0, -23), 5.0, 0.018)
		for z in [-25, -30, -35]:
			_piece(Vector3(0.48 * side, 0.04, z), Vector3(1.26, 0.02, 0.32), TEAL, -side * 0.60)


func _edges() -> void:
	for z in [NEAR_BANK, FAR_BANK]:
		for side in [-1, 1]:
			for i in 2:
				var w := 6.0 if i == 0 else 13.5
				var x: float = (5.5 if i == 0 else 20.25) * side
				_rail(Vector3(x, 0, z), w, PI/2)
	for side in [-1, 1]:
		_rail(Vector3(26.8 * side, 0, 32), 24, 0)
		_rail(Vector3(26.8 * side, 0, -24), 36, 0)
	_solid(Vector3(0, 2, 45), Vector3(54, 4, 1))


func _rail(base: Vector3, length: float, yaw: float) -> void:
	var dir := Vector3.BACK.rotated(Vector3.UP, yaw)
	_solid(base + Vector3.UP * 0.61, Vector3(0.19, 1.22, 0.19) + dir.abs() * length)
	for height in [0.43, 1.04]:
		_piece(base + Vector3.UP * height, Vector3(0.14, 0.11, length), IVORY, yaw)
	var count := ceili(length / 2.8)
	for i in count + 1:
		var foot := base + dir * length * (float(i) / count - 0.5)
		_piece(foot + Vector3.UP * 0.44, Vector3(0.23, 1.54, 0.23), TIMBER)
		_piece(foot + Vector3.UP * 1.20, Vector3(0.25, 0.14, 0.25), TEAL)


func _span(x: float, a: float, b: float, index: int) -> void:
	var length := b - a
	var centre := Vector3(x, -0.18, (a + b) * 0.5)
	_solid(centre, Vector3(5, 0.36, length))
	_piece(centre - Vector3.UP * 0.04, Vector3(4.95, 0.24, length), TIMBER)
	var count := roundi(length / 0.46)
	for i in count:
		_piece(Vector3(x, -0.072, a + (i + 0.5) * length / count),
				Vector3(5.0, 0.144, length / count - 0.018), PLANKS[(i * 3 + floori(i / 3.0)) % 4])
	for side in [-1, 1]:
		_rail(Vector3(x + side * 2.41, 0, centre.z), length, 0)
		_piece(Vector3(x + side * 2.15, 0.02, centre.z), Vector3(0.27, 0.08, length), PAINT[index])
		for i in range(0, count, 6):
			_piece(Vector3(x + 2.16 * side, -1.0, a + i * length / count),
					Vector3(0.34, 1.9, 0.4), TIMBER)


func _break(x: float) -> void:
	for side in [-1, 1]:
		for i in 8:
			var tilt: float = side * (0.7 + 0.18 * (i % 4))
			_piece(Vector3(x - 2.1 + i * 0.6, -0.32, 7.0 - side * 1.32),
					Vector3(0.51, 0.14, 0.8), PLANKS[i%4], 0, tilt)
		for z in [9.4, 10.6]:
			_piece(Vector3(x + side * 0.58, 0.017, z), Vector3(1.45, 0.028, 0.32), IVORY, -side * 0.6)
	_piece(Vector3(x, 0.025, 8.57), Vector3(4.4, 0.05, 0.3), PAINT[2])


func _sign(index: int, x: float) -> void:
	# One, two or three gold diamonds also identify the routes without colour.
	var post := Vector3(x - 2.59, 0, NEAR_BANK + 0.45)
	var at := post + Vector3.UP * 1.97
	_piece(post + Vector3.UP * 1.36, Vector3(0.32, 2.72, 0.32), TIMBER)
	_piece(at, Vector3(3.35, 1.51, 0.28), NAVY)
	_piece(at + Vector3.BACK * 0.15, Vector3(3.17, 1.36, 0.07), PAINT[index])
	_piece(at + Vector3.BACK * 0.195, Vector3(2.99, 0.87, 0.035), NAVY)
	# The reverse faces the village when seen from the water.
	_piece(at - Vector3.BACK * 0.15, Vector3(3.13, 1.34, 0.06), TIMBER)
	for y in [-0.41, 0.0, 0.41]:
		_piece(at + Vector3(0, y, -0.19), Vector3(3.08, 0.37, 0.04), PLANKS[0])
	for dx in [-1.12, 1.12]:
		_piece(at + Vector3(dx, 0, -0.23), Vector3(0.18, 1.28, 0.09), TIMBER)
	_solid(at, Vector3(3.35, 1.51, 0.35))
	_solid(post + Vector3.UP, Vector3(0.35, 2.0, 0.35))
	var label := Label3D.new()
	label.text = ["EASY", "MEDIUM", "HARD"][index]
	label.font_size = 108
	label.pixel_size = 0.0061
	label.outline_size = 2
	label.modulate = IVORY
	label.position = at + Vector3.BACK * 0.225
	add_child(label)
	for i in index+1:
		var patch := _block(at + Vector3((i - index * 0.5) * 0.385, 0.67, 0.248),
				Vector3(0.235, 0.235, 0.09), GOLD)
		patch.rotation.z = PI/4


func _gardens() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 183
	for i in 115:
		var x: float = rng.randf_range(15.0, 25.0) * (-1 if i%2 else 1)
		var z := rng.randf_range(21.0, 40.0) if i < 65 else rng.randf_range(-31.0, -7.0)
		var height := rng.randf_range(0.22, 0.57)
		for side in [-1, 0, 1]:
			_piece(Vector3(x + side * 0.13, height * 0.43, z), Vector3(0.075, height, 0.11),
					Color("4e923e") if side else Color("76b934"), 0.8, side * 0.42)
		if i%3 != 0:
			_piece(Vector3(x, height, z), Vector3(0.22, 0.16, 0.22), IVORY if i%2 else GOLD, 0.58)
	for side in [-1, 1]:
		for z in [-22, -31]:
			var p := Vector3(4.4 * side, 0, z)
			_piece(p + Vector3.UP * 2, Vector3(0.13, 4.4, 0.13), TIMBER)
			_solid(p + Vector3.UP * 2, Vector3(0.13, 4.4, 0.13))
			_banner(p + Vector3.UP * 4, 1.26, TEAL if z == -22 else CORAL)


func _range() -> void:
	for side in [-1, 1]:
		for z in [-49, -61]:
			_block(Vector3(side * 21, 0.39, z), Vector3(4, 0.78, 3), SAND, true)
			_block(Vector3(side * 21, 0.77, z), Vector3(4.26, 0.18, 3.22), TEAL)
			for i in 5:
				_piece(Vector3(21 * side - 1.4 + i * 0.68, 1.09, z),
						Vector3(0.52, 0.55 + 0.46 * sin(i), 1.84), Color("7fbf46"), i * 0.8)
		_pennants(Vector3(23.8 * side, 6.6, -54), Vector3(23.8 * side, 6.6, -66))
	for x in [-3, 0, 3]:
		for side in [-1, 1]:
			_piece(Vector3(x + side, 0.013, -51), Vector3(0.52, 0.022, 0.12), TEAL)
		_piece(Vector3(x, 0.014, -51), Vector3(1.18, 0.023, 0.15), CORAL)


func _waterfront() -> void:
	for side in [-1, 1]:
		# Daisies in the grass at the fork.
		for i in 8:
			var foot := Vector3(side * (3.55 + 0.49 * (i % 3)), 0, 21.4 + i * 0.47)
			_piece(foot + Vector3.UP * 0.16, Vector3(0.05, 0.33, 0.04), Color("3f882e"))
			_piece(foot + Vector3.UP * 0.33, Vector3(0.26, 0.12, 0.18), IVORY, i, 0.35)
			_piece(foot + Vector3.UP * 0.40, Vector3(0.11, 0.08, 0.13), GOLD)
		for j in 5:
			var at := Vector3((19 + j * 6) * side, -1.4, 3 + j % 3 * 5)
			var band := CORAL if side == 1 else PAINT[0]
			_piece(at, Vector3(1.1, 0.72, 1.1), band, 0.4)
			_piece(at + Vector3.UP * 0.49, Vector3(0.76, 0.26, 0.76), IVORY, 0.4)
			_piece(at + Vector3.UP * 0.79, Vector3(0.64, 0.36, 0.64), band, 0.4)
			_piece(at + Vector3.UP * 1.09, Vector3(0.12, 0.42, 0.12), NAVY)
			_piece(at + Vector3.UP * 1.35, Vector3(0.29, 0.22, 0.29), GOLD)
	# A flock of gulls above the crossing, with contrasting wingtips.
	for at in [Vector3(-19, 9, 6), Vector3(-15, 11, 5), Vector3(-12, 10, 4),
			Vector3(24, 13, -3), Vector3(20, 12, -5)]:
		_piece(at, Vector3(0.34, 0.22, 0.68), IVORY)
		_piece(at + Vector3(0, 0.07, 0.38), Vector3(0.17, 0.11, 0.25), GOLD)
		for sign_x in [-1, 1]:
			var elbow: Vector3 = at + Vector3(0.61 * sign_x, 0.37, 0.02)
			var tip: Vector3 = at + Vector3(sign_x * 1.21, 0.18, -0.17)
			_triangle(at + Vector3.BACK * 0.21, elbow, at + Vector3.FORWARD * 0.24, IVORY)
			_triangle(at + Vector3.FORWARD * 0.24, elbow, tip, IVORY)
			_triangle(elbow.lerp(tip, 0.79), tip, tip + Vector3(sign_x * 0.22,-0.16,-0.13), NAVY)
