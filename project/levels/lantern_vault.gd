@tool
extends "res://levels/vault_trim.gd"
## The high star walk and low moon court frame a two-storey lamp house.
## Its cellar crosses under the key. The return drops into the exit court.
const Beacon := preload("res://levels/vault_beacon.gd")
const Lamps := preload("res://levels/vault_lamps.gd")
var _marks := Lamps.new()


func _ready() -> void:
	_stonework()
	_materials[FLOOR].set_shader_parameter("tint", Color("be9b78"))
	_materials[FLOOR].set_shader_parameter("court_half_extent", Vector2(57, 62))
	_materials[CHALK].set_shader_parameter("tint", Color("baac91"))
	_bounds()
	_approach()
	_star()
	_moon()
	_cellar()
	_lamp_house()
	_crossing()
	_batch(BoxMesh.new(), _trim)
	_batch(_drum(0.5), _bands)


func _bounds() -> void:
	_lower_floor(Rect2(-57, -54, 114, 116), [
			Vector2(26, 21), Vector2(26, 13), Vector2(26, -5), Vector2(36, -5),
			Vector2(36, -21), Vector2(24, -21), Vector2(24, -33), Vector2(24, -41)],
			Rect2(29, -21, 14, 16), Gallery.Style.MINE)
	_rock_block(-59, -57, -54, 36, 30)
	_rock_block(57, 59, -54, 36, 30)
	_rock_block(-59, 59, -56, -54, 30, CHALK)
	_rock_block(-57, -10, 36, 62, 24)
	_rock_block(10, 57, 36, 62, 24)
	_rock_block(-10, 10, 62, 64, 24, CHALK)
	for side in [-1, 1]:
		for y in [15.5, 23.5]:
			_slat(Vector3(side * 56.85, y, -9), Vector3(0.48, 0.65, 90), PEACOCK)
			_slat(Vector3(side * 56.65, y + 0.38, -9), Vector3(0.14, 0.12, 90), BRASS)
	for x in range(-54, 55, 9):
		_slat(Vector3(x, 23, -53.8), Vector3(0.92, 14, 0.86), INK)
		_ogee(Vector3(x + 4.5, 18.4, -53.62), 4.5, 0)
		_slat(Vector3(x, 23, -53.25), Vector3(1.48, 1.48, 0.37), GILT, PI/4)


# A clear circle around each moth's anchor lets it bank before committing.
func _nest(at: Vector3, ceiling: float) -> void:
	_lamps.hang(self, at + Vector3.UP * 6.85, 1.0, ceiling)
	var cage := CylinderShape3D.new()
	cage.height = 1.66
	cage.radius = 0.86
	_collision(at + Vector3.UP * 6.95, cage)
	for ring in [3.95, 4.22]:
		for i in 56:
			var angle := TAU * i / 56
			var base: Vector3 = at + Vector3.UP * 0.014 + Vector3.BACK.rotated(Vector3.UP, angle) * ring
			_slat(base, Vector3(0.48, 0.015, 0.12), GILT if ring > 4 else PEACOCK, 0, 0, angle)


func _arch(at: Vector3, radius: float, rise: float, yaw := 0.0) -> void:
	var across := EAST.rotated(Vector3.UP, yaw) * radius
	for side in [-1, 1]:
		_fluted_pier(at + across * side, rise)
	_ogee(at + Vector3.UP * rise, radius, yaw)


func _approach() -> void:
	_nest(Vector3(0, 0, 45), 12.3)
	for z in [37, 45, 53, 61]:
		_arch(Vector3(0, 0, z), 9.48, 5.6)
		_slat(Vector3(0, 12.3, z), Vector3(15.2, 0.4, 0.53), PEACOCK)
	for side in [-1, 1]:
		_slat(Vector3(side * 9.7, 5.88, 49), Vector3(0.76, 0.64, 26), TILE)
		_slat(Vector3(side * 9.4, 6.24, 49), Vector3(0.33, 0.14, 26), BRASS)
		for z in [41, 49, 57]:
			_slat(Vector3(side * 9.87, 2.96, z), Vector3(0.5, 2.0, 2.0), PEACOCK, 0, PI/4)
			_slat(Vector3(side * 9.55, 2.96, z), Vector3(0.4, 1.13, 1.13), GILT, 0, PI/4)
		var x: int = side * 16
		_arch(Vector3(x, 0, 30), 5.44, 6.0, PI/2)
		_marks.place(self, Vector3(x, 6.65, 30), -side * PI/2, 1.34, side < 0, 11.4)
		for edge in [-1, 1]:
			var line := Vector3(side * 14.5, 0.012, 30 + edge * 1.85)
			_slat(line, Vector3(19, 0.02, 0.21), GILT if side < 0 else TILE)
	_crate(&"Wick", Vector3(-7, 0, 41), 1.5)
	_crate(&"Oil", Vector3(7, 0, 38), 1.6)


func _star() -> void:
	_steps(Vector3(-22, 0, 30), Vector3.LEFT, GILT)
	_rock_block(-57, -36, -6, 36, 5.29)
	_deck(-57, -36, 8, 36, 6, GILT)
	_guardrail(Vector3(-36, 6, 8), Vector3(-36, 6, 26), GILT)
	_guardrail(Vector3(-57, 6, 8), Vector3(-50, 6, 8), GILT)
	_guardrail(Vector3(-42, 6, 8), Vector3(-36, 6, 8), GILT)
	_face_lamps(-57, 6, 23, PI/2, GILT)
	_arch(Vector3(-46, 6, 12), 7.5, 5.7)
	_marks.place(self, Vector3(-46, 12.5, 12), 0, 1.56, true, 19.2)
	_crate(&"Sextant", Vector3(-39, 6, 16), 1.5)
	_steps(Vector3(-46, 6, 8), NORTH, GILT)
	_rock_block(-57, -35, -54, -6, 11.29)
	_deck(-57, -35, -54, -6, 12, GILT)
	_guardrail(Vector3(-57, 12, -6), Vector3(-50, 12, -6), GILT)
	_guardrail(Vector3(-42, 12, -6), Vector3(-35, 12, -6), GILT)
	_guardrail(Vector3(-35, 12, -6), Vector3(-35, 12, -36), GILT)
	_guardrail(Vector3(-35, 12, -44), Vector3(-35, 12, -54), GILT)
	_arch(Vector3(-46, 12, -16), 9.4, 6.8)
	_slat(Vector3(-46, 23.52, -16), Vector3(17.2, 0.42, 0.57), PEACOCK)
	_nest(Vector3(-46, 12, -16), 23.5)
	_ore(-39, 12, -31, GILT)
	_crate(&"Oilcloth", Vector3(-54, 12, -28), 1.68)
	_face_lamps(-45, 12, -54, 0, GILT)
	_steps(Vector3(-21, 6, -40), Vector3.LEFT, GILT)
	_arch(Vector3(-35, 12, -40), 5.3, 4.7, PI/2)
	_marks.place(self, Vector3(-35, 17.6, -40), PI/2, 1.1, true, 22.1)


func _moon() -> void:
	_rock_block(34, 57, 14, 36, 18, CHALK)
	_rock_block(33, 57, 2, 14, 13)
	_rock_block(30, 33, 6, 14, 2.35, CHALK)
	_slat(Vector3(31.5, 2.14, 10), Vector3(3.18, 0.37, 8.17), TILE)
	_arch(Vector3(24, 0, 19), 7.6, 5.7)
	_marks.place(self, Vector3(24, 6.4, 19), 0, 1.5, false, 13.2)
	_arch(Vector3(24, 0, 9), 8.4, 5.0)
	_slat(Vector3(24, 10, 9), Vector3(14.1, 0.45, 0.53), PEACOCK)
	_nest(Vector3(24, 0, 9), 10.0)
	_rock_block(14, 17, -15, 24, 16)
	_rock_block(17, 39, -14, -11, 16, CHALK)
	_rock_block(39, 41, -34, -23, 14)
	_rock_block(52, 57, -38, -15, 15)
	_face_lamps(57, 0, -5, -PI/2, GREEN)
	_arch(Vector3(46.5, 0, -20), 5.3, 5.0)
	_marks.place(self, Vector3(46, 5.25, -20), 0, 1.4, false, 10.1)
	_steps(Vector3(46, 0, -24), NORTH, GREEN)
	_rock_block(36, 57, -54, -38, 5.28)
	_deck(21, 57, -54, -38, 6, GREEN)
	_guardrail(Vector3(21, 6, -38), Vector3(42, 6, -38), GREEN)
	_guardrail(Vector3(50, 6, -38), Vector3(57, 6, -38), GREEN)
	_arch(Vector3(29, 6, -46), 6.45, 5.23, PI/2)
	_marks.place(self, Vector3(29, 11.83, -46), PI/2, 1.3, false, 17.5)
	_crate(&"Prism", Vector3(53, 6, -50), 1.6)
	_crate(&"Shade", Vector3(31, 0, 28), 1.48)


func _cellar() -> void:
	# Use the gap before the moon stair or slip inside the star stair.
	# The high walk conceals this route from the entrance.
	_rock_block(-35, -27, -54, -43, 5.2)
	_rock_block(-21, -15, -54, -43, 5.2)
	_rock_block(-27, -21, -54, -51, 5.2, CHALK)
	_rock_block(-35, -18, -35, -32, 4.8)
	_rock_block(-12, 13, -36, -33, 5.28, CHALK)
	_rock_block(16, 19, -37, -23, 5.24)
	_rock_block(-17, -13, -27, -6, 13)
	_rock_block(-35, -24, -17, -12, 9, CHALK)
	_rock_block(-21, -17, -1, 14, 12)
	_rock_block(-35, -24, 15, 18, 11)
	_rock_block(-16, -14, 2, 24, 14)
	_rock_block(6, 13, -29, -23, 5.2)
	_rock_block(31, 39, -34, -23, 5, CHALK)
	_rock_block(34, 36, -54, -37, 5.25)
	_rock_block(-8, 6, -20, -16, 5.29, CHALK)
	# The only dark lamp in the row hangs in front of the narrow side cut.
	for i in 3:
		var x := -30 + 6 * i
		_lamps.hang(self, Vector3(x, 3.29, -41.5), 0.83, 5.35, i != 1)
		_slat(Vector3(x, 5.35, -42), Vector3(6.04, 0.33, 2.52), PEACOCK)
		_fluted_pier(Vector3(x - 3, 0, -42), 5.23)
	_fluted_pier(Vector3(-15, 0, -42), 5.23)
	_arch(Vector3(-24, 0, -48), 2.71, 2.31)
	_slat(Vector3(-24, 5.46, -47), Vector3(6.1, 0.58, 8.4), INK)
	for x in [-12, 12]:
		for z in [-49, -37, -25]:
			_fluted_pier(Vector3(x, 0, z), 5.34)
			_lantern(Vector3(x - signi(x) * 0.64, 3.24, z))
	for x in [-6, 0, 6]:
		_ogee(Vector3(x, 2.23, -36.26), 2.93, 0)
		_lantern(Vector3(x, 2.8, -36.82))
	_arch(Vector3(26, 0, -30), 6.55, 5.8)
	_rock_block(-36, -35, -6, 8, 9)
	_face_lamps(-35, 0, 1, PI/2, GILT)
	_ore(5, 0, -50, GREEN)
	_ore(-9, 0, 9, GILT)
	_crate(&"Cradle", Vector3(29, 0, -40), 1.45)
	_crate(&"Flint", Vector3(-7, 0, -51), 1.65)
	_crate(&"Bell", Vector3(-31, 0, -38), 1.6)
	_crate(&"Chain", Vector3(-25, 0, 11), 1.48)
	_crate(&"Glass", Vector3(10, 0, -12), 1.6)


func _lamp_house() -> void:
	_deck(-21, 21, -54, -24, 6, GILT)
	_guardrail(Vector3(-21, 6, -54), Vector3(-21, 6, -44), GILT)
	_guardrail(Vector3(-21, 6, -36), Vector3(-21, 6, -24), GILT)
	_guardrail(Vector3(21, 6, -38), Vector3(21, 6, -24), GREEN)
	for side in [-1, 1]:
		_guardrail(Vector3(side * 6, 6, -24), Vector3(side * 21, 6, -24), GILT)
		_ore(side * 15, 6, -30, GILT if side < 0 else GREEN)
		_fluted_pier(Vector3(side * 5, 6, -40), 8)
		_lamps.hang(self, Vector3(side * 3.55, 9.83, -40), 0.86, 14.5)
		_marks.place(self, Vector3(side * 10, 12.2, -52), 0, 1.75, side < 0, 19.2)
		_slat(Vector3(side * 10, 19.2, -52), Vector3(4.8, 0.37, 4.3), PEACOCK)
	_slat(Vector3(0, 14.5, -40), Vector3(11.4, 1.0, 2.12), PEACOCK)
	_slat(Vector3(0, 14.04, -40), Vector3(11.56, 0.14, 2.21), BRASS)
	_face_lamps(0, 6, -54, 0, GILT)
	_crate(&"Copper", Vector3(-17, 6, -50), 1.65)


func _crossing() -> void:
	_deck(-6, 6, -24, 4, 6, GILT)
	for side in [-1, 1]:
		_guardrail(Vector3(5.93 * side, 6, -24), Vector3(5.93 * side, 6, 4), GILT)
		for z in [-22, -11, 2]:
			_fluted_pier(Vector3(5.52 * side, 0, z), 5.31)
		for z in [-21, -5, 12]:
			_fluted_pier(Vector3(13.43 * side, 0, z), 18.0)
			_slat(Vector3(side * 13.45, 18.04, -5), Vector3(1.05, 0.51, 40), INK)
	_arch(Vector3(0, 0, -13), 10.7, 8.0)
	_slat(Vector3(0, 16.6, -13), Vector3(14.2, 0.56, 0.72), PEACOCK)
	_nest(Vector3(0, 6, -13), 16.6)
	for z in [-8, 8]:
		_arch(Vector3(0, 0, z), 13, 14)
	_slat(Vector3(0, 27.15, 0), Vector3(1.35, 0.84, 18), MIDNIGHT)
	_slat(Vector3(0, 26.74, 0), Vector3(1.44, 0.12, 18), BRASS)
	Beacon.new().build(self, Vector3(0, 18, 0))
	for i in 2:
		var y := 4.0 - 2 * i
		var z := 6 + 4 * i
		_block(Vector3(0, 0.5 * y, z), Vector3(12, y, 4), CHALK, true)
		for side in [-1, 1]:
			_slat(Vector3(side * 5.6, y, z), Vector3(0.71, 0.03, 4), PEACOCK)
		_slat(Vector3(0, y - 0.08, z + 2), Vector3(12, 0.17, 0.11), BRASS)
	$ExitGate.position = Vector3(0, 0, 22)
	_rock_block(-15, 15, 22, 25, 3.5, CHALK, 3)
	_rock_block(-15, 15, 24, 25, 3, CHALK)
	for side in [-1, 1]:
		_block(Vector3(side * 8.2, 1.5, 23), Vector3(13.6, 3, 2), SHALE, true)
		_lantern(Vector3(side * 3.39, 3.14, 21.42))
		_marks.place(self, Vector3(side * 7.74, 6.1, 25.48), 0, 1.14, side < 0, 8.7)
		_slat(Vector3(side * 7.74, 8.7, 24), Vector3(0.49, 0.48, 4.23), INK)
		_fluted_pier(Vector3(side * 7.74, 0, 21.98), 8.7)
	_arch(Vector3(0, 0, 21.3), 4.1, 3.6)
	_crate(&"Lens", Vector3(11, 0, 18), 1.53)
