extends "res://campaign/sand_sculpt.gd"
## A marsh fly with a jointed siphon. One shared set of meshes and the two
## matching wing hulls, all built in the local coordinates of their hinges.
static var _parts := {}
static var hulls: Array[PackedVector3Array] = []


func meshes() -> Dictionary:
	if _parts.is_empty():
		_body()
		_mask()
		_siphon()
		_limbs()
		_parts[&"wing0"] = _wing(-1)
		_parts[&"wing1"] = _wing(1)
	return _parts


func _body() -> void:
	_loft([[-0.965,0,-0.063,0.002,0.002,0.82],[-0.84,0,-0.065,0.08,0.079,0.76],
			[-0.59,0,-0.034,0.13,0.138,0.93],[-0.34,0,-0.02,0.162,0.17,0.76],
			[-0.235,0,0,0.214,0.224,0.94],[-0.074,0,0,0.304,0.277,1],
			[0.11,0,0.018,0.298,0.267,1],[0.215,0,0.017,0.24,0.211,0.85],
			[0.34,0,0.025,0.048,0.043,0.56]], Transform3D.IDENTITY, Finish.SAND, 24)
	# Alternating dark scales and exposed rings of ochre sand.
	for i in 5:
		var r := 0.102 + 0.024*i
		var frame := _frame(Vector3(0,-0.065+0.013*i,-0.815+0.119*i),Vector3(0,0.106,1))
		_loft([[-0.072,0,0,r*0.68,r*0.71,0.48],[-0.042,0,0,r*0.99,r,1.14],
				[-0.021,0,0,r,r,1.04],[0.02,0,0,r*0.94,r*0.97,0.96],
				[0.047,0,0,r*0.76,r*0.78,0.68]], frame, Finish.PLUME)
		_loft([[-0.036,0,0,r,r,0.78],[-0.024,0,0,r*1.03,r*1.04,1.24],
				[-0.011,0,0,r,r,0.75]], frame, Finish.BRASS)
	for s in [-1,1]:
		for i in 3:
			var root := Vector3(s*(0.112+0.072*i),0.207-0.085*i,0.224)
			var lip := Vector3(s*(0.062+0.093*i),0.199-0.105*i,-0.35+0.026*i)
			var up := Vector3(s*(0.35+0.42*i),1.0-0.46*i,0)
			_mussel(root,lip,0.172-0.014*i,up)
		_loft([[-0.15,0,0,0.001,0.001,0.64],[-0.051,0,0.021,0.051,0.064,0.98],
				[0.115,0,0.028,0.038,0.049,1.1],[0.173,0,0.0,0.002,0.002,0.89]],
				_frame(Vector3(0.294*s,-0.008,0),Vector3(0,0.38,1)),Finish.BRASS,12)
		var hinge := _frame(Vector3(0.223*s,0.126,0.018),Vector3(s,0.48,0.1))
		_loft([[-0.063,0,0,0.061,0.045,0.6],[0.012,0,0,0.112,0.093,1],
				[0.082,0,0,0.086,0.074,1.28],[0.119,0,0,0.038,0.031,0.58]],hinge,Finish.BRASS)
	_loft([[-0.36,0,0.18,0.002,0.001,0.52],[-0.15,0,0.263,0.079,0.062,1.03],
			[0.03,0,0.271,0.112,0.066,1.26],[0.23,0,0.217,0.042,0.029,0.82]],
			Transform3D.IDENTITY,Finish.BRASS)
	_parts[&"thorax"] = _finish_mesh()


func _eye_frame(side: int) -> Transform3D:
	return _frame(Vector3(side*0.182,0.013,0.136),Vector3(side,0.51,-0.61))


# Offset the concentric shells along the local face normal. Both eyes need
# the same uninterrupted rim, even when the fly banks past the player.
func _lens(side: int, offset: float, radii: Vector3, finish: int) -> void:
	var rows := []
	for i in 13:
		var arc := (i/12.0 - 0.5)*PI
		var r := maxf(0.005,cos(arc))
		rows.append([radii.z*sin(arc),0,0,radii.x*r,radii.y*r,0.61+0.39*r])
	var frame := _eye_frame(side).translated_local(Vector3(-side*offset,0,0))
	_loft(rows,frame,finish,24)


func _mask() -> void:
	_loft([[-0.25,0,0,0.035,0.041,0.42],[-0.13,0,0.025,0.23,0.208,0.91],
			[-0.027,0,0.028,0.29,0.234,1],[0.095,0,0.024,0.264,0.217,1.1],
			[0.184,0,-0.045,0.157,0.156,0.96],[0.234,0,-0.086,0.059,0.057,0.82]],
			Transform3D.IDENTITY,Finish.SAND,24)
	for s in [-1,1]:
		var socket := _eye_frame(s)
		_lens(s,-0.041,Vector3(0.168,0.177,0.212),Finish.BRASS)
		_lens(s,0.0,Vector3(0.151,0.165,0.201),Finish.SOCKET)
		_loft([[-0.171,0,0.068,0.024,0.028,0.58],[-0.083,0,0.122,0.091,0.059,1.09],
				[0.036,0,0.149,0.117,0.066,1.18],[0.163,0,0.162,0.066,0.036,0.96],
				[0.239,0,0.198,0.002,0.002,0.73]],socket,Finish.PLUME)
		# Swept feelers above the eyes and chitinous guards either side of the siphon.
		_loft([[0,0,0,0.031,0.028,0.64],[0.113,0,0.033,0.024,0.024,1.22],
				[0.209,0,0.065,0.017,0.017,1],[0.313,0,0.052,0.009,0.009,1],
				[0.39,0,0.024,0.001,0.001,0.8]],
				_frame(Vector3(0.053*s,0.137,0.126),Vector3(s,0.81,-0.45)),Finish.BRASS,9)
		_loft([[-0.047,0,0,0.032,0.028,0.67],[0.03,0,0,0.073,0.074,1.18],
				[0.105,-0.013*s,-0.016,0.043,0.046,0.93],[0.17,-0.064*s,-0.036,0.001,0.001,1.14]],
				_frame(Vector3(0.14*s,-0.132,0.117),Vector3(0,-0.64,1)),Finish.PLUME,12)
	_loft([[-0.16,0,0.136,0.022,0.02,0.7],[0.03,0,0.182,0.085,0.088,1.18],
			[0.149,0,0.129,0.055,0.084,1.16],[0.243,0,0.018,0.027,0.073,1.11],
			[0.256,0,-0.046,0.003,0.004,0.63]],Transform3D.IDENTITY,Finish.BRASS)
	_parts[&"mask"] = _finish_mesh()
	for shut in [false,true]:
		for s in [-1,1]:
			if shut:
				_lens(s,0.042,Vector3(0.117,0.009,0.155),Finish.SAND)
			else:
				_lens(s,0.052,Vector3(0.134,0.144,0.177),Finish.AMBER)
		_parts[&"closed" if shut else &"eyes"] = _finish_mesh()


func _siphon() -> void:
	# Two nested sections. The rim doubles back into a recessed, dark bore.
	_loft([[-0.058,0,0,0.05,0.05,0.61],[0.008,0,0,0.101,0.101,1],
			[0.064,0,0,0.083,0.083,1.26],[0.082,0,0,0.06,0.06,0.6],
			[0.224,0,0,0.048,0.048,1.08],[0.244,0,0,0.057,0.057,1.18],
			[0.263,0,0,0.052,0.052,1.12],[0.267,0,0,0.032,0.032,0.38]],
			Transform3D.IDENTITY,Finish.BRASS)
	for i in 4:
		var r := 0.074-i*0.004
		_loft([[0,0,0,r*0.78,r*0.78,0.76],[0.012,0,0,r,r,1.16],[0.027,0,0,r*0.78,r*0.78,0.82]],
				_frame(Vector3(0,0,0.078+0.034*i),Vector3.BACK),Finish.PLUME,12)
	_parts[&"socket"] = _finish_mesh()
	_loft([[0,0,0,0.037,0.037,0.51],[0.185,0,0,0.031,0.031,1.16],
			[0.24,0,0,0.048,0.048,0.84],[0.254,0,0,0.061,0.061,1.32],
			[0.281,0,0,0.057,0.057,1.21],[0.286,0,0,0.04,0.04,1.37],
			[0.274,0,0,0.038,0.038,0.53]],Transform3D.IDENTITY,Finish.BRASS)
	_loft([[0.276,0,0,0.039,0.039,0.71],[0.251,0,0,0.025,0.025,0.34],
			[0.244,0,0,0.001,0.001,0.04]],Transform3D.IDENTITY,Finish.SOCKET)
	_parts[&"needle"] = _finish_mesh()


func _limbs() -> void:
	_loft([[0,0,0,0.018,0.018,0.48],[0.15,0,0,0.048,0.049,0.96],
			[0.46,0,0.018,0.037,0.038,1.19],[0.89,0,0,0.021,0.021,0.83],
			[1.07,0,0,0.023,0.023,0.63]],Transform3D.IDENTITY,Finish.PLUME,10)
	_loft([[0.88,0,0,0.018,0.018,0.62],[0.984,0,0,0.043,0.043,1.28],
			[1.07,0,0,0.033,0.033,1],[1.121,0,0,0.002,0.002,0.79]],
			Transform3D.IDENTITY,Finish.BRASS,10)
	_parts[&"thigh"] = _finish_mesh()
	_loft([[0,0,0,0.024,0.024,0.72],[0.16,0,0,0.029,0.029,1.26],
			[0.61,0,-0.025,0.019,0.019,0.91],[0.97,0,-0.008,0.012,0.012,1]],
			Transform3D.IDENTITY,Finish.BRASS,9)
	_loft([[0.72,0,-0.021,0.014,0.012,0.72],[0.917,0,-0.016,0.024,0.021,1.16],
			[1.042,0,0.018,0.014,0.015,0.97],[1.10,0,0.069,0.001,0.001,0.89]],
			Transform3D.IDENTITY,Finish.PLUME,9)
	_parts[&"shin"] = _finish_mesh()


func _wing(side: int) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hull := PackedVector3Array()
	for i in 25:
		var t := i/24.0
		var radius: float = 0.008+(0.092+0.139*t)*pow(maxf(0.0,sin(t*PI)),0.51)
		for j in 5:
			var v := j/4.0
			var y := 0.048*sin(PI*t) + radius*(2*v-1)
			var z := 0.029*sin(v*PI)*sin(t*PI) - 0.071*t*t
			var point := Vector3(side*0.933*t,y,z)
			if i%4 == 0 and j%2 == 0:
				hull.append(point + Vector3.BACK*0.032)
				hull.append(point - Vector3.BACK*0.032)
			tool.set_uv(Vector2(t,v))
			tool.set_uv2(Vector2(0,1))
			tool.add_vertex(point)
			if i > 0 and j > 0:
				var n := i*5+j
				var a := n-5 if side > 0 else n-1
				var b := n-1 if side > 0 else n-5
				for ix in [n-6,a,n,n-6,n,b]:
					tool.add_index(ix)
	hulls.append(hull)
	tool.generate_normals()
	return tool.commit()
