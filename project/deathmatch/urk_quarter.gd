extends "res://levels/urk_shore.gd"
## Reuse the island's carpentry, windows and summer lindens in a playable
## neighbourhood. Each detached house has two dressed gables and solid slopes.
const Kotter := preload("beam_trawler.gd")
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
		angle := 0.0, open_front := false) -> void:
	var first := _boards.size()
	var flowers := _leaves.size()
	var paint: Color = CLADDING[style % CLADDING.size()]
	var roof := TERRACOTTA.lightened((style % 4) * 0.045) if style % 3 else SLATE
	var eaves := 3.32 + 0.28 * (style % 4)
	var rise := 2.67 + 0.43 * (style % 2)
	var pose := Transform3D(Basis(Vector3.UP, angle + (PI/2 if sideways else 0.0)), Vector3(x, 0, z))
	if open_front:
		_open_storey(pose, paint, eaves, rise)
	else:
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
		_gable(style, paint, eaves, rise, side, open_front and side < 0)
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


# The loft keeps the pitched roof collider. Below it a player can pass
# between the folded doors and a level can continue through the floor.
func _open_storey(pose: Transform3D, paint: Color, eaves: float, rise: float) -> void:
	gabled_hull(pose.translated_local(Vector3.UP * 2.88), 3, eaves - 2.88, rise)
	_board(Vector3.UP * (eaves + 2.88)/2, Vector3(5.96, eaves - 2.88, 8), paint.darkened(0.16))
	_panel(pose, Vector3(0, 1.44, 3.85), Vector3(6, 2.88, 0.3), paint)
	_board(Vector3(0, 2.9, -4.1), Vector3(3.21, 0.21, 0.3), WHITE)
	for s: int in [-1, 1]:
		_panel(pose, Vector3(2.85*s, 1.44, -0.15), Vector3(0.3, 2.88, 7.7), paint)
		_panel(pose, Vector3(2.2*s, 1.44, -3.85), Vector3(1.6, 2.88, 0.31), paint)
		_board(Vector3(1.46*s, 1.44, -4.1), Vector3(0.15, 2.88, 0.26), WHITE)
		var leaf := Vector3(2.2*s, 1.38, -4.1)
		_board(leaf, Vector3(1.3, 2.72, 0.14), SLATE)
		for j in 7:
			_board(leaf + Vector3((j-3)*0.175, 0, -0.08), Vector3(0.17, 2.64, 0.05), paint)
		_board(leaf, Vector3(2.39, 0.12, 0.29), WHITE, -1.08*s)
		for y in [-1.06, 1.06]:
			_board(leaf + Vector3.UP*y, Vector3(1.25, 0.16, 0.3), WHITE)
			_board(leaf + Vector3(-0.49*s, y, -0.16), Vector3.ONE*0.095, GOLD, PI/4)
		_board(Vector3(2.85*s, 0.19, 0), Vector3(0.35, 0.38, 8.1), SLATE)
		for j in 4:
			_board(Vector3(2.61*s, 1.42, 2*j-3), Vector3(0.2, 2.84, 0.19), TIMBER)
	for j in 4:
		_board(Vector3(0, 2.79, 2*j-3), Vector3(5.4, 0.22, 0.23), TIMBER)


func _panel(pose: Transform3D, at: Vector3, size: Vector3, tint: Color) -> void:
	_board(at, size, tint)
	var box := BoxShape3D.new()
	box.size = size
	var collider := CollisionShape3D.new()
	collider.shape = box
	collider.transform = pose.translated_local(at)
	add_child(collider)


func _gable(style: int, paint: Color, eaves: float, rise: float, side: int, open := false) -> void:
	var first := _boards.size()
	var flowers := _leaves.size()
	for j in ceili((eaves + rise) / 0.24):
		var y := 0.12 + j * 0.24
		var width := 5.94 * (1.0 - maxf(0, y - eaves) / rise)
		if width > 0.0 and (not open or y > 2.88):
			_board(Vector3(0, y, -4.01), Vector3(width, 0.239, 0.064), paint.lightened(0.022 * (j % 2)))
	for edge in [-2.92, 2.92]:
		_board(Vector3(edge, eaves/2, -4.07), Vector3(0.12, eaves, 0.1), WHITE)
	_board(Vector3(0, eaves, -4.07), Vector3(5.95, 0.13, 0.14), WHITE)
	_window(Vector3(0, eaves + 1.05, -4.08), false)
	if open:
		return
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


# The playable berths and distant fleet share the same vessel. The position
# is the waterline amidships. Westhaven has less room between its ramps.
func cutter(x: float, z: float, number: int, yaw: float, length := 16.8, backdrop := false) -> void:
	var boat := Kotter.new()
	boat.name = "DistantKotter" if backdrop else "UK%d" % number
	boat.position = Vector3(x, -0.86, z)
	boat.rotation.y = yaw
	boat.build(number == 45, not backdrop, length)
	add_child(boat, true)
