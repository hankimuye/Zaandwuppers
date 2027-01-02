extends Node3D
## Rounded portrait for the wardrobe and remote players. Origin at the feet, facing +Z.
## All the curved pieces share a single indexed mesh and vertex-colour material.
const Outfit := preload("outfit.gd")
const INK := Color("201822")
const FELT := Color("1d2232")
const SATIN := Color("35425d")
const OILSKIN := Color("ffb311")
const GOLD := Color("edaa32")
const LACE := Color("fff7de")
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
var _tool := SurfaceTool.new()
var _count := 0
var _model: MeshInstance3D


func build(hero: int, hat: int, skin: Color, hair_style := 0, hair_colour := 0) -> void:
	_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	_count = 0
	_portrait(hero, skin)
	var hair := Color("683225") if hero == 0 else Color("b95324")
	if hair_colour != 0:
		hair = Outfit.HAIR_COLOURS[hair_colour]
	_hair(hero, hat, hair_style, hair)
	match hat:
		1: _viltjen()
		2: _zuidwester()
		3: _tassels()
		4: _bonnet()
	var paint := StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo = true
	paint.vertex_color_is_srgb = true
	paint.roughness = 0.73
	_tool.set_material(paint)
	if not _model:
		_model = MeshInstance3D.new()
		add_child(_model)
	_model.mesh = _tool.commit()
	_tool.clear()


func _portrait(hero: int, skin: Color) -> void:
	_lathe([Vector2(0.328, 1.075), Vector2(0.345, 1.126), Vector2(0.35, 1.26),
			Vector2(0.35, 1.44), Vector2(0.338, 1.53), Vector2(0.303, 1.615),
			Vector2(0.247, 1.687), Vector2(0.175, 1.743), Vector2(0.091, 1.778),
			Vector2(0.0001, 1.79)], skin)
	var eye := Color("0d1926")
	var iris := Color("277484") if hero == 0 else Color("32816c")
	var brow := Color("412421") if hero == 0 else Color("803b23")
	for s: float in [-1, 1]:
		var face := Basis(Y, s*0.39)
		var p := face.z*0.348 + Y*1.378
		_ball(p, Vector3(0.042, 0.053, 0.018), eye, face, 14)
		_ball(p+face.z*0.012-Y*0.009, Vector3(0.034, 0.039, 0.009), iris, face)
		_ball(p+face.z*0.017+Y*0.003, Vector3(0.031, 0.039, 0.009), eye, face)
		_ball(p+face.z*0.025+Y*0.019-face.x*0.011, Vector3.ONE*0.009, LACE)
		if hero == 1:
			_lock(p+face.x*s*0.018+Y*0.027, p+face.x*s*0.034+Y*0.041,
					p+face.x*s*0.051+Y*0.024, p+face.x*s*0.064+Y*0.045, 0.009, INK)
		var y: float = 1.464 + (0.012 if s > 0 else 0)
		_lock(Vector3(0.058*s, y, 0.348), Vector3(0.1*s, y+0.009, 0.347),
				Vector3(0.151*s, y+0.048, 0.332), Vector3(0.209*s, y+0.002, 0.278),
				0.019 if hero == 0 else 0.012, brow)
		for dot: Vector2 in [Vector2(0.157, 1.301), Vector2(0.194, 1.316), Vector2(0.218, 1.287)]:
			var spot := Basis(Y, s*asin(dot.x/0.35)).z
			_ball(spot*0.349+Y*dot.y, Vector3.ONE*0.009, skin.lerp(Color("882e21"), 0.6), Basis.IDENTITY, 6)
	# Tilt a small smile up at the corner.
	var lip := Color("462027") if hero == 0 else Color("9a2831")
	_lock(Vector3(-0.102, 1.26, 0.337), Vector3(-0.068, 1.201, 0.362),
			Vector3(0.059, 1.207, 0.363), Vector3(0.113, 1.272, 0.333), 0.014, lip)


func _hair(hero: int, hat: int, style: int, hair: Color) -> void:
	var short := style == 1 or (style == 0 and hero == 0)
	# The hairline drops towards the nape, wrapping both temples.
	var rows := []
	for j in 8:
		var row := PackedVector3Array()
		for i in 32:
			var a := i*TAU/32
			var nape := (1.301 if style == 1 else (1.29 if short else 1.196)) + 0.014*sin(a*8)
			var forehead := smoothstep(-0.14, 0.91, cos(a))
			if style == 1:
				forehead = smoothstep(0.06, 0.83, cos(a))
			var edge := lerpf(nape, 1.563, forehead)
			var y := lerpf(edge, 1.808, sin(j*PI/14))
			var r := sqrt(maxf(0.000001, 0.368*0.368 - pow(maxf(y-1.44, 0), 2)))
			if j == 0:
				r -= 0.014
			row.append(Vector3(sin(a)*r, y, cos(a)*r))
		rows.append(row)
	_shell(rows, hair.darkened(0.18))
	if hat != 4:
		for i in range(-4, 5):
			var angle := Basis(Y, PI+i*0.299)
			var tip := (1.334 if style == 1 else (1.273 if short else 1.166)) + 0.024*sin(i*1.35)
			_lock(angle*Vector3(0.071, 1.746, 0.168), angle*Vector3(-0.099, 1.587, 0.347),
					angle*Vector3(0.017, 1.44, 0.347), angle*Vector3(-0.061, tip, 0.346),
					0.05, hair if i%2 else hair.darkened(0.09))
	for s: float in [-1, 1]:
		_lock(Vector3(s*0.29, 1.61, 0.12), Vector3(s*0.347, 1.52, 0.15),
				Vector3(s*0.301, 1.397, 0.21), Vector3(s*0.339, 1.354, 0.127), 0.039, hair)
	if style == 2:
		_long_locks(hair, hat)
	elif style == 3:
		_plaits(hair)
	if style == 1:
		for s: float in [-1, 1]:
			_lock(Vector3(s*0.306, 1.576, 0.146), Vector3(s*0.331, 1.508, 0.168),
					Vector3(s*0.32, 1.489, 0.193), Vector3(s*0.294, 1.427, 0.194), 0.036, hair)
		for i in range(-3, 4):
			var turn := Basis(Y, i*0.276)
			_lock(turn*Vector3(0.081, 1.67, 0.21), turn*Vector3(0, 1.636, 0.36),
					turn*Vector3(-0.027, 1.573, 0.342), turn*Vector3(-0.084, 1.522, 0.338),
					0.06, hair if i%2 else hair.darkened(0.07))
	elif not short or hat == 4:
		# Two rolls tucked into the front edge of the bonnet.
		for s: float in [-1, 1]:
			if hat in [1, 2, 3]:
				_lock(Vector3(s*0.31, 1.464, 0.17), Vector3(s*0.25, 1.574, 0.26),
						Vector3(s*0.065, 1.623, 0.302), Vector3(-s*0.023, 1.533, 0.35), 0.064, hair)
			else:
				_lock(Vector3(s*0.319, 1.464, 0.174), Vector3(s*0.274, 1.653, 0.258),
						Vector3(s*0.073, 1.816, 0.272), Vector3(-s*0.01, 1.535, 0.343), 0.103, hair)
	else:
		_lock(Vector3(0.22, 1.61, 0.17), Vector3(0.045, 1.736, 0.247),
				Vector3(-0.145, 1.53, 0.345), Vector3(-0.289, 1.59, 0.204), 0.084, hair)
		_lock(Vector3(0.093, 1.627, 0.284), Vector3(0.201, 1.711, 0.248),
				Vector3(0.244, 1.531, 0.227), Vector3(0.311, 1.546, 0.17), 0.056, hair)


func _long_locks(hair: Color, hat: int) -> void:
	# Splayed tips curve out behind the coat. Leave the back of the hulle clear.
	for i in range(-5, 6):
		var angle := Basis(Y, PI + i*0.285)
		var y := 0.698 + absf(i)*0.041 + 0.035*sin(i*2.7)
		var wave := 0.054*cos(i*1.1)
		var lock_color := hair if i%2 else hair.darkened(0.15)
		var top := 1.341 if hat == 4 else 1.592
		_lock(angle*Vector3(0.06, top, 0.323), angle*Vector3(-0.109, 1.187, 0.404),
				angle*Vector3(wave, y+0.12, 0.472), angle*Vector3(-0.059, y, 0.476),
				0.092, lock_color)
	# Two swept-back shoulder curls on each side frame the face from the front.
	for s: float in [-1, 1]:
		_lock(Vector3(0.303*s, 1.505, 0.128), Vector3(0.392*s, 1.307, 0.06),
				Vector3(0.453*s, 1.023, 0.036), Vector3(0.486*s, 0.829, 0.18), 0.084,
				hair.darkened(0.125))
		_lock(Vector3(0.328*s, 1.42, 0.113), Vector3(0.265*s, 1.111, 0.245),
				Vector3(0.402*s, 1.006, 0.18), Vector3(0.324*s, 0.862, 0.235), 0.066, hair)


func _plaits(hair: Color) -> void:
	for s: float in [-1, 1]:
		_lock(Vector3(0.298*s, 1.478, 0.108), Vector3(0.358*s, 1.357, 0.158),
				Vector3(0.34*s, 1.263, 0.173), Vector3(0.321*s, 1.164, 0.216), 0.069, hair)
		var centre := Vector3.ZERO
		for i in 8:
			var u := i/7.0
			centre = Vector3(s*(0.317 - 0.018*u), 1.224 - 0.386*u, 0.198 + 0.11*u)
			var radius := 0.058 - 0.021*u
			for turn: float in [-1, 1]:
				var axes := Basis(Z, -turn*0.704)
				var offset := Vector3(turn*radius*0.43, turn*0.01, 0)
				var dye := hair if turn > 0 else hair.darkened(0.17)
				_ball(centre+offset, Vector3(radius*0.677, radius*1.284, radius),
						dye, axes)
		_lock(centre, centre-Y*0.061, centre-Y*0.145, centre-Y*0.182+X*s*0.052,
				0.049, hair)
		_ball(centre-Y*0.042, Vector3(0.053, 0.022, 0.053), GOLD)


func _viltjen() -> void:
	_lathe([Vector2(0.295, 1.634), Vector2(0.514, 1.652), Vector2(0.536, 1.666),
			Vector2(0.536, 1.685), Vector2(0.518, 1.694), Vector2(0.346, 1.682),
			Vector2(0.335, 1.7), Vector2(0.326, 1.846), Vector2(0.307, 1.89),
			Vector2(0.252, 1.908), Vector2(0.001, 1.909)], FELT)
	_lathe([Vector2(0.34, 1.7), Vector2(0.336, 1.755)], SATIN)


func _zuidwester() -> void:
	# A raised front brim and a long, dipped oilskin rain flap in back.
	_lathe([Vector2(0.32, 1.614), Vector2(0.451, 1.631), Vector2(0.49, 1.648),
			Vector2(0.49, 1.668), Vector2(0.477, 1.68), Vector2(0.37, 1.695),
			Vector2(0.354, 1.715), Vector2(0.317, 1.803), Vector2(0.259, 1.864),
			Vector2(0.158, 1.906), Vector2(0.001, 1.923)], OILSKIN, true)
	_lathe([Vector2(0.372, 1.689), Vector2(0.37, 1.716), Vector2(0.35, 1.738)], Color("d67617"))
	for i in 8:
		var out := Basis(Y, TAU*i/8).z
		_lock(out*0.359+Y*1.725, out*0.31+Y*1.899, out*0.15+Y*1.918, Y*1.926, 0.008, Color("ffda55"))
		_ball(out*0.368+Y*1.706, Vector3.ONE*0.013, GOLD, Basis.IDENTITY, 6)


func _tassels() -> void:
	_lathe([Vector2(0.354, 1.559), Vector2(0.399, 1.576), Vector2(0.397, 1.625), Vector2(0.389, 1.727),
			Vector2(0.36, 1.81), Vector2(0.319, 1.86), Vector2(0.227, 1.898),
			Vector2(0.001, 1.915)], FELT, false, 0.26)
	_lathe([Vector2(0.403, 1.591), Vector2(0.403, 1.606), Vector2(0.4, 1.633)], SATIN, false, 0.26)
	var knot := Vector3(0.166, 1.854, 0.30)
	_ball(knot, Vector3.ONE*0.056, FELT)
	for i in 8:
		var a := i*0.45 - 0.52
		var end := knot + Vector3(cos(a), sin(a), 0.08)*(0.135 if i%2 else 0.097)
		_lock(knot, knot+Y*0.056, end-Y*0.035, end, 0.023, SATIN if i%2 else FELT)


func _bonnet() -> void:
	_ball(Vector3(0, 1.494, -0.18), Vector3(0.37, 0.357, 0.338), FELT, Basis.IDENTITY, 24)
	# Concentric gathers run into the small white linen centre at the nape.
	_gathers([Vector2(0.369, -0.212), Vector2(0.377, -0.284),
			Vector2(0.347, -0.389), Vector2(0.261, -0.487),
			Vector2(0.137, -0.545), Vector2(0.109, -0.52)], INK, 0.014)
	_gathers([Vector2(0.123, -0.517), Vector2(0.092, -0.55), Vector2(0.015, -0.534),
			Vector2(0.0001, -0.535)], LACE, 0.009)
	var rows := []
	for band: Vector2 in [Vector2(0.266, -0.302), Vector2(0.372, -0.29),
			Vector2(0.411, -0.242), Vector2(0.426, 0.079), Vector2(0.413, 0.156),
			Vector2(0.38, 0.17), Vector2(0.272, 0.084)]:
		rows.append(_arch(band.x, band.y))
	_shell(rows, LACE, false)
	_shell([_arch(0.428, 0.018), _arch(0.43, 0.125), _arch(0.418, 0.16),
			_arch(0.383, 0.178)], GOLD, false)
	var lace := _arch(0.427, 0.109)
	for i in range(1, lace.size(), 2):
		var band := Basis(Z, (i-24)*2.02/24)
		_ball(lace[i], Vector3(0.016, 0.012, 0.046), LACE, band, 6)
		_ball(lace[i]+band.y*0.003-Z*0.003, Vector3(0.026, 0.011, 0.015), LACE, band, 6)
		_ball(lace[i]-band.y*0.018+Z*0.068, Vector3.ONE*0.012, LACE, band, 6)
	for s: float in [-1, 1]:
		_ball(Vector3(0.373*s, 1.29, 0.161), Vector3(0.019, 0.046, 0.019), GOLD)
		_ball(Vector3(0.373*s, 1.237, 0.161), Vector3.ONE*0.036, GOLD)
		_ball(Vector3(0.373*s-0.01, 1.25, 0.19), Vector3.ONE*0.009, LACE)


func _gathers(profile: Array[Vector2], cloth: Color, fold: float) -> void:
	var rows := []
	for mark in profile:
		var row := PackedVector3Array()
		for i in 96:
			var a := TAU*i/96
			var drape := sin(16*a + 3.2*mark.x) * fold * minf(1, mark.x*11)
			var r := mark.x + drape*0.38
			row.append(Vector3(sin(a)*r, 1.494+cos(a)*r*0.967, mark.y+drape))
		rows.append(row)
	_shell(rows, cloth)


func _arch(r: float, z: float) -> PackedVector3Array:
	var row := PackedVector3Array()
	for i in 49:
		var a := (24-i)*2.02/24
		row.append(Vector3(sin(a)*r, 1.47+cos(a)*r, z+0.087*cos(a)))
	return row


func _lathe(profile: Array[Vector2], color: Color, rain := false, tilt := 0.0) -> void:
	var rows := []
	for p in profile:
		var row := PackedVector3Array()
		for i in 32:
			var a := TAU*i/32
			var point := Vector3(p.x*sin(a), p.y, p.x*cos(a))
			point.y += point.z*tilt*(1.0-smoothstep(1.66, 1.925, p.y))
			if rain:
				var flap := smoothstep(0.355, 0.49, p.x)
				point += Vector3(0, 0.184*cos(a)-0.115, -0.062)*flap
			row.append(point)
		rows.append(row)
	_shell(rows, color)


func _ball(at: Vector3, size: Vector3, color: Color, axes := Basis.IDENTITY, sides := 10) -> void:
	var rows := []
	for j in range(0, sides/2 + 1):
		var b := (2.0*j/sides - 0.5)*(PI-0.002)
		var row := PackedVector3Array()
		for i in sides:
			var a := TAU*i/sides
			var p := Vector3(cos(b)*sin(a), sin(b), cos(b)*cos(a))
			row.append(at + axes*(p*size))
		rows.append(row)
	_shell(rows, color)


func _lock(a: Vector3, b: Vector3, c: Vector3, d: Vector3, width: float, color: Color) -> void:
	var rows := []
	for j in 11:
		var t := j*0.1
		var at := a.bezier_interpolate(b, c, d, t)
		var axis := a.bezier_derivative(b, c, d, t).normalized()
		var right := axis.cross(Z if absf(axis.z) < 0.94 else X).normalized()
		var out := right.cross(axis)
		var r := width * (0.065+0.935*sqrt(maxf(0, sin(t*PI))))
		var row := PackedVector3Array()
		for i in 8:
			var angle := TAU*i/8
			row.append(at + (sin(angle)*right + cos(angle)*out)*r)
		rows.append(row)
	_shell(rows, color)


# Join successive rings with shared vertices and smooth normals.
func _shell(rows: Array, color: Color, loop := true) -> void:
	_tool.set_color(color)
	var n: int = rows[0].size()
	for j in rows.size():
		var row: PackedVector3Array = rows[j]
		for i in n:
			var along: Vector3 = rows[mini(j+1,rows.size()-1)][i] - rows[maxi(0,j-1)][i]
			var across := row[(i+1)%n if loop else mini(i+1,n-1)] - row[i-1 if loop else maxi(0,i-1)]
			_tool.set_normal(across.cross(along).normalized())
			_tool.add_vertex(row[i])
			if j > 0 and (loop or i < n-1):
				var next := _count+1 if i+1 < n else _count-i
				_tool.add_index(_count-n)
				_tool.add_index(_count)
				_tool.add_index(next)
				_tool.add_index(_count-n)
				_tool.add_index(next)
				_tool.add_index(next-n)
			_count += 1
