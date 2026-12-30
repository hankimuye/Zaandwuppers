extends "res://campaign/sand_sculpt.gd"
## A low brass-bound scallop. The Korrel's rope sling, hands and feet fit this rig.
const Korrel := preload("res://campaign/korrel_sculpt.gd")
static var _parts := {}


func meshes() -> Dictionary:
	if _parts.is_empty():
		var shared := Korrel.new().meshes()
		for part in [&"body", &"fist", &"foot", &"link"]:
			_parts[part] = shared[part]
		_visor()
		_fan()
		_bracer()
		_ball()
	return _parts


func _visor() -> void:
	# One continuous shadow under the sandstone brim, split by the centre ridge.
	var upright := _frame(Vector3.ZERO, Vector3.UP, Vector3.FORWARD)
	_loft([[0.79,0,0,0.34,0.31,0.4], [0.91,0,0,0.56,0.415,0.8],
		[0.97,0,0,0.54,0.452,0.5], [1.13,0,0,0.47,0.41,0.7]],
		upright, Finish.SOCKET, 24)
	_loft([[1.063,0,0,0.46,0.46,0.51], [1.088,0,0,0.59,0.504,0.77],
		[1.19,0,0.012,0.55,0.45,0.95], [1.305,0,0.02,0.399,0.35,0.88],
		[1.373,0,0,0.249,0.234,0.61], [1.398,0,0,0.001,0.001,0.55]], upright, Finish.SAND, 24)
	for s in [-1.0, 1.0]:
		_loft([[-0.24,0,0,0.013,0.01,0.74], [-0.12,0,0,0.104,0.085,0.94],
			[0.046,0,0.023,0.127,0.089,0.88], [0.219,0,0.026,0.079,0.073,0.88],
			[0.36,0,0.076,0.006,0.008,0.64]],
			_frame(Vector3(0.226*s,0.855,0.395), Vector3(s,0.045,-0.58)))
		# Paired hooked valves meet beneath the bill like a crab's mouthparts.
		_mussel(Vector3(s*0.49,0.907,0.197), Vector3(s*0.085,0.755,0.598),
				0.092, Vector3(s*0.65,0.14,1))
		for i in 3:
			_mussel(Vector3(s*0.384,0.95+0.06*i,0.338),
					Vector3(s*(0.63+0.037*i),0.736+0.17*i,-0.272),0.132,Vector3(s,0.3,0.11))
	_loft([[0,0,0,0.134,0.032,0.75], [0.19,0,0,0.17,0.13,0.94],
		[0.336,0,-0.023,0.098,0.104,0.84], [0.45,0,-0.058,0.033,0.059,0.91],
		[0.502,0,-0.115,0.003,0.006,0.72]],
		_frame(Vector3(0,1.245,0.209), Vector3(0,-0.72,0.89)))
	_parts[&"visor"] = _finish_mesh()
	for s in [-1.0,1.0]:
		_loft([[-0.149,0,0,0.003,0.004,0.61], [-0.075,0,0,0.035,0.033,1],
			[0.045,0,0,0.036,0.031,1], [0.166,0,0,0.004,0.003,0.72]],
			_frame(Vector3(0.236*s,1.01,0.4), Vector3(s,0.214,-0.46)), Finish.AMBER, 10)
	_parts[&"eyes"] = _finish_mesh()


func _fan() -> void:
	# Eleven flutes share a cupped shell. Turn the brass lip over to the reverse.
	var profile := [[0.05,0,0.51], [0.33,0.068,0.67], [0.67,0.113,0.92],
			[0.885,0.061,0.98], [0.91,0.05,0.69], [0.91,0.05,0.74],
			[0.933,0.079,1.0], [1.0,0.032,0.99], [1.0,-0.031,0.83],
			[0.906,-0.005,0.82], [0.906,-0.005,0.71], [0.66,0.035,0.81],
			[0.33,-0.01,0.65], [0.05,-0.07,0.51]]
	const STEPS := 88
	for row in profile.size():
		var radius: float = profile[row][0]
		var finish := Finish.BRASS if row >= 5 and row < 10 else Finish.NACRE
		for i in STEPS + 1:
			var u := (i - STEPS * 0.5) / (STEPS * 0.5)
			var angle := 1.31 * u
			var ridge := 0.5 - 0.5 * cos(i * PI / 4)
			var chip := 0.082 if i == 21 or i == 57 or i == 58 else 0.0
			var reach := radius * (0.894 + 0.071 * ridge + 0.022 * sin(18*u) - chip)
			var depth := radius * (0.091 * ridge - 0.17 - 0.18 * u*u)
			_points.append(Vector3(sin(angle) * reach, cos(angle) * reach, profile[row][1] + depth))
			_uv.append(Vector2(radius * 0.89, u))
			_finish.append(Vector2(finish, profile[row][2] * (0.63 + 0.37 * ridge)))
			if row > 0 and i > 0 and row != 5 and row != 10:
				var n := _points.size() - 1
				var p := n - (STEPS + 1)
				_indices.append_array(PackedInt32Array([p-1,n-1,n,p-1,n,p]))
	for n in _points.size():
		var i := n % (STEPS + 1)
		var tangent := _points[n + int(i < STEPS)] - _points[n - int(i > 0)]
		var previous := n - (STEPS + 1) if n > STEPS else n
		var next := n + STEPS + 1 if n + STEPS + 1 < _points.size() else n
		var radial := _points[next] - _points[previous]
		_normals.append(tangent.cross(radial).normalized())
	for s in [-1.0,1.0]:
		for i in 3:
			_mussel(Vector3(0.23*s,0,0.17), Vector3((0.73+i*0.075)*s,0.06+0.126*i,-0.296),
					0.103, Vector3(s*0.42,1,1))
	_parts[&"fan"] = _finish_mesh()


func _bracer() -> void:
	var down := _frame(Vector3.ZERO, Vector3.DOWN, Vector3.BACK)
	_loft([[-0.109,0,0,0.024,0.031,0.52], [0,0,0,0.205,0.173,0.82],
		[0.21,0,0,0.161,0.142,1], [0.47,0,0,0.121,0.119,0.6]], down)
	_loft([[0.19,0,0,0.16,0.144,0.57], [0.21,0,0,0.182,0.164,0.95],
		[0.363,0,0,0.191,0.179,0.87], [0.39,0,0,0.139,0.139,0.71]], down, Finish.BRASS)
	for i in range(-1,2):
		_mussel(Vector3(0.092*i,0,0.117), Vector3(0.121*i,-0.314,0.181-0.035*absf(i)),
				0.072,Vector3(0.55*i,0,1))
	_parts[&"bracer"] = _finish_mesh()


func _ball() -> void:
	var rings := []
	for i in 13:
		var angle := PI * i/12
		var r := maxf(0.001, 0.2225 * sin(angle))
		rings.append([-0.2225*cos(angle),0,0,r,r,1])
	_loft(rings, Transform3D.IDENTITY, Finish.CLUMP, 18)
	# Match the loose clumps on the projectile at release. Bake them into this mesh.
	for i in 18:
		var y := (i - 8.5) / 9.0
		var radial := sqrt(1.0 - y*y)
		var at := Vector3(cos(i*2.4)*radial, y, sin(i*2.4)*radial) * 0.208
		var r := 0.026 + (i % 3) * 0.006
		_loft([[-r,0,0,0.001,0.001,1], [0,0,0,r,r,1], [r,0,0,0.001,0.001,1]],
				_frame(at, at), Finish.CLUMP, 6)
	_parts[&"ball"] = _finish_mesh()
