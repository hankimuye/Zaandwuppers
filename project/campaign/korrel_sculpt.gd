extends "res://campaign/sand_sculpt.gd"
## A wind-carved watchman. +Z faces the player, and the pivot is between its heels.
static var _parts := {}


func meshes() -> Dictionary:
	if _parts.is_empty():
		_body()
		_hood()
		_plume()
		_limbs()
	return _parts


func _body() -> void:
	# A low centre of gravity. Leave space under the brow for the eye sockets.
	_loft([[0.234,0,0,0.001,0.001,0.37], [0.296,0,0,0.316,0.281,0.62],
		[0.408,0,0,0.492,0.421,0.94], [0.52,0,0,0.559,0.475,1],
		[0.69,0,0.015,0.544,0.46,0.91], [0.82,0,0.022,0.511,0.421,0.73],
		[0.94,0,0.02,0.452,0.384,0.56], [1.07,0,0,0.13,0.12,0.44]],
		_frame(Vector3.ZERO, Vector3.UP, Vector3.FORWARD), Finish.SAND, 24)
	# A plaited hawser slung over one shoulder, tied off on a tarnished brass ring.
	_sling()
	_parts[&"body"] = _finish_mesh()


func _sling() -> void:
	var pivot := Vector3(0,0.617,0)
	var along := Vector3(0.872,0.489,0)
	var normal := along.cross(Vector3.BACK)
	var steps := 112
	var sides := 6
	for strand in 3:
		var base := _points.size()
		for i in steps:
			var angle := TAU * i / steps
			var twist := angle * 7 + TAU * strand / 3
			var radial := along * sin(angle) + Vector3.BACK * cos(angle)
			var radius := 0.637 - 0.011 * sin(angle)
			var path := pivot + along * (radius * sin(angle))
			path += Vector3.BACK * ((0.518 + 0.02 * cos(angle)) * cos(angle))
			for k in sides:
				var theta := TAU * k / sides
				var offset := normal * cos(twist) + radial * sin(twist)
				var n := normal * cos(theta + twist) + radial * sin(theta + twist)
				_points.append(path + offset * 0.029 + n * 0.032)
				_normals.append(n)
				_finish.append(Vector2(Finish.HEMP, 0.794 + 0.206 * cos(theta)))
				_uv.append(Vector2.ZERO)
				var a := base + i * sides
				var b := base + ((i+1) % steps) * sides
				var next := (k+1) % sides
				_indices.append_array(PackedInt32Array([a+k, b+next, b+k, a+k, a+next, b+next]))
	var ring := Vector3(-0.276,0.461,0.522)
	# A fluted scallop brooch, set a little below the lip of the brass bezel.
	var setting := _frame(ring, Vector3(-0.38,-0.07,1))
	_loft([[-0.08,0,0,0.109,0.118,0.48], [0.018,0,0,0.123,0.123,0.69],
		[0.047,0,0,0.121,0.121,0.86],[0.062,0,0,0.109,0.109,1],
		[0.062,0,0,0.096,0.096,1],[0.052,0,0,0.088,0.088,0.89],
		[0.021,0,0,0.083,0.083,0.56],[0.018,0,0,0.001,0.001,0.27]],
		setting, Finish.BRASS, 24)
	var hinge := setting * Vector3(0,-0.064,0.034)
	for i in range(-3,4):
		var angle := i * 0.265
		var lip := setting * Vector3(0.113*sin(angle),0.137*cos(angle)-0.055,0.046)
		var run := hinge.distance_to(lip)
		_loft([[0,0,0,0.004,0.004,0.47],[run*0.56,0,0.008,0.017,0.012,0.98],
				[run*0.85,0,0.005,0.021,0.009,1.08],[run,0,0,0.004,0.002,0.87]],
				_frame(hinge, lip-hinge, setting.basis.z), Finish.NACRE, 8)


# One continuous shell from crown to throat. Each row wraps around a half
# head from the bill to the nape, in cm, with exposure in the last column.
# The orbital rim turns back under the brow into the eye well. The tall
# bridge continues past both cheeks and folds under the tip of the bill.
const MASK := [
	[[0,139,0.1,68],[0.02,139,0.1,68],[0.04,139,0.09,68],[0.06,139,0.07,68],[0.08,139,0.04,65],[0.09,139,0,62],
			[0.08,139,-0.04,62],[0.06,139,-0.07,62],[0.03,139,-0.09,62],[0,139,-0.1,62]],
	[[0,134,25,97],[6,132,22,78],[14,132,22,82],[24,131,19,88],[31,130,13,91],[33,129,4,91],
			[34,129,-11,75],[29,129,-22,73],[16,129,-31,68],[0,129,-34,61]],
	[[0,125,40,107],[7,123,37,77],[16,123,36,86],[27,125,32,94],[37,127,23,99],[42,124,12,83],
			[44,122,-7,81],[38,122,-24,87],[21,122,-36,84],[0,122,-42,80]],
	[[0,118,50,115],[8,116,46,87],[17,118,46,99],[31,122,40,99],[44,127,31,108],[51,129,22,97],
			[49,117,3,78],[42,117,-23,76],[24,117,-37,83],[0,117,-44,87]],
	[[0,111,56,110],[8,111,54,102],[18,113,51,110],[32,118,46,114],[46,124,37,110],[56,129,26,113],
			[52,113,4,69],[44,113,-22,76],[24,113,-38,80],[0,113,-45,82]],
	[[0,108,58,102],[8,105,53,80],[17,107,50,79],[31,113,44,86],[45,120,34,81],[52,124,22,78],
			[52,111,3,64],[44,111,-22,76],[24,111,-38,80],[0,111,-45,82]],
	[[0,105,60,106],[8,101,49,58],[16,103,43,38],[30,109,37,44],[42,116,29,53],[48,118,20,60],
			[51,109,3,72],[44,109,-22,73],[24,109,-38,76],[0,109,-45,78]],
	[[0,101,62,112],[8,98,48,51],[15,100,38,21],[28,105,30,17],[40,111,24,31],[47,113,19,58],
			[50,105,3,76],[43,105,-22,82],[23,105,-38,86],[0,105,-45,84]],
	[[0,97,64,114],[7,95,48,57],[16,95,38,32],[29,98,34,39],[39,105,28,44],[47,110,21,66],
			[50,102,4,78],[43,102,-22,82],[23,102,-38,86],[0,102,-45,84]],
	[[0,93,65,112],[7,92,49,62],[16,94,44,47],[30,98,39,54],[40,101,32,64],[48,107,25,78],
			[49,100,4,76],[42,100,-22,81],[23,100,-38,83],[0,100,-45,79]],
	[[0,88,65,108],[6,87,51,73],[16,91,47,85],[30,94,43,97],[41,98,36,100],[50,104,27,105],
			[49,98,3,78],[41,98,-22,73],[23,98,-37,76],[0,98,-44,72]],
	[[0,83,64,101],[5,84,53,76],[15,86,46,82],[29,89,42,87],[41,94,34,88],[48,100,23,90],
			[48,95,3,70],[40,95,-21,68],[23,95,-36,75],[0,95,-43,72]],
	[[0,79,61,86],[4,82,52,66],[14,84,43,62],[28,86,38,65],[38,90,31,69],[47,95,20,73],
			[47,92,2,69],[40,92,-20,63],[22,92,-34,71],[0,92,-40,70]],
	[[0,76,61,64],[4,80,46,43],[12,80,40,53],[26,81,35,48],[36,85,27,53],[43,89,15,62],
			[44,87,1,49],[37,87,-18,53],[20,87,-30,54],[0,87,-36,60]],
	[[0,80,40,38],[4,78,36,39],[8,76,29,37],[17,74,25,40],[26,74,19,39],[30,74,10,36],
			[30,74,0,38],[23,74,-12,39],[14,74,-23,39],[0,74,-28,39]]
]


func _hood() -> void:
	var rings: Array[PackedVector4Array] = []
	for row: Array in MASK:
		var ring := PackedVector4Array()
		for p: Array in row:
			ring.append(Vector4(p[0],p[1],p[2],p[3]) * 0.01)
		for j in range(row.size()-2,0,-1):
			var mirrored := ring[j]
			mirrored.x *= -1.0
			ring.append(mirrored)
		rings.append(_round(ring, true))
	var width := rings[0].size()
	for j in width:
		var column := PackedVector4Array()
		for row in rings:
			column.append(row[j])
		for p in _round(column, false):
			_points.append(Vector3(p.x,p.y,p.z))
			_finish.append(Vector2(Finish.SAND,p.w))
			_uv.append(Vector2.ZERO)
	var height := MASK.size()*2 - 1
	for j in width:
		for i in height:
			var n := j * height + i
			var right := ((j+1) % width) * height + i
			var left := ((j+width-1) % width) * height + i
			var down := _points[n if i == height-1 else n+1] - _points[n if i == 0 else n-1]
			var across := _points[right] - _points[left]
			_normals.append(down.cross(across).normalized())
			if i:
				_indices.append_array(PackedInt32Array([n-1,right-1,right,n-1,right,n]))
	for s in [-1,1]:
		var eye := _frame(Vector3(0.237*s,1.032,0.363),Vector3(s,0.41,-0.493))
		_loft([[-0.186,0,0.018,0.002,0.002,0.36],[-0.114,0,0.002,0.052,0.045,0.69],
				[-0.022,0,0,0.074,0.069,0.84],[0.032,0,-0.002,0.071,0.074,0.88],
				[0.081,0,0,0.063,0.069,0.83],
				[0.148,0,0.012,0.031,0.043,0.58],[0.217,0,0.025,0.002,0.003,0.27]],
				eye,Finish.SOCKET)
		_mussel(Vector3(0.431*s,1.04,0.213),Vector3(0.568*s,1.018,-0.216),
				0.089,Vector3(s,0.45,0))
	_parts[&"hood"] = _finish_mesh()
	for s in [-1,1]:
		_loft([[-0.132,0,0.016,0.001,0.002,0.32],[-0.098,0,0.006,0.017,0.019,0.63],[-0.071,0,0,0.019,0.029,0.89],
				[-0.01,0,-0.003,0.022,0.035,1.18],[0.068,0,0.003,0.018,0.027,0.9],
				[0.097,0,0.011,0.012,0.017,0.58],[0.122,0,0.023,0.001,0.002,0.32]],
				_frame(Vector3(0.249*s,1.033,0.421),Vector3(s,0.41,-0.479)),Finish.IRIS,12)
	_parts[&"eyes"] = _finish_mesh()


# Catmull-Rom midpoints across and down the mask. Only the rings wrap.
func _round(data: PackedVector4Array, loop: bool) -> PackedVector4Array:
	var result := PackedVector4Array()
	var last := data.size()-1
	for i in data.size():
		result.append(data[i])
		if not loop and i == last:
			break
		var prev := data[i-1] if loop or i else data[0]
		var next := data[(i+1) % data.size()]
		var end := data[(i+2) % data.size()] if loop or i+2 <= last else data[last]
		result.append(((data[i]+next)*9.0 - prev - end) / 16.0)
	return result


func _plume() -> void:
	# Swept mussel shells fan out from their narrow hinges over the crown.
	for i in range(-3,4):
		var s := i / 3.0
		var start := Vector3(s*0.333,0.025-0.068*s*s,0.105-0.129*s*s)
		var axis := Vector3(0.328*s-0.133,0.552-0.401*absf(s),-0.698+0.042*s)
		var shell := _frame(start, axis, Vector3(s*0.65,1,0.32))
		shell.basis.z *= 1.043 - 0.187*absf(s) + 0.036*sin(4.2*i)
		_loft([[0,0,-0.031,0.015,0.018,0.54], [0.155,0,0.054,0.072,0.046,0.76],
			[0.341,0,0.152,0.096,0.046,0.87], [0.54,0,0.19,0.109,0.044,1],
			[0.714,0,0.157,0.085,0.039,0.92], [0.824,0,0.119,0.043,0.022,0.97],
			[0.916,0,0.045,0.003,0.004,0.87]], shell, Finish.PLUME, 14)
	for s in [-1.0,1.0]:
		for i in 3:
			_mussel(Vector3(0.24*s,0.05-0.069*i,-0.035), Vector3(s*(0.45+0.048*i),
					0.292-0.179*i, -0.59), 0.111, Vector3(s*0.73,1,0))
	# The small leading scales shingle over the roots of the longer plumes.
	for i in [-1,0,1]:
		var root := Vector3(0.127*i,-0.011,0.125-0.035*absf(i))
		var tip := Vector3(0.257*i-0.066,0.359-0.112*absf(i),-0.165)
		_mussel(root,tip,0.115,Vector3(0.4*i,0.5,1))
	_parts[&"plume"] = _finish_mesh()


func _limbs() -> void:
	# +Y points over the elbow, +Z along the bone. The long cap of the
	# upper arm flows into a shorter biceps on the inside of the bend.
	_loft([[-0.124,0,0,0.002,0.002,0.42],[-0.101,0,0,0.098,0.084,0.58],
		[-0.041,0,0.005,0.158,0.134,0.83],[0.021,0,0.014,0.174,0.158,0.94],
		[0.086,0,0.018,0.172,0.16,1.03],[0.14,0,0.004,0.153,0.147,0.98],
		[0.193,0,-0.017,0.142,0.147,0.96],[0.237,0,-0.018,0.135,0.141,0.91],
		[0.302,0,-0.006,0.117,0.108,0.74],[0.361,0,0.003,0.113,0.097,0.84],
		[0.408,0,0.007,0.089,0.076,0.85],[0.443,0,0,0.002,0.002,0.53]])
	_parts[&"upper_arm"] = _finish_mesh()
	# Weight close to the elbow, a broad, flat wrist under the knuckle plates.
	_loft([[-0.106,0,0,0.003,0.003,0.48],[-0.069,0,0.003,0.089,0.076,0.81],
		[-0.013,0,0.006,0.117,0.111,0.94],[0.048,0,0.014,0.135,0.122,1],
		[0.096,0,0.004,0.144,0.133,1],[0.148,0,-0.011,0.137,0.125,0.94],
		[0.206,0,-0.013,0.116,0.107,0.89],[0.266,0,-0.007,0.102,0.091,0.78],
		[0.311,0,0,0.106,0.093,0.85],[0.36,0,0,0.097,0.084,0.62],
		[0.391,0,0,0.003,0.003,0.37]])
	_mussel(Vector3(0,0.105,0.206),Vector3(0,0.117,-0.054),0.078)
	_parts[&"forearm"] = _finish_mesh()
	_loft([[-0.107,0,0,0.004,0.004,0.45],[-0.061,0,-0.012,0.131,0.125,0.57],
		[0.006,0,-0.015,0.185,0.18,0.72],[0.073,0,-0.016,0.203,0.198,0.89],
		[0.133,0,0,0.201,0.176,0.96],[0.182,0,0.009,0.177,0.151,0.92],
		[0.228,0,0.017,0.153,0.132,0.91],[0.266,0,0.023,0.141,0.117,1],
		[0.318,0,0.027,0.113,0.095,0.95],[0.357,0,0.029,0.065,0.053,0.87],
		[0.368,0,0.029,0.003,0.003,0.73]])
	_parts[&"haunch"] = _finish_mesh()
	# The calf pulls back from the knee to a narrow heel tendon.
	_loft([[-0.086,0,0,0.003,0.003,0.5],[-0.03,0,0,0.124,0.115,0.66],
		[0.028,0,0,0.14,0.132,0.82],[0.086,0,-0.02,0.149,0.136,0.9],
		[0.138,0,-0.031,0.136,0.122,0.88],[0.194,0,-0.019,0.105,0.088,0.74],
		[0.235,0,-0.006,0.109,0.1,0.75],[0.27,0,0,0.098,0.088,0.61],
		[0.304,0,0,0.003,0.003,0.53]],Transform3D.IDENTITY,Finish.SAND,14)
	_parts[&"shin"] = _finish_mesh()

	for side in [-1,1]:
		_grip()
		_loft([[-0.03,0,0,0.004,0.004,0.51],[0,0,0,0.066,0.068,0.7],
			[0.066,0,-0.008,0.064,0.068,0.92],[0.109,0,-0.02,0.053,0.054,0.87],
			[0.144,0,-0.026,0.044,0.04,0.94],[0.172,0,-0.023,0.006,0.006,0.66]],
			_frame(Vector3(-0.121*side,-0.018,-0.033),Vector3(-side*0.428,-0.18,1)),Finish.SAND,12)
		_parts[&"fist_left" if side == -1 else &"fist_right"] = _finish_mesh()
	_foot()
	_loft([[-0.125,0,0,0.001,0.001,0.82], [-0.086,0,0,0.128,0.132,0.92],
		[0,0,0,0.152,0.145,0.99], [0.103,0,0,0.093,0.109,0.89],
		[0.143,0,0,0.002,0.003,0.62]], Transform3D.IDENTITY,Finish.CLUMP,14)
	_parts[&"pinch"] = _finish_mesh()


# Three flexed fingers curl around the palm. The centre knuckle leads.
func _grip() -> void:
	_loft([[-0.173,0,0,0.003,0.003,0.46],[-0.148,0,0,0.093,0.081,0.6],
		[-0.081,0,0.003,0.139,0.117,0.76],[-0.009,0,0.004,0.161,0.14,0.91],
		[0.065,0,0.004,0.17,0.128,0.98],[0.109,0,0.01,0.148,0.102,0.88],
		[0.145,0,0,0.007,0.007,0.54]])
	for i in [-1,0,1]:
		var edge := absf(i)
		var origin := Vector3(0.103*i,0.009,0.045-edge*0.026)
		var finger := _frame(origin,Vector3(i*0.084,-0.11,1))
		_loft([[-0.046,0,0,0.022,0.054,0.56],[0.043,0,0,0.071,0.094,0.88],
			[0.104,0,0,0.068,0.078,1],[0.142,0,-0.004,0.055,0.062,0.86],
			[0.161,0,-0.004,0.055,0.06,0.92],[0.194,0,-0.012,0.049,0.057,0.98],
			[0.224,0,-0.032,0.042,0.047,0.95],[0.245,0,-0.068,0.022,0.03,0.8],
			[0.248,0,-0.092,0.002,0.003,0.57]],finger,Finish.SAND,12)
		# Rounded plates bridge the knuckles, then fold back under the skin.
		var plate := Transform3D(Basis(Vector3.BACK,-0.31*i),
				Vector3(0.108*i,0.127-0.025*edge,-0.017-edge*0.018))
		_loft([[-0.082,0,0.001,0.002,0.002,0.4],[-0.042,-0.013*i,0.012,0.028,0.016,0.71],
			[0.019,-0.01*i,0.024,0.041,0.019,0.84],[0.079,0,0.017,0.052,0.026,0.99],
			[0.129,0,0.004,0.055,0.026,1.04],[0.167,0,-0.02,0.048,0.021,1.02],
			[0.188,0,-0.041,0.026,0.015,0.91],[0.201,0,-0.061,0.001,0.001,0.87]],
			plate,Finish.NACRE,10)


func _foot() -> void:
	# Splayed toe pads and raised tendons run into a planted heel.
	_loft([[-0.17,0,-0.039,0.003,0.003,0.54],[-0.152,0,-0.036,0.088,0.084,0.69],
		[-0.107,0,-0.014,0.129,0.126,0.81],[-0.031,0,-0.003,0.149,0.147,0.86],
		[0.033,0,-0.008,0.153,0.126,0.91],[0.094,0,-0.033,0.167,0.093,0.88],
		[0.157,0,-0.051,0.194,0.093,0.79],[0.204,0,-0.060,0.171,0.076,0.66],
		[0.244,0,-0.071,0.002,0.002,0.45]])
	for i in [-1,0,1]:
		var edge := absf(i)
		var toe := _frame(Vector3(0.069*i,-0.017-edge*0.008,0.046-edge*0.023),
				Vector3(i*0.34,0,1))
		_loft([[-0.041,0,0.03,0.022,0.055,0.64],[0.029,0,0.016,0.045,0.081,0.87],
			[0.093,0,-0.015,0.069,0.087,0.91],[0.148,0,-0.036,0.082,0.088,1],
			[0.211,0,-0.054,0.073,0.073,0.88],[0.242,0,-0.057,0.065,0.069,0.94],
			[0.269,0,-0.062,0.061,0.061,0.98],[0.293,0,-0.072,0.046,0.051,0.78],
			[0.316,0,-0.083,0.004,0.007,0.46]],toe,Finish.SAND,12)
		_loft([[0.216,0,-0.022,0.002,0.002,0.54],[0.238,0,-0.007,0.038,0.029,0.77],
			[0.269,0,-0.006,0.044,0.035,0.99],[0.303,0,-0.018,0.041,0.034,1.08],
			[0.336,0,-0.048,0.033,0.029,0.99],[0.354,0,-0.087,0.02,0.022,0.84],
			[0.36,0,-0.123,0.003,0.004,0.63]],toe,Finish.NACRE,10)
	_parts[&"foot"] = _finish_mesh()
