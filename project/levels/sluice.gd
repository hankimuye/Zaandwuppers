@tool
extends Node3D
## A counterweighted oak gate. The exit clock advances both winches and the
## physical barrier, so the waterway, ropes and weights stop together on pause.
const LIFT := 10.0
const SECONDS := 1.60
const AXLE := 21.3
const RADIUS := 2.85
const BRONZE := Color("bd671f")
const GOLD := Color("ffbf43")
const LIGHT := Color("ffe198")
const OAK := Color("a45a32")
const IRON := Color("182e38")
const SEA := Color("11706e")
const BLUE := Color("173951")
const AQUA := Color("36c4b8")
const STONE := Color("e1c59b")
const RED := Color("d84426")

var open_amount := 0.0
var _elapsed := 0.0
var _barrier := StaticBody3D.new()
var _jump_stop := StaticBody3D.new()
var _door: MeshInstance3D
var _weights: MeshInstance3D
var _wheels: Array[MeshInstance3D]
var _falls: Array[MeshInstance3D]
var _mesh := SurfaceTool.new()
var _finish := ShaderMaterial.new()


func _ready() -> void:
	_finish.shader = preload("res://levels/sluice.gdshader")
	_mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	_bridge()
	_mount()
	_leaf()
	_door = _mount()
	for side in [-1, 1]:
		_box(side * 13, 17.65, 1.65, 2.57, 0.75, IRON)
		for j in 7:
			_box(side * 13, 16.56 + j * 0.36, 1.8, 0.31, 0.88, GOLD if j % 3 == 0 else BRONZE)
		_box(side * 13, 19.1, 0.8, 0.49, 0.52, SEA)
	_weights = _mount()
	_winch()
	var first := _mount()
	for side in [-1, 1]:
		var wheel := first if side == -1 else first.duplicate() as MeshInstance3D
		if side == 1:
			add_child(wheel)
		wheel.position = Vector3(10.15 * side, AXLE, 0)
		_wheels.append(wheel)
	for x in [7.3, 13.0]:
		for side in [-1, 1]:
			_box(side * x, -0.5, 0.21, 1, 0.19, IRON)
			_box(side * x, -0.5, 0.11, 1, 0.2, GOLD)
		var cables := _mount()
		cables.position.y = AXLE
		_falls.append(cables)
	# Keep shots clear of the sky opening above a lowered gate.
	_wall(_barrier, 0.0, 10.36)
	_jump_stop.collision_layer = 32
	_jump_stop.collision_mask = 0
	_wall(_jump_stop, 10.36, 36.0)
	advance(0.0)


func _wall(body: StaticBody3D, base: float, top: float) -> void:
	var shape := CollisionShape3D.new()
	var wall := BoxShape3D.new()
	wall.size = Vector3(16, top - base, 1.54)
	shape.shape = wall
	shape.position.y = (base + top) * 0.5
	body.add_child(shape)
	add_child(body)


func advance(delta: float) -> void:
	if open_amount == 1.0:
		return
	_elapsed = minf(SECONDS, _elapsed + delta)
	open_amount = smoothstep(0.0, SECONDS, _elapsed)
	var travel := open_amount * LIFT
	_door.position.y = travel
	_barrier.position.y = travel
	_weights.position.y = -travel
	_falls[0].scale.y = AXLE - 10.2 - travel
	_falls[1].scale.y = AXLE - 19.1 + travel
	_wheels[0].rotation.z = travel / RADIUS
	_wheels[1].rotation.z = -travel / RADIUS
	if open_amount == 1.0:
		_jump_stop.collision_layer = 0


# One surface for each independently moving assembly, both faces included.
func _mount() -> MeshInstance3D:
	_mesh.set_material(_finish)
	_mesh.index()
	var unit := MeshInstance3D.new()
	unit.mesh = _mesh.commit()
	add_child(unit)
	_mesh.clear()
	_mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	return unit


func _quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, paint: Color) -> void:
	# A solid hub tapers to a single vertex at the centre.
	var normal := (c - a).cross(b - a)
	if normal.is_zero_approx():
		normal = (d - a).cross(c - a)
	if normal.is_zero_approx():
		return
	_mesh.set_color(paint)
	_mesh.set_normal(normal.normalized())
	if not a.is_equal_approx(b) and not b.is_equal_approx(c):
		for point in [a, b, c]:
			_mesh.add_vertex(point)
	if not c.is_equal_approx(d) and not d.is_equal_approx(a):
		for point in [a, c, d]:
			_mesh.add_vertex(point)


func _box(x: float, y: float, w: float, h: float, depth: float, tint: Color, turn := 0.0) -> void:
	var centre := Vector3(x, y, 0)
	var u := Vector3(cos(turn), sin(turn), 0) * (w * 0.5)
	var v := Vector3(-sin(turn), cos(turn), 0) * (h * 0.5)
	_strip(centre-u-v, centre-u+v, centre+u+v, centre+u-v, depth, tint)


func _strip(a: Vector3, b: Vector3, c: Vector3, d: Vector3, depth: float, tint: Color) -> void:
	# Mirrored fins need the same outward winding on both sides.
	if (c-a).cross(b-a).z < 0:
		var old := b
		b = d
		d = old
	var z := Vector3.BACK * (depth * 0.5)
	_quad(a+z,b+z,c+z,d+z,tint)
	_quad(d-z,c-z,b-z,a-z,tint)
	var p := [a,b,c,d,a]
	for i in 4:
		_quad(p[i]-z,p[i+1]-z,p[i+1]+z,p[i]+z,tint.darkened(0.17))


func _ring(x: float, y: float, radius: float, width: float, depth: float, tint: Color, n := 48) -> void:
	var hub := Vector3(x,y,0)
	var z := Vector3.BACK * (depth*0.5)
	for j in n:
		var a := Vector3.RIGHT.rotated(Vector3.BACK, TAU*j/n)
		var b := Vector3.RIGHT.rotated(Vector3.BACK, TAU*(j+1)/n)
		var p := hub + a*radius
		var q := hub + b*radius
		var r := q - b*width
		var s := p - a*width
		_quad(q+z,p+z,s+z,r+z,tint)
		_quad(p-z,q-z,r-z,s-z,tint)
		_quad(p+z,q+z,q-z,p-z,tint.darkened(0.19))
		if width < radius:
			_quad(r+z,s+z,s-z,r-z,tint.darkened(0.21))


func _winch() -> void:
	for i in 24:
		var a := TAU*i/24
		_box(2.84*cos(a),2.84*sin(a),0.38,0.27,1.58,BRONZE,a)
		if i % 3 == 0:
			_box(1.47*cos(a),1.47*sin(a),2.16,0.31,1.57,BRONZE,a)
			_box(1.47*cos(a),1.47*sin(a),2.16,0.1,1.63,GOLD,a)
		_box(2.64*cos(a),2.64*sin(a),0.13,0.13,1.84,LIGHT,a+PI/4)
	_ring(0,0,RADIUS,0.46,1.67,IRON)
	_ring(0,0,2.77,0.31,1.74,BRONZE)
	_ring(0,0,2.80,0.075,1.78,GOLD)
	_ring(0,0,2.47,0.08,1.78,GOLD)
	_ring(0,0,1.55,0.1,1.69,GOLD)
	_ring(0,0,0.74,0.74,1.77,GOLD)
	_ring(0,0,0.55,0.55,1.86,SEA)
	_ring(0,0,0.38,0.38,1.98,LIGHT,8)


func _bridge() -> void:
	_box(0,21.8,25,2.1,1.22,BLUE)
	for i in range(-9,10):
		_box(i*0.78,21.67,0.48,0.48,1.39,GOLD,PI/4)
		_box(i*0.78,21.67,0.25,0.25,1.44,SEA,PI/4)
	for h in [20.82,22.58]:
		_box(0,h,25,0.2,1.38,BRONZE)
		_box(0,h+0.12,25,0.06,1.42,LIGHT)
	_box(0,22.99,26,0.66,1.31,SEA)
	for side in [-1, 1]:
		var x: float = 10.15*side
		_box(x,14.3,4.27,12.6,1.17,STONE)
		_box(x,16,2.8,16,1.22,BLUE)
		_box(x,14,2.22,10,1.23,SEA)
		for u in [-1.76,1.76]:
			_box(x+u,14.2,0.43,12.4,1.35,STONE)
		for j in 11:
			_box(x,8.35+j*0.78,0.59,0.46,1.27,IRON,PI/4)
		for h in [8.36,10.06,17.4,18.19,24.54]:
			_box(x,h,4.66,0.45,1.42,SEA)
			_box(x,h+0.25,4.74,0.13,1.44,GOLD)
		_box(x,23.64,4.41,1.63,1.28,STONE)
		_box(x,25.15,5.65,1.03,1.51,BLUE)
		for i in range(-3,4):
			_box(x+i*0.72,25.15,0.42,0.62,1.54,LIGHT)
		# Stepped copper cupola and finial above each axle.
		_box(x,25.83,6.12,0.34,1.82,GOLD)
		for i in 7:
			var width := 3.24-0.44*i
			var y := 26.0 + 0.50*i
			_strip(Vector3(x-width,y,0), Vector3(x-width+0.56,y+0.52,0),
					Vector3(x+width-0.56,y+0.52,0), Vector3(x+width,y,0),
					1.78-i*0.19, SEA.lightened(i*0.017))
		_box(x,30.52,0.17,3.8,0.17,IRON)
		_box(x,29.8,0.59,0.59,0.59,GOLD,PI/4)
		_box(x,32.43,0.24,0.24,0.24,LIGHT,PI/4)
		_strip(Vector3(x,30.64,0),Vector3(x,32.2,0),Vector3(x+4.4,31.9,0.34),
				Vector3(x+3.03,31.54,0.22),0.05,RED)
		_box(14.98*side,13.2,1.38,10.4,1.67,STONE)
		_box(14.98*side,18.69,1.88,0.48,1.95,SEA)
		_box(14.98*side,19.01,1.96,0.16,1.99,GOLD)
		_box(14.98*side,19.72,1.05,1.05,1.06,SEA,PI/4)


func _leaf() -> void:
	_box(0,5.18,16,10.36,0.66,IRON)
	for i in 24:
		var x := (i-11.5)*0.66
		_box(x,5.18,0.645,10.22,0.72,OAK.darkened((i*3%7)*0.044))
		for y in [0.48,5.18,9.88]:
			_box(x,y,0.134,0.134,1.13,GOLD,PI/4)
	for side in [-1,1]:
		for y in [-1,1]:
			_box(side*4.3,5.18+2.42*y,7.85,0.49,0.8,IRON,side*y*0.52)
			_box(side*4.3,5.18+2.42*y,7.85,0.17,0.85,BRONZE,side*y*0.52)
		_box(side*7.36,5.18,0.86,10.39,1.01,IRON)
		_box(side*7.36,5.18,0.51,10.32,1.04,SEA)
		for j in 7:
			_box(side*7.36,1.54+j*1.21,0.22,0.22,1.06,LIGHT,PI/4)
	for y in [0.48,5.18,9.88]:
		_box(0,y,16,0.72,0.92,BLUE)
		for s in [-1,1]:
			_box(0,y+s*0.34,16,0.11,0.98,GOLD)
	_medallion()


func _medallion() -> void:
	const Y := 5.18
	for j in 32:
		var a := TAU*j/32
		var span := 2.12 if j%4==0 else (1.45 if j%2==0 else 0.92)
		var p := Vector3(cos(a),sin(a),0)
		var n := Vector3(-p.y,p.x,0)
		var base := Vector3(0,Y,0)+p*2.88
		_strip(base-n*0.2,base+n*0.2,base+p*span+n*0.04,base+p*span-n*0.04,1.17,GOLD)
	_ring(0,Y,3.41,3.41,1.21,IRON,64)
	_ring(0,Y,3.25,3.25,1.28,BRONZE,64)
	_ring(0,Y,3.29,0.12,1.39,LIGHT,64)
	_ring(0,Y,3.1,3.1,1.42,SEA,64)
	_ring(0,Y,2.93,2.93,1.5,BLUE,64)
	_ring(0,Y,2.86,0.08,1.58,GOLD,64)
	for j in 16:
		var a := TAU*(j+0.5)/16
		_box(3.045*cos(a),Y+3.045*sin(a),0.138,0.138,1.58,LIGHT,a+PI/4)
	# Opposing curved fins and scalloped enamel scales around a pearl eye.
	for side in [-1,1]:
		_strip(Vector3(-0.74,Y,0),Vector3(-1.93,Y+1.18*side,0),Vector3(-1.98,Y+0.42*side,0),
				Vector3(-1.52,Y,0),1.62,GOLD)
		_strip(Vector3(-0.87,Y,0),Vector3(-0.67,Y+1.92*side,0),Vector3(0.53,Y+1.47*side,0),
				Vector3(0.99,Y,0),1.66,BRONZE)
	for i in 30:
		var a := i*PI/30
		var b := (i+1)*PI/30
		var p := Vector3(0.47+1.66*cos(a),Y,0)
		var q := Vector3(0.47+1.66*cos(b),Y,0)
		var u := Vector3.UP*1.35*sin(a)
		var v := Vector3.UP*1.35*sin(b)
		_strip(p-u,q-v,q+v,p+u,1.71,GOLD)
	_ring(1.46,Y+0.22,0.31,0.31,1.8,BRONZE)
	_ring(1.46,Y+0.22,0.22,0.22,1.87,IRON)
	_ring(1.51,Y+0.26,0.125,0.125,1.94,AQUA)
	for j in 3:
		_ring(1.83-j*0.33,Y+0.86+j*0.41,0.12+j*0.045,0.045,1.62,AQUA,16)
