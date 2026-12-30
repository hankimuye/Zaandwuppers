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
	_loft([[0.234,0,0,0.04,0.03,0.37], [0.296,0,0,0.316,0.281,0.62],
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
	var steps := 128
	var sides := 6
	for strand in 3:
		var base := _points.size()
		for i in steps:
			var angle := TAU * i / steps
			var twist := angle * 10 + TAU * strand / 3
			var radial := along * sin(angle) + Vector3.BACK * cos(angle)
			var path := pivot + along * ((0.658 - 0.033 * sin(angle)) * sin(angle)) + Vector3.BACK * (0.542 * cos(angle))
			for k in sides:
				var theta := TAU * k / sides
				var offset := normal * cos(twist) + radial * sin(twist)
				var n := normal * cos(theta + twist) + radial * sin(theta + twist)
				_points.append(path + offset * 0.03 + n * 0.032)
				_normals.append(n)
				_finish.append(Vector2(Finish.HEMP, 0.794 + 0.206 * cos(theta)))
				_uv.append(Vector2.ZERO)
				var a := base + i * sides
				var b := base + ((i+1) % steps) * sides
				var next := (k+1) % sides
				_indices.append_array(PackedInt32Array([a+k, b+next, b+k, a+k, a+next, b+next]))
	var ring := Vector3(-0.276,0.461,0.522)
	_loft([[-0.08,0,0,0.109,0.118,0.55], [0.018,0,0,0.123,0.123,0.74],
		[0.044,0,0,0.115,0.115,1], [0.046,0,0,0.079,0.079,1],
		[0.021,0,0,0.067,0.067,0.43], [0.02,0,0,0.002,0.002,0.37]],
		_frame(ring, Vector3(-0.38,-0.07,1)), Finish.BRASS, 20)
	_mussel(ring + Vector3(0.03,0.051,0.063), ring + Vector3(-0.04,-0.129,0.061),
			0.047, Vector3.BACK)


func _hood() -> void:
	_loft([[0.788,0,0,0.073,0.074,0.38], [0.865,0,-0.01,0.383,0.37,0.56],
		[0.962,0,0,0.508,0.418,0.64], [1.096,0,0.034,0.521,0.431,0.71],
		[1.21,0,0.026,0.441,0.39,0.85], [1.336,0,0.03,0.271,0.247,0.73],
		[1.388,0,0,0.042,0.035,0.42]],
		_frame(Vector3.ZERO, Vector3.UP, Vector3.FORWARD), Finish.SAND, 26)
	for side in [-1.0,1.0]:
		var eye := Vector3(0.208*side,1.017,0.398)
		var ridge := Vector3(side,0.332,-0.54)
		_loft([[-0.177,0,0,0.001,0.002,0.26], [-0.103,0,0,0.061,0.053,0.53],
			[0,0,0,0.079,0.088,0.73], [0.112,0,0.009,0.067,0.067,0.64],
			[0.21,0,0.04,0.003,0.004,0.32]], _frame(eye, ridge), Finish.SOCKET)
		# Two swept, split sandstone brows and a sharp cheek under each eye.
		_loft([[-0.241,0,0,0.011,0.012,0.86], [-0.167,0,0,0.085,0.074,0.92],
			[0,0,0.019,0.128,0.086,0.91], [0.227,0,0.047,0.132,0.09,0.80],
			[0.359,0,0.064,0.068,0.064,0.87], [0.434,0,0.095,0.003,0.002,1]],
			_frame(eye+Vector3(0,0.105,-0.013), Vector3(side,0.275,-0.65)))
		_loft([[-0.151,0,0,0.011,0.014,0.78], [-0.066,0,0,0.079,0.061,0.87],
			[0.098,0,0.015,0.106,0.081,0.73], [0.243,0,0.068,0.085,0.089,0.66],
			[0.319,0,0.095,0.003,0.002,0.43]],
			_frame(eye+Vector3(0,-0.107,-0.016), Vector3(side,0.235,-0.72)))
		_mussel(Vector3(0.37*side,1.042,0.257), Vector3(0.54*side,1.032,-0.21),
				0.089, Vector3(side,0.45,0))
	# The bridge tapers into a crooked point, like the projecting prow of a boat.
	_loft([[0,0,0,0.16,0.093,0.64], [0.114,0,0,0.172,0.116,0.86],
		[0.238,0,0,0.117,0.121,0.97], [0.345,0,-0.012,0.083,0.095,0.88],
		[0.444,0,-0.043,0.048,0.054,0.95], [0.573,0,-0.122,0.003,0.005,0.72]],
		_frame(Vector3(0,1.222,0.247), Vector3(0,-0.69,0.86)))
	_parts[&"hood"] = _finish_mesh()
	for side in [-1.0,1.0]:
		_loft([[-0.137,0,0,0.001,0.002,0.46], [-0.056,0,-0.009,0.021,0.025,0.97],
			[0.025,0,0,0.023,0.027,1], [0.096,0,0.009,0.016,0.014,0.85],
			[0.134,0,0.024,0.001,0.001,0.45]],
			_frame(Vector3(side*0.205,1.016,0.474), Vector3(side,0.36,-0.505)), Finish.AMBER)
	_parts[&"eyes"] = _finish_mesh()


func _plume() -> void:
	# Swept mussel shells fan out from their narrow hinges over the crown.
	for i in range(-3,4):
		var s := i / 3.0
		var start := Vector3(s*0.333,0.025-0.068*s*s,0.071-0.129*s*s)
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
	_mussel(Vector3(0,0.012,0.098),Vector3(-0.132,0.383,-0.052),0.104,Vector3.BACK)
	_parts[&"plume"] = _finish_mesh()


func _limbs() -> void:
	# The same taper connects shoulder, elbow and wrist, and hip to ankle.
	_loft([[-0.055,0,0,0.006,0.006,0.59], [0,0,0,0.109,0.117,0.72],
		[0.088,0,0.017,0.139,0.127,0.96], [0.235,0,0.011,0.101,0.105,0.81],
		[0.322,0,0,0.089,0.088,0.77], [0.371,0,0,0.011,0.009,0.62]])
	_parts[&"link"] = _finish_mesh()
	_loft([[-0.175,0,0,0.008,0.006,0.45], [-0.123,0,0,0.131,0.142,0.64],
		[0.015,0,0.009,0.172,0.175,0.83], [0.103,0,0.014,0.142,0.124,0.93],
		[0.142,0,0,0.006,0.008,0.71]])
	for i in [-1,0,1]:
		_loft([[-0.057,0,0,0.024,0.051,0.72], [0.025,0,0,0.064,0.079,0.87],
			[0.138,0,0.007,0.054,0.057,1], [0.203,0,0.045,0.038,0.046,0.93],
			[0.239,0,0.09,0.004,0.006,0.78]],
			_frame(Vector3(0.095*i,-0.052,0.042-absf(i)*0.025),Vector3(i*0.146,-0.37,1)),Finish.SAND,10)
		_mussel(Vector3(0.079*i,0.158-absf(i)*0.026,-0.115),
				Vector3(0.124*i,0.177-absf(i)*0.043,0.119),0.057,Vector3(i*0.62,1,0))
	_parts[&"fist"] = _finish_mesh()
	_loft([[-0.176,0,-0.013,0.023,0.03,0.46], [-0.122,0,-0.015,0.154,0.111,0.68],
		[0.018,0,0,0.178,0.145,0.92], [0.149,0,-0.054,0.187,0.089,0.87],
		[0.217,0,-0.07,0.1,0.052,0.64]])
	for i in [-1,0,1]:
		_loft([[0,0,0,0.04,0.049,0.6], [0.119,0,-0.015,0.085,0.085,0.97],
			[0.214,0,-0.02,0.075,0.069,0.89], [0.276,0,-0.047,0.032,0.034,0.72],
			[0.314,0,-0.075,0.004,0.003,0.47]],
			_frame(Vector3(0.095*i,-0.052,0.078-absf(i)*0.046),Vector3(i*0.26,0,1)),Finish.SAND,10)
	_parts[&"foot"] = _finish_mesh()
	_loft([[-0.125,0,0,0.001,0.001,0.82], [-0.086,0,0,0.128,0.132,0.92],
		[0,0,0,0.152,0.145,0.99], [0.103,0,0,0.093,0.109,0.89],
		[0.143,0,0,0.002,0.003,0.62]], Transform3D.IDENTITY,Finish.CLUMP,14)
	_parts[&"pinch"] = _finish_mesh()
