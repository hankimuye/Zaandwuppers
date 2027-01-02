extends "res://campaign/sand_sculpt.gd"
## The apien wears polished mussel shells over its ears and a brass-bound
## sling. Each joint has its own origin so long reaches can follow the wall.
const Korrel := preload("res://campaign/korrel_sculpt.gd")
const TAIL_LINKS := 28
const TAIL_STEP := 0.105
static var _parts := {}
static var tail_skin: Skin


func meshes() -> Dictionary:
	if _parts.is_empty():
		_head()
		_chest()
		_limbs()
		_tail()
		_parts[&"pinch"] = Korrel.new().meshes()[&"pinch"]
	return _parts


func _head() -> void:
	var up := _frame(Vector3.ZERO, Vector3.UP, Vector3.FORWARD)
	_loft([[-0.365,0,-0.09,0.049,0.05,0.49], [-0.29,0,-0.065,0.282,0.265,0.73],
		[-0.139,0,0,0.401,0.358,0.81], [0.023,0,0.018,0.431,0.375,0.84],
		[0.17,0,0.032,0.403,0.35,0.94], [0.304,0,0.048,0.307,0.259,0.94],
		[0.377,0,0.06,0.167,0.156,0.87], [0.391,0,0.073,0.013,0.019,0.76]],
		up, Finish.SAND, 24)
	for s in [-1,1]:
		_ear(s)
		# The dark mask wraps around the cheekbones. One brow arches higher.
		var eye := Vector3(0.167*s,0.041,0.309)
		_loft([[-0.207,0,0,0.018,0.032,0.42], [-0.139,0,0.01,0.078,0.109,0.73],
			[-0.017,0,0,0.098,0.157,0.95], [0.109,0,0,0.091,0.152,0.84],
			[0.202,0,-0.014,0.048,0.092,0.69], [0.264,0,-0.008,0.003,0.005,0.44]],
			_frame(eye,Vector3(s,0.155,-0.485)), Finish.SOCKET)
		_loft([[-0.189,0,0,0.007,0.008,0.59], [-0.117,0,0,0.071,0.066,0.78],
			[-0.029,0,0.013,0.09,0.074,0.99], [0.112,0,0.031,0.105,0.067,1],
			[0.209,0,0.023,0.062,0.039,0.89], [0.321,0,0.075,0.004,0.005,0.72]],
			_frame(eye+Vector3(0,0.111+0.013*s,0.022),Vector3(s,0.204,-0.553)))
		for i in 3:
			_loft([[0,0,0,0.011,0.016,0.56], [0.117,0,0.028,0.085,0.092,0.85],
				[0.198,0,0.035,0.077,0.068,0.94], [0.311,0,0,0.003,0.005,0.76]],
				_frame(Vector3(0.238*s,-0.041-i*0.057,0.24),Vector3(s,-0.24-i*0.36,-0.77)),
				Finish.SAND, 10)
	# A swept fan of crooked sand tufts with a split central crest.
	for i in range(-2,3):
		var tuft := _frame(Vector3(i*0.083,0.226,0.192-0.017*i*i),
				Vector3(-0.22+0.29*i,0.64-0.089*i*i,-1))
		_loft([[0,0,0,0.019,0.025,0.64], [0.149,0,0.031,0.112,0.126,0.83],
			[0.294,0,0.062,0.102,0.101,1], [0.401,0,0.062,0.066,0.057,0.95],
			[0.558-0.021*i*i,0,0.01,0.003,0.004,0.89]], tuft, Finish.SAND, 12)
	_muzzle()
	_parts[&"head"] = _finish_mesh()
	for s in [-1,1]:
		_loft([[-0.12,0,0,0.002,0.003,0.56], [-0.066,0,0,0.025,0.04,0.88],
			[0.006,0,0.004,0.032,0.054,1], [0.075,0,0.019,0.019,0.038,0.92],
			[0.131,0,0.043,0.002,0.002,0.63]], _eye_frame(s), Finish.IRIS, 12)
	_parts[&"eyes"] = _finish_mesh()
	for s in [-1,1]:
		_loft([[-0.101,0,0,0.003,0.004,0.51], [0,0,-0.035,0.018,0.013,0.81],
			[0.113,0,0,0.003,0.004,0.56]], _eye_frame(s), Finish.SAND, 10)
	_parts[&"closed"] = _finish_mesh()


func _eye_frame(s: int) -> Transform3D:
	return _frame(Vector3(0.177*s,0.047,0.411),Vector3(s,0.163,-0.481))


func _ear(s: int) -> void:
	# Return the shell rim inwards to make a scooped concha, then add a whorl.
	var ear := _frame(Vector3(0.442*s,0.009,0.005),Vector3(0.42*s,0.09,1))
	_loft([[-0.178,0,0,0.029,0.034,0.49], [-0.111,0,0,0.154,0.143,0.82],
		[-0.019,0,0.013,0.203,0.213,0.95], [0.037,0,0.012,0.209,0.218,1],
		[0.081,0,0,0.181,0.183,0.95], [0.067,0,0,0.141,0.147,0.77],
		[-0.029,0,0.012,0.106,0.103,0.59], [-0.05,0,0,0.011,0.011,0.42]],
		ear, Finish.NACRE, 20)
	_loft([[0.043,0,0,0.208,0.214,0.72], [0.078,0,0,0.209,0.209,0.96],
		[0.101,0,0,0.187,0.186,1], [0.077,0,0,0.164,0.164,0.84],
		[0.033,0,0,0.163,0.162,0.63]], ear, Finish.SAND, 20)
	_mussel(ear*Vector3(-s*0.077,-0.12,0.052),ear*Vector3(s*0.078,0.067,0.035),
		0.059,ear.basis.z)
	if s > 0:
		_loft([[-0.022,0,0,0.048,0.047,0.78], [0,0,0,0.073,0.074,0.9],
			[0.018,0,0,0.065,0.069,1], [0.019,0,0,0.043,0.049,0.91],
			[-0.022,0,0,0.048,0.047,0.67]],
			_frame(ear*Vector3(0.069,-0.217,0.097),Vector3(-0.31,0,1)),Finish.BRASS)


func _muzzle() -> void:
	# Separate upper and lower lips leave a crooked, dark seam.
	_loft([[0.179,0,-0.183,0.141,0.103,0.54], [0.324,0,-0.177,0.298,0.166,0.84],
		[0.439,0,-0.17,0.256,0.132,0.98], [0.506,0,-0.152,0.184,0.101,1],
		[0.53,0,-0.154,0.089,0.063,0.96], [0.539,0,-0.153,0.003,0.005,0.77]])
	_loft([[-0.238,0.15,0.071,0.002,0.006,0.32], [-0.201,0.092,0.043,0.024,0.018,0.79],
		[-0.111,0.026,0.007,0.034,0.023,0.81], [0,0,0,0.026,0.024,0.91],
		[0.11,0.024,0.008,0.035,0.019,0.8], [0.213,0.097,0.034,0.021,0.013,0.71],
		[0.239,0.143,0.064,0.003,0.004,0.45]],
		_frame(Vector3(0,-0.218,0.503),Vector3.RIGHT), Finish.SOCKET, 10)
	_loft([[0.418,0,-0.069,0.044,0.056,0.48], [0.5,0,-0.067,0.106,0.063,0.94],
		[0.563,0,-0.082,0.091,0.045,1], [0.594,0,-0.093,0.006,0.005,0.79]],
		Transform3D.IDENTITY, Finish.SOCKET, 12)
	for s in [-1,1]:
		_loft([[0,0,0,0.018,0.023,0.34], [0.045,0,0,0.021,0.014,0.24],
			[0.057,0,0,0.006,0.003,0.17]],
			_frame(Vector3(0.041*s,-0.088,0.53),Vector3(s*0.28,-0.1,1)),Finish.SOCKET,8)


func _chest() -> void:
	var up := _frame(Vector3.ZERO,Vector3.UP,Vector3.FORWARD)
	_loft([[-0.406,0,0,0.034,0.03,0.51], [-0.322,0,0,0.242,0.197,0.76],
		[-0.216,0,0,0.268,0.212,0.94], [-0.079,0,0.01,0.233,0.177,0.87],
		[0.128,0,0,0.327,0.222,0.96], [0.247,0,0,0.379,0.231,0.89],
		[0.367,0,0,0.292,0.202,0.56], [0.457,0,0,0.102,0.107,0.42]], up)
	var sling := _frame(Vector3(0,0.039,0),Vector3(-0.65,1,0),Vector3.FORWARD)
	_loft([[-0.112,0,0,0.329,0.204,0.49], [-0.081,0,0,0.356,0.248,0.85],
		[0,0,0,0.386,0.263,1], [0.084,0,0,0.398,0.261,0.89],
		[0.116,0,0,0.362,0.227,0.56]], sling, Finish.PLUME, 20)
	for s in [-1,1]:
		var h: float = 0.073*s
		var r: float = 0.379+0.022*s
		_loft([[h-0.017,0,0,r-0.02,0.247,0.64], [h,0,0,r+0.011,0.27,1],
			[h+0.016,0,0,r,0.253,0.76]], sling, Finish.BRASS, 20)
	var buckle := Vector3(-0.092,-0.019,0.251)
	_loft([[-0.049,0,0,0.079,0.074,0.58], [0.025,0,0,0.103,0.103,1],
		[0.052,0,0,0.092,0.091,1], [0.049,0,0,0.067,0.066,0.78],
		[0.032,0,0,0.058,0.059,0.52], [0.031,0,0,0.003,0.004,0.37]],
		_frame(buckle,Vector3(-0.25,0.06,1)),Finish.BRASS,12)
	_mussel(buckle+Vector3(-0.028,-0.055,0.035),buckle+Vector3(0.01,0.064,0.047),
		0.035,Vector3.BACK)
	_parts[&"chest"] = _finish_mesh()


func _limbs() -> void:
	# Each piece spans one joint interval. Broad roots overlap the next
	# segment even when the arm folds back to grip the wall.
	_loft([[-0.22,0,0,0.008,0.008,0.44],[-0.116,0,0,0.105,0.109,0.69],
		[0.05,0,0,0.144,0.138,0.82],[0.22,0,0.006,0.141,0.132,0.96],
		[0.39,0,0.008,0.108,0.116,0.88],[0.57,0,0.015,0.104,0.118,1],
		[0.75,0,0.009,0.089,0.099,0.87],[0.91,0,0,0.078,0.079,0.72],
		[1.04,0,0,0.082,0.083,0.82],[1.16,0,0,0.063,0.055,0.68],
		[1.21,0,0,0.003,0.004,0.56]],Transform3D.IDENTITY,Finish.SAND,14)
	_parts[&"arm"] = _finish_mesh()
	# Long flexors taper into a single cuff just above the palm.
	_loft([[-0.18,0,0,0.016,0.014,0.54],[-0.08,0,0,0.069,0.079,0.72],
		[0.055,0,0,0.094,0.094,0.83],[0.224,0,0.004,0.119,0.104,0.97],
		[0.33,0,0.006,0.114,0.111,1],[0.448,0,0.008,0.103,0.104,0.93],
		[0.61,0,0.003,0.082,0.084,0.86],[0.737,0,0,0.074,0.076,0.68],
		[0.883,0,0,0.073,0.07,0.69],[1.012,0,0,0.088,0.082,0.88],
		[1.123,0,0,0.009,0.009,0.57]],Transform3D.IDENTITY,Finish.SAND,14)
	_loft([[0.667,0,0,0.076,0.071,0.62],[0.682,0,0,0.10,0.097,0.91],
		[0.703,0,0,0.104,0.102,1.12],[0.744,0,0,0.095,0.093,0.88],
		[0.816,0,0,0.094,0.092,0.89],[0.846,0,0,0.099,0.096,1.09],
		[0.865,0,0,0.095,0.092,0.88],[0.879,0,0,0.071,0.072,0.64]],
		Transform3D.IDENTITY,Finish.BRASS,14)
	_parts[&"forearm"] = _finish_mesh()
	_loft([[-0.214,0,0,0.019,0.012,0.52],[-0.112,0,0,0.117,0.109,0.71],
		[0.053,0,0,0.153,0.144,0.82],[0.247,0,0.016,0.173,0.16,0.94],
		[0.454,0,0.014,0.161,0.16,1],[0.692,0,0.005,0.122,0.127,0.9],
		[0.882,0,0,0.095,0.098,0.74],[1.026,0,0,0.104,0.096,0.89],
		[1.14,0,0,0.072,0.068,0.74],[1.19,0,0,0.006,0.005,0.53]],
		Transform3D.IDENTITY,Finish.SAND,14)
	_parts[&"thigh"] = _finish_mesh()
	_loft([[-0.17,0,0,0.011,0.012,0.48],[-0.055,0,0,0.082,0.085,0.72],
		[0.11,0,0,0.101,0.094,0.9],[0.31,0,0.008,0.115,0.119,0.97],
		[0.48,0,0.009,0.102,0.111,1],[0.687,0,0.004,0.074,0.077,0.85],
		[0.853,0,0,0.067,0.071,0.73],[1.006,0,0,0.09,0.087,0.84],
		[1.137,0,0,0.005,0.005,0.54]],Transform3D.IDENTITY,Finish.SAND,12)
	_parts[&"calf"] = _finish_mesh()
	for s in [-1,1]:
		_grip(s)


func _grip(side: int) -> void:
	# The inner thumb opposes three fingers. The hollow of the palm
	# faces the wall and the small shell nails face the player.
	_loft([[-0.115,0,0,0.013,0.012,0.48], [-0.078,0,0,0.089,0.081,0.73],
		[-0.032,0,-0.009,0.125,0.111,0.85],[0.023,0,-0.018,0.133,0.124,0.97],
		[0.077,0,-0.013,0.109,0.088,0.95],[0.106,0,0,0.003,0.003,0.67]],
		Transform3D.IDENTITY, Finish.SAND, 12)
	for i in [-1,0,1]:
		var axis := Vector3(0.39*i,1,-0.1).normalized()
		var base := Vector3(0.075*i,0.044,-0.008)
		var frame := _frame(base,axis,Vector3.BACK)
		frame.basis.z *= 1.0 - 0.13*absf(i)
		_loft([[-0.045,0,0,0.027,0.035,0.58], [0.039,0,0.003,0.054,0.056,0.93],
			[0.078,0,0.009,0.048,0.046,1],[0.113,0,0.009,0.039,0.037,0.83],
			[0.145,0,0.004,0.041,0.04,0.95],[0.178,0,-0.016,0.044,0.044,1],
			[0.212,0,-0.037,0.036,0.037,0.94],[0.222,0,-0.049,0.003,0.004,0.78]],
			frame,Finish.SAND,10)
		_mussel(frame*Vector3(0,0.048,0.101),frame*Vector3(0,0.006,0.22),0.035,Vector3.BACK)
	var thumb := _frame(Vector3(-0.066*side,-0.037,0), Vector3(-side,0.21,-0.18),Vector3.BACK)
	_loft([[-0.06,0,0,0.021,0.025,0.6],[0.006,0,0,0.072,0.063,0.84],
		[0.054,0,0.012,0.064,0.055,0.95],[0.098,0,0.003,0.045,0.046,0.82],
		[0.14,0,-0.024,0.048,0.044,1],[0.165,0,-0.046,0.006,0.008,0.6]],
		thumb,Finish.SAND,10)
	_mussel(thumb*Vector3(0,0.048,0.081),thumb*Vector3(0,-0.02,0.175),0.03,Vector3.BACK)
	_parts[&"grip%d" % side] = _finish_mesh()


func _tail() -> void:
	# One continuous surface. A ring rides each sampled point on the curl.
	# Inverse bind transforms move each ring's centre to its bone origin.
	var rings := []
	var bones := PackedInt32Array()
	var weights := PackedFloat32Array()
	tail_skin = Skin.new()
	const SIDES := 12
	for i in TAIL_LINKS + 1:
		var t := float(i) / TAIL_LINKS
		var r := 0.046 + 0.073 * (1.0-t) * (1.0-t)
		r += 0.031 * smoothstep(0.76, 0.917, t) - 0.043 * smoothstep(0.92, 0.99, t)
		if i == TAIL_LINKS:
			r = 0.002
		var z := i * TAIL_STEP
		rings.append([z,0,0,r,r,lerpf(0.72,0.96,smoothstep(0,0.2,t))])
		tail_skin.add_bind(i,Transform3D(Basis.IDENTITY, Vector3.FORWARD*z))
		for j in SIDES:
			bones.append_array(PackedInt32Array([i,0,0,0]))
			weights.append_array(PackedFloat32Array([1,0,0,0]))
	_loft(rings,Transform3D.IDENTITY,Finish.SAND,SIDES)
	var arrays := _take_arrays()
	arrays[Mesh.ARRAY_BONES] = bones
	arrays[Mesh.ARRAY_WEIGHTS] = weights
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	_parts[&"tail"] = mesh
