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


# Sections in millimetres from the keel of the nose to the right temple.
# The deep eye hollows, downturned beak and swept brows form one continuous
# surface. The nape closes in a half ellipse behind each pair of temples.
# Each row holds X, Y, Z and exposure, followed by the depth of the nape.
const MASK := [
	[[0,304,-40,95],[11,304,-42,95],[18,304,-46,95],[26,304,-54,95],[30,304,-66,95],[31,304,-77,95],40],
	[[0,263,178,105],[55,263,154,90],[107,264,135,86],[179,267,102,83],[237,265,54,76],[259,262,-34,73],256],
	[[0,186,336,110],[62,183,290,90],[139,182,253,84],[214,183,212,83],[318,197,158,78],[359,197,-34,69],326],
	[[0,100,426,110],[68,102,375,93],[145,124,332,94],[234,156,306,95],[341,187,264,100],[395,169,-24,67],348],
	[[0,46,467,114],[72,53,430,105],[152,78,402,110],[255,120,372,114],[372,172,301,112],[407,144,-22,67],353],
	[[0,28,478,111],[64,29,443,90],[152,51,409,98],[263,95,371,109],[375,149,288,104],[412,119,-16,61],354],
	[[0,8,486,108],[62,2,415,58],[139,22,362,49],[241,65,317,48],[347,117,239,60],[411,92,-14,54],355],
	[[0,-29,499,112],[69,-39,401,61],[139,-26,311,27],[225,14,249,21],[318,70,206,42],[409,55,-11,52],356],
	[[0,-83,502,102],[63,-77,418,70],[145,-68,348,49],[218,-42,282,32],[310,21,213,50],[398,9,-12,56],340],
	[[0,-137,492,99],[58,-127,426,85],[130,-108,383,83],[226,-65,325,88],[321,0,254,96],[389,-26,-20,61],336],
	[[0,-169,473,89],[57,-156,421,79],[139,-131,390,98],[232,-89,336,105],[333,-30,261,116],[379,-64,-21,69],322],
	[[0,-199,451,69],[44,-189,410,68],[143,-155,363,87],[220,-126,316,81],[320,-81,246,92],[364,-107,-22,62],297],
	[[0,-217,437,55],[41,-205,386,56],[117,-195,341,63],[197,-170,273,54],[295,-148,203,62],[328,-145,-22,52],282],
	[[0,-226,368,48],[39,-222,340,50],[110,-209,299,57],[187,-194,243,56],[250,-181,169,61],[284,-180,-22,46],244],
	[[0,-264,238,58],[41,-259,232,57],[87,-250,211,60],[129,-241,179,60],[190,-229,128,55],[214,-223,-18,41],207],
	[[0,-303,44,32],[14,-303,42,32],[29,-303,39,32],[41,-303,31,32],[51,-303,18,32],[54,-303,-10,32],56]
]


func _hood() -> void:
	var rings: Array[PackedVector4Array] = []
	for row in MASK:
		var ring := PackedVector4Array()
		for i in 6:
			var p: Array = row[i]
			ring.append(Vector4(p[0], p[1], p[2], p[3]))
		var temple := ring[-1]
		for i in range(1,6):
			var a := PI * i / 10
			ring.append(Vector4(temple.x*cos(a), temple.y, temple.z - row[6]*sin(a), temple.w))
		for i in range(9,0,-1):
			ring.append(ring[i] * Vector4(-1,1,1,1))
		rings.append(ring)
	# Interpolate across the muzzle without softening the incised eyelids.
	var cols := rings[0].size() * 2
	for ring in rings:
		for j in ring.size():
			var a := ring[j-1]
			var b := ring[j]
			var c := ring[(j+1) % ring.size()]
			var d := ring[(j+2) % ring.size()]
			for p: Vector4 in [b, (9*(b+c)-a-d)/16]:
				_points.append(Vector3(p.x,p.y,p.z) * 0.001)
				_uv.append(Vector2.ZERO)
				_finish.append(Vector2(Finish.SAND, p.w * 0.01))
	_stitch(rings.size(), cols)
	# Crown between the two swept shell vanes.
	var crown := _points.size()
	_points.append(Vector3(0,0.306,-0.076))
	_normals.append(Vector3.UP)
	_uv.append(Vector2.ZERO)
	_finish.append(Vector2(Finish.SAND,0.95))
	for j in cols:
		_indices.append_array(PackedInt32Array([crown,(j+1)%cols,j]))
	for s in [-1,1]:
		var orbit := _frame(Vector3(0.201*s,0.001,0.303), Vector3(s,0.414,-0.647))
		_loft([[-0.168,0,0.014,0.002,0.002,0.51],[-0.114,0,0,0.043,0.049,0.56],
				[-0.037,0,0,0.061,0.068,0.69],[0.051,0,0,0.059,0.069,0.65],
				[0.133,0,0.016,0.033,0.047,0.57],[0.183,0,0.044,0.002,0.002,0.5]],orbit,Finish.SOCKET)
		# Stagger the mussel covers so they wrap behind the jaw.
		for j in 3:
			_mussel(Vector3(0.298*s,-0.124+0.081*j,0.182),
					Vector3((0.454+0.057*j)*s,-0.166+0.186*j,-0.328-0.044*j),
					0.105,Vector3(s,0.34,0.48))
		# From behind, the layered ear covers grow from one curved ridge.
		_loft([[0,0,0,0.072,0.073,0.52],[0.12,0,0.03,0.142,0.090,0.82],
				[0.229,0,0.057,0.164,0.102,0.76],[0.356,0,0.124,0.085,0.068,0.69],
				[0.411,0,0.152,0.004,0.006,0.87]],
				_frame(Vector3(0.231*s,-0.057,0.043),Vector3(0.24*s,0.19,-1),Vector3(s,0,0)))
	_parts[&"hood"] = _finish_mesh()
	for s in [-1,1]:
		_loft([[-0.124,0,0.002,0.001,0.002,0.48],[-0.084,0,-0.007,0.016,0.019,0.93],
				[-0.032,0,-0.011,0.023,0.032,1.32],[0.017,0,-0.01,0.024,0.033,1.38],
				[0.069,0,0,0.014,0.021,1.06],[0.117,0,0.018,0.002,0.002,0.52]],
				_frame(Vector3(0.224*s,0.012,0.352),Vector3(s,0.43,-0.647)),Finish.IRIS,12)
	_parts[&"eyes"] = _finish_mesh()
	# Twin vanes catch light along their ridged margins. Their tips rise
	# during the crouch while the legs disappear into the silhouette.
	for s in [-1.0,1.0]:
		for j in 2:
			var axis := Vector3(s*(0.52-0.264*j),0.264+0.03*j,-0.674)
			var base := Vector3(0.171*s,0.092+0.06*j,0.276)
			_loft([[0,0,0,0.017,0.018,0.64],[0.18,0,0.068,0.093,0.069,0.77],
					[0.37,0,0.093,0.126,0.063,0.92],[0.596,0,0.074,0.118,0.05,1],
					[0.77,0,0.037,0.082,0.046,0.87],[0.903,0,0,0.0002,0.0002,0.97]],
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
			_mussel(Vector3(s*0.246,0.434,0.207-j*0.166),
					Vector3(s*(0.632+j*0.025),0.176+j*0.072,0.157-j*0.262),0.168,
					Vector3(s,1,0.22))
	# A recessed mussel cabochon and a four-pointed compass in cast brass.
	var clasp := Transform3D(Basis(Vector3.UP,-0.13), Vector3(-0.079,0.363,0.431))
	_loft([[-0.132,0,0,0.078,0.078,0.35],[-0.016,0,0,0.099,0.099,0.6],
			[0.006,0,0,0.099,0.099,0.96],[0.017,0,0,0.090,0.090,1.08],
			[0.021,0,0,0.083,0.083,1.02],[0.018,0,0,0.075,0.075,0.83],
			[0.005,0,0,0.071,0.071,0.67]], clasp,Finish.BRASS,24)
	_loft([[0,0,0,0.085,0.085,0.34],[0.01,0,0,0.074,0.074,0.85],
			[0.019,0,0,0.047,0.047,1],[0.02,0,0,0.002,0.002,1]],clasp,Finish.NACRE,20)
	for i in 4:
		var ray := Vector3.RIGHT.rotated(Vector3.BACK,PI*0.5*i)
		_loft([[0,0,0,0.023,0.018,0.78],[0.027,0,0,0.014,0.012,1.0],
				[0.071,0,-0.011,0.001,0.003,1.1]],
				clasp * _frame(Vector3(0,0,0.024),ray,Vector3.BACK),Finish.BRASS,8)
	_parts[&"chest"] = _finish_mesh()
	_scarf()


func _scarf() -> void:
	# Rolled linen with two creases and a striped selvage. Wrap the folds
	# around the neck, lifting the cloth under one ear and into the knot.
	const SEAMS := [
		[0.56,0.21,"632024"], [0.57,0.300,"ae3420"], [0.55,0.384,"dd5030"],
		[0.508,0.399,"cd4122"],[0.481,0.391,"ad2d1d"],[0.458,0.364,"661724"],
		[0.449,0.384,"a12921"],[0.433,0.413,"d74626"],[0.40,0.419,"cd3d27"],
		[0.374,0.405,"a32b22"],[0.361,0.378,"741724"],[0.348,0.399,"c23722"],
		[0.333,0.410,"df4c29"],[0.321,0.412,"c44320"],[0.318,0.412,"f7cc85"],
		[0.309,0.411,"ffd692"],[0.305,0.411,"a92d20"],[0.296,0.407,"aa281d"],
		[0.293,0.405,"e6a658"],[0.288,0.401,"f3b063"],[0.284,0.399,"a42b1b"],
		[0.264,0.359,"98201d"],[0.253,0.28,"5a1622"]]
	const SIDES := 48
	var colours := PackedColorArray()
	for seam in SEAMS:
		var dye := Color(seam[2])
		var y: float = seam[0]
		for i in SIDES:
			var a := TAU*i/SIDES
			var wave := sin(3*a + y*4.8)
			var radius: float = seam[1] + 0.008*wave + 0.005*cos(7*a - y*6)
			var height := y + 0.03 - 0.037*cos(a) + 0.039*sin(2*a + y*6) + 0.01*wave
			_points.append(Vector3(1.09*radius*sin(a), height, radius*cos(a)))
			_uv.append(Vector2.ZERO)
			_finish.append(Vector2.ZERO)
			colours.append(dye.darkened(0.11+0.032*wave))
	_stitch(SEAMS.size(),SIDES)
	# Tails emerge from a gathered knot on the back of the right shoulder.
	_loft([[-0.124,0,0,0.025,0.025,1],[-0.08,0,0,0.092,0.076,1],
			[0,0,0,0.105,0.096,1],[0.074,0,0,0.096,0.082,1],
			[0.131,0,0,0.022,0.021,1]],
			_frame(Vector3(0.263,0.438,-0.322),Vector3(0.14,1,0.37)),Finish.PLUME,16)
	while colours.size() < _points.size():
		colours.append(Color("b73420"))
	for i in 2:
		var base := _points.size()
		_loft([[0,0,0,0.064,0.045,1],[0.144,0,0.074,0.096,0.043,1],
				[0.287,0,0.107,0.109,0.028,1],[0.446,0,0.048,0.093,0.025,1],
				[0.580,0,-0.002,0.081,0.021,1],[0.672,0,-0.011,0.072,0.019,1],
				[0.731,0,0.006,0.061,0.015,1],[0.817,0,0.039,0.007,0.005,1]],
				_frame(Vector3(0.198,0.469,-0.217),Vector3(0.58-0.18*i,-0.41*i,-1)),Finish.PLUME,12)
		for j in range(base,_points.size()):
			var edge := absf(_uv[j].y) > 0.98
			colours.append(Color("e5a060" if edge else "bd3521"))
	_parts[&"scarf"] = _finish_mesh(colours)


func _stitch(rows: int, cols: int) -> void:
	for i in rows:
		for j in cols:
			var n := i * cols + j
			var right := i * cols + (j + 1) % cols
			var tangent := _points[right] - _points[i*cols + (j+cols-1)%cols]
			var path := _points[n if i == rows-1 else n+cols] - _points[n if i == 0 else n-cols]
			_normals.append(path.cross(tangent).normalized())
			if i:
				_indices.append_array(PackedInt32Array([n-cols, right-cols, right, n-cols, right, n]))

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
