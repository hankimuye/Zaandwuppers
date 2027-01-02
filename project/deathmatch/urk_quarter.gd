extends "res://levels/urk_shore.gd"
## Reuse the island's carpentry, windows and summer lindens in a playable
## neighbourhood. Each detached house has two dressed gables and solid slopes.
const CLADDING := [Color("175d52"), Color("a0503f"), Color("264656"),
		Color("426b68"), Color("d7b889"), Color("782e26"), Color("254c34")]
const TAR := Color("242e31")
const TERRACOTTA := Color("b84927")


func _ready() -> void:
	# The arena supplies the streets and its own tower.
	pass


func finish() -> void:
	var foliage := SphereMesh.new()
	foliage.radial_segments = 8
	foliage.rings = 3
	_batch(foliage, _leaves)
	_batch(BoxMesh.new(), _boards)


# Assemble at the origin and place the whole group of instances at once.
func _place(parts: Array, first: int, pose: Transform3D) -> void:
	for i in range(first, parts.size()):
		parts[i][0] = pose * parts[i][0]


func linden(at: Vector3) -> void:
	_linden(at)


func gabled_hull(pose: Transform3D, half_width: float, eaves: float, rise: float) -> void:
	var hull := ConvexPolygonShape3D.new()
	var points := PackedVector3Array()
	for end in [-4.12, 4.12]:
		for side in [-half_width, half_width]:
			points.append(pose.basis * Vector3(side, 0, end))
			points.append(pose.basis * Vector3(side, eaves, end))
		points.append(pose.basis * Vector3(0, eaves + rise, end))
	hull.points = points
	_collision(pose.origin, hull)


func home(x: float, z: float, style: int, sideways := false, backdrop := false,
		angle := 0.0) -> void:
	var first := _boards.size()
	var flowers := _leaves.size()
	var paint: Color = CLADDING[style % CLADDING.size()]
	var roof := TERRACOTTA.lightened((style % 4) * 0.045) if style % 3 else SLATE
	var eaves := 3.32 + 0.28 * (style % 4)
	var rise := 2.67 + 0.43 * (style % 2)
	var pose := Transform3D(Basis(Vector3.UP, angle + (PI/2 if sideways else 0.0)), Vector3(x, 0, z))
	if not backdrop:
		gabled_hull(pose, 3, eaves, rise)
	_board(Vector3.UP * eaves/2, Vector3(5.96, eaves, 8), paint.darkened(0.16))
	_board(Vector3.UP * 0.19, Vector3(6, 0.38, 8.15), SLATE)
	for side in [-1, 1]:
		var tilt: float = -side * atan2(rise, 3.0)
		var middle := Vector3(1.5 * side, eaves + rise/2, 0)
		var length := Vector2(3.0, rise).length() + 0.26
		_board(middle, Vector3(length, 0.22, 8.6), roof, tilt)
		for j in 11:
			var edge := middle + Vector3(3.0 * side, -rise, 0) * (j / 11.0 - 0.45)
			_board(edge + Vector3.UP * 0.15, Vector3(0.09, 0.09, 8.56), roof.darkened(0.18), tilt)
		for end in [-1, 1]:
			_board(middle + Vector3(0, -0.07, 4.29 * end), Vector3(length, 0.25, 0.14), WHITE, tilt)
		_board(Vector3(side * 3.07, eaves, 0), Vector3(0.16, 0.2, 8.55), WHITE)
		_gable(style, paint, eaves, rise, side)
		if not backdrop:
			var start := _boards.size()
			for along in [-2.5, 0, 2.5]:
				_window(Vector3(along, 1.64, -3.015), false)
			_place(_boards, start, Transform3D(Basis(Vector3.UP, side * PI/2), Vector3.ZERO))
	_board(Vector3.UP * (eaves + rise), Vector3(0.29, 0.23, 8.72), roof)
	var stack := Vector3(1.47, eaves + rise - 0.34, 2.31)
	_board(stack, Vector3(0.69, 2.53, 0.71), BRICK)
	_board(stack + Vector3.UP * 1.25, Vector3(0.8, 0.16, 0.84), SLATE)
	_place(_boards, first, pose)
	_place(_leaves, flowers, pose)


func _gable(style: int, paint: Color, eaves: float, rise: float, side: int) -> void:
	var first := _boards.size()
	var flowers := _leaves.size()
	for j in ceili((eaves + rise) / 0.24):
		var y := 0.12 + j * 0.24
		var width := 5.94 * (1.0 - maxf(0, y - eaves) / rise)
		if width > 0.0:
			_board(Vector3(0, y, -4.01), Vector3(width, 0.239, 0.064), paint.lightened(0.022 * (j % 2)))
	for edge in [-2.92, 2.92]:
		_board(Vector3(edge, eaves/2, -4.07), Vector3(0.12, eaves, 0.1), WHITE)
	_board(Vector3(0, eaves, -4.07), Vector3(5.95, 0.13, 0.14), WHITE)
	_window(Vector3(0, eaves + 1.05, -4.08), false)
	for i in 3:
		var x := 1.84 * (i - 1)
		if i == style % 3:
			var door := Vector3(x, 1.3, -4.08)
			_board(door, Vector3(1.45, 2.6, 0.13), WHITE)
			_board(door, Vector3(1.18, 2.38, 0.16), SLATE)
			_board(door + Vector3(0, 0.68, -0.09), Vector3(0.92, 0.69, 0.04), Color("77b9ca"))
			_board(door + Vector3(-0.4, -0.13, -0.12), Vector3.ONE * 0.13, GOLD)
			_board(door + Vector3(0, -1.19, -0.16), Vector3(1.64, 0.22, 0.39), SLATE)
		else:
			_window(Vector3(x, 1.67, -4.07), style % 2 == i % 2)
	if side > 0:
		var turn := Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)
		_place(_boards, first, turn)
		_place(_leaves, flowers, turn)


func heap(x: float, z: float, height: float) -> void:
	# Low, overlapping drifts on the seaward bank.
	for i in 7:
		var centre := Vector3(x + sin(i * 2.43) * height, -0.38, z + cos(i * 2.43) * height)
		var size := Vector3(3.6, 2.1 - i * 0.2, 2.7) * height
		_leaves.append([Transform3D(Basis.from_scale(size), centre), SAND.lightened(i * 0.032)])


func _wire(a: Vector3, b: Vector3, width: float, tint: Color) -> void:
	var basis := Basis.looking_at(b - a)
	var size := Vector3(width, width, a.distance_to(b))
	_boards.append([Transform3D(basis.scaled_local(size), (a + b)/2), tint])


# Fixed fishing cutters moored in the two slips. A low hull preserves shots
# across the water. Wheelhouses provide solid, visible crossfire cover.
func cutter(x: float, z: float, paint: Color, reverse: bool, moored := true) -> void:
	var first := _boards.size()
	var pose := Transform3D(Basis(Vector3.UP, PI if reverse else 0.0), Vector3(x, 0, z))
	for j in 23:
		var t := j / 22.0
		var beam := 4.12 - 3.75 * pow(t, 6.0) - 0.73 * pow(1 - t, 3.0)
		var deck := 0.54 + 0.74 * pow(t, 5.0)
		var middle := Vector3((j - 11) * 0.57, deck, 0)
		_board(middle - Vector3.UP, Vector3(0.58, 2, beam), paint)
		_board(middle - Vector3.UP * 0.21, Vector3(0.58, 0.13, beam + 0.04), WHITE)
		_board(middle, Vector3(0.58, 0.12, beam + 0.18), TAR)
		_board(middle + Vector3.UP * 0.065, Vector3(0.57, 0.05, beam * 0.83), TIMBER)
	var cabin := Vector3(-2.87, 1.86, 0)
	_board(cabin, Vector3(3.47, 2.64, 3.43), WHITE)
	_board(cabin + Vector3.UP * 0.4, Vector3(3.58, 0.89, 3.54), SLATE)
	for j in [-1, 0, 1]:
		_board(cabin + Vector3(j * 1.15, 0.4, 0), Vector3(0.09, 0.94, 3.58), WHITE)
		_board(cabin + Vector3(0, 0.4, j * 1.11), Vector3(3.62, 0.94, 0.09), WHITE)
	_board(cabin + Vector3.UP * 1.32, Vector3(3.92, 0.17, 3.91), paint)
	_board(cabin + Vector3(-0.74, 1.95, 0), Vector3(0.83, 1.12, 0.88), TAR)
	_board(cabin + Vector3(-0.74, 2.19, 0), Vector3(0.86, 0.22, 0.91), BRICK)
	if moored:
		var box := BoxShape3D.new()
		box.size = Vector3(3.52, 2.69, 3.46)
		_collision(pose * cabin, box)
		var hold := BoxShape3D.new()
		hold.size = Vector3(11.62, 1.66, 3.82)
		_collision(pose * Vector3(-0.45, -0.24, 0), hold)
	var mast := Vector3(2.55, 8.82, 0)
	_board(mast - Vector3.UP * 4.13, Vector3(0.24, 8.36, 0.24), TIMBER)
	_board(mast + Vector3.UP * 0.42, Vector3(0.08, 1.12, 0.08), TAR)
	_board(mast - Vector3.UP * 0.45, Vector3(0.12, 0.13, 3.19), WHITE)
	for side in [-1, 1]:
		var boom := Vector3(5.85, 6.42, 2.3 * side)
		_wire(mast, boom, 0.045, TAR)
		_wire(mast, Vector3(-5.72, 0.62, side * 1.76), 0.043, TAR)
		_wire(boom, Vector3(2.57, 1.86, side * 0.87), 0.17, GOLD)
		for j in 4:
			_board(Vector3(j * 0.66 - 0.59, 0.57, side * 2.23), Vector3(0.33, 0.74, 0.33),
					BRICK if j % 2 else WHITE)
	for j in 3:
		_board(mast + Vector3(-0.84, 0.77 - j * 0.32, 0), Vector3(1.71, 0.33, 0.044),
				[Color("c12d32"), WHITE, Color("234faf")][j])
	_place(_boards, first, pose)
