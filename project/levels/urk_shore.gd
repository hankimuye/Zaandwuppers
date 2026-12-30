extends "res://levels/courtyard.gd"
## The seaward edge of the fictional village. Only the quay side is playable.
const WHITE := Color("fff2d9")
const SLATE := Color("203946")
const BRICK := Color("af4832")
const LAMP := Color("de3c32")
const LIGHT := Vector3(-23, 0, 24.5)
var _boards := []
var _leaves := []


func _ready() -> void:
	var paints := [Color("1f545d"), Color("9d4c37"), Color("245e48"),
			Color("335678"), Color("155642"), Color("b7613f"),
			Color("294a57"), Color("35775e"), Color("953f32")]
	for i in paints.size():
		_house(i, paints[i])
	for p in [Vector3(-21, 0, 38), Vector3(-9, 0, 41.6), Vector3(9, 0, 41.6),
			Vector3(21, 0, 38), Vector3(23, 0, 30)]:
		_linden(p)
	_beacon()
	var foliage := SphereMesh.new()
	foliage.radial_segments = 8
	foliage.rings = 3
	_batch(foliage, _leaves)
	_batch(BoxMesh.new(), _boards)


# Batch repeated details into one draw per primitive, independent of physics.
func _batch(mesh: PrimitiveMesh, parts: Array) -> void:
	var paint := StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo = true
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
	add_child(view)
	parts.clear()


func _board(at: Vector3, size: Vector3, color: Color, tilt := 0.0, yaw := 0.0) -> void:
	var basis := Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, tilt)
	_boards.append([Transform3D(basis.scaled_local(size), at), color])


func _house(i: int, paint: Color) -> void:
	var step := 0.12 * (1 + (i * 2) % 3)
	var front := Vector3((i - 4) * 6, step, 44.0 + 0.32 * (i % 3))
	var eaves := 3.25 + 0.26 * ((i * 3) % 4)
	var rise := 2.8 + (i % 2) * 0.53
	var roof := BRICK if i % 3 else Color("ce5937")
	var solid := BoxShape3D.new()
	solid.size = Vector3(6.0, 5, 8.6)
	_collision(front + Vector3(0, 2.5 - step, 4.08), solid)
	_board(front + Vector3(0, -step/2, 3.84), Vector3(6, step, 8.8), SLATE)
	_board(front + Vector3(0, eaves/2, 4.2), Vector3(5.95, eaves, 8.4), paint)
	# Clapboards narrow towards the ridge. The fascia covers the cut ends.
	for j in ceili((eaves + rise) / 0.22):
		var y := 0.11 + j * 0.22
		var width := 5.9 * (1.0 - maxf(0, y - eaves) / rise)
		if width > 0.0:
			_board(front + Vector3(0, y, -0.02), Vector3(width, 0.215, 0.065),
					paint.lightened(0.035 * (j % 2)))
	var length := Vector2(3, rise).length()
	for side in [-1, 1]:
		var slope: float = -side * atan2(rise, 3)
		var ridge := front + Vector3(side * 1.5, eaves + rise/2, 0)
		_board(ridge + Vector3(0, 0, 4), Vector3(length, 0.2, 9), roof, slope)
		_board(ridge + Vector3(0, -0.07, -0.5), Vector3(length, 0.28, 0.14), WHITE, slope)
		_board(front + Vector3(side * 2.91, eaves/2, -0.08), Vector3(0.1, eaves, 0.12), WHITE)
	_board(front + Vector3(0, eaves + rise, 4), Vector3(0.27, 0.26, 9.1), roof)
	var chimney := front + Vector3(1.54, eaves + rise - 0.27, 2.8)
	_board(chimney, Vector3(0.65, 2.65, 0.72), BRICK)
	_board(chimney + Vector3.UP * 1.3, Vector3(0.8, 0.16, 0.84), SLATE)
	_board(front + Vector3(0, eaves, -0.11), Vector3(5.95, 0.13, 0.16), WHITE)
	var door := 1.8 * (i % 3 - 1)
	for x in [-1.8, 0.0, 1.8]:
		if x != door:
			_window(front + Vector3(x, 1.63, -0.1), i % 2 == 0)
	var entry := front + Vector3(door, 1.27, -0.1)
	_board(entry, Vector3(1.4, 2.54, 0.15), WHITE)
	_board(entry, Vector3(1.16, 2.34, 0.18), SLATE)
	_board(entry + Vector3(0, 0.7, -0.1), Vector3(0.85, 0.62, 0.05), Color("77b9ca"))
	_board(entry + Vector3(-0.39, -0.15, -0.13), Vector3.ONE * 0.13, GOLD)
	if i != 4:
		_window(front + Vector3(0, eaves + 1.11, -0.1), false)
	else:
		var plaque := front + Vector3(0, eaves + 0.91, -0.15)
		_board(plaque, Vector3(2.47, 0.96, 0.14), WHITE)
		_board(plaque, Vector3(2.35, 0.84, 0.16), Color("164b84"))
		var nameplate := Label3D.new()
		nameplate.text = "U R K"
		nameplate.position = plaque + Vector3.FORWARD * 0.1
		nameplate.rotation.y = PI
		nameplate.font_size = 96
		nameplate.pixel_size = 0.008
		nameplate.outline_size = 0
		add_child(nameplate)


func _window(at: Vector3, flowers: bool) -> void:
	_board(at, Vector3(1.34, 1.55, 0.13), WHITE)
	_board(at, Vector3(1.13, 1.35, 0.15), Color("244960"))
	_board(at + Vector3(0, 0.45, -0.08), Vector3(1.13, 0.45, 0.02), Color("619cae"))
	_board(at, Vector3(0.063, 1.4, 0.21), WHITE)
	for y in [-0.22, 0.22]:
		_board(at + Vector3.UP * y, Vector3(1.18, 0.06, 0.21), WHITE)
	_board(at + Vector3.DOWN * 0.8, Vector3(1.53, 0.095, 0.35), WHITE)
	if flowers:
		var box := at + Vector3(0, -0.72, -0.22)
		_board(box, Vector3(1.25, 0.22, 0.26), TIMBER)
		for i in 7:
			var p := box + Vector3(i * 0.17 - 0.51, 0.16 + 0.06 * (i % 2), 0)
			_leaves.append([Transform3D(Basis.from_scale(Vector3.ONE * 0.26), p), Color("58923e")])
			_leaves.append([Transform3D(Basis.from_scale(Vector3.ONE * 0.15), p + Vector3(0, 0.08, -0.09)),
					Color("ff5060") if i % 2 else Color("ffd545")])


func _linden(at: Vector3) -> void:
	_board(at + Vector3.UP * 1.7, Vector3(0.39, 3.4, 0.39), TIMBER)
	var trunk := BoxShape3D.new()
	trunk.size = Vector3(0.39, 3.4, 0.39)
	_collision(at + Vector3.UP * 1.7, trunk)
	for i in 6:
		var p := at + Vector3(1.09 * sin(i * 2.4), 3.2 + 0.36 * i, cos(i * 2.4))
		_leaves.append([Transform3D(Basis.from_scale(Vector3(2.85, 2.74, 2.48)), p),
				Color("417935").lerp(Color("a2c941"), i / 5.0)])


func _drum(y: float, h: float, base: float, top: float, paint: Color) -> void:
	var drum := CylinderMesh.new()
	drum.height = h
	drum.bottom_radius = base
	drum.top_radius = top
	drum.radial_segments = 24
	drum.material = _material(paint)
	var view := MeshInstance3D.new()
	view.mesh = drum
	view.position = LIGHT + Vector3.UP * y
	add_child(view)


func _beacon() -> void:
	var wall := CylinderShape3D.new()
	wall.height = 14
	wall.radius = 2.48
	_collision(LIGHT + Vector3.UP * 7, wall)
	_drum(0.33, 0.66, 2.57, 2.57, SLATE)
	_drum(7, 13, 2.42, 1.69, WHITE)
	_drum(13.25, 0.62, 1.74, 2.32, WHITE)
	_drum(13.65, 0.24, 2.48, 2.48, SLATE)
	_drum(14.22, 1, 1.55, 1.55, LAMP)
	_drum(15.48, 1.56, 1.46, 1.46, Color("ffcc64"))
	_drum(16.36, 0.24, 1.69, 1.69, SLATE)
	_drum(16.92, 0.96, 1.84, 0.3, LAMP)
	_drum(17.45, 0.26, 0.34, 0.34, SLATE)
	for i in 16:
		var a := i * TAU / 16.0
		var outward := Vector3(sin(a), 0, cos(a))
		_board(LIGHT + outward * 1.45 + Vector3.UP * 15.48, Vector3(0.095, 1.56, 0.11), LAMP, 0, a)
		_board(LIGHT + outward * 2.29 + Vector3.UP * 14.22, Vector3(0.07, 1.1, 0.07), SLATE, 0, a)
		for h in [14.2, 14.76]:
			var edge := outward.rotated(Vector3.UP, PI/16) * 2.25
			_board(LIGHT + edge + Vector3.UP * h, Vector3(0.93, 0.07, 0.07), SLATE, 0, a + PI/16)
	for i in 4:
		var p := LIGHT + Vector3(2.39 - i * 0.155, 1.7 + i * 2.8, 0)
		_board(p, Vector3(0.22, 2.4 if i == 0 else 1.19, 1.29 if i == 0 else 0.67), SLATE)
		_board(p + Vector3(0.12, 0.36, 0), Vector3(0.04, 0.35, 0.51), Color("5c99aa"))
	_drum(19.11, 3.44, 0.055, 0.055, SLATE)
	_drum(20.86, 0.2, 0.12, 0.12, GOLD)
	var stripes := [LAMP, WHITE, Color("194c97")]
	for i in 8:
		var a := LIGHT + Vector3(0.48 * i, 20.35, sin(i * 0.9) * 0.28)
		var b := LIGHT + Vector3(0.48 * (i + 1), 20.35, sin((i + 1) * 0.9) * 0.28)
		for k in 3:
			_board((a + b)/2 - Vector3.UP * k * 0.73, Vector3(a.distance_to(b) + 0.01, 0.73, 0.05),
					stripes[k], 0, -atan2(b.z - a.z, b.x - a.x))
