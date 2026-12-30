@tool
extends RefCounted
## A copper reservoir hangs between two shipyard trestles. All timber, cables
## and fittings join the street's existing batches. The facade has no doorway.
const ENAMEL := preload("res://campaign/bucket_enamel.gdshader")
const OAK := Color("854624")
const TAR := Color("48291e")
const IRON := Color("2f363c")
const GOLD := Color("e3a651")
const TEAL := Color("176d72")
const STONE := Color("e2c191")
const AXLE := Vector3(0, 22.52, -47)
var _yard: Node3D


func build(market: Node3D) -> void:
	_yard = market
	_front()
	_frame()
	_reservoir()
	_winch()
	_yard = null


func _beam(a: Vector3, b: Vector3, size: float, tint: Color) -> void:
	var axis := (b - a).normalized()
	var up := Vector3.RIGHT if absf(axis.y) > 0.99 else Vector3.UP
	var basis := Basis.looking_at(axis, up).scaled_local(Vector3(size, size, a.distance_to(b) + 0.024))
	_yard._trim.append([Transform3D(basis, a.lerp(b, 0.5)), tint])


func _disc(at: Vector3, width: float, length: float, tint: Color, axis := Vector3.UP) -> void:
	var basis := Basis(Quaternion(Vector3.UP, axis)).scaled_local(Vector3(width, length, width))
	_yard._bands.append([Transform3D(basis, at), tint])


func _front() -> void:
	# Keep the window well above the key so it never reads as a second gate.
	_yard._slat(Vector3(0, 9.26, -42.94), Vector3(6.1, 1.48, 0.12), TAR)
	_yard._slat(Vector3(0, 8.47, -42.87), Vector3(8.1, 0.3, 0.26), STONE)
	_yard._slat(Vector3(0, 8.24, -42.89), Vector3(7.72, 0.16, 0.22), OAK)
	for i in range(-8, 9):
		var a := i * PI / 17
		var x := 0.36 * i
		var h := sqrt(3.06 * 3.06 - x * x)
		_yard._slat(Vector3(x, 10 + h/2, -42.94), Vector3(0.36, h, 0.105), TAR)
		var out := Vector3(sin(a), cos(a), 0)
		var origin := Vector3(0, 10, -42.82)
		_yard._slat(origin + out * 3.38, Vector3(0.66, 0.84 if i else 1.21, 0.18),
				STONE if i % 2 else Color("bc8752"), -a)
		_beam(origin + out * 0.4, origin + out * 3, 0.084, GOLD)
	_disc(Vector3(0, 10, -42.82), 1.42, 0.15, TEAL, Vector3.BACK)
	_disc(Vector3(0, 10, -42.74), 0.87, 0.04, GOLD, Vector3.BACK)
	for i in range(-8, 9):
		_yard._slat(Vector3(0.346*i, 9.31, -42.84), Vector3(0.13, 1.38, 0.081), TEAL)
	for side in [-1, 1]:
		_yard._slat(Vector3(side * 3.4, 8, -42.89), Vector3(0.83, 4, 0.22), STONE)
		for h in [6.29, 9.87]:
			_yard._slat(Vector3(side * 3.4, h, -42.87), Vector3(1.13, 0.42, 0.26), OAK)
		_yard._slat(Vector3(side * 5.84, 10.45, -42.91), Vector3(1.54, 6.6, 0.16), TEAL)
		for x in [-0.67, 0.67]:
			_yard._slat(Vector3(side*5.84+x, 10.45, -42.79), Vector3(0.07, 6.6, 0.06), GOLD)
		_disc(Vector3(side * 5.84, 11.63, -42.81), 1.05, 0.15, GOLD, Vector3.BACK)
		_disc(Vector3(side * 5.84, 11.63, -42.73), 0.59, 0.08, TEAL, Vector3.BACK)
	for y in [14.31, 15.08]:
		_yard._slat(Vector3(0, y, -47), Vector3(17.46, 0.58, 9.24), TAR if y < 15 else OAK)
	_yard._slat(Vector3(0, 14.71, -47), Vector3(17.04, 0.26, 8.9), GOLD)
	for i in range(-6, 7):
		_yard._slat(Vector3(i*1.27, 14.08, -42.52), Vector3(0.42, 0.98, 0.6), OAK)


func _frame() -> void:
	for side in [-1.0, 1.0]:
		var x: float = side * 7.13
		for end in [-1.0, 1.0]:
			var foot := Vector3(x, 15, -47 + end*3.39)
			var peak := Vector3(x, 30.32, -47 + end*0.44)
			_beam(foot, peak, 0.91, OAK)
			for k in 4:
				var at := foot.lerp(peak, 0.055 + k*0.303)
				_yard._slat(at, Vector3(1.09, 0.53, 1.11), IRON, 0, -end*0.189)
				_disc(at + Vector3.BACK * end*0.55, 0.259, 0.17, GOLD, Vector3.BACK)
			_beam(Vector3(x, 25.26, -47 + end*1.47), Vector3(x*0.53, 29.77, -47 + end*0.56), 0.54, TAR)
		for h in [17.2, 21.72, 26.23]:
			_yard._slat(Vector3(x, h, -47), Vector3(1.05, 0.44, 8.58-0.385*(h-15)), TAR)
		_beam(Vector3(x, 17.2, -49.95), Vector3(x, 21.7, -44.83), 0.39, OAK)
		_beam(Vector3(x, 17.2, -44.05), Vector3(x, 21.7, -49.17), 0.39, OAK)
		_beam(Vector3(x, 25.36, -47), Vector3(side * 11.58, 29.65, -47), 0.51, OAK)
		_beam(Vector3(0, 32.3, -47), Vector3(side*11.8, 29.88, -47), 0.39, TAR)
		_beam(Vector3(x, 30, -47), Vector3(0, 32.3, -47), 0.41, OAK)
		# Auxiliary lines hang at different heights to break the skyline symmetry.
		var drop := 17.9 if side < 0 else 22.09
		_beam(Vector3(11.63*side, 29.87, -47), Vector3(11.63*side, drop+3.28, -47), 0.135, TAR)
		_yard._pail(Vector3(11.63*side, drop, -47), 3.08, Color("ad5c30") if side < 0 else TEAL)
		for edge in [-1, 1]:
			_beam(Vector3(side*11.63, drop+3.28, -47), Vector3(side*11.63+edge*1.52, drop+1.59, -47), 0.148, IRON)
	_yard._slat(Vector3(0, 29.77, -47), Vector3(24.95, 1.11, 1.56), OAK)
	_yard._slat(Vector3(0, 30.37, -47), Vector3(25.2, 0.14, 1.72), GOLD)
	for x in [-11.63, -7.13, 7.13, 11.63]:
		_yard._slat(Vector3(x, 29.77, -47), Vector3(0.84, 1.34, 1.94), IRON)
		_disc(Vector3(x, 29.77, -46), 0.47, 0.14, GOLD, Vector3.BACK)


func _reservoir() -> void:
	# Rolled rim, tapered shell and a recessed underside, in the same chipped
	# metal as the Drulepuul. Each ring holds height, radius, light and wear.
	var profile := [
		[0.679, 0.02, 0.17, 0.0], [0.679, 0.47, 0.25, 0.18],
		[0.728, 0.472, 0.86, 0.74], [0.739, 0.486, 1.0, 0.97],
		[0.735, 0.512, 1.0, 0.96], [0.72, 0.519, 0.95, 0.69],
		[0.686, 0.519, 0.91, 0.66], [0.678, 0.493, 0.65, 0.32],
		[0.626, 0.484, 0.85, 0.11], [0.125, 0.403, 1.0, 0.0],
		[0.036, 0.389, 0.73, 0.25], [0.024, 0.401, 0.91, 0.89],
		[0.0, 0.401, 0.84, 0.78], [-0.003, 0.373, 0.55, 0.23],
		[0.017, 0.366, 0.45, 0.06], [0.017, 0.0, 0.45, 0.13],
	]
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sides := 64
	for i in profile.size():
		var row: Array = profile[i]
		tool.set_uv(Vector2(row[2], row[3]))
		for j in sides:
			var a := TAU * j / sides
			tool.add_vertex(Vector3(row[1]*sin(a), row[0], row[1]*cos(a)))
			if i > 0:
				var n := i*sides+j
				var k := i*sides+(j+1)%sides
				for index in [n-sides, k, n, n-sides, k-sides, k]:
					tool.add_index(index)
	tool.generate_normals()
	var skin := ShaderMaterial.new()
	skin.shader = ENAMEL
	skin.set_shader_parameter("enamel", Color("268f84"))
	var bowl := MeshInstance3D.new()
	bowl.mesh = tool.commit()
	bowl.material_override = skin
	bowl.position = Vector3(0, 16.19, -47)
	bowl.scale = Vector3.ONE * 10.4
	_yard.add_child(bowl)
	for h in [16.96, 22.33]:
		var d := 8.48 if h < 20 else 10.22
		_disc(Vector3(0, h, -47), d, 0.43, IRON)
		for i in 32:
			var axis := Vector3(sin(TAU*i/32), 0, cos(TAU*i/32))
			_disc(Vector3(0, h, -47) + axis*d*0.5, 0.205, 0.145, GOLD, axis)


func _winch() -> void:
	var last := AXLE + Vector3.RIGHT * 5.21
	for i in range(1, 25):
		var a := PI * i / 24
		var next := AXLE + Vector3(5.21*cos(a), 5.21*sin(a), 0)
		_beam(last, next, 0.42, IRON)
		last = next
	for side in [-1, 1]:
		_disc(AXLE + Vector3.RIGHT * side * 5.19, 1.29, 0.6, IRON, Vector3.RIGHT)
		_disc(AXLE + Vector3.RIGHT * side * 5.53, 0.63, 0.27, GOLD, Vector3.RIGHT)
		_beam(Vector3(side*0.92, 27.68, -47), Vector3(side*0.92, 29.5, -47), 0.28, TAR)
	_disc(Vector3(0, 27.74, -47), 0.86, 2.54, OAK, Vector3.RIGHT)
	for i in 3:
		_disc(Vector3(0, 29.79, -46.19 + 0.29*i), 2.74-0.87*i, 0.35, [TAR, GOLD, IRON][i], Vector3.BACK)
	_yard._slat(Vector3(0, 32.8, -47), Vector3(0.28, 6.2, 0.28), OAK)
	_disc(Vector3(0, 35.9, -47), 0.47, 0.31, GOLD)
	# A wind-bent, forked pennon on the high mast.
	for i in 16:
		var t := i / 15.0
		var height := 1.86 - 0.4*t
		var y := 34.4 + 0.25*sin(t*TAU) - 0.48*t
		var z := -47 + 0.29*sin(t*TAU)
		var slit := maxf(t-0.68,0) * 2.84
		for side in [-1, 1]:
			_yard._slat(Vector3(i*0.31, y+side*(height+slit)*0.25, z),
					Vector3(0.36, (height-slit)*0.5, 0.056), Color("b83822"), 0, 0, -0.37*cos(t*TAU))
