@tool
extends "res://levels/shaft_timbers.gd"
## The ramps climb to a common drive gallery. A short spillway drops between
## the drums and delivers the player back to the outbound tracks.
const Drums := preload("res://levels/rattle_drums.gd")
const Broken := preload("res://levels/split_drum.gd")
const Rim := preload("res://levels/chalk_rim.gd")


func _ready() -> void:
	_stonework()
	_materials[FLOOR].set_shader_parameter("tint", Color("bb9877"))
	_pit()
	Drums.new().build(self)
	Broken.new().build(self)
	_feed()
	_west()
	_east()
	_drive()
	_spillway()
	_lowers()
	_side_exit(Vector3(-9, 0, -35.75), 0, PATINA)
	_rails(Vector3(-9, 0, -31), Vector3(-9, 0, -35.45))
	for x in [-11.15, -6.85]:
		_lantern(Vector3(x, 2.14, -35.23))
	_batch(BoxMesh.new(), _trim)
	_batch(_drum(0.5), _bands)


func _pit() -> void:
	$ExitGate.position = Vector3(-26, 0, 48)
	_lower_floor(Rect2(-48, -48, 96, 96), [
			Vector2(40, 37), Vector2(40, 29), Vector2(40, 7), Vector2(28, 7),
			Vector2(28, -15), Vector2(28, -23)],
			Rect2(24, 0, 20, 14), Gallery.Style.MINE)
	for side in [-1, 1]:
		_block(Vector3(side * 49, 20, 0), Vector3(2, 40, 96), SHALE, true)
	_block(Vector3(0, 20, -49), Vector3(100, 40, 2), CHALK, true)
	_block(Vector3(0, 21.5, 49), Vector3(100, 37, 2), SHALE, true)
	_block(Vector3(-37.7, 1.5, 49), Vector3(20.6, 3, 2), SHALE, true)
	_block(Vector3(11.7, 1.5, 49), Vector3(72.6, 3, 2), SHALE, true)
	_block(Vector3(-26, -0.25, 48.8), Vector3(3.6, 0.5, 1.6), FLOOR, true)
	_block(Vector3(-26, 1.5, 49.7), Vector3(3.6, 3, 0.2), SHALE, true)
	Rim.new().build(self)
	# A pair of high crane beams cut across the skylight.
	for z in [-17, 18]:
		for y in [23.0, 26.4]:
			_slat(Vector3(0, y, z), Vector3(96, 0.61, 1.15), OIL)
			_slat(Vector3(0, y + 0.29, z), Vector3(96, 0.17, 1.32), RUST)
		for x in range(-48, 48, 6):
			var at := Vector3(x, 23, z)
			_beam(at, at + Vector3(3, 3.4, 0), 0.42, 0.55, OAK)
			_beam(at + Vector3(3, 3.4, 0), at + EAST * 6, 0.42, 0.55, OAK)
			_slat(at, Vector3(0.91, 0.94, 1.42), BRASS)
		for side in [-1, 1]:
			_prop(Vector3(side * 46.9, 0, z), 23)


func _feed() -> void:
	# The intake apron is clear on both sides of the first charge.
	_rails(Vector3(-31, 0, 26), Vector3(14, 0, 26))
	_rails(Vector3(14, 0, 26), Vector3(17, 0, 29))
	_gantry(-31, 22.6, 0, 4.65, RUST)
	_gantry(-26, 46.6, 0, 4.4, GREEN)
	for x in [-29, -23]:
		_lantern(Vector3(x, 3.75, 46.55))
	_block(Vector3(-9, 3.7, 41), Vector3(2, 7.4, 14), CHALK, true)
	_block(Vector3(-27, 2.85, 33), Vector3(26, 5.7, 2), SHALE, true)
	_slat(Vector3(-27, 5.82, 33), Vector3(26.3, 0.37, 2.4), GREEN)
	# The loading bay leads to the boarded entrance.
	_rails(Vector3(0, 0, 25), Vector3(-11.5, 0, 33))
	_rails(Vector3(-11.5, 0, 33), Vector3(-11.5, 0, 40))
	_rails(Vector3(-11.5, 0, 40), Vector3(-26, 0, 40))
	_rails(Vector3(-26, 0, 40), Vector3(-26, 0, 47))
	_ore(-33, 0, 37, GREEN)
	_ore(12, 0, 39, RUST)
	_block(Vector3(32, 4.5, 44), Vector3(32, 9, 8), CHALK, true)
	_crate(&"Intake", Vector3(8, 0, 45), 1.4)
	_crate(&"Dispatch", Vector3(-18, 0, 45), 1.6)


func _west() -> void:
	_steps(Vector3(-31, 0, 22), NORTH, RUST)
	_deck(-48, -20, -12, 8, 6, RUST)
	_guardrail(Vector3(-20.2, 6, -12), Vector3(-20.2, 6, 8), RUST)
	_guardrail(Vector3(-47, 6, 7.8), Vector3(-35, 6, 7.8), RUST)
	_guardrail(Vector3(-27, 6, 7.8), Vector3(-20, 6, 7.8), RUST)
	_guardrail(Vector3(-34, 6, -11.8), Vector3(-20, 6, -11.8), RUST)
	_steps(Vector3(-38, 6, -12), NORTH, RUST)
	_face_lamps(-48, 6, -3, PI / 2, RUST)
	_ore(-23, 6, 4, RUST)
	_crate(&"Chaff", Vector3(-24, 6, -9), 1.5)
	for x in [-44, -21]:
		for z in [-11, 7]:
			_prop(Vector3(x, 0, z), 5.3)
	# Capped western rock encloses the back of the damaged drum.
	_block(Vector3(-43, 2.64, -3), Vector3(10, 5.28, 42), CHALK, true)
	_block(Vector3(-43, 4, 26), Vector3(10, 8, 12), SHALE, true)
	_ore(-20, 0, 20, RUST)


func _east() -> void:
	_steps(Vector3(18, 0, 29), EAST, GREEN)
	_deck(32, 48, -12, 38, 6, GREEN)
	_deck(18, 32, 4, 16, 6, GREEN)
	_steps(Vector3(22, 6, 4), NORTH, GREEN)
	_deck(18, 34, -26, -10, 12, GREEN)
	_guardrail(Vector3(32.2, 6, 33), Vector3(32.2, 6, 38), GREEN)
	_guardrail(Vector3(32.2, 6, 16), Vector3(32.2, 6, 25), GREEN)
	_guardrail(Vector3(32.2, 6, -12), Vector3(32.2, 6, 4), GREEN)
	_guardrail(Vector3(18.2, 6, 4), Vector3(18.2, 6, 16), GREEN)
	_guardrail(Vector3(18, 6, 15.8), Vector3(32, 6, 15.8), GREEN)
	_guardrail(Vector3(26, 6, 4.2), Vector3(32, 6, 4.2), GREEN)
	for x in [18.2, 33.8]:
		_guardrail(Vector3(x, 12, -26), Vector3(x, 12, -10), GREEN)
	_guardrail(Vector3(26, 12, -10.2), Vector3(34, 12, -10.2), GREEN)
	_face_lamps(48, 6, 13, -PI / 2, GREEN)
	_block(Vector3(40, 10, -13), Vector3(16, 8, 2), SHALE, true)
	_block(Vector3(41, 12.3, -3), Vector3(14, 1, 18), CHALK, true)
	for z in [5, -3, -11]:
		_gantry(40, z, 6, 6.1, GREEN)
		_lantern(Vector3(40, 10.65, z))
	_rails(Vector3(40, 6, 8), Vector3(40, 6, -11))
	_crate(&"Screen", Vector3(44, 6, -8), 1.45)
	_crate(&"Scoop", Vector3(36, 6, 35), 1.5)
	for x in [33, 46]:
		for z in [-11, 6, 22, 37]:
			_prop(Vector3(x, 0, z), 5.3)
	for x in [19, 33]:
		_prop(Vector3(x, 0, -23), 11.3)
		_prop(Vector3(x, 0, -15), 11.3)


func _drive() -> void:
	_deck(-48, 48, -48, -26, 12, GILT)
	_guardrail(Vector3(-34, 12, -26.2), Vector3(-4, 12, -26.2), GILT)
	_guardrail(Vector3(4, 12, -26.2), Vector3(18, 12, -26.2), GILT)
	_guardrail(Vector3(34, 12, -26.2), Vector3(48, 12, -26.2), GILT)
	_face_lamps(-25, 12, -48, 0, RUST)
	_face_lamps(16, 12, -48, 0, GREEN)
	_ore(-14, 12, -31, RUST)
	_ore(33, 12, -33, GREEN)
	_crate(&"Grit", Vector3(-38, 12, -43), 1.6)
	_crate(&"Coal", Vector3(22, 12, -43), 1.5)
	_gantry(0, -36, 12, 6, GILT)
	# A brass crown gear hangs above the key, visible from both climbs.
	var hub := Vector3(0, 22.1, -36)
	for i in 36:
		var yaw := TAU * i / 36.0
		var radial := Transform3D(Basis(Vector3.BACK, yaw), hub)
		for pair in [[4.65, 1.28, 0.75, INK], [4.59, 0.96, 0.89, GILT], [5.4, 0.42, 0.47, BRASS]]:
			var frame := radial.translated_local(Vector3.UP * pair[0])
			_trim.append([frame.scaled_local(Vector3(pair[2], pair[1], 1.34)), pair[3]])
		if i % 6 == 0:
			var spoke := radial.translated_local(Vector3.UP * 2.16)
			_trim.append([spoke.scaled_local(Vector3(0.42, 4.32, 0.53)), GILT])
	for pair in [[2.85, 1.56, PATINA], [2.4, 1.68, BRASS], [1.56, 1.8, LAMP]]:
		var center := Transform3D(Basis(EAST, PI / 2), hub)
		_bands.append([center.scaled_local(Vector3(pair[0], pair[1], pair[0])), pair[2]])
	for side in [-1, 1]:
		_lantern(Vector3(side * 3.6, 16.1, -36))
		_prop(Vector3(side * 6, 17.7, -36), 8.9)
	_slat(Vector3(0, 26.7, -36), Vector3(13, 0.55, 0.78), OIL)


func _spillway() -> void:
	_steps(Vector3(0, 6, -12), NORTH, GILT)
	_deck(-4, 4, -12, 12, 6, GILT)
	_rails(Vector3(0, 6, -12), Vector3(0, 6, 12))
	for side in [-1, 1]:
		var x: float = side * 3.85
		# A gap above the ore line lets a runner drop straight into the
		# undercroft. The main rail continues to the stepped descent.
		if side < 0:
			_guardrail(Vector3(x, 6, -12), Vector3(x, 6, -9), GILT)
			_guardrail(Vector3(x, 6, -5), Vector3(x, 6, 12), GILT)
			_rails(Vector3(-1, 6, -7), Vector3(-4, 6, -7))
		else:
			_guardrail(Vector3(x, 6, -12), Vector3(x, 6, 12), GILT)
		for z in [-11, 0, 11]:
			_prop(Vector3(x, 0, z), 5.3)
	# Three two-metre drops let a runner descend without a jump. The top
	# bridge stays beyond an ordinary jump from the intake.
	for i in 2:
		var h := 4.0 - 2 * i
		var z := 15 + 6 * i
		_block(Vector3(0, h / 2, z), Vector3(8, h, 6), OIL, true)
		_slat(Vector3(0, h - 0.04, z), Vector3(7.98, 0.1, 6), PINE)
		_slat(Vector3(0, h - 0.25, z + 2.99), Vector3(8.2, 0.42, 0.15), BRASS)
		_rails(Vector3(0, h, z - 3), Vector3(0, h, z + 3))
		for x in [-3.9, 3.9]:
			_slat(Vector3(x, h - 0.9, z + 3), Vector3(0.38, 2.25, 0.29), GREEN)


func _lowers() -> void:
	# The undercroft links the covered loading dock and the salvaged drum.
	for side in [-1, 1]:
		_block(Vector3(side * 35, 5.64, -37), Vector3(26, 11.28, 22), SHALE, true)
		_ore(side * 9, 0, -20, PATINA)
		_ore(side * 10, 0, 19, RUST)
		_prop(Vector3(side * 19, 0, -30), 11.3)
		_lantern(Vector3(side * 18, 4, -30))
	_block(Vector3(0, 5.6, -43), Vector3(44, 11.2, 10), CHALK, true)
	_block(Vector3(41, 3.7, -20), Vector3(14, 7.4, 12), SHALE, true)
	_block(Vector3(24, 2.63, 9), Vector3(8, 5.26, 8), SHALE, true)
	_block(Vector3(31, 2.5, 36), Vector3(13, 5, 5), CHALK, true)
	_rails(Vector3(-5, 0, -7), Vector3(-17, 0, -7))
	_rails(Vector3(-17, 0, -7), Vector3(-17, 0, -27))
	_rails(Vector3(-22, 0, -4), Vector3(-22, 0, -22))
	_rails(Vector3(-22, 0, -22), Vector3(-13, 0, -31))
	_rails(Vector3(-13, 0, -31), Vector3(13, 0, -31))
	_rails(Vector3(13, 0, -31), Vector3(23, 0, -21))
	_rails(Vector3(36, 0, -6), Vector3(36, 0, 29))
	_face_lamps(0, 0, -38, 0, GILT)
	_crate(&"Swarf", Vector3(43, 0, 0), 1.42)
	_crate(&"Tailings", Vector3(-16, 0, -33), 1.5)
	_crate(&"Splint", Vector3(-27, 0, 5), 1.5)
