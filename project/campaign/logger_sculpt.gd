extends "res://campaign/sand_sculpt.gd"
## Parts cast in the same mould share a mesh. The metal shader interprets
## the finish channel separately from the exposed sand.
const BRONZE := Finish.BRASS
const PATINA := Finish.HEMP
const GILT := Finish.CLUMP
const VEIN := Finish.AMBER
const IRON := Finish.SOCKET
static var _parts := {}


func meshes() -> Dictionary:
	if _parts.is_empty():
		_castings()
		_helmet()
		_face()
		_limbs()
	return _parts


func _axis(at := Vector3.ZERO) -> Transform3D:
	return _frame(at, Vector3.UP, Vector3.FORWARD)


# Turn a sequence of heights, radii and crevice shades about local Y.
func _turn(rows: Array, metal: int, axis := Transform3D.IDENTITY, sides := 32) -> void:
	var profile := []
	for p in rows:
		profile.append([p[0], 0, 0, p[1], p[1], p[2]])
	_loft(profile, axis * _axis(), metal, sides)


func _band(y: float, radius: float, w: float, metal: int, sides := 32) -> void:
	_turn([[y-w, radius-w, 0.39], [y-0.58*w, radius, 0.92], [y+0.57*w, radius, 1.07],
			[y+w, radius-w, 0.68]], metal, Transform3D.IDENTITY, sides)


func _stud(at: Vector3, normal: Vector3, radius: float, metal: int, sides := 8) -> void:
	var face := _frame(at, normal, Vector3.FORWARD if absf(normal.y)>0.93 else Vector3.UP)
	_loft([[-radius*0.52,0,0,radius,radius,0.44], [0,0,0,radius,radius,1],
			[radius*0.42,0,0,radius*0.75,radius*0.75,1.08],
			[radius*0.51,0,0,0.001,0.001,1.1]], face, metal, sides)


func _rivet_ring(y: float, radius: float, w: float, count: int) -> void:
	for i in count:
		var normal := Vector3.BACK.rotated(Vector3.UP, TAU * i / count)
		_stud(normal * radius + Vector3.UP * y, normal, w, GILT)


func _rib(a: Vector3, b: Vector3, width: float, metal: int) -> void:
	var up := Vector3.BACK if absf(a.direction_to(b).y) > 0.95 else Vector3.UP
	var length := a.distance_to(b)
	_loft([[0,0,0,width,width,0.68], [length*0.14,0,0,width,width,1.10],
			[length,0,0,width*0.80,width*0.80,0.93]], _frame(a,b-a,up), metal, 7)


func _chevrons(y: float, radius: float, h: float, count: int) -> void:
	for i in count:
		var a := TAU * i / count
		var point := Vector3.BACK.rotated(Vector3.UP,a)*radius
		for s in [-1,1]:
			var tip := point.rotated(Vector3.UP, s * PI / count)
			_rib(tip + Vector3.UP * (y+h), point + Vector3.UP * (y-h), 0.021, GILT)
		_stud(point + Vector3.UP * (y+h*0.3),point.normalized(),h*0.47,VEIN,6)


func _castings() -> void:
	# Round deep-sea cuirass and a flared skirt. Two lines of annealed
	# bronze follow the seam that opens between the shoulder plates.
	_turn([[-0.90,0.22,0.4],[-0.82,0.81,0.47],[-0.66,0.72,0.95],
			[-0.49,0.69,0.86],[-0.24,0.81,0.97],[0.12,0.92,1.19],
			[0.39,0.893,0.79],[0.65,0.76,0.94],[0.84,0.60,0.8],
			[0.91,0.08,0.37]],BRONZE)
	_band(-0.783,0.841,0.056,GILT)
	_band(-0.59,0.778,0.107,PATINA)
	_rivet_ring(-0.59,0.78,0.057,18)
	_band(-0.478,0.784,0.033,GILT)
	_band(-0.309,0.79,0.053,IRON)
	_band(-0.292,0.798,0.024,VEIN)
	_band(0.09,0.933,0.042,PATINA)
	_band(0.27,0.938,0.053,GILT)
	_band(0.369,0.926,0.04,VEIN)
	_band(0.61,0.819,0.066,GILT)
	for i in 12:
		var n := Vector3.BACK.rotated(Vector3.UP,TAU*i/12)
		_rib(n*0.767-Vector3.UP*0.32,n*0.91+Vector3.UP*0.07,0.033,GILT)
		_rib(n*0.889+Vector3.UP*0.38,n*0.642+Vector3.UP*0.78,0.032,PATINA)
	_parts[&"cuirass"] = _finish_mesh()

	# Hammer bells. Broad striking rims and recessed rivets surround a
	# luminous clapper on the underside, visible when the arms swing up.
	_turn([[-0.31,0.01,0.35],[-0.31,0.29,0.36],[-0.55,0.449,0.50],
			[-0.54,0.55,0.99],[-0.42,0.54,0.83],[-0.265,0.46,0.95],[-0.03,0.42,1.14],
			[0.228,0.39,0.98],[0.35,0.355,0.90],[0.42,0.24,0.86],[0.46,0.02,0.48]],BRONZE)
	_stud(Vector3(0,-0.36,0),Vector3.DOWN,0.209,VEIN,16)
	_band(-0.489,0.572,0.059,GILT)
	_band(-0.395,0.554,0.044,VEIN)
	_band(-0.327,0.513,0.033,IRON)
	_band(-0.218,0.488,0.127,PATINA)
	_chevrons(-0.206,0.5,0.078,12)
	_band(-0.087,0.472,0.041,GILT)
	_band(0.257,0.43,0.054,GILT)
	_band(0.339,0.414,0.051,PATINA)
	_band(0.408,0.367,0.031,VEIN)
	for i in 10:
		var n := Vector3.BACK.rotated(Vector3.UP,i*TAU/10)
		_rib(n*0.448-Vector3.UP*0.075,n*0.412+Vector3.UP*0.25,0.045,GILT)
		_stud(n*0.426 + Vector3.UP*0.067,n,0.06,IRON)
		_stud(n*0.456 + Vector3.UP*0.067,n,0.055,GILT)
	_parts[&"hammer"] = _finish_mesh()

	# Shoulder cap in three overlapping scales, worn verdigris around the studs.
	_turn([[-0.166,0.47,0.29],[-0.09,0.474,0.99],[0.21,0.37,1],
			[0.345,0.23,1.15],[0.40,0.012,1.03]],PATINA,Transform3D.IDENTITY,20)
	_band(-0.138,0.507,0.056,GILT,20)
	_band(-0.037,0.482,0.031,VEIN,20)
	_rivet_ring(0.064,0.446,0.046,12)
	for i in 8:
		var dir := Vector3.BACK.rotated(Vector3.UP,(i+0.5)*TAU/8)
		_rib(dir*0.458,dir*0.335+Vector3.UP*0.26,0.028,GILT)
	_parts[&"plate"] = _finish_mesh()


func _helmet() -> void:
	# Weathered bell with a hanging eye forged into the crown.
	_turn([[0.222,0.32,0.18],[0.236,0.7,0.28],[0.27,0.747,0.86],
			[0.363,0.647,0.79],[0.492,0.538,1.08],[0.61,0.49,1.08],
			[0.728,0.403,0.85],[0.814,0.27,1.06],[0.838,0.007,0.83]],BRONZE)
	_band(0.303,0.757,0.044,GILT)
	_band(0.369,0.694,0.038,PATINA)
	_band(0.421,0.626,0.027,VEIN)
	_band(0.573,0.551,0.078,PATINA)
	_rivet_ring(0.58,0.56,0.044,14)
	_band(0.668,0.511,0.045,GILT)
	_band(0.789,0.35,0.041,GILT)
	var ring := Transform3D(Basis(Vector3.RIGHT,PI/2),Vector3(0,0.906,0))
	_turn([[-0.053,0.088,0.38],[-0.05,0.172,0.9],[0.04,0.176,1.14],
			[0.066,0.094,1.04],[-0.051,0.084,0.67]],GILT,ring,20)
	for s in [-1,1]:
		var dir := Vector3(s,0,0)
		var pin := dir * 0.549
		_stud(pin,dir,0.225,GILT,16)
		_stud(pin+dir*0.076,dir,0.16,PATINA,16)
		_stud(pin+dir*0.144,dir,0.089,VEIN)
		_rib(pin+Vector3.UP*0.02,pin+Vector3.UP*0.29,0.094,BRONZE)
		_stud(Vector3(s*0.47,-0.138,0.34),Vector3(0,0,1),0.078,VEIN)
	_parts[&"crown"] = _finish_mesh()


func _face() -> void:
	_turn([[-0.55,0.03,0.47],[-0.339,0.47,0.86],[-0.165,0.53,1.07],
			[0.085,0.568,0.8],[0.231,0.53,0.67],[0.39,0.25,0.39]],Finish.SAND)
	for s in [-1,1]:
		# The heavy orbital ridge runs into the cheek. Bristled ends
		# catch light in several clumps rather than one smooth curve.
		var brow := _frame(Vector3(0,0.081,0.555),Vector3(s,0.32,-0.28))
		_loft([[0,0,0,0.043,0.038,0.5],[0.11,0,0.028,0.107,0.092,0.78],
				[0.33,0,0.01,0.119,0.13,1.2],[0.53,0,-0.012,0.089,0.108,0.93],
				[0.628,0,-0.02,0.039,0.006,0.6]],brow,Finish.SAND,15)
		var cheek := _frame(Vector3(0.115*s,-0.136,0.523),Vector3(s,0.09,-0.22))
		_loft([[0,0,0,0.076,0.048,0.38],[0.235,0,0,0.114,0.056,1.0],
			[0.372,0,0.048,0.086,0.092,1.06],[0.466,0,0.13,0.015,0.023,0.48]],
			cheek,Finish.SAND,14)
		# Carved beard. Uneven curled tips give the beard its broken outline.
		for j in 5:
			var width := 0.133 - 0.007*j
			var root := Vector3(s*(0.059 + 0.095*j),-0.179+0.02*j,0.50-0.009*j*j)
			var l := 0.69-0.078*j+0.045*cos(3*j)
			var strand := _frame(root,Vector3(0.075*s,-1,0.092),Vector3.BACK)
			_loft([[-0.062,0,0,width,0.035,0.37],[0.123,0,0.044,width,0.082,0.71],
					[l*0.52,0,0.069,width*0.83,0.099,1.13],
					[l*0.76,-s*0.057,0.114,width*0.55,0.077,0.90],
					[l,0.015*s,0.173,0.003,0.001,0.74]],strand,Finish.SAND,11)
		var whisker := _frame(Vector3(0,-0.186,0.669),Vector3(s,-0.21,-0.21))
		_loft([[0,0,0,0.067,0.073,0.59],[0.132,0,0.025,0.133,0.116,1.24],
				[0.331,0,-0.039,0.116,0.103,1.09],[0.536,0.039,-0.077,0.057,0.073,1.24],
				[0.65,0,-0.027,0.03,0.013,1.0]],whisker,Finish.SAND,14)
	_loft([[0.443,0,0,0.125,0.217,0.44],[0.593,0,-0.016,0.088,0.179,1.11],
			[0.73,0,-0.087,0.142,0.105,0.85],[0.79,0,-0.109,0.073,0.054,0.91],
			[0.815,0,-0.125,0.005,0.011,0.68]])
	_parts[&"beard"] = _finish_mesh()
	for shut in [false,true]:
		for s in [-1,1]:
			var face := Transform3D(Basis(Vector3.UP,0.32*s)*Basis(Vector3.BACK,0.22*s),
				Vector3(0.248*s,0.018,0.48))
			var h := 0.008 if shut else 0.063
			_loft([[-0.083,0,0,0.261,0.148,0.5],[0.064,0,0,0.218,0.104,0.31],
					[0.099,0,0,0.184,0.083,0.31],[0.108,0,0,0.015,0.01,0.51]],face,Finish.SOCKET)
			_loft([[0.075,0,0,0.153,h*0.52,0.82],[0.106,0,0,0.17,h,1.22],
					[0.121,0,0,0.14,h*0.8,1.34],[0.126,0,0,0.01,0.001,1.42]],
					face,Finish.SAND if shut else Finish.AMBER)
			if not shut:
				_loft([[0.114,0,0,0.025,0.057,0.41],[0.132,0,0,0.013,0.053,0.4],
						[0.133,0,0,0.001,0.001,0.4]],face,Finish.SOCKET,8)
		_parts[&"closed" if shut else &"eyes"] = _finish_mesh()


func _limbs() -> void:
	_loft([[-0.22,0,0,0.12,0.12,0.45],[0.018,0,0,0.328,0.308,0.78],
			[0.36,0,0,0.375,0.355,1.04],[0.76,0,0.04,0.321,0.317,0.88],
			[1.0,0,0,0.282,0.281,0.67],[1.24,0,0,0.02,0.022,0.4]],Transform3D.IDENTITY,Finish.SAND,16)
	_parts[&"link"] = _finish_mesh()
	_turn([[0,0.134,0.54],[0.04,0.405,0.78],[0.213,0.419,0.82],
			[0.385,0.327,1.0],[0.483,0.301,0.54]],Finish.SAND,Transform3D.IDENTITY,20)
	for i in 3:
		_loft([[0.18,0,0.137,0.134,0.129,0.53],[0.465,0,0.151,0.155,0.151,1.08],
				[0.572,0,0.137,0.111,0.125,0.92],[0.613,0,0.133,0.013,0.023,0.59]],
				Transform3D(Basis.IDENTITY, Vector3(0.24*(i-1),0,0)),Finish.SAND,12)
	_parts[&"foot"] = _finish_mesh()
	_band(0.322,0.41,0.07,PATINA,20)
	_band(0.39,0.408,0.043,GILT,20)
	_rivet_ring(0.302,0.422,0.04,10)
	_parts[&"gaiter"] = _finish_mesh()
