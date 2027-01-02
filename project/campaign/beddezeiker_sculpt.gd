extends "res://campaign/sand_sculpt.gd"
## Each shield is a slice of the same sphere. The lip covers the next
## shield even when the spine closes to the full 40 degrees per joint.
const HINGE := 0.31
static var _parts := {}


func meshes() -> Dictionary:
	if _parts.is_empty():
		_shield()
		_mask()
		_feeler()
		_leg()
		_belly()
	return _parts


func _shield() -> void:
	# Three stepped ribs, a chipped brass edge and a double row of amber
	# pores follow the sphere, including the returns low on either flank.
	var rows := [
		[-0.41, 0.715, 0.39], [-0.39, 0.807, 0.76], [-0.34, 0.839, 1.17],
		[-0.29, 0.832, 1.06], [-0.18, 0.831, 0.96], [0.02, 0.812, 1.45],
		[0.14, 0.802, 1.39], [0.26, 0.794, 1.05], [0.36, 0.781, 0.52],
		[0.395, 0.742, 0.36], [0.37, 0.573, 0.26], [-0.37, 0.57, 0.31],
		[-0.41, 0.715, 0.39]]
	var base := _points.size()
	const N := 28
	for i in rows.size():
		var pair: Array = rows[i]
		var angle: float = pair[0]
		for j in N + 1:
			var u := float(j) / N
			var arc := PI * (u - 0.5)
			var r: float = pair[1] + 0.019 * cos(arc * 12) * pow(cos(arc), 2)
			var skew := angle - 0.055 * cos(arc * 4)
			var v := Vector3(sin(arc), cos(arc) * cos(skew), cos(arc) * sin(skew))
			_points.append(r * v - Vector3.UP * HINGE)
			var tangent := Vector3(0, -sin(skew), cos(skew))
			var bevel := 0.0
			if i <= 2:
				bevel = -0.82 + i * 0.32
			elif i >= 8:
				bevel = 0.68
			_normals.append((v + bevel * tangent).normalized() * (-1 if i > 9 else 1))
			_uv.append(Vector2(1.0 - i * 0.105, sin(arc)))
			_finish.append(Vector2(Finish.PLUME, pair[2]))
			if i > 0 and j > 0:
				var p := base + i * (N + 1) + j
				_indices.append_array(PackedInt32Array([p-N-2,p-N-1,p,p-N-2,p,p-1]))
	for side in [-1, 1]:
		var pin := _frame(Vector3(0.625 * side, 0.213, -0.048), Vector3(side, 0.87, -0.3))
		_loft([[-0.04,0,0,0.036,0.07,0.48], [0,0,0,0.066,0.086,1.3],
				[0.021,0,0,0.054,0.066,1.23], [0.035,0,0,0.004,0.005,0.7]],
				pin, Finish.BRASS, 10)
		_loft([[0.021,0,0,0.039,0.047,0.47], [0.047,0,0,0.028,0.039,0.79],
				[0.06,0,0,0.003,0.004,0.66]], pin, Finish.AMBER, 10)
		var groove := _frame(Vector3(0.28 * side, 0.46, 0), Vector3(-0.15*side, 0.10, 1))
		_loft([[-0.286,0,-0.063,0.002,0.003,0.41], [-0.196,0,0.002,0.033,0.042,1.09],
				[-0.094,0,0.008,0.048,0.021,1.27], [0.119,0,-0.062,0.004,0.005,0.78]],
				groove, Finish.BRASS, 8)
	_parts[&"shield"] = _finish_mesh()


func _mask() -> void:
	_loft([[-0.23,0,0,0.04,0.07,0.34], [-0.14,0,0,0.421,0.27,0.56],
			[0.02,0,0,0.466,0.303,0.78], [0.142,0,-0.02,0.431,0.254,0.96],
			[0.245,0,-0.032,0.258,0.199,0.93], [0.282,0,-0.021,0.02,0.019,0.83]],
			Transform3D.IDENTITY, Finish.SAND, 24)
	for s in [-1, 1]:
		var eye := Vector3(s * 0.205, 0.026, 0.214)
		var angle := Vector3(s, 0.23, -0.395)
		_loft([[-0.174,0,0,0.018,0.027,0.26], [-0.104,0,0,0.059,0.104,0.37],
				[0,0,0,0.072,0.132,0.86],[0.12,0,0,0.068,0.146,0.74],
				[0.223,0,0.014,0.006,0.009,0.56]], _frame(eye, angle), Finish.SOCKET)
		_loft([[-0.209,0,-0.064,0.01,0.026,0.62],[-0.123,0,-0.012,0.089,0.077,1.08],
				[0.018,0,0.021,0.11,0.106,1.23],[0.127,0,0.037,0.094,0.098,1.16],
				[0.273,0,0.025,0.081,0.067,1.23],[0.362,0,0.084,0.009,0.006,0.68]],
				_frame(eye + Vector3(0, 0.109, 0.014), angle), Finish.PLUME)
		var jaw := _frame(Vector3(s * 0.323,-0.082,0.131),Vector3(-s*0.52,-0.59,0.66))
		_loft([[-0.145,0,0,0.018,0.021,0.36],[0,0,0,0.125,0.104,0.89],
				[0.1,0,0,0.126,0.081,1.13],[0.206,0,0.013,0.094,0.061,0.89],
				[0.334,0,0.055,0.009,0.011,1.24]], jaw, Finish.BRASS)
		_loft([[-0.037,0,0,0.04,0.04,0.52],[0.05,0,0,0.065,0.054,0.91],
				[0.111,0,0.02,0.062,0.055,1],[0.214,0,0.062,0.012,0.013,0.8]],
				_frame(Vector3(0.069*s,-0.106,0.24), Vector3(0.283*s,-0.52,1)), Finish.SAND)
	# Center ridge continues the arch of the foremost plate down between the eyes.
	_loft([[0,0,0,0.04,0.04,0.63],[0.095,0,0,0.186,0.097,1.21],
			[0.206,0,0.019,0.126,0.086,1.18],[0.34,0,0.055,0.051,0.053,1.27],
			[0.397,0,0,0.007,0.006,0.87]],
			_frame(Vector3(0,0.243,0.004),Vector3(0,-0.68,0.74)), Finish.BRASS)
	_parts[&"face"] = _finish_mesh()
	for s in [-1, 1]:
		_loft([[-0.127,0,-0.037,0.003,0.002,0.61], [-0.073,0,-0.021,0.034,0.029,0.85],
				[0,0,-0.003,0.043,0.061,1.0], [0.074,0,0.01,0.029,0.04,1.0],
				[0.144,0,0.021,0.002,0.003,0.58]], _eye(s), Finish.IRIS, 12)
	_parts[&"eyes"] = _finish_mesh()
	for s in [-1, 1]:
		_loft([[-0.121,0,0,0.003,0.002,0.52], [0,0,-0.041,0.024,0.017,0.81],
				[0.118,0,0,0.002,0.002,0.62]], _eye(s), Finish.SAND, 8)
	_parts[&"closed"] = _finish_mesh()


func _eye(s: int) -> Transform3D:
	return _frame(Vector3(s * 0.205, 0.018, 0.286), Vector3(s, 0.28, -0.401))


func _feeler() -> void:
	_loft([[-0.037,0,0,0.012,0.016,0.46], [0.039,0,0,0.055,0.052,0.95],
			[0.109,0,0,0.047,0.049,1.24],[0.263,0,-0.02,0.028,0.031,0.95],
			[0.382,0,-0.027,0.049,0.045,1.03],[0.451,0,0.037,0.023,0.026,0.7],
			[0.6,0,0.166,0.018,0.019,1.2],[0.717,0,0.285,0.006,0.009,0.85]],
			Transform3D.IDENTITY, Finish.PLUME, 10)
	_loft([[0.31,0,-0.019,0.036,0.036,0.61], [0.369,0,-0.035,0.058,0.058,1.28],
			[0.404,0,-0.027,0.036,0.042,0.8]], Transform3D.IDENTITY, Finish.BRASS, 10)
	_loft([[0.6,0,0.176,0.009,0.009,0.42], [0.7,0,0.269,0.034,0.041,0.82],
			[0.8,0,0.327,0.004,0.004,0.45]], Transform3D.IDENTITY, Finish.AMBER, 10)
	_parts[&"feeler"] = _finish_mesh()


func _leg() -> void:
	# A squat folded haunch projects below each shield. The soft crease
	# fits inside the flared knee plate as the fourteen legs retract.
	_loft([[-0.13,0,0,0.02,0.021,0.29], [0.09,0,-0.009,0.078,0.084,0.53],
			[0.39,0,-0.018,0.098,0.104,0.96], [0.58,0,-0.023,0.089,0.087,1.04],
			[0.73,0,-0.016,0.067,0.062,0.63], [0.84,0,0.001,0.078,0.073,0.97],
			[0.97,0,0,0.074,0.063,0.76], [1.09,0,0,0.011,0.014,0.42]],
			Transform3D.IDENTITY, Finish.SAND, 8)
	_parts[&"leg"] = _finish_mesh()
	# The outer shell bows over a short hooked tip. Keep the point on
	# the planted toe so the contact survives a change of gait or pitch.
	_loft([[-0.16,0,0.067,0.004,0.005,0.87], [-0.072,0,0.036,0.085,0.065,1.21],
			[0.045,0,0.019,0.095,0.089,1.31], [0.19,0,0.026,0.078,0.069,1.11],
			[0.37,0,0.035,0.052,0.045,1.26], [0.62,0,0.042,0.041,0.043,1.04],
			[0.77,0,0.051,0.046,0.051,0.78], [0.882,0,0.047,0.034,0.033,1.22],
			[1,0,0,0.004,0.003,0.89]], Transform3D.IDENTITY, Finish.PLUME, 8)
	_loft([[0.61,0,0.042,0.04,0.04,0.68], [0.674,0,0.045,0.054,0.055,1.37],
			[0.733,0,0.048,0.045,0.045,0.85]], Transform3D.IDENTITY, Finish.BRASS, 8)
	_parts[&"claw"] = _finish_mesh()


func _belly() -> void:
	for i in range(-3,4):
		var pad := _frame(Vector3(0, -0.062 + 0.011 * i * i, i * 0.189), Vector3.RIGHT)
		var w := 0.533 - 0.014 * i * i
		_loft([[-w,0,0.048,0.015,0.03,0.47],[-w*0.74,0,0.022,0.121,0.181,0.84],
				[-w*0.36,0,-0.014,0.117,0.226,1.32],[0,0,0,0.118,0.266,1.51],
				[w*0.36,0,-0.014,0.117,0.226,1.32],[w*0.74,0,0.022,0.121,0.181,0.84],
				[w,0,0.048,0.015,0.03,0.47]],pad,Finish.SAND,12)
	_loft([[-0.901,0,0.121,0.029,0.043,0.35],[-0.659,0,0.084,0.487,0.223,0.57],
			[0,0,0.041,0.647,0.283,0.61],[0.667,0,0.082,0.499,0.243,0.58],
			[0.891,0,0.01,0.023,0.029,0.44]], Transform3D.IDENTITY, Finish.SOCKET)
	_parts[&"belly"] = _finish_mesh()
