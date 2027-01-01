@tool
extends "res://levels/rampart_ring.gd"
## A sheltered hook round the west wall, an exposed southern climb and a shared return.
const Mast := preload("res://levels/signal_mast.gd")
const Beds := preload("res://levels/bazaar_palms.gd")
const INDIGO := Color("253e78")
const SAFFRON := Color("ffa536")
var _signals := Mast.new()


func _ready() -> void:
	_paving()
	_ramparts()
	_signals.build(self, Vector3(40, 9, -4))
	_muster()
	_arcade()
	_north_walk()
	_windward()
	_signal_court()
	_low_flags()
	_dyers()
	_side_exit(Vector3(33.25, 0, -5), -PI/2, INDIGO)
	_flags(Vector3(28, 0, -9), Vector3(28, 0, -1), 4, JADE, 5.3)
	_batch(BoxMesh.new(), _trim)
	_batch(_drum(0.5), _bands)


func _flags(a: Vector3, b: Vector3, n: int, cloth: Color, h := 6.6, length := 1.55) -> void:
	for base in [a, b]:
		_block(base + Vector3.UP * h/2, Vector3(0.21, h, 0.21), OIL, true)
		_ring(base + Vector3.UP * 0.36, 0.39, 0.72, BRASS)
		_slat(base + Vector3.UP * (h + 0.1), Vector3.ONE * 0.33, GOLD, PI/4)
	_signals.line(self, a + Vector3.UP*h, b + Vector3.UP*h, n, length, cloth)


func _merlons(at: Vector3, count: int, tint: Color, along := NORTH) -> void:
	var span := along.abs() * (count * 2.0)
	var width := along.cross(Vector3.UP).abs()
	_block(at + Vector3.UP*0.38, span + width * 0.56 + Vector3.UP*0.76, SAND, true)
	_slat(at + Vector3.UP*0.72, span + width * 0.68 + Vector3.UP*0.13, tint)
	for i in count:
		var p := at + along * (2*i - count + 1)
		_block(p + Vector3.UP*1.04, Vector3(1.03, 0.58, 1.03) - width*0.48, BRICK, true)
		_slat(p + Vector3.UP*1.34, Vector3(1.19, 0.13, 1.19) - width*0.49, GLAZE)


# An iron spindle through tightly rolled, brightly dyed sailcloth. Solid waist-high cover.
func _reel(at: Vector3, tint: Color, radius := 1.14) -> void:
	var shape := CylinderShape3D.new()
	shape.height = 1.65
	shape.radius = radius
	_collision(at + Vector3.UP * 0.825, shape)
	for row in [[0.10, 0.2, 1.0, OAK], [0.79, 1.20, 0.84, tint],
			[0.43, 0.08, 0.86, SALT], [1.13, 0.08, 0.86, SALT],
			[1.45, 0.17, 1.0, OAK], [1.56, 0.08, 0.96, BRASS], [1.65, 0.17, 0.15, IRON]]:
		_ring(at + Vector3.UP * row[0], 2*radius*row[2], row[1], row[3])


func _muster() -> void:
	# Open corners let the first jumper miss on either side before the routes split.
	_flags(Vector3(-28,0,38), Vector3(-12,0,38), 8, RUSSET)
	_flags(Vector3(-30,0,21), Vector3(-10,0,21), 10, JADE)
	_wall(-31, 35, 4, 13, 5, RUSSET)
	_wall(-8, 38, 4, 8, 4, INDIGO)
	_wall(-41, 43, 7, 7, 4.8, RUSSET)
	_chest(-38, 33)
	_crate(&"Bunting", Vector3(-39,0,29), 1.7)
	_crate(&"Twine", Vector3(-41,0,29), 1.36)
	_reel(Vector3(-28,0,43), INDIGO)
	_reel(Vector3(-14,0,35), RUSSET)
	for x in [-23.4, -16.6]:
		_slat(Vector3(x,0.004,40), Vector3(0.43,0.012,21), LAPIS)
		_slat(Vector3(x+0.31,0.005,40), Vector3(0.06,0.014,21), BRASS)
	# The southern dye stores can be bypassed or entered from behind the ramp.
	_wall(3, 44, 13, 5, 4.7, JADE)
	_wall(9, 36, 6, 4, 3.6, RUSSET)
	_reel(Vector3(-1,0,36), JADE)
	_chest(21, 46)
	_crate(&"Spindles", Vector3(24,0,46), 1.4)


func _arcade() -> void:
	# Pier gaps let the player leave the shaded lane and circle past the parapet.
	for z in [19, 9, -1, -11, -21]:
		for x in [-43,-31]:
			_pier(x, z, 8)
			_slat(Vector3(x,3.85,z), Vector3(1.58,0.31,1.58), RUSSET)
		_arch(Vector3(-37,2.54,z), 5.39, 1.17)
		_slat(Vector3(-37,8.1,z), Vector3(13.5,0.38,1.38), CHAR)
	for z in [14,-6,-16]:
		_block(Vector3(-37,8.46,z), Vector3(13.8,0.52,10), BRICK, true)
		for i in 10:
			_slat(Vector3(-37,8.76,z-4.5+i), Vector3(13.97,0.18,0.89), RUSSET)
	_flags(Vector3(-42,0,4), Vector3(-32,0,4), 5, RUSSET, 6.0)
	_reel(Vector3(-40,0,8), RUSSET)
	_reel(Vector3(-33.5,0,-7), INDIGO)
	_wall(-45, -14, 3, 8, 4.5, RUSSET)
	_wall(-27, 4, 4, 19, 6, RUSSET)
	_wall(-24, -18, 10, 12, 7, RUSSET)
	_wall(-32, -42, 7, 10, 5, INDIGO)
	_wall(-10, -46, 14, 5, 5.4, RUSSET)
	_chest(-42,-30)
	_crate(&"Rolls", Vector3(-42,0,-37), 1.57)
	_reel(Vector3(-24,0,-41), JADE, 1.45)
	_reel(Vector3(-13,0,-31), RUSSET)
	_flags(Vector3(-30,0,-29), Vector3(-8,0,-29), 11, RUSSET)


func _north_walk() -> void:
	_flight(Vector3(-6,0,-36), EAST, 6, RUSSET)
	_terrace(8,46,-47,-26,6,RUSSET)
	for x in [9,22,32,45]:
		for z in [-46,-27]:
			_pier(x,z,6)
	_merlons(Vector3(27,6,-46.5), 18, RUSSET, EAST)
	_wall(23,-39,5,10,4.2,RUSSET,6)
	_reel(Vector3(14,6,-42), RUSSET)
	_reel(Vector3(37,6,-34), JADE)
	_flags(Vector3(10,6,-30), Vector3(27,6,-30), 8, RUSSET)
	_crate(&"Braces", Vector3(41,6,-41), 1.46)
	# The lower passage remains open under the second stair.
	_block(Vector3(30,5.74,-22.5), Vector3(8,0.52,7), BRICK, true)
	for x in [26.7,33.3]:
		_pier(x,-22,5.5)
	_flight(Vector3(30,6,-26), Vector3.BACK, 3, RUSSET)


func _windward() -> void:
	_flight(Vector3(-6,0,29), EAST, 9, INDIGO)
	_terrace(15,46,22,46,9,INDIGO)
	for x in [16,27,37,45]:
		for z in [23,45]:
			_pier(x,z,9)
	_flags(Vector3(16,9,25), Vector3(16,9,33), 4, INDIGO)
	_merlons(Vector3(45.5,9,34), 11, INDIGO)
	_merlons(Vector3(27,9,45.5), 11, INDIGO, EAST)
	# A break in the south wall leads behind the defenders at the bridge.
	_wall(28,30,7,15,5.3,INDIGO,9)
	_reel(Vector3(21,9,35), INDIGO)
	_reel(Vector3(34,9,38), RUSSET)
	_crate(&"Sheets", Vector3(43,9,26), 1.42)
	_terrace(34,42,12,22,9,INDIGO)
	for x in [34.55,41.45]:
		_pier(x,17,9)
		_merlons(Vector3(x,9,17), 5, INDIGO)
	_flags(Vector3(34.55,9,12), Vector3(41.45,9,12), 4, INDIGO)
	_arch(Vector3(38,3.8,17), 3.06, 1.1)


func _signal_court() -> void:
	_terrace(18,47,-19,12,9,JADE)
	for x in [19,29,39,46]:
		for z in [-18,11]:
			_pier(x,z,9)
	_wall(40,-4,9,9,8.3,INDIGO)
	for row in [[7.1,CHAR],[6.35,BRASS],[5.7,LAPIS],[5.2,BRASS]]:
		_ring(Vector3(32,9.04 - 0.005*row[0],-4), row[0], 0.02, row[1])
	_merlons(Vector3(46.5,9,-3), 14, JADE)
	_merlons(Vector3(18.5,9,6), 5, JADE)
	_merlons(Vector3(18.5,9,-14), 4, JADE)
	_reel(Vector3(24,9,6), JADE)
	_reel(Vector3(35,9,-12.5), INDIGO)
	_crate(&"Colours", Vector3(22,9,-15), 1.46)
	_flags(Vector3(19,9,-9), Vector3(19,9,-1), 4, JADE, 5.3)


func _low_flags() -> void:
	# Step off the lip on the west of the key court. The remaining two flights
	# are reversible so the sheltered ledge also has ordinary walking access.
	_terrace(-7,18,-9,-1,6,JADE)
	_terrace(2,14,-17,-9,6,JADE)
	for x in [-6,3,13,17]:
		for z in [-8,-2]:
			_pier(x,z,6)
	for x in [3,13]:
		_pier(x,-16,6)
	_wall(6.4,-10,8,1.4,3.3,JADE,6)
	_merlons(Vector3(8,6,-16.5), 5, JADE, EAST)
	_flags(Vector3(10.8,6,-10), Vector3(13.6,6,-10), 3, SAFFRON, 3.85, 0.98)
	_flags(Vector3(-6,6,-8.5), Vector3(15,6,-8.5), 11, JADE, 4.1, 1.14)
	for z in [-8.5,-1.5]:
		_slat(Vector3(5.5,6.005,z), Vector3(24.9,0.018,0.52), JADE)
	_block(Vector3(-10.5,2.74,-5),Vector3(7,0.52,8),BRICK,true)
	_flight(Vector3(-14,3,-5), EAST, 3, JADE)
	_terrace(-24,-14,-10,14,3,JADE)
	for x in [-23,-15]:
		for z in [-9,2,13]:
			_pier(x,z,3)
	_flight(Vector3(-20,0,21), NORTH, 3, JADE)
	_flags(Vector3(-23.7,3,13), Vector3(-15.2,3,13), 4, JADE, 4.9)


func _dyers() -> void:
	# Service lanes under the signal court join both flanks and the dye shops.
	_wall(-8,-22,6,13,4.8,JADE)
	_wall(10,-24,10,7,4,INDIGO)
	_wall(4,13,6,12,5.2,RUSSET)
	_wall(18,17,7,6,5.6,INDIGO)
	_wall(25,-12,4,8,4,JADE)
	_wall(32,33,12,6,5.4,JADE)
	_wall(31,-39,13,6,4.5,INDIGO)
	_reel(Vector3(-2,0,3), RUSSET, 1.48)
	_reel(Vector3(10,0,2), INDIGO)
	_reel(Vector3(25,0,4), SAFFRON, 1.44)
	_reel(Vector3(39,0,21), JADE)
	_reel(Vector3(34,0,-30), RUSSET)
	_chest(45,-10)
	_chest(43,4)
	_crate(&"Silk", Vector3(45,0,4), 1.6)
	_crate(&"Indigo", Vector3(10,0,-12), 1.5)
	_crate(&"Scarlet", Vector3(11.5,0,-12), 1.46)
	var beds := Beds.new()
	for p in [Vector3(-44,0,25),Vector3(-14,0,49),Vector3(-29,0,15),Vector3(2,0,21),
			Vector3(41,0,39),Vector3(-44,0,-45),Vector3(-30,0,-25),Vector3(19,0,-44),
			Vector3(43,6,-29),Vector3(20,9,43),Vector3(43,9,-16),Vector3(25,9,-16.5),
			Vector3(-2,0,-19),Vector3(-27,0,-10),Vector3(15,0,6),Vector3(29,0,21)]:
		beds.build(self,p,p.z*0.3)
