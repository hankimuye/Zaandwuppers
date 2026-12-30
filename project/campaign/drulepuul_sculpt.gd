extends RefCounted
## A small library of lofted shell plates and articulated pieces, built once per scene load.
## Profiles run along local +Z. Each section gives distance, lateral offset, lift,
## half-width, half-height and the amount of light reaching the recess.
enum Finish { SAND, NACRE, SOCKET, AMBER }
static var _parts := {}
var _points := PackedVector3Array()
var _normals := PackedVector3Array()
var _uv := PackedVector2Array()
var _finish := PackedVector2Array()
var _indices := PackedInt32Array()


func meshes() -> Dictionary:
	if _parts.is_empty():
		_head()
		_pincer()
		_leg()
	return _parts


func _store(id: StringName) -> void:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = _points
	arrays[Mesh.ARRAY_NORMAL] = _normals
	arrays[Mesh.ARRAY_TEX_UV] = _uv
	arrays[Mesh.ARRAY_TEX_UV2] = _finish
	arrays[Mesh.ARRAY_INDEX] = _indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	_parts[id] = mesh
	_points.clear()
	_normals.clear()
	_uv.clear()
	_finish.clear()
	_indices.clear()


func _frame(at: Vector3, axis: Vector3, up := Vector3.UP) -> Transform3D:
	var z := axis.normalized()
	var x := up.cross(z).normalized()
	return Transform3D(Basis(x, z.cross(x), z), at)


func _loft(sections: Array, frame := Transform3D.IDENTITY, finish := Finish.SAND, sides := 16) -> void:
	var base := _points.size()
	for i in sections.size():
		var row: Array = sections[i]
		var along := float(i) / (sections.size() - 1)
		for j in sides:
			var a := TAU * j / sides
			var x := cos(a)
			var y := sin(a)
			var radius := 1.0
			if finish == Finish.SAND:
				# Worn ridges break up the outline without perturbing the joints.
				radius += 0.038 * sin(5 * a + along * 2.6) + 0.022 * cos(9 * a - i * 0.51)
			var vertex := Vector3(row[1] + row[3] * x * radius, row[2] + row[4] * y * radius, row[0])
			_points.append(frame * vertex)
			_uv.append(Vector2(along, x))
			_finish.append(Vector2(finish, row[5]))
	for i in sections.size():
		var start := base + i * sides
		for j in sides:
			var n := start + j
			var next := start + (j + 1) % sides
			var tangent := _points[next] - _points[start + (j + sides - 1) % sides]
			var path := _points[n if i == sections.size()-1 else n+sides] - _points[n if i == 0 else n-sides]
			_normals.append(tangent.cross(path).normalized())
			if i > 0:
				_indices.append_array(PackedInt32Array([n-sides, n, next, n-sides, next, next-sides]))


# Tapering, overlapping mussel valves. The growth lines follow each valve's own UVs.
func _mussel(hinge: Vector3, lip: Vector3, width: float, up := Vector3.UP) -> void:
	var length := hinge.distance_to(lip)
	_loft([[0, 0, 0, 0.002, 0.002, 0.46],
		[length*0.21, 0, width*0.19, width*0.61, width*0.29, 0.67],
		[length*0.47, 0, width*0.26, width*0.89, width*0.37, 0.95],
		[length*0.71, 0, width*0.2, width, width*0.30, 1],
		[length*0.89, 0, width*0.09, width*0.74, width*0.18, 1],
		[length, 0, 0, 0.002, 0.002, 1]], _frame(hinge, lip - hinge, up), Finish.NACRE, 12)


func _head() -> void:
	# A broad wedge, pulled into a keel between the two eye sockets.
	_loft([[-0.47,0,0.51,0.004,0.004,0.44], [-0.39,0,0.51,0.29,0.14,0.60],
		[-0.24,0,0.53,0.434,0.21,0.72], [-0.07,0,0.53,0.51,0.248,0.77],
		[0.14,0,0.525,0.5,0.236,0.71], [0.292,0,0.53,0.397,0.212,0.67],
		[0.403,0,0.52,0.285,0.175,0.55], [0.51,0,0.489,0.12,0.119,0.70],
		[0.579,0,0.428,0.022,0.047,0.88], [0.60,0,0.40,0.001,0.001,1]],
		Transform3D.IDENTITY, Finish.SAND, 28)
	for s in [-1.0, 1.0]:
		var out := Vector3(s * 0.92, 0.38, -0.37)
		var eye := Vector3(s * 0.185, 0.568, 0.438)
		_loft([[-0.154,0,0,0.002,0.002,0.28], [-0.085,0,0,0.065,0.057,0.45],
			[0.022,0,0,0.075,0.076,0.60], [0.124,0,0,0.056,0.039,0.38],
			[0.175,0,0,0.001,0.001,0.21]], _frame(eye, out), Finish.SOCKET)
		_loft([[-0.18,0,-0.029,0.002,0.001,0.80], [-0.126,0,-0.01,0.064,0.039,0.7],
			[-0.024,0,0,0.094,0.055,0.65], [0.135,0,-0.005,0.074,0.061,0.42],
			[0.223,0,0.005,0.001,0.001,0.48]], _frame(eye + Vector3(0,0.067,-0.028), out))
		_loft([[-0.23,0,0,0.001,0.003,0.98], [-0.12,0,0.002,0.047,0.062,0.89],
			[0.035,0,0,0.083,0.062,0.79], [0.165,0,0.03,0.121,0.086,0.52],
			[0.245,0,0.036,0.002,0.002,0.48]],
			_frame(Vector3(0.189*s,0.43,0.412), Vector3(s,0.23,-0.69)))
		_mussel(Vector3(0.32*s,0.496,-0.28), Vector3(0.083*s,0.43,-0.46), 0.076,
				Vector3(s*0.4,0.34,-1))
	_loft([[0,0,0,0.002,0.002,0.81], [0.102,0,0,0.046,0.054,0.92],
		[0.212,0,0,0.067,0.067,0.67], [0.345,0,0,0.11,0.056,0.48],
		[0.402,0,0,0.002,0.002,0.34]],
		_frame(Vector3(0,0.382,0.604), Vector3(0,0.89,-0.52), Vector3.BACK))
	_store(&"head")
	for s in [-1.0, 1.0]:
		_loft([[-0.077,0,0,0.001,0.001,0.66], [-0.039,0,0,0.017,0.019,1],
			[0.019,0,0,0.022,0.023,1], [0.073,0,0,0.015,0.016,0.93],
			[0.099,0,0.007,0.001,0.001,0.71]],
			_frame(Vector3(s*0.19,0.566,0.505), Vector3(s,0.46,-0.39)), Finish.AMBER)
	_store(&"eyes")


func _pincer() -> void:
	# Fixed lower jaw and palm are a continuous shell, with a movable upper finger.
	_loft([[-0.084,0,0,0.002,0.002,0.53], [-0.042,0,0,0.119,0.121,0.69],
		[0.04,0,0.006,0.174,0.173,0.83], [0.137,0,0.005,0.198,0.202,0.95],
		[0.214,0,0.001,0.191,0.199,1], [0.278,0,-0.018,0.178,0.178,1],
		[0.328,0,-0.048,0.149,0.15,1], [0.365,0,-0.105,0.124,0.106,1],
		[0.433,0,-0.129,0.104,0.082,1], [0.51,0,-0.143,0.091,0.076,0.96],
		[0.581,0,-0.137,0.059,0.060,1], [0.659,0,-0.111,0.039,0.04,0.98],
		[0.716,0,-0.078,0.017,0.017,0.82], [0.752,0,-0.045,0.001,0.001,0.57]],
		Transform3D.IDENTITY, Finish.SAND, 22)
	for i in 4:
		_tooth(Vector3(0, -0.066 - 0.01 * i, 0.395 + i * 0.066), 0.049 - i * 0.006, 1)
	_mussel(Vector3(0,0.098,-0.025), Vector3(0,0.207,0.273), 0.083)
	for s in [-1.0, 1.0]:
		_mussel(Vector3(s*0.07,0.093,-0.012), Vector3(s*0.162,0.139,0.274), 0.078,
				Vector3(s*0.58,1,0))
		_mussel(Vector3(s*0.112,0.061,-0.011), Vector3(s*0.201,0.019,0.221), 0.065,
				Vector3(s,0.27,0))
		_mussel(Vector3(s*0.162,0.086,0.121), Vector3(s*0.15,0.06,0.337), 0.045,
				Vector3(s,0.51,0))
	_store(&"claw")
	_loft([[-0.068,0,0,0.001,0.001,0.46], [0.005,0,0,0.102,0.087,0.80],
		[0.089,0,0.04,0.126,0.082,1], [0.177,0,0.064,0.11,0.078,1],
		[0.265,0,0.07,0.091,0.069,1], [0.332,0,0.063,0.066,0.06,0.96],
		[0.398,0,0.037,0.042,0.047,0.92], [0.463,0,-0.008,0.021,0.026,0.88],
		[0.508,0,-0.06,0.001,0.001,0.62]])
	for i in 4:
		_tooth(Vector3(0,0.039 - absf(i-1.3)*0.013,0.137+i*0.069), 0.042-i*0.005, -1)
	_store(&"jaw")


func _tooth(at: Vector3, r: float, side: int) -> void:
	_loft([[-r,0,0,r*1.27,r*1.15,0.57], [r*0.53,0,0,r*0.60,r*0.79,0.73],
		[r*1.22,0,0,0.001,0.001,0.86]], _frame(at, Vector3(0,side,0.21), Vector3.BACK),
		Finish.SAND, 7)


func _leg() -> void:
	# All joint-to-joint pieces are built down +Z with the dorsal surface towards +Y.
	_loft([[-0.065,0,0,0.001,0.001,0.46], [-0.009,0,0,0.076,0.073,0.74],
		[0.049,0,0.003,0.083,0.082,0.56], [0.068,0,0.011,0.094,0.093,0.91],
		[0.211,0,0.022,0.071,0.064,1], [0.263,0,0.012,0.059,0.072,0.91],
		[0.315,0,0,0.066,0.056,0.72], [0.351,0,0,0.002,0.002,0.43]])
	_store(&"arm")
	_loft([[-0.044,0,0,0.001,0.001,0.40], [0.011,0,0,0.077,0.068,0.78],
		[0.066,0,0.015,0.086,0.087,0.97], [0.191,0,0.044,0.069,0.068,0.88],
		[0.272,0,0.049,0.066,0.059,0.91], [0.312,0,0.036,0.055,0.055,0.85],
		[0.392,0,0.031,0.045,0.038,0.75], [0.502,0,0,0.004,0.003,0.46]])
	_mussel(Vector3(0,0.03,-0.024), Vector3(0,0.118,0.148), 0.063)
	for s in [-1.0, 1.0]:
		_mussel(Vector3(s*0.045,0.045,0.021), Vector3(s*0.078,0.074,0.217), 0.043,
				Vector3(s,0.5,0))
		_loft([[-0.076,0,0,0.012,0.026,0.58], [0.009,0,0,0.034,0.044,0.83],
			[0.069,0,0,0.001,0.001,0.80]], _frame(Vector3(s*0.049,0.048,0.289),
				Vector3(s*0.36,-0.03,1)), Finish.SAND, 8)
	_store(&"shin")
