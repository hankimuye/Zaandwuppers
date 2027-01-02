extends "res://levels/underpass.gd"
## Port and starboard stairs lead into opposite ends of a continuous dry
## hold. Use the same well cuts, tread dimensions and ramps as the quays.
const AFT := -30.0
const BOW := 16.0
const TEAL := Color("227879")
const VERMILION := Color("c73924")
const ALLOY := Color("8ba3ab")
const PIPE := Color("df7730")
const STEEL := Color("425b67")


func _init() -> void:
	super([Vector2(AFT,-5),Vector2(AFT,3),Vector2(BOW,-3),Vector2(BOW,5)], TEAL, VERMILION, 3.2)


func fit(level) -> void:
	slab(level, Vector3(-4.5,-0.2,0), Vector3(57,0.4,20), level.DECK)
	level._block(Vector3(-4.5,-4.31,0), Vector3(57,0.62,19.94), STEEL, true)
	for side: int in [-1,1]:
		level._block(Vector3(-4.5,-2.2,side*9.51), Vector3(57,3.6,0.92), ALLOY, true)
		# The keel is continuous below the engine room. A swimmer can
		# dive underneath but cannot see or shoot through the floor.
		for x in range(-32,24,4):
			level._slat(Vector3(x,-2.2,side*8.95),Vector3(0.28,3.6,0.27),DARK)
			level._slat(Vector3(x,-0.55,side*4.55),Vector3(0.22,0.29,9.1),DARK)
		for y in [-3.6,-1.23]:
			level._slat(Vector3(-4.5,y,side*9),Vector3(57,0.27,0.16),TEAL)
		for z in [3.8,4.1]:
			level._slat(Vector3(-4.5,-0.8,side*z),Vector3(57,0.16,0.15),PIPE if z<4 else ALLOY)
		for z in [1.32,7.88]:
			level._slat(Vector3(-4.5,-3.992,side*z),Vector3(56.7,0.009,0.09),GOLD)
	for x in [-32.83,23.83]:
		level._block(Vector3(x,-2.2,0), Vector3(0.3,3.6,18.1), DARK, true)
	_hatch(level,AFT,1,TEAL)
	_hatch(level,BOW,-1,VERMILION)
	level._trim.append_array(_trim)
	# Opposite passages through each bulkhead stagger the firing lanes.
	for x in [-19,1]:
		_bulkhead(level,x)
	for s: int in [-1,1]:
		_diesel(level,Vector3(-9,-4,3.65*s),TEAL if s==1 else VERMILION)
		_bins(level,Vector3(7,-4,3.5*s),2 if s == 1 else 1)
		_bins(level,Vector3(12,-4,s*6),1 if s == 1 else 2)
		_bins(level,Vector3(-23,-4,2.4*s),1)
	for x in [-27,-17,-9,-1,9,20]:
		for z in [-5.7,5.7]:
			level._yard_lamp(Vector3(x,-0.91,z), Color("ffcd91") if x < 0 else Color("92deff"))
	for x in [-22,-12,-6,5,14]:
		level._yard_lamp(Vector3(x,-0.95,0),Color("ffdcaf"))


func _hatch(level, x: float, sign_z: int, colour: Color) -> void:
	_stair(level,Vector2(x,-5*sign_z),Vector2(x,3*sign_z),colour)
	for s: int in [-1,1]:
		var edge := Vector3(x+s*1.72,-2.2,-1.12*sign_z)
		level._block(edge,Vector3(0.24,3.6,7.76),STEEL,true)
		var at := Vector3(edge.x,0.41,-2*sign_z)
		level._block(at,Vector3(0.24,0.82,6),colour,true)
		for j in 6:
			level._slat(at + Vector3(0,0.42,j-2.5),Vector3(0.28,0.062,0.985),GOLD if j%2 else DARK)
		level._ring(Vector3(edge.x,0.69,-4.87*sign_z),0.34,1.38,DARK)
		level._ring(Vector3(edge.x,1.44,-4.87*sign_z),0.32,0.31,GOLD)
	var back := Vector3(x,0.41,1.12*sign_z)
	level._block(back,Vector3(3.68,0.82,0.24),colour,true)
	level._slat(back+Vector3.UP*0.42,Vector3(3.7,0.08,0.28),GOLD)
	level._slat(Vector3(x,0.011,-5.22*sign_z),Vector3(3.6,0.022,0.24),colour)


func _bulkhead(level, x: float) -> void:
	level._block(Vector3(x,-2.2,0),Vector3(0.46,3.6,4.1),DARK,true)
	for s: int in [-1,1]:
		level._block(Vector3(x,-2.2,7.51*s),Vector3(0.46,3.6,3.1),DARK,true)
		level._block(Vector3(x,-0.86,4*s),Vector3(0.46,0.92,4),DARK,true)
		for z in [2.05,5.95]:
			level._slat(Vector3(x,-2.66,z*s),Vector3(0.56,2.68,0.17),PIPE)
		level._slat(Vector3(x,-1.32,4*s),Vector3(0.56,0.15,4.08),GOLD)
		# Red handwheel on both sides of the sealed central panel.
		var hub := Vector3(x+s*0.30,-2.36,0)
		level._slat(hub,Vector3(0.27,0.18,0.18),GOLD)
		for j in 16:
			var a := j*TAU/16
			level._slat(hub+Vector3(0,cos(a),sin(a))*0.57,Vector3(0.13,0.10,0.24),VERMILION,0,a)
			if j%4 == 0:
				level._slat(hub+Vector3(0,cos(a),sin(a))*0.28,Vector3(0.1,0.57,0.07),VERMILION,0,a)


func _diesel(level, at: Vector3, paint: Color) -> void:
	level._block(at+Vector3.UP*0.92,Vector3(8.7,1.84,2.75),paint,true)
	for side: int in [-1,1]:
		for j in 6:
			var p := at + Vector3(1.37*j-3.425,0,side*1.39)
			level._slat(p+Vector3.UP*0.96,Vector3(1.22,1.35,0.1),DARK)
			for k in 6:
				level._slat(p+Vector3(0,0.44+0.2*k,side*0.058),Vector3(1.06,0.075,0.085),ALLOY)
		level._slat(at+Vector3(0,1.78,side*1.37),Vector3(8.9,0.14,0.2),GOLD)
	for j in 6:
		var head := at+Vector3(1.37*j-3.425,1.84,0)
		level._ring(head+Vector3.UP*0.24,1.12,0.48,DARK)
		level._ring(head+Vector3.UP*0.52,1.22,0.11,ALLOY)
		level._ring(head+Vector3.UP*0.68,0.94,0.21,paint)
		var body := CylinderShape3D.new()
		body.height = 0.78
		body.radius = 0.56
		level._collision(head+Vector3.UP*0.39,body)


func _bins(level, at: Vector3, tiers: int) -> void:
	var tint := Color("217aa2") if at.z>0 else Color("138677")
	level._block(at+Vector3.UP*(tiers*0.53),Vector3(2.94,tiers*1.06,2.28),tint,true)
	for i in tiers:
		var p := at+Vector3.UP*(i*1.06)
		for j in [0.09,0.94]:
			level._slat(p+Vector3.UP*j,Vector3(3,0.12,2.35),IVORY)
		for s: int in [-1,1]:
			level._slat(p+Vector3(0,0.67,s*1.15),Vector3(0.68,0.14,0.07),DARK)
			level._slat(p+Vector3(s*1.49,0.67,0),Vector3(0.07,0.14,0.68),DARK)
