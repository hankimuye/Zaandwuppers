@tool
extends "res://levels/kiln_masonry.gd"
## Shared potteries geometry. The solo roster, objective and supplies live in the encounter.
const Kiln := preload("res://levels/firing_kiln.gd")
const GreatKiln := preload("res://levels/great_kiln.gd")
const Rack := preload("res://levels/pottery_rack.gd")
const Palms := preload("res://levels/bazaar_palms.gd")


func _ready() -> void:
	_paving()
	_enclosure()
	_skyline()
	_court()
	_hot_steps()
	_cooling_lane()
	_crown()
	_cold_kiln()
	_chute()
	_pottery()
	_batch(BoxMesh.new(), _trim)
	_batch(_drum(0.5), _bands)


func _court() -> void:
	var kiln := Kiln.new()
	kiln.build(self, Vector3(-5.8, 0, 38))
	kiln.build(self, Vector3(9.5, 0, 34))
	for side in [-1, 1]:
		_wall(side * 13, 43, 6, 12, 7, RUSSET)
		_slat(Vector3(side * 3.6, 0.002, 42), Vector3(0.32, 0.008, 18), BRICK)
		_slat(Vector3(side * 3.34, 0.002, 42), Vector3(0.085, 0.01, 18), SALT)
		_wall(side * 30, 45, 11, 7, 6, RUSSET if side < 0 else LAPIS)
	_chest(-41, 39)
	_crate(&"Charcoal", Vector3(-37, 0, 40), 1.7)
	_crate(&"Clay", Vector3(10, 0, 25), 1.56)
	_crate(&"Glaze", Vector3(11.45, 0, 25), 1.14)
	var beds := Palms.new()
	for at in [Vector3(8, 0, 46), Vector3(-10, 0, 25), Vector3(23, 0, 25), Vector3(-43, 0, 25),
			Vector3(45, 0, 17), Vector3(15, 0, 4), Vector3(-18, 0, 2), Vector3(-15, 9, -43),
			Vector3(14, 9, -40), Vector3(42, 9, -37), Vector3(-43, 6, -30), Vector3(-44, 0, -44)]:
		beds.build(self, at, at.x * 0.4)


func _hot_steps() -> void:
	# Three turns. Between flights the player can circle the chimney, or drop to the flues.
	_flight(Vector3(-27, 0, 22), NORTH, 3, RUSSET)
	_terrace(-44, -21, 5, 15, 3, RUSSET)
	_flight(Vector3(-39, 3, 5), NORTH, 3, RUSSET)
	_terrace(-46, -24, -33, -2, 6, RUSSET)
	_flight(Vector3(-24, 6, -28), EAST, 3, RUSSET)
	for x in [-43, -33, -22]:
		for z in [6, 14]:
			_pier(x, z, 3)
	for x in [-45, -34, -25]:
		for z in [-32, -21, -11, -3]:
			_pier(x, z, 6)
	# The third flight spans a service passage underneath the clinker press.
	_block(Vector3(-20.5, 5.74, -28), Vector3(7, 0.52, 8), BRICK, true)
	for x in [-23, -18]:
		_pier(x, -31.3, 5.5)
		_pier(x, -24.7, 5.5)
	var kiln := Kiln.new()
	kiln.build(self, Vector3(-32, 3, 7.5))
	kiln.build(self, Vector3(-36, 6, -11.5))
	kiln.build(self, Vector3(-27.2, 6, -20))
	_wall(-44, -15, 3, 10, 4.5, RUSSET, 6)
	_wall(-28, -6, 5, 6, 3.2, RUSSET, 6)
	_crate(&"Briquettes", Vector3(-39, 6, -24), 1.62)
	_wall(-18, 16, 6, 13, 7, RUSSET)
	_wall(-33, 21, 3, 9, 4, RUSSET)
	_wall(-35, -16, 9, 7, 5.3, RUSSET)
	_wall(-30, -45, 17, 5, 7, RUSSET)
	_chest(-19, -6)
	_crate(&"Timber", Vector3(-21, 0, -11), 1.45)
	_chest(-41, -36)


func _cooling_lane() -> void:
	# A ground-level colonnade leads to a single long flight with no intermediate cover.
	_wall(23, 11, 6, 20, 6.4, LAPIS)
	_wall(43, 21, 6, 17, 6.4, LAPIS)
	_wall(15, 17, 6, 13, 4.6, LAPIS)
	_wall(45, -8, 5, 17, 10, LAPIS)
	_wall(25, -9, 6, 16, 8, LAPIS)
	_wall(22, -35, 5, 14, 7, LAPIS)
	_wall(39, -46, 14, 4, 6.6, LAPIS)
	_chest(43, -31)
	_chest(15, -13)
	_crate(&"Ash", Vector3(39.9, 0, -39.6), 1.67)
	_crate(&"Salt", Vector3(41.5, 0, -39.6), 1.37)
	for z in [25, 14, 3]:
		for x in [28, 38]:
			_pier(x, z, 7)
			_slat(Vector3(x, 5.75, z), Vector3(1.51, 0.23, 1.51), JADE)
		_block(Vector3(33, 6.96, z), Vector3(11.6, 0.4, 1.35), LAPIS, true)
		_arch(Vector3(33, 2.82, z), 4.39, 0.84)
		_slat(Vector3(33, 7.23, z), Vector3(12, 0.19, 1.68), GLAZE)
	_flight(Vector3(35, 0, 1), NORTH, 9, LAPIS)
	_terrace(27, 44, -40, -20, 9, LAPIS)
	_terrace(18, 27, -34, -26, 9, JADE)
	for x in [28, 43]:
		for z in [-39, -30, -21]:
			_pier(x, z, 9)
	# Local rails only. The outside of the landing gives access to the pearl store.
	for z in [-33.8, -26.2]:
		_block(Vector3(22.5, 9.45, z), Vector3(9, 0.9, 0.32), LAPIS, true)
		_slat(Vector3(22.5, 9.9, z), Vector3(9, 0.12, 0.45), SALT)
		for x in range(19, 27, 2):
			_slat(Vector3(x, 9.46, z), Vector3(0.19, 1.12, 0.42), BRASS)


func _crown() -> void:
	_terrace(-17, 18, -48, -24, 9, BRICK)
	for x in [-16, -5, 6, 17]:
		for z in [-47, -25]:
			_pier(x, z, 9)
	for x in [-10.5, 0.5, 11.5]:
		_arch(Vector3(x, 3.3, -25), 5.04, 0.96)
	GreatKiln.new().build(self, Vector3(4, 9, -40))
	for i in 4:
		_ring(Vector3(4, 9.004 + i * 0.004, -30), 6.4 - 0.42*i, 0.012, [CHAR, BRASS, LAPIS, BRASS][i])
	_crate(&"Coal", Vector3(12, 9, -35), 1.67)
	_crate(&"Chips", Vector3(-7, 9, -27), 1.47)
	_wall(10, -39, 5, 9, 6.7, JADE)
	_wall(0, -32, 3, 5, 7.6, BRICK)


func _cold_kiln() -> void:
	# Cooled firebox under the great kiln. The missing grate is the way inside.
	_wall(-8, -42, 11, 1, 6, LAPIS)
	_wall(-13, -37, 1, 9, 6, LAPIS)
	_wall(-3, -37, 1, 9, 6, LAPIS)
	for x in [-11.5, -4.5]:
		_wall(x, -32, 4, 1, 6, LAPIS)
	_block(Vector3(-8, 4.92, -32), Vector3(3, 2.16, 1), BRICK, true)
	_arch(Vector3(-8, 2.38, -31.42), 1.68, 0.44)
	_block(Vector3(-8, 6.2, -37), Vector3(11.4, 0.4, 11.4), BRICK, true)
	_block(Vector3(-8, 7.38, -37), Vector3(5, 1.96, 5), SAND, true)
	_crate(&"Screen", Vector3(-9.35, 0, -30.5), 1.65)
	_chest(-5, -40)
	for x in [-9.56, -6.44]:
		_slat(Vector3(x, 1.24, -31.45), Vector3(0.26, 2.48, 0.29), CHAR)
		for h in [0.4, 1.2, 2.0]:
			_slat(Vector3(x, h, -31.25), Vector3(0.28, 0.28, 0.1), BRASS, PI/4)


func _chute() -> void:
	# Drop three metres at a time. An ordinary jump cannot skip the climb from below.
	for i in 2:
		var z := -24 + i*21
		var top := 6 - i*3
		_terrace(0, 8, z, z+21, top, LAPIS)
		for x in [0.8, 7.2]:
			for dz in [1, 10, 20]:
				_pier(x, z+dz, top)
			for j in 21:
				var tint := JADE if j%3 else GLAZE
				_slat(Vector3(x, top+0.008, z+j+0.5), Vector3(0.77, 0.021, 0.96), tint)
		for end in [z, z+21]:
			_slat(Vector3(4, top+0.01, end), Vector3(8, 0.03, 0.23), BRASS)
	# Two hot kilns frame the final drop and the sightline to the gate.
	for x in [-2, 10]:
		Kiln.new().build(self, Vector3(x, 0, 14))
	_chest(10, -9)
	_chest(-5, -14)


func _pottery() -> void:
	var rack := Rack.new()
	for at in [Vector3(-8, 0, 43), Vector3(8, 0, 39), Vector3(-25, 0, 40), Vector3(-37, 0, 27),
			Vector3(32, 0, 40), Vector3(15, 0, 36), Vector3(-14, 0, -22), Vector3(-32, 0, -10),
			Vector3(37, 0, -32), Vector3(-34, 3, 14), Vector3(-29, 6, -12), Vector3(38, 9, -38),
			Vector3(-9, 9, -37), Vector3(11, 9, -43)]:
		rack.build(self, at, 0, at.x > 0)
	for at in [Vector3(-13, 0, 13), Vector3(18.7, 0, 16), Vector3(-27, 0, -3), Vector3(42, 0, 5),
			Vector3(-42, 0, -23), Vector3(11, 0, -19), Vector3(42, 9, -25)]:
		rack.build(self, at, PI/2, at.x > 0)
