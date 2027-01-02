@tool
extends Node3D
## Beyond the beds, an open gallery overlooks moonlit water. The mobile
## and its planets clear the upper walk even at the bottom of their swing.
const INK := Color("242144")
const BLUE := Color("3c4579")
const JADE := Color("23727e")
const COPPER := Color("b87344")
const GOLD := Color("f5bd62")
const PEARL := Color("fff3af")
const ICE := Color("5bcbce")
const WINE := Color("932e55")
const AXIS := Vector3(0, 28.7, -6.5)
const UP := Vector3.UP
const FACE := Vector3.BACK
var _frame := Transform3D.IDENTITY
var _wood := []
var _lights := []
var _halos := []
var _mobile := Node3D.new()
var _time := 0.0
var _velvet := SurfaceTool.new()
var _vertices := 0


func _ready() -> void:
	_velvet.begin(Mesh.PRIMITIVE_TRIANGLES)
	for wall in 4:
		var turn := Basis(UP, PI/2 * wall)
		_frame = Transform3D(turn, turn * Vector3.FORWARD * (58 if wall%2 == 0 else 56))
		_gallery(14.0 if wall%2 == 0 else 14.5, wall)
		_horizon(wall)
	var fabric := StandardMaterial3D.new()
	fabric.vertex_color_use_as_albedo = true
	fabric.vertex_color_is_srgb = true
	fabric.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fabric.cull_mode = BaseMaterial3D.CULL_DISABLED
	_velvet.set_material(fabric)
	var curtains := MeshInstance3D.new()
	curtains.mesh = _velvet.commit()
	_velvet.clear()
	curtains.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(curtains)
	_frame = Transform3D.IDENTITY
	_line(AXIS+UP*11, AXIS+UP*73, 0.19, GOLD)
	_flush(self)
	add_child(_mobile)
	_mobile.position = AXIS
	_planetarium()
	_flush(_mobile)
	set_process(not Engine.is_editor_hint())


func _process(delta: float) -> void:
	_time += delta
	_mobile.rotation.y = 0.45 * sin(_time*0.23)
	_mobile.rotation.z = 0.046 * sin(_time*0.56)
	# Keep the point where the suspension lines meet fixed on the chain.
	_mobile.position = AXIS + UP*11 - _mobile.basis*UP*11


func _piece(at: Vector3, size: Vector3, tint: Color, basis := Basis.IDENTITY, lit := false) -> void:
	var shape := _frame * Transform3D(basis.scaled_local(size), at)
	if lit:
		_lights.append([shape, tint])
	else:
		_wood.append([shape, tint])


func _line(a: Vector3, b: Vector3, width: float, tint: Color, lit := false) -> void:
	var span := b - a
	var edge := Basis(Quaternion(UP, span.normalized()))
	_piece((a+b)*0.5, Vector3(width, span.length()+width*0.21, width), tint, edge, lit)


func _glow(at: Vector3, size: float, tint: Color) -> void:
	var panel := Transform3D(Basis.from_scale(Vector3(size, size, 1)), at)
	_halos.append([_frame * panel, tint])


func _flush(host: Node3D) -> void:
	for group in [_wood, _lights, _halos]:
		var data := MultiMesh.new()
		data.transform_format = MultiMesh.TRANSFORM_3D
		data.use_colors = true
		if group == _halos:
			var veil := QuadMesh.new()
			var haze := ShaderMaterial.new()
			haze.shader = preload("res://levels/dream_glow.gdshader")
			veil.material = haze
			data.mesh = veil
		else:
			var beam := BoxMesh.new()
			var finish := StandardMaterial3D.new()
			finish.vertex_color_use_as_albedo = true
			if group == _lights:
				finish.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			beam.material = finish
			data.mesh = beam
		data.instance_count = group.size()
		for i in group.size():
			data.set_instance_transform(i, group[i][0])
			data.set_instance_color(i, group[i][1])
		var batch := MultiMeshInstance3D.new()
		batch.multimesh = data
		batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		host.add_child(batch)
		group.clear()


# Each bay is cut from two circular arcs which meet at a pointed crown.
func _gallery(span: float, wall: int) -> void:
	var width := span * 8.0
	_piece(Vector3(0, -0.5, 0), Vector3(width, 2.8, 2.1), INK)
	_piece(Vector3(0, 0.9, 0), Vector3(width, 0.24, 2.38), GOLD)
	for i in 9:
		var p := Vector3.RIGHT * (i-4) * span
		_piece(p + UP*8, Vector3(1.63, 16, 1.53), INK)
		_piece(p + UP*8, Vector3(1.12, 16, 1.73), BLUE)
		_piece(p + UP*8, Vector3(0.13, 16, 1.8), GOLD)
		for y in [1.32, 2.05, 11.46, 12.22, 16.0]:
			_piece(p + UP*y, Vector3(2.32, 0.54, 2.12), JADE)
			_piece(p + UP*(y+0.29), Vector3(2.39, 0.1, 2.21), GOLD)
		_piece(p + UP*17, Vector3(1.65, 1.65, 1.35), COPPER, Basis(FACE, PI/4))
		_piece(p + UP*17 + FACE*0.7, Vector3(0.91, 0.91, 0.12), ICE, Basis(FACE, PI/4), true)
		if i == 8:
			continue
		var apex := p + Vector3(span/2, 12, 0)
		for sign_x in [-1, 1]:
			var arm: Vector3 = Vector3.RIGHT * sign_x * span * 0.5
			var prev := apex + arm
			for j in range(1, 13):
				var t := j * PI/36
				var next := apex + arm*(2*cos(t)-1) + UP*10.6*sin(t)
				_line(prev, next, 0.97, JADE)
				_line(prev+FACE*0.54, next+FACE*0.54, 0.16, GOLD)
				_line(prev-UP*0.95, next-UP*0.95, 0.13, COPPER)
				prev = next
			if (i+wall)%2 == 0:
				_curtain(apex + arm, -sign_x)
		_lamp(apex + UP*9.15, 3.25 + 2.0*sin(3.83*i + wall))
		var fin := apex + UP*9.31
		_piece(fin, Vector3(1.34, 1.34, 1.29), COPPER, Basis(FACE, PI/4))
		_line(fin, fin+UP*3.2, 0.16, GOLD)
		_piece(fin+UP*3.2, Vector3(0.54, 0.54, 0.54), PEARL, Basis(FACE, PI/4), true)


func _curtain(at: Vector3, side: int) -> void:
	# Pleats gather at a brass tie and fan out to follow the arch.
	for row in 13:
		var y := (row - 4.0)/8.0
		var spread := pow(absf(y), 1.65)
		for col in 33:
			var t := col/32.0
			var x := 0.52 + t*1.35 + spread*(1.71 + t*3.1)
			var h := -5.3 + y*10.6 + spread*(3.52*t + 0.37*sin(t*PI))
			var fold := cos(t*TAU*5 + 0.3*y)
			var z := 1.29 + fold*(0.17+0.38*spread)
			var tint := WINE.lightened(0.13).darkened(0.3 - 0.24*fold)
			if row == 0 or col >= 31 or row == 12:
				tint = GOLD.darkened(0.25 - 0.17*fold)
			_velvet.set_color(tint)
			_velvet.add_vertex(_frame * (at + Vector3(side*x, h, z)))
			if row and col:
				for idx in [-34,-33,0,-34,0,-1]:
					_velvet.add_index(_vertices+idx)
			_vertices += 1
	_piece(at+Vector3(side*1.22, -5.3, 1.32), Vector3(2.06, 0.52, 1.32), GOLD)
	_piece(at+Vector3(side*1.22, -5.3, 2.01), Vector3(0.62, 0.62, 0.19), JADE, Basis(FACE, PI/4))
	_piece(at+Vector3(side*1.22, -5.3, 2.13), Vector3(0.28, 0.28, 0.1), ICE, Basis(FACE, PI/4), true)


func _lamp(at: Vector3, drop: float) -> void:
	var lamp := at - UP*drop
	_line(at, lamp, 0.091, COPPER)
	_piece(lamp, Vector3(0.87, 1.44, 0.87), PEARL, Basis.IDENTITY, true)
	for side in [-1, 1]:
		_piece(lamp+Vector3(0.44*side, 0, 0.44), Vector3(0.1, 1.62, 0.1), COPPER)
		_line(lamp+Vector3(0.52*side, 0.85, 0.5), lamp+UP*1.34, 0.11, GOLD)
	for y in [-0.79, 0.79]:
		_piece(lamp+UP*y, Vector3(1.26, 0.24, 1.26), GOLD)
	_piece(lamp-UP*1.14, Vector3.ONE*0.46, GOLD, Basis(FACE, PI/4))
	_glow(lamp+FACE*0.46, 6.3, Color(1.0, 0.53, 0.12, 0.81))


func _horizon(wall: int) -> void:
	_piece(Vector3(0, -2.6, -56), Vector3(340, 0.7, 112), Color("29457a"))
	for i in 88:
		var at := Vector3(84*sin(i*3.8), -2.2, -15.0 - 11.5*cos(i*2.7))
		_piece(at, Vector3(0.63+3.0*absf(sin(i)), 0.038, 0.13), Color("6194b7"), Basis.IDENTITY, true)
	for i in 17:
		var high := 3.2 + 3.6*sin(i*1.81 + wall)
		var roof := Vector3((i-8)*12, high, -57 - 15*cos(i*3.77))
		_piece(roof-UP*6, Vector3(12, 12, 8), INK)
		_piece(roof, Vector3(12.4, 0.45, 8.45), BLUE)
		if i%4 != 2:
			for side in [-1, 1]:
				var slope := Basis(FACE, side*0.53)
				_piece(roof+Vector3(-3*side, 1.73, 0), Vector3(6.96, 0.38, 8.52), BLUE, slope)
			_piece(roof+UP*1.41, Vector3(4.65, 4.65, 7.92), INK, Basis(FACE, PI/4))
		for j in 4:
			_piece(roof+Vector3(j*2.7-4, -2.1, 4), Vector3(0.54, 1.25, 0.3), GOLD, Basis.IDENTITY, true)
		if i%4 == 2:
			_piece(roof+UP*3, Vector3(4, 6, 4), INK)
			_piece(roof+UP*6.35, Vector3(3.7, 1.3, 3.7), PEARL, Basis.IDENTITY, true)
			_piece(roof+UP*7, Vector3(4.5, 0.45, 4.5), JADE)
			_piece(roof+UP*9, Vector3(0.33, 5, 0.33), GOLD)
			_glow(roof+Vector3(0, 6.35, 2.2), 8, Color(1.0, 0.56, 0.18, 0.6))


func _planetarium() -> void:
	# Brass equatorial band and an inclined ecliptic around a perforated moon.
	var tilt := Basis(FACE, -0.22) * Basis(Vector3.RIGHT, 0.19)
	for i in 96:
		var a := i*TAU/96
		var b := (i+1)*TAU/96
		var u := FACE.rotated(UP, a)
		var v := FACE.rotated(UP, b)
		_line(tilt*u*12, tilt*v*12, 0.21, GOLD)
		_line(tilt*u*12-UP*0.44, tilt*v*12-UP*0.44, 0.12, COPPER)
		_line(u*9.7+UP*2, v*9.7+UP*2, 0.14, GOLD)
		_line(tilt*u*12.06, tilt*u*(13.07 if i%4 == 0 else 12.52), 0.11, GOLD, true)
		if i%12 == 6:
			_line(tilt*u*12, UP*11.08, 0.067, COPPER)
			var hook := tilt*u*12-UP*0.51
			var star := Vector3(hook.x, -7.23 + 0.51*sin(i*0.83) - 0.047*hook.z, hook.z)
			_line(hook, star, 0.072, GOLD)
			# Face each star outwards so the high walk has a distinct view.
			_frame = Transform3D(Basis(UP, a), star)
			_star(Vector3.ZERO, 1.28)
			_frame = Transform3D.IDENTITY
	_piece(UP*11, Vector3.ONE*0.94, GOLD, Basis(FACE, PI/4))
	_line(UP*10.9, UP*5.96, 0.12, COPPER)
	for i in 64:
		var p := UP.rotated(FACE, i*TAU/64)
		var q := UP.rotated(FACE, (i+1)*TAU/64)
		_line(p*6.1, q*6.1, 0.17, GOLD, true)
		if i%4 == 0:
			_line(p*6.1, p*6.63, 0.11, GOLD)
	# The two arcs share their tips. Cross braces leave the sky visible.
	var lift := Basis(FACE, 0.36)
	for side in [0, 1]:
		var angle := 1.06 if side == 0 else PI-1.06
		var span := TAU - 2*angle
		var shift: Vector3 = Vector3.RIGHT * side * 2*cos(1.06)
		for i in 48:
			var u := Vector3.RIGHT.rotated(FACE, angle+span*i/48) + shift
			var v := Vector3.RIGHT.rotated(FACE, angle+span*(i+1)/48) + shift
			_line(lift*u*5.3, lift*v*5.3, 0.52 if side == 0 else 0.31, GOLD, true)
			if side == 0 and i%3 == 0:
				var tie := Vector3.RIGHT.rotated(FACE, PI-1.06+2.12*i/48) + Vector3.RIGHT*2*cos(1.06)
				_line(lift*u*5.3, lift*tie*5.3, 0.11, COPPER)
	_star(Vector3(2.34, 0.25, 0), 2.13)


func _star(at: Vector3, radius: float) -> void:
	for i in 8:
		var ray := UP.rotated(FACE, i*PI/4)
		var tip := at + ray*radius*(1.0 if i%2 == 0 else 0.59)
		for side in [-1, 1]:
			var root := at + ray.rotated(FACE, side*PI/8) * radius*0.23
			_line(root, tip, 0.13, GOLD, true)
	_piece(at, Vector3.ONE*0.57*radius, PEARL, Basis(FACE, PI/4), true)
	_glow(at+FACE*0.32*radius, radius*3.23, Color(1.0, 0.49, 0.05, 0.69))
