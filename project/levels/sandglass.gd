@tool
extends "res://levels/glass_court.gd"
## A descending circuit of the glass. West and east share the same two
## landings, whether the player crosses the neck or takes the buried gallery.
const Vessel := preload("res://levels/hourglass.gd")
const MIDNIGHT := Color("203458")
const TURQUOISE := Color("148a89")
const WINE := Color("962f2a")
const LINEN := Color("ffe1aa")


func _ready() -> void:
	_paving()
	_glass_court()
	Vessel.new().build(self)
	_crown()
	_neck()
	_tunnels()
	_dial()
	_descent()
	_inner_spiral()
	_undercroft()
	_batch(BoxMesh.new(), _trim)
	_batch(_drum(0.5), _bands)


# Continuous cap with ceramic balusters. Breaks align with the stair edges.
func _rail(a: Vector3, b: Vector3, paint: Color) -> void:
	var mid := (a + b) * 0.5
	var length := a.distance_to(b)
	var along := (b-a).normalized().abs()
	var width := along.cross(Vector3.UP).abs()
	var beam := along * length
	var body := BoxShape3D.new()
	body.size = beam + width*0.44 + Vector3.UP*1.12
	_collision(mid + Vector3.UP*0.56, body)
	for row in [[0.15,0.30,0.46,paint],[0.98,0.13,0.43,paint],[1.09,0.13,0.53,GLAZE]]:
		_slat(mid + Vector3.UP*row[0], beam + width*row[2] + Vector3.UP*row[1], row[3])
	var count := ceili(length / 0.88)
	for i in count + 1:
		var p := a.lerp(b, float(i)/count)
		if i % 5 == 0 or i == count:
			_slat(p + Vector3.UP*0.56, Vector3(0.61,1.12,0.61), paint)
			_slat(p + Vector3.UP*1.19, Vector3(0.71,0.14,0.71), DOME_GOLD)
		else:
			_ring(p + Vector3.UP*0.59, 0.25, 0.73, SALT)
			_ring(p + Vector3.UP*0.59, 0.35, 0.26, LINEN)


# These enamel columns mark turns. The heavy base can catch a sandball.
func _finial(x: float, y: float, z: float, paint: Color, height := 3.8) -> void:
	var base := Vector3(x,y,z)
	var shape := CylinderShape3D.new()
	shape.radius = 0.87
	shape.height = height
	_collision(base + Vector3.UP*height/2, shape)
	for row in [[height/2,1.5,height,paint],[0.23,2,0.46,CHAR],[0.55,1.86,0.18,DOME_GOLD],
			[height-0.6,1.68,0.13,DOME_GOLD],[height-0.34,1.92,0.27,SALT],[height-0.1,2,0.19,LINEN]]:
		_ring(base + Vector3.UP*row[0],row[1],row[2],row[3])
	for i in 8:
		var a := TAU*i/8
		var p := base + Vector3.BACK.rotated(Vector3.UP,a)*0.75 + Vector3.UP*height/2
		_slat(p,Vector3(0.34,0.34,0.08),DOME_GOLD,PI/4,0,a)


func _crown() -> void:
	_terrace(-34,20,31,52,18,MIDNIGHT)
	_rail(Vector3(-19,18,31.3),Vector3(19.6,18,31.3),MIDNIGHT)
	_rail(Vector3(-33.6,18,31.3),Vector3(-29,18,31.3),MIDNIGHT)
	for x in [-33.7,19.7]:
		_rail(Vector3(x,18,31.3),Vector3(x,18,51.7),MIDNIGHT)
	for x in [-32,-14,8,18]:
		for z in [32,50]:
			_pier(x,z,18)
	_wall(13,42,5,12,4.3,MIDNIGHT,18)
	_wall(-13,48,7,5,4.7,MIDNIGHT,18)
	_finial(-17,18,34,MIDNIGHT)
	_finial(8,18,34,MIDNIGHT)
	_crate(&"Spring",Vector3(-6,18,34),1.62)
	_crate(&"Weight",Vector3(-8,18,34),1.4)
	_crate(&"Axle",Vector3(-30,18,47),1.6)
	for z in [37.5,43.5]:
		_slat(Vector3(-8,18.008,z),Vector3(26,0.016,0.24),MIDNIGHT)
		_slat(Vector3(-8,18.01,z+0.2),Vector3(26,0.02,0.06),DOME_GOLD)
	_flight(Vector3(-24,12,17),Vector3.BACK,6,MIDNIGHT)
	_terrace(-43,-16,-26,17,12,MIDNIGHT)
	# A long external stair gives a fallen player a way back to the fork.
	_flight(Vector3(-39,0,45),NORTH,12,MIDNIGHT)
	_rail(Vector3(-16.3,12,-15),Vector3(-16.3,12,16.7),MIDNIGHT)
	_wall(-37,4,7,13,5,MIDNIGHT,12)
	_finial(-28,12,-7,MIDNIGHT)
	_crate(&"Cog",Vector3(-39,12,-17),1.65)
	for x in [-42,-18]:
		for z in [-25,-10,15]:
			_pier(x,z,12)


func _neck() -> void:
	_terrace(-16,16,-24,-16,12,WINE)
	for z in [-23.7,-16.3]:
		_rail(Vector3(-16,12,z),Vector3(16,12,z),WINE)
		for x in [-15,15]:
			_finial(x,12,z,WINE,3.2)
			_pier(x,z,12)
	for z in [-22.55,-17.45]:
		_slat(Vector3(0,12.01,z),Vector3(32,0.02,0.53),WINE)
		for i in range(-15,16,2):
			_slat(Vector3(i,12.025,z),Vector3(0.27,0.02,0.27),DOME_GOLD,0,0,PI/4)
	# Open spans over the ground-level route.
	for x in [-8,8]:
		_pier(x,-20,11.5)
	for x in [-11.5,0,11.5]:
		_arch(Vector3(x,4.1,-20),3.5 if x else 7.1,1.1)


func _tunnels() -> void:
	_terrace(-42,41,-51,-40,6,WINE)
	for x in [-32,30]:
		_flight(Vector3(x,6,-40),Vector3.BACK,6,WINE)
		for side in [-1,1]:
			_wall(x + 4.65*side,-33,1.3,14,7.6,WINE,6)
		_arch(Vector3(x,13.4,-26),4.06,1.2)
		_arch(Vector3(x,9,-40),4.06,1.2)
	# Two galleries meet in a sun well. Double arches allow a side dodge.
	for x in [-21,21]:
		_wall(x,-50.4,42,1.2,7.7,WINE,6)
		_block(Vector3(x,13.95,-45.5),Vector3(35,0.7,11),BRICK,true)
		_wall(x,-40.5,12,1,7.7,WINE,6)
	for x in [-39,-26,-15,-5,5,15,24,38]:
		for z in [-49.5,-40.6]:
			_finial(x,6,z,WINE,7.6)
		_arch(Vector3(x,8.6,-45),4.34,1.12,PI/2)
		for z in [-49,-41]:
			_slat(Vector3(x,9.1,z),Vector3(0.26,1.75,0.26),DOME_GOLD)
	for x in [-32,-24,-10,10,22,36]:
		for z in [-49,-41]:
			_pier(x,z,6)
	_rail(Vector3(-8,6,-40.35),Vector3(8,6,-40.35),WINE)
	_crate(&"Brass",Vector3(-11,6,-48),1.4)
	_crate(&"Bronze",Vector3(20,6,-42),1.66)


func _dial() -> void:
	_terrace(16,43,-26,-10,12,TURQUOISE)
	for x in [18,41]:
		for z in [-25,-11]:
			_pier(x,z,12)
	_rail(Vector3(16.3,12,-15.7),Vector3(16.3,12,-10.4),TURQUOISE)
	_rail(Vector3(42.7,12,-25.6),Vector3(42.7,12,-10.4),TURQUOISE)
	_wall(40,-24,4,3.5,5,TURQUOISE,12)
	# A brass dial under the key marks the end of both crossings.
	var center := Vector3(32,12,-19)
	for row in [[8.0,CHAR],[7.72,DOME_GOLD],[7.41,MIDNIGHT],[6.13,BRASS],[5.86,GLAZE]]:
		_ring(center + Vector3.UP*(0.048-row[0]*0.005),row[0],0.019,row[1])
	for i in 24:
		var a := i*TAU/24
		var hand := Vector3.BACK.rotated(Vector3.UP,a)
		_slat(center + hand*3.37 + Vector3.UP*0.055,Vector3(0.15,0.05,0.51 if i%2 else 0.29),LINEN,0,0,a)
	_finial(36,12,-15,TURQUOISE,4.4)
	_finial(24,12,-12,TURQUOISE,4.4)
	_arch(Vector3(30,15.6,-13.5),5.65,1.09)
	_flight(Vector3(29,6,4),NORTH,6,TURQUOISE)


func _descent() -> void:
	_terrace(19,41,4,12,6,TURQUOISE)
	_terrace(-4,41,12,24,6,TURQUOISE)
	for x in [20,40]:
		_pier(x,5,6)
	for x in [-3,8,23,40]:
		_pier(x,23,6)
	_rail(Vector3(-3.7,6,23.7),Vector3(9.5,6,23.7),TURQUOISE)
	_rail(Vector3(18.5,6,23.7),Vector3(40.7,6,23.7),TURQUOISE)
	_wall(36,13,6,11,4.8,TURQUOISE,6)
	_finial(21,6,14,TURQUOISE)
	_crate(&"Pivot",Vector3(5,6,21),1.4)
	_flight(Vector3(14,0,38),NORTH,6,TURQUOISE)
	# The bottom of the return is visible between the teal pillars from the stairs.
	for x in [-6,6]:
		_finial(x,0,47,TURQUOISE,11)
		_pier(x,47,17.5)
	_arch(Vector3(0,5.0,47),5.64,1.12)
	for x in [-2.1,2.1]:
		_slat(Vector3(x,0.01,43),Vector3(0.46,0.02,17.9),TURQUOISE)


func _inner_spiral() -> void:
	# One continuous half turn. The first four segments meet the low balcony.
	# Join the treads in one static mesh so the capsule crosses the radial
	# seams without hitting the side of the next tread.
	var strip := SurfaceTool.new()
	strip.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 26:
		var a := PI * i / 24
		var b := PI * (i+1) / 24
		var h := 6.0 + clampf((i-4)/18.0,0,1)*3
		var k := 6.0 + clampf((i-3)/18.0,0,1)*3
		var u := Vector3.BACK.rotated(Vector3.UP,-a)
		var v := Vector3.BACK.rotated(Vector3.UP,-b)
		var corners := [
			u*11 + Vector3.UP*h, u*15.5 + Vector3.UP*h,
			v*11 + Vector3.UP*k, v*15.5 + Vector3.UP*k,
		]
		for j in 4:
			corners.append(corners[j] + Vector3.DOWN*0.46)
		for j in [0,1,2, 2,1,3, 4,6,5, 5,6,7, 0,2,4, 4,2,6, 1,5,3, 3,5,7]:
			strip.add_vertex(corners[j])
		if i == 25:
			for j in [2,3,6, 6,3,7]:
				strip.add_vertex(corners[j])
		var mid := (a+b)/2
		var rise := atan2(k-h,1.73)
		var at := (u+v)*6.625 + Vector3.UP*((h+k)*0.5)
		for r in [11.18,15.32]:
			_slat(at + (u+v)*((r-13.25)/2),Vector3(r*0.134,0.05,0.25),MIDNIGHT,-rise,0,-mid)
		if i % 5 == 3:
			_pier(at.x,at.z,h-0.42)
	strip.generate_normals()
	strip.set_material(_material(GLAZE))
	var ramp := MeshInstance3D.new()
	ramp.mesh = strip.commit()
	add_child(ramp)
	_collision(Vector3.ZERO,ramp.mesh.create_trimesh_shape())


func _undercroft() -> void:
	# Shortcuts between the column bases stay open beneath both high routes.
	_wall(-30,-8,10,23,9.8,WINE)
	_wall(-35,-32,10,12,5.65,TURQUOISE)
	_wall(34,-27,8,15,5.6,MIDNIGHT)
	_wall(29,11,10,19,5.25,TURQUOISE)
	_wall(34,36,12,9,5.4,WINE)
	_wall(-20,43,14,8,6,MIDNIGHT)
	_wall(-17,22,4,13,6,MIDNIGHT)
	_wall(2,28,12,5,4.8,TURQUOISE)
	_wall(2,-29,14,9,5.35,WINE)
	_wall(0,-41,10,1.5,5.6,MIDNIGHT)
	_chest(4,-46)
	_chest(-45,-16)
	_chest(34,-3)
	_crate(&"Quartz",Vector3(26,0,23),1.5)
	_crate(&"Copper",Vector3(-15,0,-37),1.3)
	_crate(&"Lid",Vector3(-12,0,34),1.7)
	var palms := PalacePalms.new()
	for p in [Vector3(-30,18,34),Vector3(17,18,36),Vector3(-40,12,13),
			Vector3(-20,12,-13),Vector3(40,12,-13),Vector3(39,6,21),
			Vector3(-45,0,45),Vector3(-46,0,2),Vector3(44,0,46),Vector3(45,0,-36),
			Vector3(24,0,46),Vector3(40,0,13),Vector3(-32,0,26),Vector3(-20,0,-31),
			Vector3(16,0,-36),Vector3(-2,0,-18),Vector3(14,0,8),Vector3(-9,0,26)]:
		palms.build(self,p,p.x*0.2)
