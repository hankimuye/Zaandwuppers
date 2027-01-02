@tool
extends "res://levels/vault_trim.gd"
## A timber ascent and a covered cut wrap around the same sea stack.
## The central ramp passes under the rock, separate from the cradle passage.
const Stone := preload("res://levels/stien_stone.gd")
const Cradle := preload("res://levels/stien_cradle.gd")
const SPAR := Color("c55a30")
const SURF := Color("42c5bb")


func _ready() -> void:
	_stonework()
	_materials[FLOOR].set_shader_parameter("tint", Color("d3b787"))
	_materials[FLOOR].set_shader_parameter("court_half_extent", Vector2(56, 74))
	_coast()
	_tunnel()
	_west()
	_east()
	_cellar()
	_overlook()
	_tide_hatch()
	_stack()
	_batch(BoxMesh.new(), _trim)
	_batch(_drum(0.5), _bands)


func _coast() -> void:
	_lower_floor(Rect2(-56, -55, 112, 87), [
			Vector2(-23, -16), Vector2(-15, -16), Vector2(6, -16), Vector2(6, 0),
			Vector2(21, 0), Vector2(29, 0)],
			Rect2(-2, -16, 16, 16), Gallery.Style.MINE)
	_rock_block(-58, -56, -55, 32, 13.4)
	_rock_block(56, 58, -55, 32, 8)
	_rock_block(-58, 58, -57, -55, 8, CHALK)
	_rock_block(-56, -8, 32, 34, 12)
	_rock_block(8, 56, 32, 34, 12)
	# Low sea walls allow a view from the walk. Keep boosted jumps in bounds.
	for x in [-57, 57]:
		_bound(Vector3(x, 19, -11), Vector3(2, 38, 92))
	_bound(Vector3(0, 19, -56), Vector3(116, 38, 2))
	_bound(Vector3(0, 23, 33), Vector3(116, 30, 2))
	_block(Vector3(0, 5.7, -115), Vector3(434, 0.4, 116), Color("168caf"))
	for i in 65:
		var x := -163.0 + 5 * i
		var z := -62 - (i * 31 % 87)
		_slat(Vector3(x, 5.93, z), Vector3(4 + i % 9, 0.06, 0.26), SURF if i % 3 else CREAM)
	for x in range(-54, 55, 9):
		if x == 0:
			continue  # Keep the chalk climbing face clear.
		var at := Vector3(x, 8, -55)
		_ring(at, 1.74, 1.22, PEACOCK)
		_ring(at + Vector3.UP * 0.64, 1.90, 0.13, GILT)
		_slat(at + Vector3.UP * 0.24, Vector3(0.18, 2.0, 0.18), OAK)
		_slat(at + Vector3(0.83, 1.02, 0), Vector3(1.69, 0.71, 0.06), SPAR if x < 0 else SURF)
	_slat(Vector3(0, 7.95, -55), Vector3(113, 0.18, 1), BRASS)


func _bound(at: Vector3, size: Vector3) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	_collision(at, shape)


func _tunnel() -> void:
	_rock_block(-30, 8, 32, 74, 0.5, FLOOR, -0.5)
	_rock_block(-32, -30, 32, 74, 9)
	_rock_block(-30, -8, 32, 42, 9)
	_rock_block(-14, 8, 58, 74, 9, CHALK)
	_rock_block(-30, -14, 74, 76, 9)
	_rock_block(8, 10, 32, 58, 9, CHALK)
	_rock_block(-30, 8, 32, 74, 2, SHALE, 8)
	for z in [72, 64, 57]:
		_rib(-22, z, 7.66)
	for z in [45, 39, 33]:
		_rib(0, z, 7.66)
	_rails(Vector3(-22, 0, 73), Vector3(-22, 0, 50))
	_rails(Vector3(-22, 0, 50), Vector3(0, 0, 50))
	_rails(Vector3(0, 0, 50), Vector3(0, 0, 29))
	_face_lamps(8, 0, 50, -PI/2, SURF)
	_crate(&"Wedge", Vector3(-27, 0, 46), 1.68)
	_crate(&"Handle", Vector3(-5, 0, 37), 1.68)
	_crate(&"Oak", Vector3(6, 0, 27), 1.45)
	# Follow the same paired bands up the corresponding stair treads.
	for side in [-1, 1]:
		var paint := SPAR if side < 0 else SURF
		for z in [17.88, 22.12]:
			_slat(Vector3(side * 15, 0.01, z), Vector3(25, 0.025, 0.24), paint)
		_gantry(16 * side, 19, 0, 6, paint)
		_ore(side * 10, 0, 11, paint)


func _rib(x: float, z: float, half: float) -> void:
	for side in [-1, 1]:
		var foot := Vector3(x + side * half, 0, z)
		_prop(foot, 7.8)
		_beam(foot + Vector3.UP * 4.3, foot + Vector3(-side * 3.1, 7.6, 0), 0.42, 0.5, PATINA)
		_lantern(foot + Vector3(-side * 0.62, 3.25, 0))
	_slat(Vector3(x, 7.71, z), Vector3(2 * half + 0.8, 0.64, 0.65), OAK)
	_slat(Vector3(x, 7.32, z), Vector3(2 * half + 0.8, 0.14, 0.74), BRASS)


func _west() -> void:
	_rock_block(-56, -40, 5, 32, 10, CHALK)
	_rock_block(-40, -24, 27, 32, 6)
	_steps(Vector3(-34, 0, 13), NORTH, SPAR)
	_deck(-39, -18, -20, -1, 6, SPAR)
	_guardrail(Vector3(-18, 6, -20), Vector3(-18, 6, -1), SPAR)
	_guardrail(Vector3(-39, 6, -20), Vector3(-18, 6, -20), SPAR)
	_guardrail(Vector3(-30, 6, -1), Vector3(-18, 6, -1), SPAR)
	_steps(Vector3(-25, 6, -11), Vector3.LEFT, SPAR)
	_deck(-56, -39, -55, -1, 12, SPAR)
	_deck(-39, -32, -55, -25, 12, SPAR)
	_guardrail(Vector3(-39, 12, -15), Vector3(-39, 12, -25), SPAR)
	_guardrail(Vector3(-39, 12, -1), Vector3(-39, 12, -7), SPAR)
	_guardrail(Vector3(-56, 12, -1), Vector3(-39, 12, -1), SPAR)
	_guardrail(Vector3(-39, 12, -25), Vector3(-32, 12, -25), SPAR)
	for z in [-53, -41, -28, -16, -3]:
		_prop(Vector3(-39.55, 0, z), 11.3)
	_guardrail(Vector3(-32, 12, -55), Vector3(-32, 12, -40), SPAR)
	_guardrail(Vector3(-32, 12, -32), Vector3(-32, 12, -25), SPAR)
	_guardrail(Vector3(-56, 12, -55), Vector3(-32, 12, -55), SPAR)
	_rock_block(-58, -56, -49, -31, 9, CHALK, 12)
	_face_lamps(-56, 12, -40, PI/2, SPAR)
	_gantry(-47, -21, 12, 7.1, SPAR)
	_steps(Vector3(-18, 6, -36), Vector3.LEFT, SPAR)
	_ore(-40, 12, -47, SPAR)
	_crate(&"Rudder", Vector3(-38, 0, 25), 1.63)
	_crate(&"Gaff", Vector3(-20, 6, -17), 1.54)
	_crate(&"Canvas", Vector3(-53, 12, -17), 1.55)
	_crate(&"Fluke", Vector3(-34, 12, -51), 1.76)


func _east() -> void:
	_rock_block(32, 56, 3, 32, 10)
	_rock_block(28, 33, -32, -11, 10, CHALK)
	_rock_block(16, 20, -12, 3, 9)
	_rock_block(16, 19, -38, -21, 6)
	_rock_block(33, 56, -36, -11, 1.7, SHALE, 8)
	for z in [-12, -22, -32]:
		_rib(44.5, z, 10.9)
	_face_lamps(56, 0, -4, -PI/2, SURF)
	_rock_block(52, 56, -32, -16, 8)
	_rock_block(33, 39, -28, -10, 8)
	_steps(Vector3(32, 0, -44), Vector3.LEFT, SURF)
	_gantry(45, -36, 0, 7.3, SURF)
	_crate(&"Knot", Vector3(29, 0, 14), 1.59)
	_crate(&"Rib", Vector3(41, 0, -19), 1.49)
	_crate(&"Bow", Vector3(52, 0, -50), 1.81)
	_ore(36, 0, -35, SURF)


func _cellar() -> void:
	_rock_block(-56, -34, -55, -20, 11.28)
	_rock_block(-56, -36, -5, -1, 6)
	_rock_block(-46, -43, -20, -13, 6, CHALK)
	_rock_block(-29, -26, -24, -14, 5)
	_rock_block(-34, -15, -44, -41, 6)
	_rock_block(-17, -14, -38, -29, 5.2)
	_rock_block(-5, 7, -48, -44, 5)
	_rock_block(9, 18, -55, -49, 5.2, CHALK)
	_rock_block(-34, -22, -55, -48, 5.29, CHALK)
	_face_lamps(-56, 0, -12, PI/2, SPAR)
	for x in [-17, 15]:
		for z in [-48, -27]:
			_prop(Vector3(x, 0, z), 5.3)
			_lantern(Vector3(x + 0.49, 2.9, z))
	_lantern(Vector3(-13, 3, -35))
	_lantern(Vector3(9, 3, -45))
	_crate(&"Cork", Vector3(-22, 0, 4), 1.37)
	_crate(&"Keel", Vector3(-31, 0, -28), 1.56)
	_crate(&"Twig", Vector3(12, 0, -31), 1.36)


func _overlook() -> void:
	_deck(-18, 18, -55, -30, 6, GILT)
	for side in [-1, 1]:
		_guardrail(Vector3(side * 4, 6, -30), Vector3(side * 18, 6, -30), GILT)
		var at := Vector3(side * 6, 6, -32)
		_fluted_pier(at, 4.15)
		_lamps.hang(self, at + Vector3.UP * 5.6, 0.73, 13.4)
		_slat(at + Vector3.UP * 7.4, Vector3(0.39, 0.2, 3.9), BRASS)
		_slat(at + Vector3(0, 3.71, -1.79), Vector3(0.24, 7.4, 0.24), BRASS)
	_guardrail(Vector3(18, 6, -30), Vector3(18, 6, -40), SURF)
	_guardrail(Vector3(18, 6, -48), Vector3(18, 6, -55), SURF)
	_guardrail(Vector3(-18, 6, -32), Vector3(-18, 6, -30), SPAR)
	_guardrail(Vector3(-18, 6, -40), Vector3(-18, 6, -55), SPAR)
	_rock_block(-7, 7, -57, -55, 8, CHALK, 6)
	_face_lamps(0, 6, -55, 0, GILT)
	# Paint the matching fan flat against the chalk, clear of the climber.
	_slat(Vector3(0, 10.02, -54.978), Vector3(10.47, 7.98, 0.035), MIDNIGHT)
	for i in range(-7, 8):
		var angle := i * 0.154
		var ray := Vector3(sin(angle), cos(angle), 0)
		var root := Vector3(0, 7.34, -54.951)
		var h := 5.73 - 0.018 * i * i
		_slat(root + ray * (h / 2), Vector3(0.86, h, 0.016), PEACOCK if i % 2 else TILE, -angle)
		_slat(root + ray * (h / 2) + Vector3.BACK * 0.014,
				Vector3(0.11, h - 0.28, 0.008), GILT, -angle)
		_slat(root + ray * h, Vector3(0.56, 0.56, 0.02), BRASS, PI/4 - angle)
	_slat(Vector3(0, 7.52, -54.921), Vector3(1.37, 1.37, 0.012), GILT, PI/4)
	_crate(&"Eye", Vector3(-14, 6, -50), 1.63)
	# The reverse slope has no opening onto either lower route.
	_steps(Vector3(0, 0, -16), NORTH, GILT)
	for x in [-5, 4]:
		_rock_block(x, x + 1, -30, -16, 6.1)
	_slat(Vector3(0, 6.94, -23), Vector3(11, 0.22, 0.21), BRASS)


# A pair of bollards shelters the two refills. The engraved hatch, teeth and
# mandibles sit flush on the deck, keeping the full width open to circle.
func _tide_hatch() -> void:
	var centre := Vector3(0, 6, -42)
	for side in [-1, 1]:
		_breaker(centre + Vector3(5.3 * side, 0, 5.3))
	for band in [[8.9, 0.016, MIDNIGHT], [8.6, 0.020, GILT], [8.43, 0.024, PEACOCK],
			[6.35, 0.028, BRASS], [6.11, 0.032, MIDNIGHT], [4.76, 0.036, GILT], [4.58, 0.04, OIL]]:
		_ring(centre, band[0], band[1], band[2])
	for i in 20:
		var angle := TAU * (i + 0.5) / 20
		var out := Vector3.BACK.rotated(Vector3.UP, angle)
		_slat(centre + out * 3.64 + Vector3.UP * 0.015, Vector3(1.02, 0.01, 0.84),
				SURF if i % 2 else TILE, 0, 0, angle)
		_slat(centre + out * 3.64 + Vector3.UP * 0.022, Vector3(0.35, 0.01, 0.35),
				MIDNIGHT, 0, 0, angle + PI/4)
		_slat(centre + out * 2.67 + Vector3.UP * 0.019, Vector3(0.19, 0.01, 0.44), GILT, 0, 0, angle)
	for i in 9:
		var width := 2.0 * sqrt(4.7 - 0.22 * (i - 4) * (i - 4))
		_slat(centre + Vector3(0, 0.024, 0.47 * (i - 4)), Vector3(width, 0.01, 0.424), INK)
	for side in [-1, 1]:
		for i in 8:
			var a := 0.4 * i - 1.24
			var tooth := Vector3(side * (0.32 + cos(a)), 0.036, sin(a) * 1.45)
			_slat(centre + tooth, Vector3(0.42 - 0.035 * i, 0.012, 0.49), SPAR, 0, 0, -side * a)
			_slat(centre + tooth + Vector3.UP * 0.008, Vector3(0.15, 0.01, 0.35), GILT, 0, 0, -side * a)


func _breaker(at: Vector3) -> void:
	var solid := CylinderShape3D.new()
	solid.height = 4.0
	solid.radius = 0.78
	_collision(at + Vector3.UP * 2.0, solid)
	_ring(at + Vector3.UP * 2.0, 1.54, 4.0, PEACOCK)
	for band in [[0.29, 1.72, 0.58, MIDNIGHT], [0.59, 1.71, 0.13, BRASS], [0.77, 1.58, 0.06, GILT],
			[2.81, 1.58, 0.06, GILT], [3.0, 1.71, 0.12, BRASS], [3.47, 1.59, 0.83, MIDNIGHT],
			[3.91, 1.76, 0.18, GILT]]:
		_ring(at + Vector3.UP * band[0], band[1], band[2], band[3])
	for i in 10:
		var a := PI * i / 5
		var edge := at + Vector3.BACK.rotated(Vector3.UP, a) * 0.78
		_slat(edge + Vector3.UP * 1.8, Vector3(0.15, 2.0, 0.055), TILE, 0, 0, a)
		_slat(edge + Vector3.UP * 3.48, Vector3(0.31, 0.31, 0.078), SURF, PI/4, 0, a)


# A scallop cut into the plinth repeats above the pearl recess on the far side.
# Both reliefs share the trim batch and have no influence on the aiming rays.
func _scallop(origin: Vector3, size: float, facing: int) -> void:
	for i in range(-7, 8):
		var angle := i * 0.146
		var spoke := Vector3(sin(angle), cos(angle), 0) * size
		var reach := 2.78 - 0.011 * i * i
		var tip := origin + spoke * reach
		var width := (0.17 + 0.094 * reach) * size
		var out := Vector3.BACK * size * facing
		_slat(origin + spoke * (reach / 2), Vector3(width, reach * size, 0.16), MIDNIGHT, -angle)
		_slat(origin + spoke * (reach / 2) + out * 0.07, Vector3(width * 0.81, reach * size, 0.11),
				PEACOCK if i % 2 else TILE, -angle)
		_slat(tip + out * 0.08, Vector3(width * 0.83, width * 0.83, 0.11), GILT, PI/4 - angle)
		_slat(origin + spoke * (reach * 0.58) + out * 0.14, Vector3(size * 0.06, reach * size * 0.83, 0.065),
				BRASS if i % 2 else GILT, -angle)
	for layer in [[0.19, 0.96, MIDNIGHT], [0.24, 0.77, GILT], [0.29, 0.53, LAMP]]:
		_slat(origin + Vector3(0, 0.36, layer[0] * facing) * size,
				Vector3(layer[1] * size, layer[1] * size, 0.06), layer[2], PI/4)


func _frieze() -> void:
	_scallop(Vector3(0, 1.7, 5), 1.23, 1)
	_scallop(Vector3(-9, 5.60, -23.07), 0.39, -1)
	_slat(Vector3(-9, 5.78, -23.01), Vector3(6.16, 2.84, 0.14), MIDNIGHT)
	for y in [0.43, 5.87]:
		_slat(Vector3(0, y, 5.04), Vector3(25.9, 0.47, 0.16), PEACOCK)
		_slat(Vector3(0, y, 5.13), Vector3(25.9, 0.069, 0.06), BRASS)
	for side in [-1, 1]:
		for i in 22:
			var x := 3.46 + i * 0.41
			var height := 2.27 + 0.36 * sin(i * PI / 5)
			var tilt: float = 0.49 * side * cos(i * PI / 5)
			for edge in [0, 1]:
				var at := Vector3(side * x, height + 0.29 * edge, 5.04)
				_slat(at, Vector3(0.52, 0.12, 0.15), GILT if edge else SURF, tilt)
		for x in [4.24, 8, 11.77]:
			var at := Vector3(side * x, 3.94, 5.03)
			_slat(at, Vector3(1.03, 1.03, 0.12), MIDNIGHT, PI/4)
			_slat(at + Vector3.BACK * 0.065, Vector3(0.79, 0.79, 0.12), BRASS, PI/4)
			_slat(at + Vector3.BACK * 0.13, Vector3(0.6, 0.6, 0.12), SURF, PI/4)


func _stack() -> void:
	_frieze()
	_rock_block(-14, 14, -23, 5, 0.83, CHALK, 7.17)
	_rock_block(-14, 14, -6, 5, 7.18)
	_rock_block(5, 14, -23, -6, 7.18, CHALK)
	_rock_block(-14, -5, -9, -6, 7.18, CHALK)
	_rock_block(-14, -12, -23, -9, 7.18)
	_rock_block(-6, -5, -23, -9, 7.18)
	# The dry recess is on the opposite side of a solid wall from the exit.
	Cradle.new().build(self, Vector3(-9, 0, -10))
	_lantern(Vector3(-9, 3.6, -9.48))
	_ogee(Vector3(-9, 2.72, -14), 3.0, 0)
	_lantern(Vector3(-11.58, 2.75, -20))
	_lantern(Vector3(-6.42, 2.75, -20))
	Stone.new().build(self, Vector3(0, 8, -9))
	# A matching cylinder stops boosted players from landing inside the stone.
	var solid := CylinderShape3D.new()
	solid.radius = 11.3
	solid.height = 14.0
	_collision(Vector3(0, 15, -9), solid)
	for band in [[6.74, 0.53, PEACOCK], [7.13, 0.16, GILT], [7.75, 0.25, BRASS]]:
		for side in [-1, 1]:
			_slat(Vector3(0, band[0], -9 + side * 14.06), Vector3(28.28, band[1], 0.18), band[2])
			_slat(Vector3(side * 14.06, band[0], -9), Vector3(0.18, band[1], 28.28), band[2])
	for side in [-1, 1]:
		_fluted_pier(Vector3(12.97 * side, 0, 5.37), 7.92)
		_lantern(Vector3(8.0 * side, 3.48, 5.4))
		_fluted_pier(Vector3(4.52 * side, 0, -9.1), 6.9)
		_lantern(Vector3(3.95 * side, 3.06, -8.91))
	$ExitGate.position = Vector3(0, 0, -8)
	_rock_block(-5, 5, -8, -6, 4.18, CHALK, 3)
	for x in [-3.2, 3.2]:
		_block(Vector3(x, 1.5, -7), Vector3(3.6, 3, 2), PEACOCK, true)
