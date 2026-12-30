extends "res://campaign/sand_sculpt.gd"
## Cross-sections from nape to muzzle, folded back beneath the jaw.
## One mirrored half, from centreline to temple. Each point gives lateral
## distance, height, depth and exposure. Darker rows carve out the sockets.
const SKULL := [
	[[0,.46,-.62,.65], [.23,.43,-.60,.70], [.36,.40,-.58,.73], [.55,.33,-.55,.72],
			[.64,.27,-.55,.69], [.68,.22,-.56,.68], [.65,.18,-.61,.61], [.51,.1,-.66,.58]],
	[[0,.70,-.16,1.08], [.23,.59,-.14,.91], [.41,.56,-.11,1], [.55,.49,-.13,.97],
			[.69,.44,-.15,.88], [.76,.36,-.17,.76], [.79,.25,-.28,.6], [.66,.15,-.59,.48]],
	[[0,.52,.33,1.16], [.23,.43,.33,.92], [.38,.43,.32,.94], [.56,.42,.28,1.05],
			[.68,.41,.19,.91], [.74,.34,.08,.77], [.81,.17,-.14,.65], [.65,.08,-.58,.58]],
	[[0,.30,.699,1.1], [.18,.28,.59,.8], [.35,.32,.514,.91], [.54,.38,.406,1.08],
			[.66,.39,.26,.9], [.78,.29,.12,.87], [.82,.13,-.11,.76], [.66,.02,-.58,.56]],
	[[0,.056,.865,1.20], [.17,.129,.776,1.08], [.34,.229,.687,1.10], [.55,.335,.566,1.23],
			[.68,.351,.398,1.08], [.79,.245,.15,.89], [.81,.07,-.09,.77], [.64,-.03,-.57,.61]],
	[[0,.023,.839,.58], [.15,.06,.747,.56], [.34,.127,.64,.59], [.55,.214,.503,.57],
			[.69,.26,.363,.72], [.78,.174,.15,.71], [.79,.02,-.09,.68], [.63,-.10,-.58,.55]],
	[[0,-.038,.78,.70], [.14,-.024,.68,.48], [.29,.018,.52,.34], [.49,.129,.413,.28],
			[.67,.20,.31,.51], [.75,.11,.14,.53], [.78,-.03,-.10,.66], [.61,-.14,-.59,.51]],
	[[0,-.079,.774,.91], [.13,-.06,.68,.64], [.22,-.09,.625,.36], [.36,-.016,.53,.20],
			[.59,.123,.325,.31], [.73,.064,.13,.51], [.74,-.08,-.11,.65], [.61,-.20,-.57,.56]],
	[[0,-.14,.765,1.03], [.15,-.14,.70,.78], [.22,-.14,.65,.52], [.39,-.08,.523,.34],
			[.56,.025,.37,.48], [.70,.049,.218,.44], [.77,-.10,-.11,.51], [.62,-.25,-.57,.46]],
	[[0,-.24,.79,1.1], [.17,-.217,.749,.94], [.251,-.21,.624,.49], [.43,-.144,.589,.84],
			[.59,-.05,.456,1.12], [.76,.007,.302,1.04], [.817,-.088,-.11,.94], [.59,-.30,-.56,.46]],
	[[0,-.43,.826,1], [.21,-.411,.804,1.01], [.265,-.352,.673,.75], [.40,-.253,.546,.54],
			[.55,-.19,.385,.48], [.73,-.113,.165,.53], [.74,-.23,-.13,.64], [.59,-.36,-.53,.47]],
	[[0,-.485,.851,.92], [.19,-.478,.842,.99], [.28,-.449,.789,.92], [.35,-.35,.50,.53],
			[.46,-.261,.332,.5], [.57,-.27,.14,.54], [.6,-.33,-.195,.47], [.53,-.42,-.50,.43]],
	[[0,-.57,.84,.60], [.18,-.559,.83,.66], [.27,-.52,.786,.65], [.31,-.457,.51,.54],
			[.37,-.389,.334,.51], [.46,-.37,.102,.41], [.53,-.4,-.23,.41], [.48,-.47,-.5,.37]],
	[[0,-.58,.51,.42], [.14,-.59,.49,.42], [.23,-.54,.41,.40], [.27,-.49,.29,.40],
			[.30,-.46,.17,.39], [.33,-.43,-.08,.38], [.36,-.49,-.27,.36], [.4,-.49,-.47,.33]],
	[[0,-.53,-.5,.35], [.06,-.53,-.50,.35], [.105,-.53,-.50,.35], [.16,-.53,-.50,.35],
			[.23,-.53,-.50,.35], [.26,-.53,-.50,.35], [.29,-.53,-.50,.35], [.31,-.53,-.50,.35]]
]


func meshes() -> Dictionary:
	for side in [-1, 1]:
		_skull(side)
		_horn(side)
	var face := _finish_mesh()
	for side in [-1, 1]:
		_eye(side, false)
	var eyes := _finish_mesh()
	for side in [-1, 1]:
		_eye(side, true)
	return {&"face": face, &"eyes": eyes, &"closed": _finish_mesh()}


func _skull(s: int) -> void:
	var base := _points.size()
	for i in SKULL.size():
		for j in SKULL[i].size():
			var p: Array = SKULL[i][j]
			_points.append(Vector3(p[0] * s, p[1], p[2]))
			_uv.append(Vector2(j, i))
			_finish.append(Vector2(Finish.SAND, p[3]))
	_surface(base, SKULL.size(), SKULL[0].size(), s, false)


# Curl around the temples, coming forward to the tips.
func _horn(s: int) -> void:
	var base := _points.size()
	const SECTIONS := 16
	const RINGS := 80
	for i in RINGS + 1:
		var t := float(i) / RINGS
		var angle := -0.08 + t * 4.1
		var axis := Vector3(s * sin(angle), cos(angle), 0)
		var stem := 1.0 - smoothstep(0.0, 0.146, t)
		var center := Vector3(s * (0.465 + 0.319 * t), 0.137 - 0.203 * stem, 0.205 + 0.343 * t - 0.172 * stem)
		center += axis * (0.361 - 0.12 * t)
		var tangent := Vector3(s * cos(angle), -sin(angle), 0.38).normalized()
		var lateral := axis.cross(tangent) * s
		for j in SECTIONS:
			var a := TAU * j / SECTIONS
			var growth := t * 16 + 0.105 * sin(3.0 * a + t * 8.0) + 0.23 * sin(a - t * 5.0)
			var groove := pow(0.5 + 0.5 * cos(growth * TAU), 3.0)
			var radius := (0.257 * pow(1.0 - t, 0.62) + 0.002) * (1.0 - 0.051 * groove) * (1.0 - 0.88 * stem)
			var normal := axis * cos(a) + lateral * sin(a)
			_points.append(center + normal * radius * (1.0 + 0.026 * sin(5.0 * a + t)))
			_uv.append(Vector2(t, a))
			var light := (0.83 + 0.18 * cos(a)) * (1.0 - 0.61 * groove) * (1.0 - 0.76 * stem)
			_finish.append(Vector2(Finish.HEMP, light))
	_surface(base, RINGS + 1, SECTIONS, s, true)


# Mirroring X reverses the winding and the normals. Wrap horn rings only.
func _surface(base: int, rows: int, cols: int, s: int, closed: bool) -> void:
	for i in rows:
		var start := base + i * cols
		for j in cols:
			var n := start + j
			var end := start + (j + 1) % cols
			var prev := start + (j + cols - 1) % cols
			var left := n if not closed and j == 0 else prev
			var right := n if not closed and j == cols - 1 else end
			var tangent := _points[right] - _points[left]
			var path := _points[n if i == rows - 1 else n + cols] - _points[n if i == 0 else n - cols]
			_normals.append(path.cross(tangent).normalized() * s)
			if i and (closed or j < cols - 1):
				if s > 0:
					_indices.append_array(PackedInt32Array([n - cols, end - cols, end, n - cols, end, n]))
				else:
					_indices.append_array(PackedInt32Array([n - cols, end, end - cols, n - cols, n, end]))


func _eye(s: int, asleep: bool) -> void:
	var frame := _frame(Vector3(0.347 * s,0.013,0.545), Vector3(0.74 * s,0.46,-0.63))
	_loft([[-0.245,0,0,0.001,0.001,0.39],[-0.115,0,0,0.047,0.048,0.55],[0,0,0,0.070,0.062,0.64],
			[0.164,0,0.007,0.057,0.048,0.53],[0.285,0,0.039,0.001,0.001,0.34]], frame, Finish.SOCKET,10)
	if not asleep:
		frame.origin += Vector3(0.018 * s,-0.004,0.052)
		_loft([[-0.119,0,0.003,0.001,0.001,0.31],[-0.061,0,-0.003,0.016,0.026,1.06],[0,0,0,0.026,0.034,1.62],
				[0.065,0,0.002,0.017,0.024,1.02],[0.113,0,0.006,0.003,0.001,0.32]], frame, Finish.AMBER,10)
