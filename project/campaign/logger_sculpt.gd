extends "res://campaign/sand_sculpt.gd"
## The shoulders roll up into a breaking dune, with a much darker, hollow
## underside. Build the parts once, independently of any one guard's pose.
const Face := preload("res://campaign/logger_head.gd")
const Legs := preload("res://campaign/logger_legs.gd")
const SECTIONS := 48
static var _parts := {}


func meshes() -> Dictionary:
	if _parts.is_empty():
		_parts.merge(Face.new().meshes())
		_parts.merge(Legs.new().meshes())
		_mantle()
		_parts[&"mantle"] = _finish_mesh()
	return _parts


func _mantle() -> void:
	# Belly, withers and haunches. The origin is at the centre of the rib cage.
	_loft([[-1.70,0,-0.27,0.07,0.07,0.43], [-1.57,0,-0.22,0.51,0.40,0.63],
			[-1.32,0,-0.18,0.78,0.55,0.82], [-0.88,0,-0.11,0.98,0.68,0.78],
			[-0.41,0,-0.07,1.10,0.80,0.73], [0.19,0,-0.02,1.16,0.91,0.82],
			[0.58,0,-0.01,1.06,0.86,0.72], [0.98,0,0.02,0.82,0.67,0.6],
			[1.23,0,0.07,0.24,0.38,0.41]], Transform3D.IDENTITY, Finish.SAND, 32)
	# Top and underside of each rib are independent, so the lip can curl
	# back on itself without filling in the hollow below it.
	_breaker([
		[1.68,0.28,-1.62,-0.22,0.11,0.55],
		[1.55,0.50,-1.58,0.14,0.55,0.75],
		[1.31,0.68,-1.35,0.40,0.84,0.85],
		[1.11,0.89,-0.98,0.51,0.98,0.91],
		[0.87,1.14,-0.52,0.66,1.00,1.01],
		[0.58,1.39,-0.22,0.84,0.93,1.03],
		[0.29,1.58,-0.12,1.05,0.86,1.04],
		[0.00,1.71,-0.17,1.24,0.78,1.04],
		[-0.31,1.79,-0.34,1.40,0.67,1.06],
		[-0.57,1.81,-0.56,1.51,0.62,1.04],
		[-0.81,1.77,-0.72,1.55,0.54,1.04],
		[-0.98,1.66,-0.89,1.54,0.41,1.12],
		[-1.08,1.53,-1.00,1.48,0.29,1.05],
		[-1.11,1.41,-1.09,1.40,0.16,1.03],
		[-1.11,1.37,-1.11,1.37,0.002,1.0]])
	# A second smaller curl trails beneath the first. Its hollow reads
	# against the sky from the side and against the darker back at an angle.
	_breaker([
		[1.18,0.34,-1.56,0.14,0.13,0.83],
		[0.91,0.74,-1.32,0.39,0.84,0.85],
		[0.56,1.07,-0.98,0.55,0.98,0.96],
		[0.16,1.26,-0.65,0.69,0.90,1.01],
		[-0.27,1.34,-0.55,0.80,0.80,0.95],
		[-0.61,1.36,-0.67,1.06,0.63,0.98],
		[-0.87,1.31,-0.82,1.14,0.48,1.07],
		[-1.04,1.19,-0.98,1.10,0.30,1.15],
		[-1.10,1.03,-1.09,1.03,0.10,0.97],
		[-1.10,1.01,-1.10,1.01,0.002,0.84]])
	# Smaller banks sweep out from the shoulders over the hind legs.
	for s in [-1, 1]:
		_breaker([
			[1.14,0.29,1.02,-0.01,0.07,0.71],
			[0.87,0.60,0.70,-0.37,0.33,0.98],
			[0.40,0.79,0.24,-0.29,0.48,1.05],
			[-0.08,0.81,-0.27,-0.33,0.49,1.09],
			[-0.57,0.71,-0.69,-0.44,0.47,1.01],
			[-0.98,0.59,-1.08,-0.50,0.43,0.99],
			[-1.30,0.43,-1.28,-0.39,0.36,1.0],
			[-1.52,0.32,-1.40,-0.23,0.29,1.1],
			[-1.67,0.05,-1.58,-0.11,0.19,0.96],
			[-1.69,-0.13,-1.68,-0.13,0.02,0.79]], s)
	# Eroded grains cling to the curled lip.
	for i in 17:
		var x := 0.18 * sin(i * 5.29)
		var r := 0.005 + 0.007 * (sin(1.34 * i) + 1.0)
		var p := Vector3(x, 1.386 - 0.058 * sin(2.07 * i) - 0.08 * absf(x), -1.099 + x*x*0.46)
		_loft([[-r,0,0,0.001,0.001,0.83], [0,0,0,r,r*1.22,1.02],
				[r,0,0,0.001,0.001,0.96]], Transform3D(Basis.IDENTITY, p), Finish.SAND, 6)


func _breaker(rows: Array, side := 0) -> void:
	var start := _points.size()
	for i in rows.size():
		var row: Array = rows[i]
		var t := float(i) / (rows.size() - 1)
		for j in SECTIONS:
			var a := TAU * j / SECTIONS
			var x := -cos(a)
			var y := sin(a)
			var channel := sin(13.0 * a + 0.61 * sin(4.0*t)) * 0.5 + 0.5
			var recess := pow(channel, 2.4)
			var wear := 0.014 * sin(a * 24 + i * 1.58) + 0.01 * sin(17*a - i * 0.92)
			var radial := 1.0 + wear - 0.14 * recess
			var v := 0.5 + 0.5 * y * radial
			var z := lerpf(row[2], row[0], v)
			var h := lerpf(row[3], row[1], v)
			var lateral: float = x * row[4] * radial
			if side:
				lateral += side * (0.72 + 0.105 * sin(PI * t))
				z -= lateral * lateral * 0.06
			else:
				z += lateral * lateral * (0.44 * t - 0.13)
				h -= lateral * lateral * (0.15 + 0.31 * t)
				h += (wear - 0.025 * recess) * minf(1.0, row[4] * 6.0)
			var light: float = row[5] * (1.0 - 0.43 * recess) * lerpf(0.37, 1.08, v)
			_points.append(Vector3(lateral, h, z))
			_uv.append(Vector2(t, x))
			_finish.append(Vector2(Finish.SAND, light))
	for i in rows.size():
		var row := start + i * SECTIONS
		for j in SECTIONS:
			var n := row + j
			var next := row + (j + 1) % SECTIONS
			var tangent := _points[next] - _points[row + (j + SECTIONS - 1) % SECTIONS]
			var forward := _points[n + SECTIONS if i + 1 < rows.size() else n]
			var back := _points[n - SECTIONS if i else n]
			_normals.append(tangent.cross(forward - back).normalized())
			if i:
				_indices.append_array(PackedInt32Array([n-SECTIONS, n, next, n-SECTIONS, next, next-SECTIONS]))
