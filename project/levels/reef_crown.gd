@tool
extends Node3D
## The two faces share one arch. The deck supplies the two solid piers.
## Only the twin pearls move, driven by the exit clock.
const GOLD := Color("ffce59")
const OCHRE := Color("eb8d21")
const COPPER := Color("99442b")
const CORAL := Color("ef4733")
const TEAL := Color("038981")
const NAVY := Color("113852")
const DARK := Color("071e32")
const IVORY := Color("ffe6ae")
const PEARL := Color("ffffff00")
const TIDE := Color("44d4ca88")
const TURN := Basis(Vector3.UP, PI)
const DIAMOND := Basis(Vector3.BACK, PI/4)
const RISE := 1.8
const REVERSE := Vector3(1,1,-1)
var open_amount := 0.0
var _clock := 0.0
var _finish := ShaderMaterial.new()
var _pearls := MeshInstance3D.new()
var _tool := SurfaceTool.new()
var _block := BoxMesh.new().get_mesh_arrays()


func _ready() -> void:
	_finish.shader = preload("res://levels/reef_crown.gdshader")
	_begin()
	for x in [-13.0, 13.0]:
		_pier(x)
	_arch()
	_circlet()
	for i in range(-2, 3):
		_point(i)
	_end(MeshInstance3D.new())
	_begin()
	for z in [-5.78, 5.78]:
		_gem(Vector3(0,0,z), 3.08, 40)
	_end(_pearls)
	advance(0.0)


func advance(delta: float) -> void:
	_clock += delta
	open_amount = smoothstep(0.0, RISE, _clock)
	_pearls.position.y = 25.9 + open_amount * (3.15 + 0.28 * sin(_clock * 2.4))
	_finish.set_shader_parameter("tide", open_amount)


func _begin() -> void:
	_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	_tool.set_smooth_group(-1)


func _end(instance: MeshInstance3D) -> void:
	_tool.generate_normals()
	_tool.index()
	instance.mesh = _tool.commit()
	_tool.clear()
	instance.material_override = _finish
	add_child(instance)


func _box(p: Vector3, size: Vector3, tint: Color, axis := Basis.IDENTITY) -> void:
	var vertices: PackedVector3Array = _block[Mesh.ARRAY_VERTEX]
	_tool.set_color(tint)
	for i in _block[Mesh.ARRAY_INDEX]:
		_tool.add_vertex(p + axis * (vertices[i] * size))


func _quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, tint: Color) -> void:
	_tool.set_color(tint)
	if a != b:
		_tool.add_vertex(a)
		_tool.add_vertex(b)
		_tool.add_vertex(c)
	if c != d:
		_tool.add_vertex(c)
		_tool.add_vertex(d)
		_tool.add_vertex(a)


func _gem(p: Vector3, radius: float, segments := 10) -> void:
	var orb := SphereMesh.new()
	orb.radius = radius
	orb.height = 2 * radius
	orb.radial_segments = segments
	orb.rings = segments >> 1
	var data := orb.get_mesh_arrays()
	var vertices: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
	_tool.set_smooth_group(0)
	_tool.set_color(PEARL)
	for i in data[Mesh.ARRAY_INDEX]:
		_tool.add_vertex(p + vertices[i])
	_tool.set_smooth_group(-1)


func _pier(x: float) -> void:
	var foot := Vector3.RIGHT * x
	_box(foot + Vector3.UP*6, Vector3(4.62,12,5.25), NAVY)
	for y in [0.0,10.22]:
		_box(foot + Vector3.UP*(y + 0.9), Vector3(4.88,1.8,5.88), DARK)
		for dy in [0.35,1.48]:
			_box(foot + Vector3.UP*(y + dy), Vector3(5,0.42,6), OCHRE)
		_box(foot + Vector3.UP*(y + 0.9), Vector3(4.96,0.46,5.94), TEAL)
	for i in 4:
		var frame := Basis(Vector3.UP, i*PI/2)
		var out := 2.61 if i%2 == 0 else 2.27
		var p := foot + frame.z * out
		var spread := 1.69 if i%2 == 0 else 2.04
		for side in [-1, 1]:
			var stem: Vector3 = p + frame.x * side * spread
			_box(stem + Vector3.UP*6, Vector3(0.54,8.5,0.29), COPPER, frame)
			_box(stem + Vector3.UP*6 + frame.z*0.1, Vector3(0.33,8.5,0.14), GOLD, frame)
			for y in [2.26,9.78]:
				_box(stem + Vector3.UP*y, Vector3(0.81,0.44,0.35), OCHRE, frame)
		_box(p + Vector3.UP*6, Vector3(2.76,8.5,0.12), TEAL, frame)
		_box(p + Vector3.UP*6, Vector3(2.33,8.5,0.18), DARK, frame)
		_fan(p + Vector3.UP*6, frame, 1.0)
		for y in [3.65,8.99]:
			var point: Vector3 = p + Vector3.UP*y
			_box(point, Vector3(0.86,0.86,0.3), OCHRE, frame * DIAMOND)
			_box(point + frame.z*0.13, Vector3(0.53,0.53,0.08), TIDE, frame * DIAMOND)


# A little ribbed scallop carved in relief, with a folded gilt lip.
func _fan(p: Vector3, frame: Basis, size: float) -> void:
	var hinge := p + frame.z * 0.1
	var axis := frame.scaled(Vector3.ONE * size)
	for i in 9:
		var previous := hinge
		var fold := previous
		for j in 5:
			var a := ((i + j/4.0) / 9.0 - 0.5) * 2.96
			var wave := sin(PI * j/4)
			var ray := axis * Vector3(sin(a), 1.12 * cos(a) + 0.57, 0)
			var v := hinge + ray * (1.24 + 0.095*wave) + frame.z * (0.03 + 0.084*wave)
			var w := v.lerp(hinge, 0.085)
			if j:
				_quad(hinge, hinge, fold, w, CORAL if i%2 else IVORY)
				_quad(fold, previous, v, w, GOLD)
			previous = v
			fold = w
	_gem(hinge - frame.z*0.03, 0.15)


# Each wedge has a coffered underside and two stepped archivolts.
func _arch() -> void:
	const COUNT := 33
	const RIB := [
		[0.0,2.7,DARK], [0.0,3.0,OCHRE], [0.13,3.18,GOLD], [0.43,3.18,COPPER],
		[0.6,2.94,NAVY], [0.97,2.94,TIDE], [1.08,2.94,NAVY], [1.42,2.94,GOLD],
		[1.42,3.08,OCHRE], [1.7,3.08,COPPER], [1.78,2.84,IVORY], [2.91,2.84,COPPER],
		[3.0,3.0,GOLD], [3.27,3.0,COPPER], [3.5,2.61,TEAL], [4.93,2.61,TEAL]]
	for i in COUNT:
		var a := PI*(float(i)/COUNT-0.5)
		var b := PI*(float(i+1)/COUNT-0.5)
		var p := Vector3(10.5*sin(a),12+6.32*cos(a),0)
		var q := Vector3(10.5*sin(b),12+6.32*cos(b),0)
		var u := Vector3(0.94*sin(a),0.66*cos(a),0)
		var v := Vector3(0.94*sin(b),0.66*cos(b),0)
		for frame in [Basis.IDENTITY, TURN]:
			for j in RIB.size()-1:
				var r: Array = RIB[j]
				var s: Array = RIB[j+1]
				var stone: Color = OCHRE if j==10 and i%2 else r[2]
				_quad(frame*(p+u*r[0]+Vector3.BACK*r[1]), frame*(p+u*s[0]+Vector3.BACK*s[1]),
						frame*(q+v*s[0]+Vector3.BACK*s[1]), frame*(q+v*r[0]+Vector3.BACK*r[1]), stone)
			var left: Vector3 = frame * (p + u*4.93 + Vector3.BACK*2.61)
			var right: Vector3 = frame * (q + v*4.93 + Vector3.BACK*2.61)
			_quad(left, Vector3(left.x,22,left.z), Vector3(right.x,22,right.z), right, TEAL)
		for j in 9:
			var z1 := Vector3.BACK * (2.7-0.6*j)
			var z2 := z1 - Vector3.BACK * 0.6
			var stone: Color = [OCHRE,NAVY,TEAL,DARK,DARK,DARK,TEAL,NAVY,OCHRE][j]
			_quad(p+z1,q+z1,q+z2,p+z2,stone)
		if i % 2 == 0 and i > 0 and i < COUNT-1:
			var axis := Basis(Vector3.BACK, atan2(q.y-p.y, q.x-p.x))
			var origin := (p+q)*0.5
			var tilt := axis * Basis(Vector3.UP, PI/4)
			_box(origin, Vector3(0.68,0.12,0.68), GOLD, tilt)
			_box(origin - axis.y*0.06, Vector3(0.46,0.08,0.46), TIDE, tilt)
	for side in [-1, 1]:
		_box(Vector3(15.15*side,16.9,0), Vector3(0.53,9.8,5.31), OCHRE)
		for frame in [Basis.IDENTITY, TURN]:
			_fan(frame*Vector3(12.15*side,17.51,2.59),frame,1.52)


# Bow the crown forwards and back so both approaches have the same silhouette.
func _circlet() -> void:
	const ROWS := [[19.92,0.0,COPPER], [20.24,0.7,GOLD], [20.86,0.7,OCHRE],
			[21.1,0.23,NAVY], [23.53,0.23,OCHRE], [23.78,0.81,GOLD],
			[24.27,0.81,OCHRE], [24.51,0.0,OCHRE]]
	for frame in [Basis.IDENTITY, TURN]:
		for i in 32:
			var left := Vector3(i-16,0,4.9-0.0065*(i-16)*(i-16))
			var right := Vector3(i-15,0,4.9-0.0065*(i-15)*(i-15))
			for j in ROWS.size()-1:
				var a: Array = ROWS[j]
				var b: Array = ROWS[j+1]
				var u := Vector3(0,a[0],a[1])
				var v := Vector3(0,b[0],b[1])
				_quad(frame*(left+u),frame*(left+v),frame*(right+v),frame*(right+u),a[2])
			_quad(frame*Vector3(right.x,24.51,right.z), frame*Vector3(left.x,24.51,left.z),
					frame*Vector3(left.x,24.51,0), frame*Vector3(right.x,24.51,0),GOLD)
			_quad(frame*Vector3(left.x,19.92,left.z), frame*Vector3(right.x,19.92,right.z),
					frame*Vector3(right.x,19.92,0), frame*Vector3(left.x,19.92,0), COPPER)
			if i % 2 == 0:
				var p: Vector3 = frame*(right + Vector3(0,22.29,0.3))
				_box(p, Vector3(1.34,1.34,0.42), GOLD, frame * DIAMOND)
				_box(p+frame.z*0.19, Vector3(0.94,0.94,0.2), CORAL, frame * DIAMOND)
				_box(p+frame.z*0.29, Vector3(0.42,0.42,0.14), IVORY, frame * DIAMOND)
			else:
				_gem(frame*(right + Vector3(0,22.29,0.25)),0.3)
		_box(frame*Vector3(15.96,22.21,0), Vector3(0.38,4.58,6.6), OCHRE)
		var side: Basis = frame * Basis(Vector3.UP, PI/2)
		_box(side.z*16.14 + Vector3.UP*22.2, Vector3(6.54,2.52,0.14),NAVY,side)
		_box(side.z*15.42 + Vector3.UP*15.9, Vector3(4.66,7.8,0.03),TEAL,side)
		_fan(side.z*15.43 + Vector3.UP*15.16,side,1.51)
		for j in [-2,0,2]:
			var p: Vector3 = side * Vector3(j,22.21,16.23)
			_box(p, Vector3(1.34,1.34,0.42), GOLD, side * DIAMOND)
			_box(p+side.z*0.19, Vector3(0.94,0.94,0.2), CORAL, side * DIAMOND)
		_mount(frame)


# A second, larger valve cups the pearl. Creases flare up and out from
# the central socket. The gilded edge folds back towards the spires.
func _mount(frame: Basis) -> void:
	const RIBS := 11
	var seam: Vector3 = frame * Vector3(0,24.02,4.99)
	var prev := PackedVector3Array()
	for i in RIBS*6+1:
		var u := 2.0 * i / (RIBS*6) - 1.0
		var wave := 0.5 + 0.5*cos(PI*u*RIBS)
		var rim := frame * Vector3(6.37*sin(1.37*u), 25.11+8.22*cos(1.37*u)+0.48*wave, 2.2+0.38*wave)
		var row := PackedVector3Array()
		for t in [0.0,0.46,0.79,0.83,0.91,0.95,1.0]:
			var p: Vector3 = seam.lerp(rim,t) + frame.z * (1.04 + 0.52 * wave) * sin(t*PI)
			row.append(p)
		row.append(rim - frame.z * 0.41)
		row.append(seam - frame.z * 0.1)
		if i:
			var paint := [GOLD, TEAL if i%6 > 1 else NAVY, TIDE, TEAL, NAVY, GOLD, OCHRE, COPPER]
			for j in paint.size():
				_quad(prev[j],prev[j+1],row[j+1],row[j],paint[j])
		prev = row


# Each point tapers through a curved shoulder to a pearl finial.
func _point(i: int) -> void:
	var base := Vector3(6.4*i,24.47,0)
	var top := Vector3(8.42*i,37.74-3.23*abs(i),0)
	var previous := PackedVector3Array()
	const TINT := [COPPER,GOLD,OCHRE,TEAL,NAVY,GOLD,CORAL,CORAL,GOLD,NAVY,TEAL,OCHRE,GOLD,COPPER]
	const PROFILE := [
		Vector2(-1,0), Vector2(-1,0.76), Vector2(-0.61,0.91), Vector2(-0.54,0.76),
		Vector2(-0.39,0.8), Vector2(-0.31,0.81), Vector2(-0.23,0.93), Vector2(0,1.0),
		Vector2(0.23,0.93), Vector2(0.31,0.81), Vector2(0.39,0.8), Vector2(0.54,0.76),
		Vector2(0.61,0.91), Vector2(1,0.76), Vector2(1,0)]
	for j in 17:
		var s := j/16.0
		var t := s*s
		var width := 0.27 + 2.93*(1.0-s)*(1.0+s*0.41)
		var depth := lerpf(5.1-0.36*i*i,0.46,t)
		var row := PackedVector3Array()
		for q in PROFILE:
			row.append(base.lerp(top,t) + Vector3(q.x*width,0,q.y*depth))
		if j:
			for k in TINT.size():
				var a := previous[k]
				var b := row[k]
				var c := row[k+1]
				var d := previous[k+1]
				_quad(a,b,c,d,TINT[k])
				_quad(d*REVERSE, c*REVERSE, b*REVERSE, a*REVERSE, TINT[k])
		previous = row
	_gem(top,1.06 if i==0 else 0.92,20)
