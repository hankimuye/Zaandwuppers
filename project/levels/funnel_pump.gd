@tool
extends Node3D
## Scenery behind the north sea rail. The exit clock starts the pump and
## stops advancing it during pause. All vanes and scoops share one axle.
const CENTER := Vector3(0, 20.8, -2.95)
const VANE_COUNT := 9
const SPEED := TAU / 16.0
const STARTUP := 1.5
const IRON := Color("162635")
const BRASS := Color("ee9a39")
const GOLD := Color("ffce6b")
const BRONZE := Color("8c3f21")
const COPPER := Color("c86531")
const BRICK := Color("aa4225")
const STONE := Color("e6c690")
const DEEP := Color("0d3d4c")
const GREEN := Color("11716e")
const BLUE := Color("21a7a5")
const FOAM := Color("9bf1e2")
const UP := Basis(Vector3.RIGHT, -PI/2)
var _rotor := MeshInstance3D.new()
var _finish := ShaderMaterial.new()
var _skin := SurfaceTool.new()
var _cube := BoxMesh.new().get_mesh_arrays()
var _startup := 0.0
var _angle := 0.0


func _ready() -> void:
	_finish.shader = preload("res://levels/funnel_pump.gdshader")
	var frame := MeshInstance3D.new()
	_begin()
	_station()
	_end(frame)
	_begin()
	_wheel()
	_rotor.position = CENTER
	_end(_rotor)


func advance(delta: float) -> void:
	# Integral of a smoothstep speed curve, followed by steady rotation.
	var spin := delta
	if _startup < STARTUP:
		var old := _startup
		_startup = minf(old + delta, STARTUP)
		var a := old / STARTUP
		var b := _startup / STARTUP
		spin -= _startup - old
		spin += STARTUP * (b*b*b*(1.0-b*0.5) - a*a*a*(1.0-a*0.5))
		_finish.set_shader_parameter("charge", b)
	_angle = fposmod(_angle + SPEED * spin, TAU)
	_rotor.rotation.z = -_angle


func _begin() -> void:
	_skin.begin(Mesh.PRIMITIVE_TRIANGLES)
	_skin.set_smooth_group(-1)


func _end(model: MeshInstance3D) -> void:
	_skin.generate_normals()
	_skin.index()
	model.mesh = _skin.commit()
	_skin.clear()
	model.material_override = _finish
	add_child(model)


func _box(p: Vector3, size: Vector3, paint: Color, axis := Basis.IDENTITY) -> void:
	var vertices: PackedVector3Array = _cube[Mesh.ARRAY_VERTEX]
	_skin.set_color(paint)
	for i in _cube[Mesh.ARRAY_INDEX]:
		_skin.add_vertex(p + axis * (vertices[i] * size))


func _quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, paint: Color) -> void:
	_skin.set_color(paint)
	if a != b:
		_skin.add_vertex(a)
		_skin.add_vertex(b)
		_skin.add_vertex(c)
	if c != d:
		_skin.add_vertex(c)
		_skin.add_vertex(d)
		_skin.add_vertex(a)


# Each row sets radius, axial offset and the paint up to the following row.
func _turn(center: Vector3, axis: Basis, profile: Array, steps := 48) -> void:
	var previous := axis.x
	for i in range(1, steps+1):
		var angle := TAU * i / steps
		var ray := axis.x * cos(angle) + axis.y * sin(angle)
		for j in profile.size()-1:
			var a: Array = profile[j]
			var b: Array = profile[j+1]
			var low: Vector3 = center + axis.z * a[1]
			var high: Vector3 = center + axis.z * b[1]
			_quad(low+previous*a[0], low+ray*a[0], high+ray*b[0], high+previous*b[0], a[2])
		previous = ray


func _wheel() -> void:
	# Recess the rotor web behind the blades. Roll the copper edge over
	# the two flanges retaining the scoops.
	_turn(Vector3.ZERO, Basis.IDENTITY, [
		[0,-0.65,IRON], [12.4,-0.65,DEEP], [12.4,1.67,GOLD], [12.6,1.89,BRASS],
		[12.86,1.89,BRONZE], [13.03,1.72,IRON], [14.1,1.72,COPPER], [14.25,1.93,GOLD],
		[14.56,1.93,BRASS], [14.86,1.7,BRONZE], [14.86,1.36,GREEN], [15.15,1.36,DEEP],
		[15.15,-1.34,COPPER], [15.5,-1.34,BRONZE], [15.5,-1.76,IRON], [0,-1.76]
	], 96)
	for i in VANE_COUNT:
		_vane(i*TAU/VANE_COUNT)
	for i in 36:
		var axis := Basis(Vector3.BACK, TAU*i/36)
		var face := axis.x*13.57 + Vector3.BACK*1.83
		_box(face, Vector3(0.65,1.31,0.34), GREEN, axis)
		_box(face + Vector3.BACK*0.23, Vector3(0.43,0.43,0.24), GOLD,
				axis * Basis(Vector3.BACK, PI/4))
		_scoop(axis)
	# Domed spindle with a pale spiral set in a deep socket.
	_turn(Vector3.ZERO, Basis.IDENTITY, [
		[0,4.0,BLUE], [1.01,3.8,GREEN], [1.68,3.52,DEEP], [2.12,3.04,IRON],
		[2.26,3.04,BRASS], [2.38,3.33,GOLD], [2.66,3.33,COPPER], [2.81,3.03,BRONZE],
		[2.81,2.52,IRON], [3.4,2.52,GOLD], [3.65,2.31,COPPER], [3.65,0.68,IRON], [3.1,-0.8]
	], 64)
	for i in 18:
		var axis := Basis(Vector3.BACK, TAU*i/18)
		_box(axis.x*3.1 + Vector3.BACK*2.59, Vector3(0.26,0.26,0.27), BRASS, axis)
	var prev := Vector3.BACK * 4.02
	var outer := prev
	for i in range(1, 81):
		var t := i/80.0
		var ray := Vector3.RIGHT.rotated(Vector3.BACK, t*TAU*1.66)
		var p := ray*1.96*t + Vector3.BACK*(4.05 - 0.76*t*t)
		var edge := p + ray*(0.1+0.12*t)
		_quad(prev, p, edge, outer, FOAM)
		prev = p
		outer = edge


# A rolled leading lip casts a shadow into each curved turquoise scoop.
func _vane(angle: float) -> void:
	var start := Basis(Vector3.BACK, angle)
	var prev := PackedVector3Array()
	const TINT := [IRON, FOAM, GOLD, BRASS, BLUE, GREEN, DEEP, IRON]
	const PROFILE := [Vector2(0,0), Vector2(0,1.23), Vector2(0.026,1.38), Vector2(0.071,1.36),
			Vector2(0.09,1.23), Vector2(0.25,1.09), Vector2(0.56,0.75), Vector2(0.84,0.26),
			Vector2(1,-0.28)]
	for i in 29:
		var t := i/28.0
		var r := 2.96 + 9.54*t
		var row := PackedVector3Array()
		for q in PROFILE:
			var a: float = -(1.0 - t)*(1.42 - 0.51*t) + q.x*TAU/VANE_COUNT
			var z: float = q.y + 0.52 - t*0.44 + sin(t*PI)*0.43
			row.append(start * Vector3(r*cos(a), r*sin(a), z))
		if i:
			for j in TINT.size():
				_quad(prev[j], prev[j+1], row[j+1], row[j], TINT[j])
		prev = row


func _scoop(axis: Basis) -> void:
	var pivot := axis.x * 15.11
	var tilt := axis * Basis(Vector3.BACK, -0.39)
	var p := pivot + tilt.x * 1.09
	_box(p, Vector3(2.42,0.32,3.7), COPPER, tilt)
	_box(p + tilt.x*1.04, Vector3(0.36,0.53,3.95), GOLD, tilt)
	_box(p + tilt.x*0.76 + tilt.y*0.37, Vector3(0.46,0.72,3.44), GREEN, tilt)
	for s in [-1, 1]:
		var rib: Vector3 = p + tilt.y * 0.36 + tilt.z * s * 1.69
		_box(rib, Vector3(2.24,0.84,0.33), BRONZE, tilt)
		_box(rib + tilt.z * s * 0.2, Vector3(1.47,0.26,0.24), BRASS, tilt)


func _station() -> void:
	_box(Vector3(0,0,-9), Vector3(57.4,6,13), BRONZE)
	for y in [0.4,2.4]:
		_box(Vector3(0,y,-9), Vector3(57.8,0.54,13.3), STONE)
	_box(Vector3(0,CENTER.y,-9), Vector3(46,4,5.5), IRON)
	for y in [CENTER.y-2.0,CENTER.y+2.0]:
		_box(Vector3(0,y,-9), Vector3(46,0.48,5.76), COPPER)
	_turn(Vector3(0,CENTER.y,-9), Basis.IDENTITY, [[0,2,IRON], [3,2,BRONZE], [3,4.4]])
	# Reinforce the foot of the shaft with two diagonal ties. Their
	# bronze straps sit behind the sweep of the paddle tips.
	for side in [-1, 1]:
		var axis := Basis(Vector3.BACK, side*PI/4)
		var brace := Vector3(9*side,CENTER.y-9,-9)
		_box(brace, Vector3(2.4,26.8,4.0), DEEP, axis)
		_box(brace + Vector3.BACK*2.15, Vector3(1.37,26.8,0.44), BRONZE, axis)
		for y in [-12,-6,0,6,12]:
			_box(brace + axis.y*y, Vector3(2.56,0.76,4.88), BRASS, axis)
		var pier := Vector3(22.8*side, 0, -7.0)
		_pier(pier)
		_pipe(side)


func _pier(p: Vector3) -> void:
	_turn(p, UP, [
		[0,32.4,GOLD], [0.49,31.82,BRASS], [0.22,31.5,BRASS], [0.22,30.5,BRONZE],
		[1.23,30.36,GOLD], [1.31,29.89,BLUE], [2.41,29.48,GREEN], [3.76,28.61,GREEN],
		[4.62,27.23,DEEP], [4.93,25.9,GOLD], [5.36,25.65,BRONZE], [5.36,25.21,IRON],
		[4.60,25.02,GREEN], [4.60,20.91,BRASS], [5.12,20.68,COPPER], [5.12,20.01,DEEP],
		[4.87,19.82,BRICK], [4.87,13.08,BRONZE], [5.16,12.86,BRASS], [5.16,12.41,IRON],
		[5.46,12.26,BRICK], [5.46,2.15,IRON], [5.89,1.8,DEEP], [5.89,-2]
	], 32)
	for i in 16:
		var axis := Basis(Vector3.UP, TAU*i/16)
		_box(p + Vector3.UP*23 + axis.z*4.64, Vector3(1.13,3.37,0.27), IRON, axis)
		_box(p + Vector3.UP*23 + axis.z*4.79, Vector3(0.55,2.41,0.14), FOAM, axis)
		_box(p + Vector3.UP*16.49 + axis.z*4.86, Vector3(0.21,6.8,0.39), STONE, axis)
		_box(p + Vector3.UP*18 + axis.z*4.99, Vector3(0.77,0.77,0.24), GOLD,
				axis * Basis(Vector3.BACK, PI/4))
	# Recessed iron grate surrounded by arch stones and a bell-mouth flange.
	var mouth := p + Vector3(0,7.36,6.07)
	_turn(mouth, Basis.IDENTITY, [
		[0,-0.39,IRON], [2.8,-0.39,DEEP], [3,0.53,COPPER], [3.34,0.94,GOLD],
		[3.63,0.94,BRONZE], [3.84,0.56,IRON], [3.84,-2.62]
	])
	for i in 24:
		var axis := Basis(Vector3.BACK, TAU*i/24)
		_box(mouth + axis.x*4.32 - axis.z*1.4, Vector3(0.91,1.06,2.97),
				STONE if i%2 else BRICK, axis)
		_box(mouth + axis.x*3.48 + axis.z*0.98, Vector3(0.19,0.19,0.17), IRON, axis)
	for i in range(-4, 5):
		var x := i*0.61
		_box(mouth + Vector3(x,0,0.03), Vector3(0.18,2*sqrt(9.0-x*x),0.17), COPPER)
	_box(mouth + Vector3.BACK*0.15, Vector3(5.96,0.27,0.24), BRASS)


# Copper transfer pipes loop over the axle, behind the rotating scoops.
func _pipe(side: int) -> void:
	var p := Vector3(13.0*side,CENTER.y+4.5,-11)
	for dx in [-9.8, 9.8]:
		_turn(p + Vector3.RIGHT*dx, UP, [[1.63,0,COPPER], [1.63,-6.0]], 24)
	for i in 33:
		var a := PI*i/32
		var b := PI*(i+1)/32
		var from := p + Vector3(cos(a),sin(a),0)*9.8
		var to := p + Vector3(cos(b),sin(b),0)*9.8
		if i % 4 == 0:
			_turn(from, UP.rotated(Vector3.BACK,a),
					[[1.57,0.4,GOLD], [1.86,0.4,BRONZE], [1.86,-0.4,BRASS], [1.57,-0.4]], 24)
		if i < 32:
			for j in 24:
				var u := TAU*j/24
				var v := TAU*(j+1)/24
				var left := Vector3(cos(a),sin(a),0)*1.63
				var right := Vector3(cos(b),sin(b),0)*1.63
				var back := Vector3.BACK*1.63
				_quad(from + left*cos(u) + back*sin(u), from + left*cos(v) + back*sin(v),
						to + right*cos(v) + back*sin(v), to + right*cos(u) + back*sin(u), COPPER)
