extends "res://campaign/sand_sculpt.gd"
## Individual profiles carry the same sand-grain coordinates as the other
## creatures. The ruler's velvet, gold and braid have their own palette.
enum Cloth { SAND, SILK, DARK, FIRE, SACK, GOLD, PEARL, INK, JEWEL }
static var _parts := {}


func meshes() -> Dictionary:
	if _parts.is_empty():
		# Tailoring and jewels already have dense, specialised profiles.
		_refine = false
		_robes()
		_portrait()
		_sleeves()
	return _parts


# A vertical section records height, offset, forward depth, radii and shade.
func _rise(rows: Array, cloth: int, n := 24) -> void:
	for row in rows:
		row[2] *= -1
	_profile(rows, Transform3D(Basis(Vector3.RIGHT, Vector3.FORWARD, Vector3.UP),
			Vector3.ZERO), cloth, n)


func _oval(at: Vector3, r: Vector3, cloth: int, light := 1.0, roll := 0.0, n := 12) -> void:
	var rows := []
	for i in 9:
		var a := PI * (i / 8.0 - 0.5)
		var k := maxf(0.001, cos(a))
		rows.append([r.z * sin(a), 0, 0, r.x * k, r.y * k, light])
	_profile(rows, Transform3D(Basis(Vector3.BACK, roll), at), cloth, n)


func _ray(a: Vector3, b: Vector3, r: float, cloth: int, light := 1.0) -> void:
	var axis := b - a
	var up := Vector3.RIGHT if absf(axis.normalized().y) > 0.96 else Vector3.UP
	var length := axis.length()
	_profile([[0,0,0,0.001,0.001,light], [length*0.42,0,0,r,r,light],
			[length,0,0,0.001,0.001,light]], _frame(a,axis,up), cloth, 8)


func _star(at: Vector3, size: float) -> void:
	_ray(at - Vector3.UP*size, at + Vector3.UP*size, size*0.24, Cloth.GOLD, 1.36)
	_ray(at - Vector3.RIGHT*size*0.78, at + Vector3.RIGHT*size*0.78, size*0.22, Cloth.GOLD, 1.36)


func _robes() -> void:
	# Underskirt and silk even out the bottom of the robe as he sinks to sleep.
	_rise([[0,0,0,1.76,1.35,.61],[.28,0,0,1.85,1.41,.84],[1.6,0,0,1.54,1.29,1.1],
		[2.62,0,0,1.23,1,.75],[3.3,0,0,1.35,1.03,1.1],[4.28,0,0,1.61,1.16,.85],
		[4.67,0,0,.72,.72,.6],[4.68,0,0,.01,.01,.4]],Cloth.INK,40)
	for i in 20:
		var a := TAU*i/20.0
		var x := sin(a)
		var z := cos(a)
		var t := 0.19 * cos(4*a)
		_rise([[.18-t,.99*x,.7*z,.19,.16,.51],[.22-t,1.48*x,1.11*z,.51,.46,1.1],
			[.78,1.42*x,1.05*z,.47,.42,1.3],[1.52,1.28*x,.99*z,.42,.4,1.13],
			[2.53,1.03*x,.79*z,.35,.34,.72],[2.94,.97*x,.76*z,.23,.17,.32]],
			Cloth.SILK if i % 4 != 2 else Cloth.INK,12)
		_rise([[.24-t,1.48*x,1.11*z,.49,.41,.52],[.26-t,1.49*x,1.12*z,.52,.47,1.12],
			[.37-t,1.48*x,1.11*z,.52,.48,1.26],[.4-t,1.48*x,1.11*z,.46,.39,1]],
			Cloth.GOLD,14)
		if i % 2 == 0:
			_oval(Vector3(1.86*x,.67-t,1.49*z), Vector3(.081,.13,.08), Cloth.GOLD)
	# Belt, central clasp and star embroidery.
	_rise([[2.26,0,0,1.40,1.14,.6],[2.46,0,0,1.45,1.19,1],[2.82,0,0,1.39,1.11,.94],
			[2.86,0,0,1.17,.9,.57]], Cloth.SACK, 32)
	for y in [2.41,2.77]:
		_rise([[y-.065,0,0,1.4,1.13,.77],[y,0,0,1.47,1.22,1.35],
			[y+.065,0,0,1.40,1.14,.97]], Cloth.GOLD, 32)
	_oval(Vector3(0,2.56,1.21),Vector3(.4,.4,.15),Cloth.GOLD)
	_oval(Vector3(0,2.56,1.32),Vector3(.31,.31,.095),Cloth.JEWEL)
	_star(Vector3(0,2.56,1.42),.225)
	for j in 3:
		_star(Vector3(0,.71+j*.53,1.50-j*.075),.20-j*.025)
	for side: int in [-1,1]:
		_ray(Vector3(side*.31,2.47,1.12),Vector3(side*.64,.21,1.48),.075,Cloth.GOLD)
		_oval(Vector3(side*1.04,4.23,0),Vector3(1.12,.63,1.09),Cloth.SILK,1.3,side*-.13)
		_oval(Vector3(side*1.21,4.37,.11),Vector3(1.02,.47,1.05),Cloth.GOLD,1,side*-.27)
		_oval(Vector3(side*1.21,4.47,.10),Vector3(.98,.47,1.03),Cloth.INK,1,side*-.27)
		_oval(Vector3(side*1.30,4.25,1.11),Vector3(.24,.24,.13),Cloth.GOLD)
		_oval(Vector3(side*1.30,4.25,1.19),Vector3(.153,.166,.11),Cloth.JEWEL)
		for j in 6:
			var u := j/5.
			_oval(Vector3(side*(.84+.99*u),4.94-.46*u,.6-.6*u),Vector3(.28,.29,.55),
				Cloth.PEARL,1.09-.17*u,side*-.41)
		for j in 10:
			var u := j/10.
			_oval(Vector3(side*1.27*u,3.12+u*u*1.12,1.36-.18*u),Vector3(.071,.077,.081),
				Cloth.GOLD,1.2,0,7)
	# The sack rests on his left hip. A rolled lip and cord close its neck.
	_rise([[1,1.32,-1,.18,.17,.6],[1.22,1.35,-1.15,.88,.79,.78],[1.92,1.30,-1.30,1.08,1.12,1],
		[2.86,1.35,-1.46,1.12,1.08,1.24],[3.57,1.31,-1.54,.87,.82,1],
		[4.14,1.37,-1.48,.29,.25,.6],[4.32,1.39,-1.47,.32,.38,.8],
		[4.86,1.65,-1.48,.65,.6,1],[4.96,1.67,-1.49,.62,.56,1.25],
		[4.98,1.67,-1.49,.08,.08,.31]], Cloth.SACK)
	for j in 3:
		_oval(Vector3(1.37,4.07+j*.12,-1.5),Vector3(.47,.1,.43),Cloth.GOLD,.69+.1*j)
	_parts[&"robe"] = _finish_mesh()


func _portrait() -> void:
	_oval(Vector3(0,.08,-.14),Vector3(1.03,1.12,.96),Cloth.SAND,.80,0,28)
	for s: int in [-1,1]:
		_oval(Vector3(s*.46,-.27,.53),Vector3(.49,.31,.31),Cloth.SAND,.96,s*.23)
		_oval(Vector3(s*.42,.056,.714),Vector3(.424,.217,.133),Cloth.DARK,.82,s*.31)
		_oval(Vector3(s*.48,.30,.766),Vector3(.55,.149,.22),Cloth.PEARL,1.1,s*.31)
		_ray(Vector3(.23*s,.205,.93),Vector3(1.03*s,.59,.63),.113,Cloth.PEARL)
		_oval(Vector3(s*.91,-.085,-.037),Vector3(.23,.36,.25),Cloth.SAND)
		_oval(Vector3(s*.98,-.41,.13),Vector3(.1,.14,.095),Cloth.GOLD)
	_oval(Vector3(0,-.071,.86),Vector3(.159,.345,.188),Cloth.SAND)
	_oval(Vector3(0,-.206,1.011),Vector3(.246,.179,.235),Cloth.SAND,1.17)
	# Layer the beard from the neck outwards. Each taper bends anew at its tip.
	for i in range(-6,7):
		var x := i*.135
		var edge := absf(x)
		var curl := sin(i*1.8)*.104
		var end := -2.29 + edge*1.75 - .17*cos(i*2.7)
		var z := 1.12-.76*edge
		_rise([[end,x*1.27+curl,z+.11,.012,.014,.85],
			[end+.21,x*1.25+curl,z+.19,.16,.15,1.12],
			[lerpf(end,-.32,.42),x*1.12-curl,z,.254,.245,.96],
			[lerpf(end,-.32,.73),x*1.16+curl*.42,z+.055,.27,.25,1.08],
			[-.44,x*1.08,z-.21,.25,.26,.7],[-.21,x*1.1,z-.32,.12,.17,.8]],
			Cloth.PEARL,14)
	for i in range(-4,5):
		var x := i*.174
		var z := 1.27-.57*absf(x)
		_rise([[-1.95+absf(x)*1.24,x*1.26+.13,z+.09,.003,.004,.73],
			[-1.75+absf(x)*1.21,x*1.26,z+.14,.108,.13,1.2],
			[-1.08+absf(x)*.63,x*1.13+.027,z,.187,.17,.93],
			[-.57,x,z-.029,.12,.15,.78],[-.42,x,z-.27,.064,.11,.73]],Cloth.PEARL,12)
	_oval(Vector3(0,-.51,1.19),Vector3(.32,.132,.093),Cloth.DARK)
	for s: int in [-1,1]:
		var tuft := _frame(Vector3(0,-.371,1.10),Vector3(s,0,-.17))
		_profile([[0,0,0,.11,.098,.81],[.22,0,-.03,.22,.174,1.19],[.59,0,-.16,.215,.164,1.23],
			[.86,.015,-.17,.144,.134,1.11],[1.08,.04,.027,.014,.014,.81]],tuft, Cloth.PEARL)
	_hat()
	_parts[&"face"] = _finish_mesh()
	for s: int in [-1,1]:
		_oval(Vector3(s*.413,.045,.838),Vector3(.248,.085,.064), Cloth.FIRE,1.2,s*.32)
		_oval(Vector3(s*.39,.051,.907),Vector3(.039,.08,.018), Cloth.DARK)
	_parts[&"eyes"] = _finish_mesh()
	for s: int in [-1,1]:
		_oval(Vector3(s*.429,.056,.817),Vector3(.375,.166,.091),Cloth.SAND,.86,s*.23)
		_oval(Vector3(s*.418,.018,.906),Vector3(.26,.021,.027),Cloth.DARK,.94,s*.24)
	_parts[&"closed"] = _finish_mesh()


func _hat() -> void:
	# Velvet stocking cap, turned over a nine-point coronal.
	_rise([[.36,0,-.08,.91,.89,.53],[.64,0,-.1,1.10,1.05,.81],[1.11,-.04,-.14,1.05,1,1.21],
		[1.46,-.24,-.20,.95,.81,1.33],[1.73,-.50,-.24,.75,.66,1.22],
		[1.92,-.82,-.26,.46,.43,1.16],[2,-.91,-.26,.067,.11,1]],Cloth.SILK)
	_profile([[0,0,0,.41,.45,.83],[.33,0,.04,.52,.49,1.1],[.68,0,.02,.43,.42,1.15],
		[1.02,0,-.23,.29,.27,.92],[1.27,0,-.65,.17,.17,1],[1.31,0,-1.03,.071,.074,.78]],
		_frame(Vector3(-.57,1.49,-.25),Vector3.LEFT),Cloth.SILK)
	_oval(Vector3(-1.88,.45,-.25),Vector3(.21,.25,.21),Cloth.GOLD,1.18)
	_star(Vector3(-1.88,.34,-.03),.36)
	for p in [Vector3(-.44,1.41,.62),Vector3(-1.21,1.59,.18),
			Vector3(-1.63,1.14,.03),Vector3(.24,1.19,.8),Vector3(-.83,1.74,.34)]:
		_star(p,.156)
	_rise([[.499,0,-.08,1.12,1.03,.65],[.54,0,-.08,1.17,1.08,1.22],
		[.87,0,-.08,1.19,1.09,.93],[.91,0,-.08,1.13,1.03,.71]],Cloth.GOLD,36)
	for i in 9:
		var a := i*TAU/9
		var axis := Vector3(sin(a),0,cos(a))
		var at := Vector3(0,.73,-.08)+axis*1.12
		var h := .73 if i == 0 else .58
		_profile([[0,0,0,.37,.09,.81],[.22,0,0,.33,.138,1.17],
			[h,.0,.09,.047,.061,1.21]],_frame(at,Vector3.UP,axis),Cloth.GOLD)
		_oval(at+Vector3.UP*h+axis*.09,Vector3.ONE*.079,Cloth.GOLD,1.4)
		_oval(at+Vector3.UP*.1+axis*.12,Vector3(.119,.177,.125),Cloth.JEWEL)


func _sleeves() -> void:
	_profile([[-.24,0,0,.14,.11,.43],[0,0,0,.59,.57,.97],[.31,0,0,.68,.67,1.19],
		[.67,0,0,.55,.57,.86],[.84,0,0,.54,.56,1.14],[1.18,0,0,.28,.31,.77],
		[1.25,0,0,.01,.01,.46]],Transform3D.IDENTITY,Cloth.SILK,20)
	_parts[&"arm"] = _finish_mesh()
	_profile([[-.32,0,0,.03,.03,.44],[-.07,0,0,.42,.44,1],[.28,0,0,.51,.53,1.3],
		[.61,0,0,.58,.61,.92],[.78,0,0,.63,.63,1],[.84,0,0,.34,.34,.28]],
		Transform3D.IDENTITY,Cloth.INK,20)
	for z in [.38,.72]:
		_profile([[z-.053,0,0,.53,.52,.75],[z,0,0,.65,.65,1.41],[z+.053,0,0,.62,.62,1.06]],
			Transform3D.IDENTITY,Cloth.GOLD,22)
	_profile([[.64,0,0,.23,.26,.84],[.86,0,0,.31,.32,1.2],[1,0,0,.29,.28,.9]])
	_parts[&"cuff"] = _finish_mesh()
	for s: int in [-1,1]:
		_oval(Vector3(0,.02,.08),Vector3(.60,.33,.55),Cloth.SAND,.94)
		for j in 4:
			var dx := (j-1.5)*.255*s
			var reach := .99 - absf(dx)*.39
			_profile([[.12,0,0,.128,.145,.75],[.40,0,0,.175,.19,1.23],
				[reach*.89,0,.09,.141,.15,1.11],[reach,0,.26,.111,.16,.95],
				[reach-.035,0,.41,.068,.071,.79],[reach-.06,0,.44,.01,.01,.78]],
				Transform3D(Basis(Vector3.UP,dx*.32), Vector3(dx,0,0)),Cloth.SAND,12)
		_oval(Vector3(-.51*s,.22,.18),Vector3(.172,.38,.19),Cloth.SAND,1.17,.30*s)
		_parts[&"left" if s < 0 else &"right"] = _finish_mesh()


func _profile(rows: Array, frame := Transform3D.IDENTITY, cloth := 0, n := 16) -> void:
	_loft(rows, frame, cloth as Finish, n)
