@tool
extends "res://levels/shaft_timbers.gd"
## Four working heights around the winding engine. No solo objectives in this shell.
const Wheel := preload("res://levels/winding_wheel.gd")


func _ready() -> void:
	_stonework()
	_rock()
	Wheel.new().build(self)
	_headwalk()
	_split()
	_cut()
	_keyhouse()
	_switchyard()
	_stores()
	_batch(BoxMesh.new(), _trim)
	_batch(_drum(0.5), _bands)


func _rock() -> void:
	$ExitGate.position = Vector3(32, 0, 48)
	_lower_floor(Rect2(-48, -48, 96, 96), [
			Vector2(-19, 4), Vector2(-11, 4), Vector2(2, 4), Vector2(2, 16),
			Vector2(19, 16), Vector2(27, 16)],
			Rect2(-5, 2, 14, 16), Gallery.Style.MINE)
	_block(Vector3(0, 20, -49), Vector3(100, 40, 2), CHALK, true)
	for side in [-1, 1]:
		_block(Vector3(side * 49, 20, 0), Vector3(2, 40, 96), SHALE, true)
	_block(Vector3(0, 21.5, 49), Vector3(100, 37, 2), SHALE, true)
	_block(Vector3(-8.7, 1.5, 49), Vector3(78.6, 3, 2), SHALE, true)
	_block(Vector3(40.7, 1.5, 49), Vector3(14.6, 3, 2), SHALE, true)
	_block(Vector3(32, -0.25, 48.8), Vector3(3.6, 0.5, 1.6), FLOOR, true)
	_block(Vector3(32, 1.5, 49.7), Vector3(3.6, 3, 0.2), SHALE, true)
	preload("res://levels/chalk_rim.gd").new().build(self)
	# The western bedrock narrows the floor below the exposed passage.
	_block(Vector3(-42, 10, 0), Vector3(12, 20, 96), SHALE, true)
	_block(Vector3(-33, 2.64, -3), Vector3(6, 5.28, 42), CHALK, true)
	_block(Vector3(-33, 5.8, 33), Vector3(6, 11.6, 30), SHALE, true)
	_block(Vector3(-39, 12, -16), Vector3(6, 24, 24), CHALK, true)
	_block(Vector3(39.5, 2.64, -8), Vector3(17, 5.28, 44), SHALE, true)
	_block(Vector3(39.5, 8.25, 7), Vector3(17, 5.94, 14), CHALK, true)
	_block(Vector3(39.5, 4.5, 16), Vector3(17, 9, 4), SHALE, true)
	_block(Vector3(44, 4.35, 27), Vector3(8, 8.7, 18), CHALK, true)
	# Under the north deck only the pump gallery remains hollow.
	for x in [-22.5, 28.5]:
		_block(Vector3(x, 2.65, -39), Vector3(27 if x < 0 else 39, 5.3, 18), SHALE, true)
		for z in [-42, -30.6]:
			_prop(Vector3(signf(x) * 8.55, 0, z), 5.24)
	_pump_drain()
	_lantern(Vector3(0, 4.5, -40))
	# Blind crosscut with a pair of wellheads under the key gallery.
	for x in [-5, 5]:
		for y in [0.18, 1.25, 3.8, 5.1]:
			_ring(Vector3(x, y, -37), 1.75, 0.28, BRASS)
		_ring(Vector3(x, 2.5, -37), 1.55, 5.0, PATINA)
	_crate(&"PumpCase", Vector3(2, 0, -38), 1.55)


# Inspection opening behind the wellheads, with standing room beyond the sill.
func _pump_drain() -> void:
	for side in [-1, 1]:
		_block(Vector3(side * 5.1, 2.63, -45.5), Vector3(7.8, 5.26, 5), CHALK, true)
		_slat(Vector3(side * 1.38, 0.58, -42.92), Vector3(0.35, 1.16, 0.3), PINE)
		for y in [0.19, 0.94]:
			_slat(Vector3(side * 1.38, y, -42.91), Vector3(0.4, 0.16, 0.38), BRASS)
		_slat(Vector3(side * 0.82, 0.018, -44.75), Vector3(0.08, 0.036, 5.8), BRASS)
	_block(Vector3(0, 3.22, -44), Vector3(2.4, 4.08, 2), CHALK, true)
	_block(Vector3(0, 4.03, -46.5), Vector3(2.4, 2.46, 3), CHALK, true)
	_slat(Vector3(0, 1.38, -42.92), Vector3(3.7, 0.4, 0.42), OIL)
	for i in range(-3, 4):
		_slat(Vector3(i * 0.48, 1.38, -42.69), Vector3(0.15, 0.42, 0.06), GILT, -0.5)
	_lantern(Vector3(0, 2.12, -47.48))


func _headwalk() -> void:
	_deck(-24, 22, 28, 48, 18, GREEN)
	_block(Vector3(-8, 22.4, 32.5), Vector3(12.5, 8.8, 3), CHALK, true)
	_face_lamps(-8, 18, 34, 0, GREEN)
	_shoring(Vector3(-8, 18, 31), 6.25, 8.8, GREEN)
	for x in [-23, -14, -2, 10, 21]:
		for z in [29, 47]:
			_prop(Vector3(x, 0, z), 17.25)
	_guardrail(Vector3(-23.8, 18, 28), Vector3(-23.8, 18, 48), GREEN)
	_guardrail(Vector3(-16.9, 18, 28.2), Vector3(10.8, 18, 28.2), GREEN)
	_guardrail(Vector3(19.2, 18, 28.2), Vector3(21.8, 18, 28.2), GREEN)
	_guardrail(Vector3(21.8, 18, 28.2), Vector3(21.8, 18, 48), GREEN)
	_ore(8, 18, 32, RUST)
	_crate(&"Gantry", Vector3(5, 18, 45), 1.42)
	_steps(Vector3(15, 12, 14), Vector3.BACK, GREEN)
	# Connect the upper deck to its uprights with diagonal knee braces.
	for x in [-23, -14, -2, 10, 21]:
		var shoulder := Vector3(x, 17.4, 29)
		for side in [-1, 1]:
			if absf(x + 3.0 * side) < 22:
				_beam(shoulder - Vector3.UP * 3.4, shoulder + EAST * side * 3.1, 0.42, 0.45, OIL)
		_beam(shoulder - Vector3.UP * 3.4, shoulder + Vector3.BACK * 3.1, 0.42, 0.45, OIL)
	# Narrow inspection brace, with a timber pocket at its far end.
	_deck(-21, -17, -10, 28, 18, GILT)
	_deck(-24, -12, -20, -10, 18, GILT)
	for x in [-20.9, -17.1]:
		_guardrail(Vector3(x, 18, -10), Vector3(x, 18, 28), GILT)
	for z in [-19, -10.7, 0, 18]:
		_prop(Vector3(-20.45, 0, z), 17.3)
		_beam(Vector3(-20.45, 14, z), Vector3(-17.4, 17.4, z), 0.47, 0.43, OIL)
	for x in [-23.8, -12.2]:
		_guardrail(Vector3(x, 18, -19.8), Vector3(x, 18, -10.3), GILT)
	_guardrail(Vector3(-23.8, 18, -19.8), Vector3(-12.2, 18, -19.8), GILT)
	_gantry(-18, -18.8, 18, 5, GILT)
	_lantern(Vector3(-18, 22.65, -18.8))


func _split() -> void:
	_deck(10, 36, -8, 14, 12, GREEN)
	_deck(36, 48, 0, 14, 12, RUST)
	for x in [11, 23, 29.8]:
		for z in [-7, 13.3]:
			_prop(Vector3(x, 0, z), 11.28)
	_block(Vector3(17, 16.3, -7.55), Vector3(13.5, 8.6, 1.1), CHALK, true)
	_face_lamps(17, 12, -7, 0, GREEN)
	_shoring(Vector3(17, 12, -8.1), 6.75, 8.6, GREEN)
	_guardrail(Vector3(10.15, 12, -7.7), Vector3(10.15, 12, 4.8), GREEN)
	_guardrail(Vector3(19.3, 12, 13.8), Vector3(48, 12, 13.8), RUST)
	_guardrail(Vector3(24, 12, -7.7), Vector3(35.85, 12, -7.7), GREEN)
	_guardrail(Vector3(35.85, 12, -7.7), Vector3(35.85, 12, 0), RUST)
	_ore(29, 12, 1, RUST)
	_crate(&"Trestle", Vector3(34, 12, 11), 1.48)
	_steps(Vector3(-4, 6, 9), EAST, GREEN)
	_deck(-36, -4, 5, 20, 6, GREEN)
	_deck(-36, -22, -30, 5, 6, GREEN)
	_guardrail(Vector3(-22.2, 6, -29.9), Vector3(-22.2, 6, 5), GREEN)
	_guardrail(Vector3(-22.2, 6, 5.2), Vector3(-4.3, 6, 5.2), GREEN)
	_guardrail(Vector3(-35.8, 6, 19.8), Vector3(-20.3, 6, 19.8), GREEN)
	_guardrail(Vector3(-11.7, 6, 19.8), Vector3(-4.3, 6, 19.8), GREEN)
	for z in [-24, -2, 6, 19]:
		_prop(Vector3(-23, 0, z), 5.26)
	_face_lamps(-36, 6, -16, PI / 2, GREEN)
	_ore(-25, 6, -8, GREEN)
	_crate(&"Slate", Vector3(-33, 6, -4), 1.62)
	_steps(Vector3(-16, 0, 34), NORTH, GREEN)


func _cut() -> void:
	_steps(Vector3(42, 6, -14), Vector3.BACK, RUST)
	_deck(36, 48, -30, -14, 6, RUST)
	_block(Vector3(33.5, 9.5, -22), Vector3(5, 9, 16), SHALE, true)
	_block(Vector3(36.8, 10.15, -7), Vector3(2.4, 10, 14), CHALK, true)
	_block(Vector3(42, 13.15, -22), Vector3(12, 1.85, 16), SHALE, true)
	for z in [-29, -22, -15]:
		_gantry(42, z, 6, 5.3, RUST)
		_lantern(Vector3(42, 10.72, z))
	# Riveted ribs above the ore tram, flush lanes beneath the charging guards.
	_rails(Vector3(42, 6, -14), Vector3(42, 6, -37))
	for x in [36.2, 47.8]:
		_slat(Vector3(x, 7.26, -22), Vector3(0.31, 0.4, 16), RUST)
		_slat(Vector3(x, 7.51, -22), Vector3(0.36, 0.08, 16), BRASS)
	_block(Vector3(42, 10.45, -47), Vector3(12, 8.9, 2), CHALK, true)
	_face_lamps(42, 6, -46, 0, RUST)
	_ore(36, 6, -33, RUST)


func _keyhouse() -> void:
	_deck(-36, 48, -48, -30, 6, GILT)
	_face_lamps(0, 6, -48, 0, GILT)
	# Three gold pendants identify the key from either approach.
	for i in [-1, 0, 1]:
		var x: float = i * 2.7
		var h := 15.15 - 1.28 * absf(i)
		_slat(Vector3(x, (18.2 + h) / 2, -39), Vector3(0.095, 18.2 - h, 0.095), OIL)
		_ring(Vector3(x, h, -39), 1.64, 2.48, GILT)
		for side in [-1, 1]:
			_ring(Vector3(x, h + side * 1.05, -39), 2.04, 0.32, OIL)
			_ring(Vector3(x, h + side * 1.26, -39), 1.8, 0.14, GILT)
		_ring(Vector3(x, h, -39), 1.7, 1.52, Color("ffe391"))
		_lantern(Vector3(x, h - 1.6, -39))
	_slat(Vector3(0, 18.25, -39), Vector3(17, 0.6, 1.1), OIL)
	for x in [-7.3, 7.3]:
		_prop(Vector3(x, 6, -39), 12.4)
		_beam(Vector3(x, 14, -39), Vector3(x * 0.45, 18.2, -39), 0.44, 0.6, BRASS)
		_ore(x * 2.8, 6, -34, GREEN if x < 0 else RUST)
	# Leave drop-offs at the ends. Both ground flights come back to this gallery.
	for x in [0, 24]:
		_steps(Vector3(x, 0, -16), NORTH, GILT)
	_guardrail(Vector3(-22, 6, -30.2), Vector3(-4.3, 6, -30.2), GILT)
	_guardrail(Vector3(4.3, 6, -30.2), Vector3(19.7, 6, -30.2), GILT)
	_crate(&"Ore", Vector3(-14, 6, -44), 1.55)
	_crate(&"Ledger", Vector3(18, 6, -44), 1.3)


func _switchyard() -> void:
	# Siding rails wrap the winding engine and finish at the lower gate.
	var trail := [Vector3(0, 0, -15), Vector3(0, 0, -11), Vector3(14, 0, -11),
			Vector3(19, 0, -6), Vector3(19, 0, 19), Vector3(32, 0, 32), Vector3(32, 0, 47.6)]
	for i in trail.size() - 1:
		_rails(trail[i], trail[i + 1])
	_rails(Vector3(-16, 0, -11), Vector3(0, 0, -11))
	_rails(Vector3(-16, 0, -11), Vector3(-16, 0, 11))
	_rails(Vector3(-26, 0, 21), Vector3(-16, 0, 11))
	_rails(Vector3(-26, 0, 21), Vector3(-26, 0, 36))
	_rails(Vector3(-26, 0, 36), Vector3(32, 0, 36))
	_face_lamps(31, 0, 8, -PI / 2, RUST)
	_face_lamps(-30, 0, 29, PI / 2, GREEN)
	for pos in [Vector2(12, 1), Vector2(25, -7), Vector2(10, 23), Vector2(34, 22),
			Vector2(25, 41), Vector2(-24, -4), Vector2(-9, 18), Vector2(-8, -21)]:
		_ore(pos.x, 0, pos.y, PATINA)
	_gantry(32, 46.6, 0, 4.2, RUST)
	_lantern(Vector3(29, 3.8, 46.5))
	_lantern(Vector3(35, 3.8, 46.5))
	_crate(&"Shale", Vector3(15, 0, 6), 1.46)
	_crate(&"Stop", Vector3(37.8, 0, 26), 1.66)
	_crate(&"Lime", Vector3(6, 0, -23), 1.5)


func _stores() -> void:
	# A dogleg into the store under the entrance. Leave a route beside the boxes.
	_block(Vector3(-8, 2.9, 38), Vector3(13, 5.8, 1), SHALE, true)
	_block(Vector3(-14.6, 2.9, 43), Vector3(1, 5.8, 10), CHALK, true)
	_block(Vector3(-1.5, 2.9, 46), Vector3(1, 5.8, 4), SHALE, true)
	_block(Vector3(-8, 6, 43), Vector3(14, 0.6, 10), OIL, true)
	_lantern(Vector3(-9, 4.75, 42))
	_crate(&"Bale", Vector3(-1.75, 0, 39.65), 1.8)
	_crate(&"Barrow", Vector3(1, 0, 44.7), 1.42)
	_block(Vector3(2, 5.5, 24), Vector3(9, 11, 8), CHALK, true)
	_block(Vector3(-22, 4, -21), Vector3(3.2, 8, 4.2), SHALE, true)
	_gantry(12, 38, 0, 5.9, GREEN)
	_lantern(Vector3(12, 4.7, 38))
