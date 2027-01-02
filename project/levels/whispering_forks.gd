@tool
extends "res://levels/shaft_timbers.gd"
## Two shell-marked climbs interlock with the low passage under the sanctuary.
## All scenery and collision are independent of the encounter and its score.
const Carvings := preload("res://levels/fork_carvings.gd")
const Crown := preload("res://levels/pearl_crown.gd")
const BED := preload("res://levels/sand_bed.gdshader")
var _shells := Carvings.new()


func _ready() -> void:
	_stonework()
	var bed := ShaderMaterial.new()
	bed.shader = BED
	bed.set_shader_parameter("half_width", 56.0)
	_materials[FLOOR] = bed
	_perimeter()
	_concourse()
	_spiral()
	_fan()
	_unmarked()
	_sanctuary()
	_return()
	_batch(BoxMesh.new(), _trim)
	_batch(_drum(0.5), _bands)


func _perimeter() -> void:
	$ExitGate.position = Vector3(25, 0, 68)
	_lower_floor(Rect2(-56, -52, 112, 120), [
			Vector2(-33, 6), Vector2(-25, 6), Vector2(-16, 6), Vector2(-16, 16),
			Vector2(9, 16), Vector2(9, 6), Vector2(21, 6), Vector2(29, 6)],
			Rect2(-13, 10, 18, 12), Gallery.Style.MINE)
	_rock_block(-58, -56, -52, 38, 32)
	_rock_block(56, 58, -52, 38, 32)
	_rock_block(-58, 58, -54, -52, 32, CHALK)
	_rock_block(-56, -37, 16, 38, 26, CHALK)
	_rock_block(37, 56, 16, 38, 26, CHALK)
	_rock_block(-56, -8, 38, 68, 24)
	_rock_block(8, 10, 38, 68, 24)
	# Seal the low bypass. Both climbs feed the pearl bridge and the exit stair.
	_rock_block(10, 17, 38, 60, 12, CHALK)
	_rock_block(38, 56, 38, 68, 24)
	_rock_block(-8, 8, 64, 66, 22, CHALK)
	_rock_block(10, 38, 68, 70, 20, SHALE, 3)
	_block(Vector3(16.8, 1.5, 69), Vector3(13.6, 3, 2), SHALE, true)
	_block(Vector3(32.2, 1.5, 69), Vector3(11.6, 3, 2), SHALE, true)
	_rock_block(23, 27, 68, 70, 0.5, FLOOR, -0.5)
	_rock_block(23, 27, 70, 71, 3)
	# Scalloped bands break the upper skyline of the cut.
	for i in range(-54, 56, 4):
		var y := 26.5 + 1.6 * cos(i * 0.27)
		_slat(Vector3(i, y, -51), Vector3(4.15, 3.4, 3.2), SALT, 0.12 * sin(i))
		_slat(Vector3(i, y + 3, -51), Vector3(4.28, 2.8, 3.9), CHALK, 0.1 * sin(i))


# High ribs leave skylights along the middle of each tunnel.
func _rib(x: float, z: float, y: float, r: float, paint: Color, turn := false) -> void:
	var base := Vector3(x, y, z)
	var across := NORTH if turn else EAST
	var along := EAST if turn else NORTH
	for side in [-1, 1]:
		var foot: Vector3 = base + across * r * side
		_prop(foot, 4.8)
		var last := foot + Vector3.UP * 4.8
		for j in range(1, 9):
			var angle := j * PI / 16
			var point: Vector3 = base + across * (side * r * cos(angle)) + Vector3.UP * (4.8 + r * sin(angle))
			_beam(last, point, 0.62, 0.56, OAK)
			_beam(last + along * 0.33, point + along * 0.33, 0.14, 0.32, paint)
			_beam(last - along * 0.33, point - along * 0.33, 0.14, 0.32, paint)
			if j % 2 == 0:
				_slat(point, Vector3.ONE * 0.68, BRASS, PI / 4)
			last = point


func _concourse() -> void:
	for z in [40, 47, 54, 61]:
		_rib(0, z, 0, 7.65, GILT)
	for side in [-1, 1]:
		for y in [0.48, 4.86, 8.1]:
			_slat(Vector3(side * 7.9, y, 51), Vector3(0.46, 0.4, 26), OAK)
		_lantern(Vector3(side * 7.11, 3.6, 47))
		_lantern(Vector3(side * 7.11, 3.6, 61))
		_slat(Vector3(side * 7.4, 8.4, 51), Vector3(2.9, 0.52, 26), INK)
		_slat(Vector3(side * 5.94, 8.4, 51), Vector3(0.19, 0.54, 26), BRASS)
	_rock_block(-56, -31, 14, 16, 21)
	_rock_block(31, 56, 14, 16, 21)
	_rock_block(-17, 17, 14, 16, 11.2, CHALK)
	for side in [-1, 1]:
		var x: int = side * 24
		var paint := RUST if side < 0 else GREEN
		_rock_block(x - 7, x + 7, 14, 16, 12, SHALE, 6)
		_gantry(x, 16.5, 0, 6.84, paint)
		_slat(Vector3(x, 6.12, 16), Vector3(14.4, 0.43, 0.96), paint)
		_shells.place(self, Vector3(x, 8.65, 16.13), 0.0, 2.46, side < 0)
		_lantern(Vector3(x - 5.98, 3.6, 16.5))
		_lantern(Vector3(x + 5.98, 3.6, 16.5))
		_ore(side * 12, 0, 21, paint)
		# Small copies stay in sight when the bridge hides the crown.
		_shells.place(self, Vector3(side * 6.5, 5.55, 16.11), 0, 2.63, side < 0)
		for y in [1.2, 9.9]:
			_slat(Vector3(side * 8.45, y, 16.06), Vector3(16.9, 0.38, 0.33), paint)
			_slat(Vector3(side * 8.45, y + 0.23, 16.24), Vector3(16.9, 0.09, 0.09), BRASS)
		_lantern(Vector3(side * 1.8, 5.55, 16.57))
		for j in 5:
			var height := 2.9 * cos(j * 0.57)
			_slat(Vector3(side * (10.0 + 0.78 * j), 5.55, 16.14),
					Vector3(0.51, 3.45 + height, 0.27), paint)
		# Inlaid bands curve outward from the entrance to the coloured portals.
		for j in 18:
			var t := float(j) / 17
			var loc := Vector3(side * (4 + 20 * sin(t * PI/2)), 0.008, 37 - 20 * (1 - cos(t * PI/2)))
			_slat(loc, Vector3(1.65, 0.015, 0.28), paint, 0, 0, side * t * PI/2)
	_crate(&"Origin", Vector3(-5, 0, 43), 1.55)
	_crate(&"Sail", Vector3(-32, 0, 33), 1.66)
	_crate(&"Linen", Vector3(33, 0, 32), 1.4)


func _spiral() -> void:
	# The near flight and the rear service stair reach the same landing.
	_rock_block(-39, -16, -10, 1, 14, CHALK)
	_rock_block(-40, -32, -12, -10, 5.27)
	_rock_block(-56, -51, -12, 1, 10)
	for x in [-36, -43, -51]:
		_rib(x, 7.5, 0, 6.10, RUST, true)
	_shells.place(self, Vector3(-55.93, 4.1, 7), PI/2, 2.8, true)
	_steps(Vector3(-46, 0, 2), NORTH, RUST)
	_deck(-56, -32, -30, -12, 6, RUST)
	_guardrail(Vector3(-41.8, 6, -12), Vector3(-32, 6, -12), RUST)
	_guardrail(Vector3(-40, 6, -30), Vector3(-32, 6, -30), RUST)
	_guardrail(Vector3(-55, 6, -30), Vector3(-48, 6, -30), RUST)
	_face_lamps(-56, 6, -22, PI/2, RUST)
	_steps(Vector3(-32, 6, -22), EAST, RUST)
	_steps(Vector3(-44, 0, -44), Vector3.BACK, RUST)
	_ore(-36, 6, -16, RUST)
	_crate(&"Spar", Vector3(-52, 6, -14), 1.5)
	for x in [-54, -34]:
		for z in [-29, -14]:
			_prop(Vector3(x, 0, z), 5.3)
	_rock_block(-56, -50, -52, -30, 21)
	_rock_block(-56, -47, -30, -12, 5.29)
	_rock_block(-47, -41, -23, -12, 5.29)


func _fan() -> void:
	# Offset galleries force a bend before the exposed flight to the high crossing.
	_rock_block(12, 17, -16, 14, 19, CHALK)
	_rock_block(32, 56, -1, 14, 20)
	_rock_block(17, 31, -19, -15, 17, CHALK)
	_rock_block(31, 39, -32, -15, 15)
	_rock_block(50, 56, -37, -15, 13)
	for z in [9, 2, -9]:
		_rib(24.5, z, 0, 7.14, GREEN)
	_shells.place(self, Vector3(24, 4.4, -14.92), 0.0, 3.1, false)
	_face_lamps(56, 0, -8, -PI/2, GREEN)
	_shells.place(self, Vector3(44.6, 11.1, -51.90), 0.0, 3.55, false)
	_steps(Vector3(44.5, 0, -23), NORTH, GREEN)
	_deck(32, 56, -52, -37, 6, GREEN)
	_guardrail(Vector3(32, 6, -37), Vector3(40.4, 6, -37), GREEN)
	_guardrail(Vector3(48.6, 6, -37), Vector3(56, 6, -37), GREEN)
	_steps(Vector3(32, 6, -44), Vector3.LEFT, GREEN)
	_crate(&"Star", Vector3(51, 6, -49), 1.4)
	_rock_block(36, 56, -52, -37, 5.28)
	_ore(27, 0, -24, GREEN)


func _unmarked() -> void:
	# Slip behind the west pillar. Narrow cuts join at the back of the sanctuary.
	_rock_block(-18, -14, -10, 6, 16)
	_rock_block(-8, -4, 1, 10, 11.25, CHALK)
	_rock_block(4, 12, -9, 5, 11.25)
	_rock_block(-9, 9, -24, -14, 11.25, SHALE)
	_rock_block(-21, -17, -39, -14, 9.7)
	_rock_block(-9, 7, -36, -31, 11.27, CHALK)
	_rock_block(-31, -18, -52, -46, 19)
	_rock_block(17, 21, -39, -26, 11)
	_rock_block(19, 31, -51, -48, 9)
	_rock_block(-5, 5, 10, 14, 5.5, SHALE, 5.69)
	_face_lamps(0, 0, -52, 0, GILT)
	_shells.place(self, Vector3(-14, 3.8, -51.94), 0, 2.8, true)
	for x in [-16, 16]:
		for z in [-44, -17]:
			_prop(Vector3(x, 0, z), 11.3)
			_lantern(Vector3(x, 4.2, z + 0.79))
	_crate(&"Brine", Vector3(0, 0, 8), 1.5)
	_crate(&"Moss", Vector3(13, 0, -35), 1.5)
	_crate(&"Staves", Vector3(-34, 0, -34), 1.6)
	_crate(&"Ink", Vector3(-6, 0, -38), 1.4)
	_ore(-28, 0, -28, RUST)


func _sanctuary() -> void:
	_deck(-18, 18, -52, -16, 12, GILT)
	_guardrail(Vector3(-18, 12, -52), Vector3(-18, 12, -26), RUST)
	_guardrail(Vector3(18, 12, -40), Vector3(18, 12, -16), GREEN)
	for side in [-1, 1]:
		_guardrail(Vector3(5 * side, 12, -16), Vector3(18 * side, 12, -16), GILT)
		_gantry(side * 10.8, -29, 12, 4.85, GILT)
		_rib(0, -47 if side < 0 else -38, 12, 16.6, GILT)
		_ore(side * 11, 12, -32, GILT)
		_lantern(Vector3(3.45 * side, 15.1, -35))
	_gantry(0, -35, 12, 4.8, GILT)
	_face_lamps(0, 12, -52, 0, GILT)
	for side in [-1, 1]:
		_shells.place(self, Vector3(10 * side, 17, -51.92), 0, 3.9, side < 0)
	_crate(&"Nacre", Vector3(-12, 12, -44), 1.6)


func _return() -> void:
	_deck(-5, 5, -16, 26, 12, GILT)
	_deck(5, 30, 18, 26, 12, GILT)
	_guardrail(Vector3(-4.9, 12, -16), Vector3(-4.9, 12, 26), GILT)
	_guardrail(Vector3(4.9, 12, -16), Vector3(4.9, 12, 18), GILT)
	_guardrail(Vector3(-5, 12, 26), Vector3(21, 12, 26), GILT)
	_guardrail(Vector3(5, 12, 18), Vector3(30, 12, 18), GILT)
	_guardrail(Vector3(29.9, 12, 18), Vector3(29.9, 12, 26), GILT)
	for side in [-1, 1]:
		for z in [10, 18]:
			_prop(Vector3(side * 4.55, 12, z), 4.6)
			_lantern(Vector3(side * 3.84, 15.35, z))
		for z in [-10, -2, 20]:
			_prop(Vector3(side * 4.65, 0, z), 11.30)
		_prop(Vector3(25 + side * 4.6, 0, 25), 11.3)
	_block(Vector3(0, 16.8, 14), Vector3(16, 0.66, 10.7), INK, true)
	_slat(Vector3(0, 17.15, 14), Vector3(16.28, 0.26, 10.92), BRASS)
	Crown.new().build(self, Vector3(0, 17.27, 14))
	_steps(Vector3(25, 6, 40), NORTH, GILT)
	_deck(17, 38, 40, 50, 6, GILT)
	_guardrail(Vector3(17, 6, 40), Vector3(17, 6, 50), GILT)
	_rock_block(17, 38, 40, 50, 5.26)
	# Walking off the two lips is enough to drop into the exit chamber.
	for i in 2:
		var h := 4.0 - 2.0 * i
		var z := 52.5 + 5.0 * i
		_block(Vector3(27.5, h/2, z), Vector3(21, h, 5), CHALK, true)
		_slat(Vector3(27.5, h - 0.15, z + 2.51), Vector3(21, 0.30, 0.14), GILT)
		_rails(Vector3(25, h, z - 2.5), Vector3(25, h, z + 2.5))
	_rails(Vector3(25, 0, 60), Vector3(25, 0, 67))
	_gantry(25, 66.6, 0, 4.4, GILT)
	_shells.place(self, Vector3(25, 9, 67.94), PI, 3.4, false)
	_lantern(Vector3(21.3, 3.9, 66.6))
	_lantern(Vector3(28.7, 3.9, 66.6))
	_crate(&"Latch", Vector3(35, 0, 65), 1.6)
