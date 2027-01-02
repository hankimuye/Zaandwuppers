extends "res://campaign/sand_sculpt.gd"
## Rising strata of sand, with wind-polished shells on the outside of each arm.
## Local +Z faces the player. The upper rig floats just below the weak-zone seam.
static var _parts := {}


func meshes() -> Dictionary:
	if _parts.is_empty():
		_mask()
		_crown()
		_hands()
		_funnel()
	return _parts


func _mask() -> void:
	# The breast rises into a deep overhang above the two eye sockets.
	_loft([[-0.06,0,0,0.28,0.23,0.34], [0.07,0,0,0.55,0.46,0.56],
			[0.26,0,0,0.58,0.455,0.63], [0.47,0,0,0.665,0.481,0.69],
			[0.67,0,0,0.66,0.54,0.71], [0.83,0,0,0.66,0.56,0.61],
			[1.04,0,0,0.58,0.51,0.79], [1.24,0,0,0.32,0.34,0.86],
			[1.32,0,0,0.01,0.01,0.98]], _frame(Vector3.ZERO,Vector3.UP,Vector3.FORWARD), Finish.SAND, 32)
	for s in [-1,1]:
		var eye := Vector3(s*0.244,0.721,0.55)
		var axis := Vector3(s,0.36,-0.43)
		_loft([[-0.225,0,0,0.002,0.002,0.3], [-0.13,0,0,0.086,0.086,0.62],
				[0,0,0,0.112,0.11,0.74], [0.14,0,0,0.078,0.094,0.62],
				[0.25,0,0.04,0.003,0.005,0.51]], _frame(eye,axis), Finish.SOCKET)
		_loft([[-0.286,0,0,0.022,0.017,0.73], [-0.178,0,0.013,0.133,0.098,1.05],
				[0,0,0.044,0.18,0.115,1], [0.22,0,0.053,0.19,0.106,0.93],
				[0.49,0,0.068,0.158,0.094,1.02], [0.71,0,0.15,0.031,0.03,1],
				[0.74,0,0.19,0.003,0.002,1]], _frame(eye + Vector3(0,0.087,-0.022), Vector3(s,0.26,-0.68)))
		# Cut the cheek in two scalloped layers. The hollow stays dark at a distance.
		for i in 2:
			var start := eye + Vector3(0,-0.108 - 0.146*i,-0.044)
			_loft([[-0.233,0,-0.041,0.047,0.063,0.46], [-0.11,0,-0.023,0.099,0.102,0.72],
					[0.06,0,0,0.131,0.088,0.91], [0.34,0,0.05,0.121,0.1,0.83],
					[0.51,0,0.075,0.107,0.053,0.96], [0.64,0,0.13,0.003,0.002,0.91]],
					_frame(start,Vector3(s,0.26,-0.68)))
		for i in 3:
			var at := Vector3(0.49*s,0.685 - 0.14*i,0.34)
			_mussel(at, at + Vector3(s*(0.43-0.017*i),0.264-0.136*i,-0.59),
					0.121,Vector3(s,0.68,0.6))
	# Projecting keel shelters the inner corners of the eyes.
	_loft([[0,0,0,0.169,0.114,0.74], [0.2,0,0,0.226,0.122,0.98],
			[0.39,0,0,0.148,0.13,1.03], [0.52,0,-0.055,0.074,0.107,0.91],
			[0.633,0,-0.10,0.052,0.072,0.835], [0.737,0,-0.173,0.007,0.009,0.72]],
			_frame(Vector3(0,1.097,0.334), Vector3(0,-0.73,0.88)))
	_parts[&"mask"] = _finish_mesh()
	for s in [-1,1]:
		_loft([[-0.167,0,0.009,0.001,0.001,0.4], [-0.08,0,-0.012,0.025,0.024,0.91],
				[-0.006,0,-0.013,0.025,0.027,1.05], [0.1,0,0,0.018,0.023,1.08],
				[0.166,0,0.041,0.002,0.001,0.56]], _frame(Vector3(s*0.257,0.717,0.654),
				Vector3(s,0.36,-0.43)), Finish.IRIS, 12)
	_parts[&"eyes"] = _finish_mesh()


func _crown() -> void:
	# The swept banks turn in the same direction as the sand below the waist.
	for i in 7:
		var theta := TAU * i / 7
		var ray := Vector3(sin(theta),0,cos(theta))
		var path := Vector3(cos(theta),0,-sin(theta))
		var sweep := _frame(ray * 0.21, path)
		_loft([[-0.39,0.105,0.002,0.04,0.01,0.43], [-0.31,0.065,0.04,0.191,0.123,0.61],
				[-0.19,-0.01,0.065,0.288,0.194,0.98], [0,-0.105,0.134,0.312,0.185,0.94],
				[0.29,-0.165,0.198,0.266,0.159,1.01], [0.497,-0.173,0.234,0.192,0.122,0.86],
				[0.69,-0.097,0.29,0.117,0.091,1.04], [0.755,0.018,0.355,0.061,0.044,1],
				[0.81,0.144,0.38,0.004,0.002,1.06]], sweep, Finish.SAND, 20)
		_mussel(ray*0.582 + Vector3.UP*0.066, ray*0.518 + path*0.644 + Vector3.UP*0.235,
				0.082,ray)
	_parts[&"crown"] = _finish_mesh()


func _hands() -> void:
	var arm := _frame(Vector3.ZERO,Vector3.DOWN,Vector3.BACK)
	# A broad shoulder and contracting biceps sweep back to the elbow.
	_loft([[-0.208,0,0,0.008,0.008,0.52],[-0.169,0,-0.009,0.136,0.127,0.74],
		[-0.1,0,-0.016,0.215,0.201,0.94],[0.015,0,-0.013,0.254,0.234,1],
		[0.116,0,-0.003,0.243,0.225,0.98],[0.172,0,0.017,0.205,0.199,0.9],
		[0.235,0,0.018,0.197,0.214,0.97],[0.318,0,0,0.17,0.184,0.94],
		[0.371,0,-0.024,0.151,0.145,0.81],[0.438,0,-0.038,0.142,0.137,0.75],
		[0.508,0,-0.045,0.086,0.101,0.83],[0.553,0,-0.046,0.006,0.007,0.55]],arm)
	_parts[&"arm"] = _finish_mesh()
	# Long forearm plates overlap the joint. The palm flares beyond
	# the cuff, carrying hooked shell tips in the spiral's direction.
	_loft([[-0.174,0,0,0.002,0.002,0.54],[-0.1,0,-0.007,0.122,0.127,0.68],
		[-0.038,0,-0.015,0.169,0.163,0.78],[0.057,0,-0.028,0.211,0.206,0.94],
		[0.139,0,-0.021,0.223,0.205,1],[0.201,0,-0.005,0.207,0.199,0.98],
		[0.27,0,0.003,0.184,0.165,0.87],[0.35,0,0.032,0.164,0.127,0.74],
		[0.425,0,0.044,0.209,0.137,0.94],[0.501,0,0.06,0.212,0.126,0.96],
		[0.558,0,0.068,0.174,0.089,0.79],[0.583,0,0.071,0.003,0.003,0.53]],arm)
	for i in range(-1,2):
		var length := 1.0 - 0.187 * absf(i)
		var finger := _frame(Vector3(0.107*i,-0.412,0.057),Vector3(i*0.34,-1,0.041),Vector3.BACK)
		_loft([[-0.03,0,0,0.066,0.052,0.58],[0.067,0,0,0.079,0.103,0.89],
				[0.176*length,0,0.012,0.078,0.093,0.98],[0.232*length,0,0.027,0.062,0.077,0.9],
				[0.28*length,0,0.064,0.068,0.086,1],[0.328*length,0,0.105,0.061,0.067,0.94],
				[0.362*length,0,0.153,0.044,0.049,0.83],[0.37*length,0,0.18,0.013,0.017,0.69]],
				finger,Finish.SAND,12)
		var talon := _frame(finger*Vector3(0,0.103,0.32*length),finger.basis.y,finger.basis.z)
		_loft([[0,0,0,0.039,0.029,0.58],[0.047,0,0.036,0.059,0.055,0.9],
			[0.097,0,0.062,0.052,0.045,1],[0.16,0,0.074,0.038,0.033,0.98],
			[0.223,0,0.07,0.021,0.016,0.86],[0.264,0,0.057,0.002,0.002,0.77]],
			talon,Finish.NACRE,10)
		_mussel(Vector3(i*0.123,-0.25,0.154),Vector3(i*0.19,0.238,0.182 - 0.105*absf(i)),
				0.092,Vector3(i*0.53,0,1))
	_loft([[0.233,0,0,0.169,0.16,0.57], [0.255,0,0,0.223,0.209,1.24],
			[0.325,0,0.02,0.212,0.192,1.21], [0.33,0,0.02,0.18,0.15,0.7]], arm, Finish.BRASS, 24)
	_parts[&"claw"] = _finish_mesh()


func _funnel() -> void:
	_loft([[0.01,0,0,0.113,0.107,0.45], [0.13,0,0,0.21,0.213,0.66],
			[0.44,0,0,0.274,0.273,0.81], [0.82,0,0,0.39,0.37,0.69],
			[1.14,0,0,0.558,0.496,0.51]], _frame(Vector3.ZERO, Vector3.UP, Vector3.FORWARD),
			Finish.SAND, 24)
	_helix(false)
	for i in 34:
		var a := i*2.39
		var y := 0.055 + fmod(0.314*i,0.84)
		var point := Vector3(0.47 + y*0.38 + sin(0.738*i)*0.064,y,0).rotated(Vector3.UP,a)
		var r := 0.017 + 0.01 * sin(2.4*i)
		_loft([[-r,0,0,0.003,0.003,0.87],[0,0,0,r,r*1.1,1.05],[r*1.6,0,0,0.001,0.001,0.84]],
				Transform3D(Basis.IDENTITY,point),Finish.SAND,6)
	_parts[&"tail"] = _finish_mesh()
	_helix(true)
	_parts[&"spiral"] = _finish_mesh()


# Raised spiral ridge and the glowing channel set into its outer edge.
func _helix(lit: bool) -> void:
	var sides := 12
	for i in 121:
		var t := i / 120.0
		var ray := Vector3(sin(t*TAU*2.37),0,cos(t*TAU*2.37))
		var fade := smoothstep(0,0.08,t)*smoothstep(0,0.08,1.0-t)
		var r := (0.214 + 0.294*t) + (0.113*fade if lit else 0.0)
		var mid := ray*r + Vector3.UP * (0.047 + t*0.973 + (0.019 if lit else 0.0))
		for j in sides:
			var a := j*TAU/sides
			var normal := ray*cos(a) + Vector3.UP*sin(a)
			var radius := 0.035 if lit else 0.121 * (1.0 + 0.079*sin(13*t+3*a))
			var n := _points.size()
			_points.append(mid + normal * radius * fade)
			_normals.append(normal)
			_finish.append(Vector2(Finish.AMBER if lit else Finish.SAND,0.83+0.21*sin(a)))
			_uv.append(Vector2(t,cos(a)))
			if i:
				var next := n+1 if j < sides-1 else n+1-sides
				_indices.append_array(PackedInt32Array([n-sides,next,n,n-sides,next-sides,next]))
