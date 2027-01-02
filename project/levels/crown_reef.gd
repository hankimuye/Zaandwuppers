@tool
extends "res://levels/breakwater_stone.gd"
## Two limestone ridges around a tidal channel. On the way down, the high
## crossing leads to the raised causeway or back into the opposite ridge.
const Causeway := preload("res://levels/reef_causeway.gd")
const Crown := preload("res://levels/reef_crown.gd")
const Gardens := preload("res://levels/reef_gardens.gd")
var _garden := Gardens.new()


func _ready() -> void:
	_paving()
	_materials[FLOOR].set_shader_parameter("tint", Color("d2c19f"))
	_materials[SAND].set_shader_parameter("tint", Color("cda577"))
	for paint in [SAND, FLOOR, BRICK]:
		_materials[paint].set_shader_parameter("court_half_extent", Vector2(52, 64))
	_sea()
	add_child(_garden)
	_shore()
	_terraces()
	_narrows()
	_crossing()
	_summit()
	_crypt()
	_reef()
	_garden.finish()
	_side_exit(Vector3(48.25, 0, 60), PI/2, POOL)
	_strip(Vector3(31, 0, 49), Vector3(46, 0, 49), POOL)
	_lantern(Vector3(48.4, 3.5, 56.9))
	_batch(BoxMesh.new(), _trim)
	_batch(_drum(0.5), _bands)


func _beacon(top: Vector3, radius: float) -> void:
	# Leave the foundation of the crown clear of the inner lighthouse pair.
	if top.z < -58:
		top.z -= 13
	super(top, radius)


func _ridge(x1: int, x2: int, z1: int, z2: int, top := 0) -> void:
	_rock_block(x1, x2, z1, z2, top + 2.0, FLOOR if not top else SAND, -2)


func _reef() -> void:
	for s in [-1, 1]:
		for i in 8:
			var size: float = 6.0 + 1.4 * ((i * 3 + s + 2) % 4)
			var at := Vector3((57 + 0.62 * (size - 6))*s, -1.6, 54 - i*16)
			_garden.add_cluster(at, size, i + 19*s, s*-0.92)
		_garden.add_cluster(Vector3(12*s, -1.6, 27), 8.5, 37 + s, s*-0.45)
		_garden.add_cluster(Vector3(42*s, 4, 60), 5.3, 73 + s)
		_garden.add_cluster(Vector3(29*s, 17, -48), 5.6, 82 + s)
	_garden.add_cluster(Vector3(-20, 10, 14), 3.8, 92)
	_garden.add_cluster(Vector3(47, 5, 31), 5.6, 93)
	_garden.add_cluster(Vector3(11, 9.5, -12), 5.2, 94)


func _shore() -> void:
	_lower_floor(Rect2(-52, 36, 104, 28), [
			Vector2(-41, 46), Vector2(-33, 46), Vector2(-10, 46), Vector2(-10, 55),
			Vector2(10, 55), Vector2(10, 52), Vector2(31, 52), Vector2(39, 52)],
			Rect2(-10, 47, 20, 14), Gallery.Style.REEF, 2, _sea_surface)
	_ridge(-52, -18, 22, 36)
	_ridge(18, 52, 16, 36)
	_ridge(-18, 18, -35, 16)
	$ExitGate.position = Vector3(0, 0, 64)
	_ridge(-2, 2, 64, 66)
	_rock_block(-2, 2, 66, 67, 5, SLATE)
	_rock_block(-9, 9, 64, 65, 6, SAND, 3)
	_arch(Vector3(0, 3.2, 64), 2.46, 0.74)
	_jump_limit(_limits, Vector3(0, 19, 64.5), Vector3(18, 32, 1))
	for s in [-1, 1]:
		_block(Vector3(5.2*s, 1.5, 64.5), Vector3(7.6, 3, 1), BRICK, true)
		_block(Vector3(1.7*s, 1.5, 65.5), Vector3(0.6, 3, 1), OIL, true)
		_banner(Vector3(5.6*s, 8.9, 63.8), 2.68, GILT, -1)
		_lantern(Vector3(2.6*s, 2.6, 63.6))
		_rim(Vector3(9*s, 0, 64), Vector3(52*s, 0, 64))
		_rim(Vector3(52*s, 0, 64), Vector3(52*s, 0, 22 if s < 0 else -16))
		_rim(Vector3(18*s, 0, 36), Vector3(18*s, 0, 16))
		for z in [36, 16]:
			_rim(Vector3(6*s, 0, z), Vector3(18*s, 0, z))
		_wall(42*s, 60, 8, 8, 4, POOL)
		_buttress(18*s, 0, 60, 8, 8, 7, REEF)
		_strip(Vector3(7*s, 0, 49), Vector3(31*s, 0, 49), REEF if s < 0 else POOL)
		_portal(Vector3(31*s, 0, 40), 5.6, REEF if s < 0 else POOL)
	_rose(Vector3(0, 0, 49), 7.5, GILT)
	_crate(&"Bow", Vector3(-9, 0, 54), 1.54)
	_crate(&"Stern", Vector3(9, 0, 54), 1.54)
	_crate(&"Quay", Vector3(-40, 0, 42), 1.67)
	_crate(&"Jetty", Vector3(49, 0, 51), 1.56)
	var bridge := Causeway.new()
	bridge.name = "Causeway"
	bridge.position.z = 26
	add_child(bridge)
	$ExitGate.unlocked_tick.connect(bridge.advance)


func _terraces() -> void:
	_ridge(-52, -18, -6, 22, 6)
	_ridge(-52, -18, -35, -6, 12)
	_steps(Vector3(-31, 0, 36), NORTH, REEF)
	_steps(Vector3(-43, 6, 8), NORTH, REEF)
	_rim(Vector3(-52, 6, 22), Vector3(-52, 6, -6))
	_rim(Vector3(-52, 12, -6), Vector3(-52, 12, -35))
	_rim(Vector3(-18, 6, 22), Vector3(-18, 6, 16))
	_guardrail(Vector3(-18, 6, 16), Vector3(-18, 6, 2), REEF)
	_guardrail(Vector3(-18, 12, -6), Vector3(-18, 12, -35), REEF)
	for x in [-31, -43]:
		var z := 22 if x == -31 else -6
		var y := 6 if x == -31 else 12
		_guardrail(Vector3(-52, y, z), Vector3(x-4, y, z), REEF)
		_guardrail(Vector3(x+4, y, z), Vector3(-18, y, z), REEF)
		_strip(Vector3(x, y, z), Vector3(x, y, z-9), REEF)
		_banner(Vector3(x-6, y-0.44, z+0.12), 2.24, REEF)
		_banner(Vector3(x+6, y-0.44, z+0.12), 2.24, REEF)
	_wall(-20, 14, 4, 6, 4, REEF, 6)
	_wall(-51, 14, 2, 14, 8, REEF, 6)
	_buttress(-33, 6, 0, 8, 10, 7, REEF)
	_rose(Vector3(-31, 6, 14), 6, REEF)
	_rose(Vector3(-43, 12, -14), 5, REEF)
	_buttress(-34, 12, -23, 8, 12, 8, REEF)
	_wall(-20, -14, 4, 10, 5, REEF, 12)
	_portal(Vector3(-43, 12, -34), 5.8, REEF)
	_strip(Vector3(-43, 12, -17), Vector3(-43, 12, -39), REEF)
	_crate(&"Tail", Vector3(-48, 0, 29), 1.52)
	_crate(&"Fern", Vector3(-23, 6, 20), 1.68)
	_crate(&"Spur", Vector3(-47, 6, 4), 1.57)
	_crate(&"Dune", Vector3(-26, 12, -17), 1.63)
	_crate(&"Spine", Vector3(-49, 12, -30), 1.61)


func _narrows() -> void:
	_ridge(18, 52, -16, 16)
	_ridge(18, 52, -35, -16, 6)
	_ridge(18, 25, -16, -12, 6)
	_steps(Vector3(36, 0, -2), NORTH, POOL)
	_steps(Vector3(28, 6, -21), NORTH, POOL)
	_rim(Vector3(52, 6, -16), Vector3(52, 6, -35))
	_guardrail(Vector3(25, 6, -16), Vector3(32, 6, -16), POOL)
	_guardrail(Vector3(40, 6, -16), Vector3(52, 6, -16), POOL)
	_guardrail(Vector3(18, 6, -12), Vector3(25, 6, -12), POOL)
	_guardrail(Vector3(25, 6, -12), Vector3(25, 6, -16), POOL)
	_guardrail(Vector3(18, 6, -21), Vector3(18, 6, -35), POOL)
	_wall(47, 31, 10, 10, 5, POOL)
	_buttress(21, 0, 27, 6, 16, 9, POOL)
	_buttress(29, 0, 16, 10, 6, 10, POOL)
	_buttress(46, 0, 11, 12, 6, 9, POOL)
	_wall(51, 0, 2, 14, 8, POOL)
	_buttress(24, 0, 0, 8, 12, 7, POOL)
	# Ribbed cover between the two charges. Both end bays offer sidestep room.
	for z in [32, 23, 10, 2]:
		var x := 31 if z > 23 else 36
		_portal(Vector3(x, 0, z), 5.3, POOL)
	_strip(Vector3(31, 0, 40), Vector3(31, 0, 24), POOL)
	_strip(Vector3(36, 0, 23), Vector3(36, 0, -2), POOL)
	_strip(Vector3(36, 6, -16), Vector3(36, 6, -23), POOL)
	_buttress(41, 6, -31, 8, 8, 8, POOL)
	_rose(Vector3(28, 6, -18), 4.5, POOL)
	_crate(&"Spout", Vector3(20, 0, 17), 1.55)
	_crate(&"Lime", Vector3(48, 0, 19), 1.63)
	_crate(&"Shell", Vector3(46, 0, -12), 1.52)
	_crate(&"Eddy", Vector3(49, 6, -28), 1.56)


func _crossing() -> void:
	_rock_block(-18, 18, -17, 2, 0.94, FLOOR, 5.06)
	_rock_block(-18, -15, -21, -17, 0.94, FLOOR, 5.06)
	_rock_block(-7, 18, -21, -17, 0.94, FLOOR, 5.06)
	for x in [-15, -7]:
		_guardrail(Vector3(x, 6, -21), Vector3(x, 6, -17), GILT)
	_steps(Vector3(0, 0, 16), NORTH, GILT)
	_steps(Vector3(0, 6, -21), NORTH, GILT)
	_steps(Vector3(-11, 0, -31), Vector3.BACK, POOL)
	for s in [-1, 1]:
		_guardrail(Vector3(4*s, 6, 2), Vector3(18*s, 6, 2), GILT)
		_strip(Vector3(0, 6, -10), Vector3(16*s, 6, -10), GILT)
		_prop(Vector3(13*s, 0, -14), 5.06)
		_prop(Vector3(8*s, 0, -3), 5.06)
		_banner(Vector3(9*s, 5.98, 2.2), 3, GILT)
	_guardrail(Vector3(-18, 6, -21), Vector3(-15, 6, -21), GILT)
	_guardrail(Vector3(-7, 6, -21), Vector3(-4, 6, -21), GILT)
	_guardrail(Vector3(4, 6, -21), Vector3(18, 6, -21), GILT)
	_guardrail(Vector3(18, 6, -12), Vector3(18, 6, 2), GILT)
	_strip(Vector3(0, 6, -21), Vector3(0, 6, 2), GILT)
	_wall(11, -12, 7, 7, 3.5, POOL, 6)
	_rose(Vector3(0, 6, -10), 6, GILT)
	_rose(Vector3(0, 0, -8), 5, POOL)
	_buttress(-13, 0, 6, 6, 6, 7, POOL)
	_buttress(10, 0, -29, 6, 8, 8, REEF)
	_crate(&"Low", Vector3(8, 0, -12), 1.56)
	_crate(&"Shoal", Vector3(-15, 0, -6), 1.6)
	_crate(&"Upper", Vector3(-14, 6, -14), 1.61)


func _summit() -> void:
	_ridge(-52, -12, -64, -35, 12)
	_ridge(14, 52, -64, -35, 12)
	_ridge(-12, 14, -64, -35, 6)
	_rock_block(-12, 14, -55, -35, 1, SAND, 11)
	_rock_block(-12, 0, -64, -55, 1, SAND, 11)
	_rock_block(0, 14, -64, -63, 1, SAND, 11)
	_rim(Vector3(-52, 12, -64), Vector3(52, 12, -64))
	for s in [-1, 1]:
		_rim(Vector3(52*s, 12, -35), Vector3(52*s, 12, -64))
		_wall(29*s, -48, 8, 8, 5, POOL, 12)
		_portal(Vector3(34*s, 12, -40), 4.7, REEF if s < 0 else POOL, PI/2)
		_buttress(46*s, 12, -58, 8, 10, 8, REEF)
		_strip(Vector3(31*s, 12, -40), Vector3(7*s, 12, -40), GILT)
		_crate(&"HighWest" if s < 0 else &"HighEast", Vector3(38*s, 12, -54), 1.67)
		var pier := BoxShape3D.new()
		pier.size = Vector3(5, 14, 6)
		_collision(Vector3(s*13, 19, -48), pier)
	_guardrail(Vector3(-18, 12, -35), Vector3(-4, 12, -35), GILT)
	_guardrail(Vector3(4, 12, -35), Vector3(24, 12, -35), GILT)
	_guardrail(Vector3(32, 12, -35), Vector3(52, 12, -35), GILT)
	_strip(Vector3(0, 12, -35), Vector3(0, 12, -49), GILT)
	_rose(Vector3(0, 12, -48), 8.4, GILT)
	var arch := Crown.new()
	arch.name = "Crown"
	arch.position = Vector3(0, 12, -48)
	add_child(arch)
	$ExitGate.unlocked_tick.connect(arch.advance)


func _crypt() -> void:
	# The cut behind the crown turns back under the key and faces the lagoon.
	_steps(Vector3(0, 6, -59), EAST, POOL)
	_guardrail(Vector3(0, 12, -55), Vector3(14, 12, -55), POOL)
	_guardrail(Vector3(0, 12, -63), Vector3(14, 12, -63), POOL)
	_guardrail(Vector3(0, 12, -55), Vector3(0, 12, -63), POOL)
	_rock_block(-12, 14, -64, -63, 5, BRICK, 6)
	_rock_block(0, 14, -55, -35, 5, BRICK, 6)
	_guardrail(Vector3(-12, 6, -35), Vector3(0, 6, -35), GILT)
	for z in [-54, -46, -38]:
		for x in [-11, -1]:
			_prop(Vector3(x, 6, z), 5.0)
			_lantern(Vector3(x, 9.2, z+0.64))
	_rose(Vector3(-6, 6, -43), 4.1, GILT)
	_crate(&"Coffer", Vector3(-9, 6, -39), 1.5)
