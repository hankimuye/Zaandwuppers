@tool
extends "res://levels/moon_court.gd"
## Two freestanding bunks leave three independent circuits under the mobile.
const WINE := Color("9d3451")
const OCEAN := Color("167782")
const MAPLE := Color("b66a44")
const WALNUT := Color("552735")
const SATIN := Color("ffe6af")
const GLEAM := Color("ffcc5e")
const PLUSH := Color("392554")
const CLOTH := preload("res://levels/nursery_floor.gdshader")
var _turned := []


func _ready() -> void:
	_paving()
	_night()
	var base := ShaderMaterial.new()
	base.shader = CLOTH
	_materials[FLOOR] = base
	_limits.collision_layer = 32
	_limits.collision_mask = 0
	add_child(_limits)
	_room()
	for s in [-1, 1]:
		_bunk(s, WINE if s < 0 else OCEAN)
	_deck(-8, 8, -16, -8, 6, GILT)
	for z in [-16, -8]:
		_guardrail(Vector3(-8, 6, z), Vector3(8, 6, z), WALNUT)
	_toy_chest()
	_furnish()
	_detail()
	add_child(preload("res://levels/nursery_sky.gd").new())
	add_child(preload("res://levels/nursery_toys.gd").new())
	_batch(BoxMesh.new(), _trim)
	_batch(_drum(0.5), _bands)
	var globe := SphereMesh.new()
	globe.radial_segments = 24
	globe.rings = 12
	globe.height = 1.0
	_batch(globe, _turned)
	var glass := BoxMesh.new()
	_batch(glass, _glass)
	glass.material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var veil := QuadMesh.new()
	_batch(veil, _halos)
	var glow := ShaderMaterial.new()
	glow.shader = preload("res://levels/dream_glow.gdshader")
	veil.material = glow


func _room() -> void:
	_lower_floor(Rect2(-52, -54, 104, 108), [
			Vector2(44, 39), Vector2(44, 31), Vector2(44, 15), Vector2(32, 15),
			Vector2(32, -9), Vector2(42, -9), Vector2(42, -29), Vector2(42, -37)],
			Rect2(25, -6, 14, 18), Gallery.Style.DREAM, 1)
	_rim(Vector3(-52, 0, 54), Vector3(52, 0, 54))
	for x in [-52, 52]:
		_rim(Vector3(x, 0, -54), Vector3(x, 0, 54))
	_rim(Vector3(-52, 0, -54), Vector3(-44, 0, -54))
	_rim(Vector3(-40, 0, -54), Vector3(52, 0, -54))
	$ExitGate.position = Vector3(-42, 0, -54)
	$ExitGate.rotation.y = 0
	_rock_block(-44, -40, -56, -54, 1, FLOOR, -1)
	_rock_block(-44, -40, -57, -56, 5, WALNUT)
	_rock_block(-46, -38, -55, -54, 2.1, OCEAN, 3)
	_jump_limit(_limits, Vector3(-42, 19, -54.5), Vector3(8, 30, 1))
	for s in [-1, 1]:
		_block(Vector3(-42+s*2.7, 1.5, -54.6), Vector3(2.6, 3, 1.2), WALNUT, true)
		_block(Vector3(-42+s*1.72, 1.5, -55.5), Vector3(0.6, 3, 1), WALNUT, true)
		_post(-42+3*s, -54, 6.3, OCEAN)
	_arch(Vector3(-42, 3.17, -53.7), 2.61, 0.58)


func _bunk(s: int, tint: Color) -> void:
	var x := 23*s
	for h in [6, 12]:
		var front := 20 if h == 6 else 4
		var deep: int = front + 20
		var cloth := Color("d65361") if s < 0 else Color("2397a3")
		_block(Vector3(x, h-0.58, front-deep/2.0), Vector3(30, 1.16, deep), FLOOR, true)
		_pad(Vector3(x, h, front-deep/2.0), Vector3(30, 0.66, deep), cloth)
		# The open section on the footboard receives the stair. Leave a drop
		# above the rear flight so the key carrier can descend in one leap.
		var stair_x: int = x if h == 6 else 21*s
		_fence(x-15, stair_x-4, h, front, tint)
		_fence(stair_x+4, x+15, h, front, tint)
		_fence(x-15, 31*s-4, h, -20, tint)
		_fence(31*s+4, x+15, h, -20, tint)
		_guardrail(Vector3(38*s,h,-20),Vector3(38*s,h,front),tint)
		var gap := -12 if h == 6 else 0
		var half := 4 if h == 6 else 3
		_guardrail(Vector3(8*s,h,-20),Vector3(8*s,h,gap-half),tint)
		_guardrail(Vector3(8*s,h,gap+half),Vector3(8*s,h,front),tint)
	for z in [-19, 19]:
		for side in [-1, 1]:
			_post(x+14*side, z, 15.6 if z < 0 else 9.6, tint)
	# Front supports sit against the side rails of the lower bunk.
	for edge in [8,38]:
		var start := Vector3(edge*s, 6, 3.78)
		_hitbox(start + Vector3.UP*2.5, Vector3(0.61, 5, 0.61))
		_ring(start + Vector3.UP*2.5, 0.66, 5.0, WALNUT)
		for y in [0.26, 0.47, 4.12, 4.36, 4.6]:
			_ring(start + Vector3.UP*y, 0.83, 0.13, GILT)
		_ring(start + Vector3.UP*2.35, 0.68, 2.8, tint)
	_steps(Vector3(x, 0, 34), NORTH, tint)
	_steps(Vector3(31*s, 0, -34), -NORTH, tint)
	_steps(Vector3(21*s, 6, 18), NORTH, tint)


func _fence(a: int, b: int, h: int, z: int, tint: Color) -> void:
	_guardrail(Vector3(a, h, z), Vector3(b, h, z), tint)


func _post(x: int, z: int, h: float, tint: Color) -> void:
	var at := Vector3(x, 0, z)
	_hitbox(at + Vector3.UP*h/2, Vector3(1.76, h, 1.76))
	_ring(at+Vector3.UP*h/2, 1.78, h, WALNUT)
	for i in range(0, int(h)-2, 6):
		var base := at + Vector3.UP*i
		_ring(base+Vector3.UP*1.4, 1.82, 2, tint)
		for height in [0.26, 0.51, 2.32, 2.56]:
			_ring(base+Vector3.UP*height, 1.98, 0.12, GILT)
	_ring(at+Vector3.UP*h, 2.2, 0.33, GILT)
	_ring(at+Vector3.UP*(h+0.26), 1.68, 0.30, MAPLE)
	_oval(at+Vector3.UP*(h+1.12), Vector3(1.86, 1.65, 1.86), GILT)
	_ring(at+Vector3.UP*(h+1.04), 1.94, 0.21, tint)
	_ring(at+Vector3.UP*(h+1.94), 0.73, 0.18, GILT)
	_oval(at+Vector3.UP*(h+2.18), Vector3(0.44, 0.46, 0.44), SATIN)
	for j in 8:
		var ray := Vector3.BACK.rotated(Vector3.UP, j*TAU/8)
		for y in range(3, int(h)-2, 6):
			_slat(at + ray*0.87 + Vector3.UP*(y+0.93), Vector3(0.09,2.52,0.09), MAPLE)


func _oval(at: Vector3, size: Vector3, tint: Color, roll := 0.0) -> void:
	var basis := Basis(Vector3.BACK, roll).scaled_local(size)
	_turned.append([Transform3D(basis, at), tint])


func _hitbox(at: Vector3, size: Vector3) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	_collision(at, shape)


func _pad(at: Vector3, size: Vector3, tint: Color) -> void:
	var half := size.z/2
	var x := at.x
	var z := at.z+half
	_slat(at-Vector3.UP*0.43, size+Vector3(0.09,0,0.09), tint)
	for row in [-0.12, -0.75, -1.11]:
		_slat(at+Vector3.UP*row, Vector3(size.x+0.16,0.085,size.z+0.16), SATIN if row > -1 else GILT)
	_slat(at-Vector3.UP*0.92, Vector3(size.x+0.11,0.31,size.z+0.11), WALNUT)
	for i in 30:
		var point := Vector3(x-14.5+i,at.y-0.43,z+0.057)
		_slat(point,Vector3(0.32,0.32,0.035),SATIN if i%2 else WALNUT, PI/4)
	for side in [-1, 1]:
		for i in int(size.z):
			var point := Vector3(x+15.057*side,at.y-0.43,z-i-0.5)
			_slat(point,Vector3(0.035,0.31,0.31),SATIN if i%2 else WALNUT,0,PI/4)
		# Scalloped eiderdowns hang below the footboards, clear of the steps.
		for i in 10:
			var xx: float = x + side*(6.55+i*0.83)
			var hem := Vector3(xx,at.y-1.03,z+0.06)
			_oval(hem, Vector3(0.95,1.31,0.19), tint if i%2 else tint.darkened(0.19))
			_oval(hem+Vector3.DOWN*0.39+Vector3.BACK*0.08,Vector3(0.12,0.12,0.12),GILT)
	for i in 9:
		var line := Vector3(x,at.y-1.24,at.z+half*(i-4)/4.2)
		_slat(line, Vector3(29.9,0.19,0.27),WALNUT)


func _toy_chest() -> void:
	# Leave a 1.14 m opening below the brass latch, with the pearl inside.
	_rock_block(39,51,-12,-6,5,WINE)
	_rock_block(39,51,-2,4,5,WINE)
	_rock_block(50,51,-6,-2,5,WALNUT)
	_rock_block(39,50,-6,-2,3.86,WALNUT,1.14)
	for z in [-11.7,-9.6,1.6,3.7]:
		_slat(Vector3(45,2.54,z),Vector3(12.15,5.08,0.32),GILT)
		for i in 6:
			_oval(Vector3(38.91,0.4+i*0.84,z),Vector3.ONE*0.135,WALNUT)
	for y in [0.2,1.07,3.65,4.82]:
		for z in [-9,1]:
			_slat(Vector3(45,y,z), Vector3(12.13,0.12,6.1),MAPLE)
	# A fall from the east bunk can land on the barrel lid. Match the hull
	# to the curved wooden ribs so neither a player nor a jet goes through.
	var lid := ConvexPolygonShape3D.new()
	var outline := PackedVector3Array()
	for i in range(-10,11):
		var a := i*0.076
		var point := Vector3(45+8.65*sin(a),-1.27+8.65*cos(a),-4)
		for end in [-8, 8]:
			outline.append(point+Vector3(0,0.14,end))
		_slat(point, Vector3(0.66,0.29,16.16), WINE if i%2 else WALNUT,-a)
		for z in [-11.7,-9.6,1.6,3.7]:
			_slat(Vector3(point.x,point.y+0.17,z),Vector3(0.71,0.14,0.33),GILT,-a)
	for x in [39,51]:
		for z in [-12,4]:
			outline.append(Vector3(x,4.9,z))
	lid.points = outline
	_collision(Vector3.ZERO, lid)
	for z in [-12.02,4.02]:
		for i in range(-8,9):
			var x := i*0.71
			var h := sqrt(8.65*8.65-x*x)-6.08
			_slat(Vector3(45+x,4.8+h/2,z),Vector3(0.708,h,0.13),MAPLE)
	_slat(Vector3(38.95,3.77,-4),Vector3(0.2,2.62,1.83),GILT)
	_oval(Vector3(38.81,3.72,-4), Vector3(0.19,0.66,0.66),WALNUT)
	_slat(Vector3(38.77,3.23,-4), Vector3(0.13,0.63,0.25),WALNUT)
	_slat(Vector3(38.94,1.33,-4),Vector3(0.16,0.32,4.2),GILT)
	_halo(Vector3(38.91,0.54,-4),-PI/2,4.6,1.42,Color(0.0,0.9,1.0,0.55))
	_lantern(Vector3(44,0.52,-5.5))


func _furnish() -> void:
	_hitbox(Vector3(0,0.8,17),Vector3(8.9,1.6,4))
	_hitbox(Vector3(0,3.25,17),Vector3(5.6,3.3,2))
	_hitbox(Vector3(-2.4,5.825,17),Vector3(2.8,1.85,1.4))
	_hitbox(Vector3(0,1.65,-38),Vector3(13.2,3.3,5.2))
	for s in [-1, 1]:
		_hitbox(Vector3(s*13,2,43),Vector3(6,4,4))
		_books(s*15,24,3,2,2.4)
		_books(s*25,-12,3,2,2.9)
		_books(s*26,-47,4,3,4.7)
		_books(s*46,21,3,3,3.3)
	_books(-45,-4,3,5,4.1)
	for at in [Vector3(-31,6,-6),Vector3(31,6,6),Vector3(-26,12,-9),Vector3(24,12,-2)]:
		_hitbox(at+Vector3.UP*1.35,Vector3(4,2.7,3.2))
	_crate(&"Compass", Vector3(-7,0,40),1.55)
	_crate(&"Anchor", Vector3(7,0,40),1.55)
	_crate(&"Bell", Vector3(-36,0,30),1.65)
	_crate(&"Button", Vector3(35,0,30),1.65)
	_crate(&"Throne", Vector3(9,0,-24),1.6)
	_crate(&"Needle", Vector3(-35,6,4),1.55)
	_crate(&"Latch", Vector3(35,6,1),1.55)
	_crate(&"Ribbon", Vector3(13,12,-10),1.7)
	_crate(&"Wind", Vector3(-30,12,-4),1.7)
	_crate(&"Tack", Vector3(23,0,-41),1.62)


func _books(x: int, z: int, dx: int, dz: int, h: float) -> void:
	_hitbox(Vector3(x,h/2,z), Vector3(2*dx,h,2*dz))
	var colors := [WINE, OCEAN, PLUSH, IVY, MAPLE]
	var count := roundi(h/0.85)
	var depth := h/count
	for i in count:
		var mid := Vector3(x,depth*(i+0.5),z)
		var rot := 0.076*sin(7.5*i+x)
		var cover: Color = colors[abs(x+z+i)%5]
		var along := EAST.rotated(Vector3.UP, rot)
		var out := Vector3.BACK.rotated(Vector3.UP, rot)
		_slat(mid,Vector3(2*dx-0.22,depth-0.12,2*dz-0.17),SATIN,0,0,rot)
		for s in [-1,1]:
			_slat(mid+Vector3.UP*(depth/2-0.059)*s,Vector3(2*dx,0.115,2*dz),cover,0,0,rot)
		var spine: Vector3 = mid+out*(dz-0.11)*(1 if i%2 else -1)
		_slat(spine, Vector3(dx*2,depth,0.26),cover,0,0,rot)
		for d in [-0.83,-0.77,-0.3,0.3,0.77,0.83]:
			_slat(spine+along*dx*d, Vector3(0.065,depth*0.96,0.295),GILT,0,0,rot)
		_slat(spine,Vector3(0.26,0.26,0.32),GILT,PI/4,0,rot)


func _detail() -> void:
	_jewel(Vector3(-42,6,-53.65),2.72)
	_lantern(Vector3(-44.1,2.5,-53.65))
	_lantern(Vector3(-39.9,2.5,-53.65))
	for s in [-1,1]:
		var color := WINE if s<0 else OCEAN
		var x: int = 18*s
		# A carved headboard sits behind the pillows. The other end of the
		# mattress is open to the rear stair and the brass key.
		_hitbox(Vector3(x, 13.63, -20.3), Vector3(16, 3.75, 0.6))
		for i in range(-10,11):
			var h := 3.65+1.65*cos(i*0.20)
			var p := Vector3(x+i*0.78,11.8+h/2,-20.3)
			_slat(p,Vector3(0.79,h,0.63), WALNUT if i%2 else WALNUT.lightened(0.046))
			_slat(p+Vector3.UP*h/2,Vector3(0.87,0.19,0.71),GILT,-0.4*sin(i*0.2))
		for y in [6,12]:
			for d in [-3.88,3.88]:
				var pos := Vector3(x+d, y+0.58,-19.34)
				_oval(pos,Vector3(7.84,2.31,2.58),SATIN,0.06*d)
				_oval(pos+Vector3.BACK*1.17,Vector3(0.39,0.39,0.27),color)
		if s<0:
			_jewel(Vector3(x,15.03,-19.84),2.43)
		else:
			var center := Vector3(x,15.54,-19.86)
			for i in 24:
				var a := TAU*i/24
				_slat(center+Vector3(sin(a),cos(a),0)*0.84,Vector3(0.27,0.27,0.18),GLEAM,-a)
			_slat(center+Vector3.DOWN*1.69,Vector3(0.29,1.81,0.2),GLEAM)
			for y in [1.73,2.34]:
				_slat(center+Vector3(0.4,-y,0),Vector3(0.69,0.19,0.2),GLEAM)
			_halo(center,0,4.6,4.6,Color(1.0,0.63,0.08,0.44))
		for z in [-17,17]:
			_lantern(Vector3(9*s,4.63,z))
			_halo(Vector3(9*s,4.63,z+0.23),0,3.95,3.92,Color(1.0,0.62,0.2,0.6))
