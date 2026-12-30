extends "res://campaign/sand_sculpt.gd"
## Eight walking legs and two clasping pincers. The fan ribs, their curled
## lip and the water target all grow from the same line of hinges.
const FLUTES := 13
const COLUMNS := 8 * FLUTES
const ROWS := 16
static var _parts := {}
static var hull := PackedVector3Array()


func meshes() -> Dictionary:
	if _parts.is_empty():
		_fan()
		_body()
		_head()
		_limbs()
	return _parts


func _valve(u: float, t: float) -> Vector3:
	var a := u * 1.69
	var crest := 0.5 + 0.5 * cos(u * PI * FLUTES)
	var lip := Vector3((1.019 + 0.043 * crest) * sin(a), 0.07 + (0.748 + 0.064 * crest) * cos(a), 0)
	var base := Vector3(0.397 * u, -0.88 + 0.098 * u * u, 0)
	var point := base.lerp(lip, t)
	point.x += 0.115 * sin(t * PI) * u
	point.z = 0.143 * sin(t * PI) * (1.0 - 0.75 * u * u) + crest * (0.012 + t * 0.068)
	return point


func _fan() -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var stride := COLUMNS + 1
	var plane := (ROWS + 1) * stride
	for face in 2:
		for i in ROWS + 1:
			var t := float(i) / ROWS
			for j in stride:
				var u := 2.0 * j / COLUMNS - 1.0
				var p := _valve(u, t)
				p.z -= 0.073 * face
				if i % 4 == 0 and (j % 8 == 4 or j == 0 or j == COLUMNS):
					hull.append(p)
				tool.set_uv(Vector2(u,t))
				tool.set_uv2(Vector2(FLUTES,face))
				tool.add_vertex(p)
				var n := i * stride + j + plane * face
				if i > 0 and j > 0:
					var a := n - 1 if face == 0 else n - stride
					var b := n - stride if face == 0 else n - 1
					_quad(tool,n-stride-1,a,n,b)
				if face == 1:
					if i == 0 and j > 0:
						_quad(tool,n-1,n-plane-1,n-plane,n)
					if i == ROWS and j > 0:
						_quad(tool,n,n-plane,n-plane-1,n-1)
					if j == 0 and i > 0:
						_quad(tool,n,n-plane,n-plane-stride,n-stride)
					if j == COLUMNS and i > 0:
						_quad(tool,n-stride,n-plane-stride,n-plane,n)
	tool.generate_normals()
	_parts[&"fan"] = tool.commit()
	# The amber band in the bronze hinge ignites before the shell rush.
	var mount := _frame(Vector3(0,-0.41,0.127),Vector3.BACK)
	_loft([[-0.11,0,0,0.22,0.22,0.57],[-0.023,0,0,0.287,0.287,1.08],
			[0.032,0,0,0.25,0.25,1.23],[0.064,0,0,0.214,0.214,0.55],
			[0.066,0,0,0.004,0.004,0.48]],mount,Finish.BRASS,32)
	_loft([[0.041,0,0,0.215,0.215,0.84],[0.079,0,0,0.211,0.211,1.19],
			[0.094,0,0,0.171,0.171,0.98]],mount,Finish.AMBER,32)
	_loft([[0.078,0,0,0.176,0.176,0.62],[0.11,0,0,0.179,0.179,1.12],
			[0.13,0,0,0.14,0.14,1.04],[0.16,0,0,0.108,0.108,1.09],
			[0.18,0,0,0.061,0.061,1],[0.184,0,0,0.001,0.001,1]],mount,Finish.NACRE,32)
	for i in 12:
		var a := i * TAU / 12
		var stud := mount.translated_local(Vector3(0.252*cos(a),0.252*sin(a),0.025))
		_loft([[-0.031,0,0,0.028,0.028,0.44],[0.017,0,0,0.024,0.024,1.2],
				[0.034,0,0,0.001,0.001,1]],stud,Finish.BRASS,8)
	_parts[&"hinge"] = _finish_mesh()


func _quad(tool: SurfaceTool, a: int, b: int, c: int, d: int) -> void:
	for i in [a,b,c,a,c,d]:
		tool.add_index(i)


func _body() -> void:
	_loft([[-0.59,0,0.021,0.01,0.014,0.75],[-0.512,0,0.045,0.35,0.252,0.93],
			[-0.32,0,0,0.555,0.374,1.11],[-0.16,0,0,0.618,0.453,0.99],
			[0.039,0,0,0.665,0.477,1.01],[0.242,0,-0.018,0.576,0.392,0.89],
			[0.401,0,-0.02,0.413,0.298,0.72],[0.558,0,0,0.013,0.012,0.53]],
			Transform3D.IDENTITY,Finish.SAND,28)
	for s in [-1,1]:
		for i in 4:
			var z := 0.319 - 0.182*i
			var root := Vector3(0.335*s,0.182,z)
			_mussel(root,root+Vector3(s*(0.39-0.037*i),-0.221,-0.175),0.149,Vector3(0.6*s,1,0))
		# Three overlapping folds of exposed sand below the shoulder.
		for i in 3:
			var frame := _frame(Vector3(0.23*s,0.21-0.134*i,-0.406),Vector3(s,-0.29,0.3))
			_loft([[-0.19,0,0,0.037,0.036,0.54],[0.031,0,0,0.089,0.089,1.12],
					[0.242,0,0.073,0.094,0.083,0.97],[0.32,0,0.092,0.012,0.029,0.51]],
					frame,Finish.SAND,12)
	_parts[&"abdomen"] = _finish_mesh()


func _head() -> void:
	_loft([[-0.388,0,-0.039,0.013,0.01,0.68],[-0.265,0,-0.037,0.312,0.256,1],
			[-0.126,0,0,0.416,0.362,1.08],[0.092,0,0,0.441,0.342,1],
			[0.251,0,-0.022,0.347,0.239,0.82],[0.34,0,-0.014,0.259,0.121,0.63],
			[0.36,0,-0.023,0.057,0.081,0.4]],Transform3D.IDENTITY,Finish.SAND,28)
	for s in [-1,1]:
		# Forehead ridges and toothed mouth parts.
		_mussel(Vector3(s*0.027,0.031,0.349),Vector3(s*0.435,0.207,0.115),0.121,Vector3(0,0.56,1))
		for i in 3:
			var jaw := _frame(Vector3(s*(0.122+i*0.047),-0.12,0.304),Vector3(s*0.19,-0.53,1))
			_loft([[-0.115,0,0,0.043,0.05,0.62],[0.017,0,0,0.051,0.071,1.07],
					[0.068,0,0,0.047,0.058,1.23],[0.142,-0.091*s,-0.041,0.008,0.011,0.75]],
					jaw,Finish.PLUME,10)
	_parts[&"face"] = _finish_mesh()
	# Eyestalks can bend independently above the lip, then retract behind it.
	_loft([[0,0,0,0.083,0.086,0.53],[0.31,0,0.027,0.107,0.091,1.04],
			[0.63,0,0.014,0.058,0.062,0.96],[0.94,0,0,0.074,0.076,1.12]],
			Transform3D.IDENTITY,Finish.PLUME,12)
	_loft([[0.66,0,0,0.06,0.06,0.75],[0.76,0,0,0.09,0.09,1.13],
			[0.83,0,0,0.083,0.083,0.81]],Transform3D.IDENTITY,Finish.BRASS,12)
	_parts[&"stalk"] = _finish_mesh()
	_loft([[-0.147,0,0,0.018,0.01,0.54],[-0.062,0,0,0.181,0.145,1.04],
			[0.069,0,0,0.183,0.136,1.08],[0.11,0,0,0.131,0.097,0.8],
			[0.115,0,0,0.005,0.005,0.39]],Transform3D.IDENTITY,Finish.SOCKET)
	_loft([[-0.144,0,0,0.041,0.039,0.62],[-0.056,0,0.082,0.186,0.088,1.13],
			[0.067,0,0.103,0.19,0.049,1.17],[0.154,0,0.091,0.148,0.012,1]],
			Transform3D.IDENTITY,Finish.BRASS)
	_parts[&"socket"] = _finish_mesh()
	for shut in [false,true]:
		var radius := 0.008 if shut else 0.076
		_loft([[0.084,0,0,0.107,radius,0.68],[0.12,0,0,0.136,radius,1],
				[0.145,0,0,0.109,radius*0.621,1.3],[0.15,0,0,0.001,0.001,1.42]],
				Transform3D.IDENTITY,Finish.SAND if shut else Finish.AMBER)
		if not shut:
			_loft([[0.125,0,0,0.039,0.084,0.38],[0.157,0,0,0.023,0.081,0.54],
					[0.159,0,0,0.001,0.002,0.45]],Transform3D.IDENTITY,Finish.SOCKET,12)
		_parts[&"closed" if shut else &"eyes"] = _finish_mesh()


func _limbs() -> void:
	_loft([[-0.07,0,0,0.067,0.071,0.54],[0.18,0,0.031,0.121,0.114,0.79],
			[0.56,0,0.057,0.104,0.121,1.18],[0.94,0,0,0.069,0.069,0.86]],
			Transform3D.IDENTITY,Finish.PLUME,12)
	_loft([[0.77,0,0.021,0.064,0.077,0.53],[0.913,0,0,0.098,0.102,1.13],
			[1.056,0,0,0.071,0.07,0.89],[1.128,0,0,0.01,0.011,0.45]],
			Transform3D.IDENTITY,Finish.BRASS,12)
	_parts[&"thigh"] = _finish_mesh()
	_loft([[-0.065,0,0,0.067,0.07,0.46],[0.231,0,0.039,0.079,0.089,1.12],
			[0.493,0,0.021,0.051,0.074,1],[0.717,0,-0.034,0.036,0.045,0.69]],
			Transform3D.IDENTITY,Finish.BRASS,12)
	_loft([[0.58,0,-0.012,0.045,0.041,0.57],[0.76,0,-0.041,0.06,0.062,1.16],
			[0.925,0,-0.012,0.028,0.045,1.12],[1.014,0,0,0.003,0.003,1.21]],
			Transform3D.IDENTITY,Finish.PLUME,10)
	_parts[&"shin"] = _finish_mesh()
	for s in [-1,1]:
		_loft([[-0.36,0,0,0.017,0.019,0.61],[-0.145,0,0,0.156,0.139,1.09],
				[0.021,0,0,0.181,0.164,1.1],[0.155,-s*0.027,0,0.143,0.117,1.23],
				[0.194,-s*0.09,0,0.078,0.091,0.83]],Transform3D.IDENTITY,Finish.PLUME)
		for edge in [-1,1]:
			var arm := _frame(Vector3(-0.02*s,edge*0.086,0.128),Vector3(-s,0,0.57))
			_loft([[-0.044,0,0,0.084,0.068,0.76],[0.106,0,0,0.071,0.064,1.18],
					[0.209,0.008*s,0,0.052,0.039,1.2],[0.31,0.039*s,-0.068*edge,0.004,0.008,1]],
					arm,Finish.BRASS,12)
		_parts[&"grip%d" % s] = _finish_mesh()
