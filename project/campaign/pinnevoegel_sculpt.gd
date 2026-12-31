extends "res://campaign/sand_sculpt.gd"
## Swallowtail. Profiles give height and the inner/outer edges of each wing.
## The two hindwings narrow into separate, spoon-shaped streamers.
const FORE := [
	Vector3(-0.15, 0.22, 0.34), Vector3(-0.06, 0.04, 0.71), Vector3(0.13, 0, 1.02),
	Vector3(0.38, 0.075, 1.21), Vector3(0.66, 0.24, 1.30), Vector3(0.92, 0.48, 1.29),
	Vector3(1.13, 0.83, 1.33), Vector3(1.27, 1.26, 1.35), Vector3(1.28, 1.341, 1.347)]
const HIND := [
	Vector3(-1.27, 0.85, 0.86), Vector3(-1.15, 0.75, 0.90), Vector3(-1.03, 0.72, 0.82),
	Vector3(-0.84, 0.61, 0.75), Vector3(-0.73, 0.26, 0.79), Vector3(-0.56, 0.12, 0.95),
	Vector3(-0.35, 0.045, 1.11), Vector3(-0.07, 0.0, 1.09),
	Vector3(0.19, 0.01, 0.69), Vector3(0.23, 0.21, 0.32)]
const ROWS := 64
const COLS := 10
static var _parts := {}
static var hulls: Array[PackedVector3Array] = []
static var tails: Array[PackedVector3Array] = []


func meshes() -> Dictionary:
	if _parts.is_empty():
		_thorax()
		_mask()
		_feeler()
		for i in 4:
			_parts[StringName("wing%d" % i)] = _wing(i % 2 * 2 - 1, i >= 2)
	return _parts


func _wing(side: int, hind: bool) -> ArrayMesh:
	var skin := SurfaceTool.new()
	skin.begin(Mesh.PRIMITIVE_TRIANGLES)
	skin.set_color(Color.RED if hind else Color.BLACK)
	var hull := PackedVector3Array()
	var tail := PackedVector3Array()
	var profile := HIND if hind else FORE
	for row in ROWS + 1:
		var t := float(row) / ROWS
		var section := t * (profile.size() - 1)
		var k := mini(floori(section), profile.size() - 2)
		var line: Vector3 = profile[k].cubic_interpolate(profile[k + 1], profile[maxi(k - 1, 0)],
				profile[mini(k + 2, profile.size() - 1)], section - k)
		var scallop := sin(t * PI * 11.0)
		line.z -= 0.045 * scallop * scallop * smoothstep(0.22, 0.55, line.z - line.y)
		for col in COLS + 1:
			var u := float(col) / COLS
			var x := lerpf(line.y, line.z, u)
			var z := 0.087 * sin(PI * x * 0.91) - 0.056 * line.x * line.x + 0.021 * u * u * scallop
			var p := Vector3(side * x, line.x, z)
			skin.set_uv(Vector2(x, line.x))
			skin.set_uv2(Vector2(u, t))
			skin.add_vertex(p)
			if row % 4 == 0 and col % 5 == 0:
				for offset in [-0.039, 0.039]:
					var point: Vector3 = p + Vector3.BACK * offset
					if not hind or line.x >= -0.81:
						hull.append(point)
					if hind and line.x < -0.68 and x > 0.54:
						tail.append(point)
			if row > 0 and col > 0:
				var n := row * (COLS + 1) + col
				var a := n - COLS - 2
				var b := n - 1 if side > 0 else a + 1
				var c := a + 1 if side > 0 else n - 1
				for id in [a, b, n, a, n, c]:
					skin.add_index(id)
	hulls.append(hull)
	if hind:
		tails.append(tail)
	skin.generate_normals()
	return skin.commit()


func _spur(root: Vector3, end: Vector3, radius: float, finish: int) -> void:
	var length := root.distance_to(end)
	var up := Vector3.BACK if absf((end - root).normalized().y) > 0.88 else Vector3.UP
	_loft([[0, 0, 0, radius * 0.57, radius * 0.74, 0.6],
			[0.34 * length, 0, 0, radius, radius, 1],
			[0.83 * length, 0, 0, radius * 0.59, radius * 0.46, 1.18],
			[length, 0, 0, 0.001, 0.001, 0.9]], _frame(root, end - root, up), finish, 10)


func _thorax() -> void:
	_loft([[-0.48, 0, -0.047, 0.11, 0.13, 0.50], [-0.31, 0, 0, 0.25, 0.27, 0.83],
			[-0.10, 0, 0, 0.324, 0.34, 1.0], [0.11, 0, 0, 0.31, 0.32, 1],
			[0.26, 0, 0, 0.21, 0.21, 0.69], [0.36, 0, 0, 0.044, 0.037, 0.38]],
			Transform3D.IDENTITY, Finish.SAND, 24)
	for i in 6:
		var r := 0.19 - 0.021 * i
		var tip := Vector3(0, -0.19 - 0.106 * i, -0.25 - 0.088 * i)
		_loft([[-0.085, 0, 0, r * 0.46, r * 0.52, 0.46], [-0.033, 0, 0, r, r, 1.11],
				[0.064, 0, 0, r * 0.91, r * 0.92, 0.95], [0.122, 0, 0, r * 0.60, r * 0.63, 0.44]],
				_frame(tip, Vector3(0, 1, 0.84)), Finish.PLUME if i % 2 == 0 else Finish.BRASS)
	for s in [-1, 1]:
		# The six legs gather into a basket under the chest.
		for j in 3:
			var hip := Vector3(0.16 * s, -0.09, 0.19 - j * 0.15)
			var knee := Vector3(s * (0.39 + 0.042 * j), -0.24 - 0.041 * j, 0.26 - j * 0.22)
			var foot := Vector3(s * (0.21 + 0.102 * j), -0.51 - 0.065 * j, 0.37 - j * 0.30)
			_spur(hip, hip.lerp(knee, 1.24), 0.053, Finish.SAND)
			_spur(knee, knee.lerp(foot, 1.13), 0.035, Finish.PLUME)
			_spur(foot, foot + Vector3(-s * 0.067, -0.03, 0.13), 0.019, Finish.BRASS)
		for j in 6:
			var x := sin(j * 0.65)
			var root := Vector3(0.17 * s, 0.139, 0.21 - j * 0.078)
			_spur(root, Vector3((0.42 - 0.04 * x) * s, -0.16 - 0.11 * x, root.z - 0.14), 0.09, Finish.SAND)
	_parts[&"thorax"] = _finish_mesh()


func _mask() -> void:
	_loft([[-0.28, 0, 0, 0.011, 0.015, 0.48], [-0.15, 0, 0.02, 0.27, 0.26, 0.81],
			[0.023, 0, 0.02, 0.34, 0.30, 1.19], [0.18, 0, 0, 0.286, 0.23, 1.04],
			[0.28, 0, -0.036, 0.13, 0.15, 0.91], [0.346, 0, -0.113, 0.029, 0.051, 0.66]],
			Transform3D.IDENTITY, Finish.SAND, 24)
	for s in [-1, 1]:
		var brow := _frame(Vector3(0.192 * s, 0, 0.202), Vector3(s, 0.46, -0.74))
		_loft([[-0.18, 0, 0, 0.013, 0.015, 0.44], [-0.086, 0, 0, 0.096, 0.106, 0.82],
				[0.042, 0, 0, 0.128, 0.15, 0.94], [0.171, 0, 0, 0.113, 0.121, 0.74],
				[0.205, 0, 0, 0.01, 0.016, 0.62]], brow, Finish.SOCKET)
		_loft([[-0.207, 0, 0.073, 0.014, 0.015, 0.5], [-0.11, 0, 0.104, 0.095, 0.076, 0.93],
				[0.06, 0, 0.154, 0.125, 0.13, 1.25], [0.23, 0, 0.204, 0.073, 0.067, 1.0],
				[0.37, 0, 0.24, 0.008, 0.008, 1.32]], brow, Finish.SAND)
		_spur(Vector3(s * 0.061, 0.097, 0.33), Vector3(s * 0.41, 0.365, 0.061), 0.035, Finish.BRASS)
		_spur(Vector3(s * 0.118, -0.089, 0.201), Vector3(s * 0.069, -0.249, 0.384), 0.061, Finish.PLUME)
		for j in 3:
			var cheek := Vector3(s * (0.40 - j * 0.046), -0.22 - j * 0.052, 0.070)
			_spur(Vector3(s * 0.21, -0.073, 0.124), cheek, 0.068, Finish.SAND)
	_parts[&"mask"] = _finish_mesh()
	for shut in [false, true]:
		for s in [-1, 1]:
			var r := 0.012 if shut else 0.082
			var eye := _frame(Vector3(0.192 * s, 0, 0.246), Vector3(s, 0.46, -0.74))
			_loft([[-0.122, 0, 0, 0.056, 0.002, 0.71], [-0.07, 0, 0, 0.093, r * 0.76, 1.22],
					[0.041, 0, 0, 0.116, r, 1.09], [0.16, 0, 0.039, 0.077, 0.009, 0.74]],
					eye, Finish.SAND if shut else Finish.AMBER)
		_parts[&"closed" if shut else &"eyes"] = _finish_mesh()


func _feeler() -> void:
	# Each curved antenna ends in a luminous club.
	_loft([[0, 0, 0, 0.032, 0.034, 0.64], [0.23, 0.024, 0, 0.019, 0.019, 1],
			[0.44, 0.113, 0.012, 0.016, 0.016, 1.1], [0.58, 0.231, 0.036, 0.017, 0.018, 1.22],
			[0.68, 0.409, 0.052, 0.021, 0.022, 1]],
			_frame(Vector3.ZERO, Vector3.UP, Vector3.FORWARD), Finish.PLUME, 9)
	var start := Vector3(0.39, 0.665, -0.052)
	_spur(start, start + Vector3(0.184, 0.097, -0.012), 0.057, Finish.BRASS)
	_spur(start + Vector3(0.052, 0.028, 0.016), start + Vector3(0.145, 0.078, 0.017),
			0.036, Finish.AMBER)
	_parts[&"feeler"] = _finish_mesh()
