extends "res://campaign/sand_sculpt.gd"
## A long-legged battlement jumper with a split, swept-back shell helmet.
const Korrel := preload("res://campaign/korrel_sculpt.gd")
static var _parts := {}


func meshes() -> Dictionary:
	if _parts.is_empty():
		var shared := Korrel.new().meshes()
		for key in [&"link", &"fist", &"foot"]:
			_parts[key] = shared[key]
		_hood()
		_chest()
		_shin()
	return _parts


func _hood() -> void:
	# The inset face sits under a projecting split rim. Both amber slits follow
	# the curve of the face to keep the glare visible from the side.
	var up := _frame(Vector3.ZERO, Vector3.UP, Vector3.FORWARD)
	_loft([[-0.31,0,0,0.09,0.09,0.36], [-0.23,0,-0.05,0.261,0.279,0.67],
			[-0.132,0,0,0.366,0.347,0.83], [0.034,0,0,0.40,0.36,0.77],
			[0.174,0,0.04,0.371,0.33,0.94], [0.283,0,0.08,0.241,0.21,0.86],
			[0.317,0,0.08,0.024,0.03,0.63]], up, Finish.SAND, 24)
	for s in [-1.0,1.0]:
		var eye := _frame(Vector3(0.186*s,-0.01,0.32), Vector3(s,0.36,-0.48))
		_loft([[-0.206,0,0,0.005,0.004,0.42], [-0.112,0,0,0.074,0.074,0.74],
				[0,0,0,0.091,0.107,0.98], [0.127,0,0.03,0.081,0.09,0.87],
				[0.28,0,0.086,0.002,0.004,0.64]],eye,Finish.SOCKET)
		# The heavy overhang and angular cheek plates leave a dark socket.
		_loft([[-0.22,0,0,0.003,0.006,0.64], [-0.162,0,0,0.079,0.053,0.81],
				[-0.007,0,0,0.133,0.081,1], [0.139,0,0,0.139,0.092,0.95],
				[0.281,0,0.036,0.094,0.065,0.92], [0.4,0,0.09,0.003,0.003,0.76]],
				_frame(eye.origin + Vector3(0,0.108,0.01),Vector3(s,0.35,-0.59)))
		_loft([[-0.162,0,0,0.003,0.009,0.63], [0,0,0,0.119,0.063,0.94],
				[0.085,0,0.043,0.089,0.081,0.78], [0.248,0,0.114,0.003,0.003,0.57]],
				_frame(eye.origin + Vector3(0,-0.121,-0.008),Vector3(s,0.36,-0.7)))
		for j in 3:
			_mussel(Vector3(0.269*s,-0.137+0.093*j,0.214),
					Vector3((0.493+0.037*j)*s,-0.172+0.165*j,-0.358),
					0.103,Vector3(s,0.2,0.4))
	# The bridge hooks down between the eyes like the stem of a shell.
	_loft([[0,0,0,0.017,0.021,0.54], [0.176,0,0,0.101,0.111,0.92],
			[0.313,0,-0.035,0.079,0.062,1], [0.394,0,-0.103,0.043,0.038,0.72],
			[0.428,0,-0.186,0.005,0.007,0.56]],
			_frame(Vector3(0,0.28,0.063),Vector3(0,-0.56,1)))
	_parts[&"hood"] = _finish_mesh()
	for s in [-1.0,1.0]:
		_loft([[-0.131,0,0,0.002,0.002,0.73],[-0.061,0,-0.01,0.024,0.034,0.99],
				[0.023,0,-0.005,0.022,0.032,1],[0.147,0,0.036,0.002,0.002,0.72]],
				_frame(Vector3(0.176*s,-0.012,0.409),Vector3(s,0.367,-0.51)),Finish.AMBER,12)
	_parts[&"eyes"] = _finish_mesh()
	# Twin vanes catch light along their ridged margins. Their tips rise
	# during the crouch while the legs disappear into the silhouette.
	for s in [-1.0,1.0]:
		for j in 2:
			var axis := Vector3(s*(0.52-0.264*j),0.264+0.03*j,-0.674)
			var base := Vector3(0.171*s,0.092+0.06*j,0.276)
			_loft([[0,0,0,0.017,0.018,0.64],[0.18,0,0.068,0.093,0.069,0.77],
					[0.37,0,0.093,0.126,0.063,0.92],[0.596,0,0.074,0.118,0.05,1],
					[0.77,0,0.037,0.082,0.046,0.87],[0.903,0,0,0.007,0.006,0.97]],
					_frame(base,axis,Vector3(0.46*s,1,0.42)),Finish.PLUME)
	_parts[&"vanes"] = _finish_mesh()


func _chest() -> void:
	var up := _frame(Vector3.ZERO, Vector3.UP, Vector3.FORWARD)
	_loft([[-0.24,0,0,0.067,0.08,0.57], [-0.184,0,0,0.254,0.234,0.72],
			[-0.021,0,0.04,0.292,0.247,0.93], [0.195,0,0,0.396,0.31,1],
			[0.305,0,-0.012,0.476,0.319,0.93], [0.405,0,0.01,0.36,0.291,0.64],
			[0.519,0,0,0.193,0.163,0.56]],up,Finish.SAND,24)
	for s in [-1.0,1.0]:
		for j in 3:
			_mussel(Vector3(s*0.224,0.41,0.218-j*0.154),
					Vector3(s*(0.612+j*0.038),0.141+j*0.057,0.096-j*0.247),0.157,
					Vector3(s,1,0.22))
	# A tarnished brass brooch at the crossed ends of the neck cloth.
	_loft([[0.278,0,0,0.095,0.095,0.45],[0.39,0,0,0.111,0.111,0.83],
			[0.408,0,0,0.086,0.086,1],[0.388,0,0,0.068,0.068,0.76],
			[0.381,0,0,0.006,0.006,0.54]],
			_frame(Vector3(-0.089,0.363,0),Vector3.BACK),Finish.BRASS,16)
	_mussel(Vector3(-0.094,0.282,0.403),Vector3(-0.093,0.447,0.393),0.042,Vector3.BACK)
	_parts[&"chest"] = _finish_mesh()
	for i in 3:
		var bias := 0.24 if i == 1 else -0.24
		var around := _frame(Vector3(0,0.367+i*0.063,0),Vector3(bias,1,0.13),Vector3.FORWARD)
		_loft([[-0.099,0,0,0.29,0.276,0.4], [-0.044,0,0,0.409,0.367,1],
				[0.012,0,0,0.416,0.37,1], [0.069,0,0,0.30,0.27,0.58]],around)
	for i in 2:
		_loft([[0,0,0,0.06,0.02,1],[0.23,0,0.06,0.105,0.027,1],
				[0.51,0,-0.04,0.082,0.018,1],[0.84-0.29*i,0,0.026,0.014,0.008,1]],
				_frame(Vector3(0.221,0.454,-0.18),Vector3(0.59,-0.42*i,-1)))
	_parts[&"scarf"] = _finish_mesh()


func _shin() -> void:
	# One long greave with two patinated rims and a dark forward knee.
	_loft([[-0.11,0,0,0.01,0.01,0.65],[0,0,0,0.145,0.149,0.8],
			[0.146,0,0,0.124,0.129,0.95],[0.331,0,0,0.089,0.093,0.8],
			[0.497,0,0,0.117,0.116,0.77],[0.553,0,0,0.007,0.01,0.49]])
	_mussel(Vector3(0,0.071,0.285),Vector3(0,0.139,-0.102),0.125)
	for h in [0.288,0.38]:
		_loft([[h,0,0,0.093,0.101,0.55],[h+0.016,0,0,0.126,0.126,1],
				[h+0.066,0,0,0.124,0.124,0.84],[h+0.081,0,0,0.083,0.082,0.46]],
				Transform3D.IDENTITY,Finish.BRASS,12)
	_parts[&"shin"] = _finish_mesh()
