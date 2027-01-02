@tool
extends "res://levels/breakwater_stone.gd"
## Two lines of casting beds surround the central return. The low arcade
## joins the spine on level ground. The higher east side needs a stair.
const Shutter := preload("res://levels/foundry_gate.gd")
const Bell := preload("res://levels/foundry_bell.gd")
const Furnaces := preload("res://levels/foundry_furnaces.gd")


func _ready() -> void:
	_paving()
	_materials[FLOOR].set_shader_parameter("tint", Color("c3ad93"))
	_materials[SAND].set_shader_parameter("tint", Color("d79f67"))
	for paint in [FLOOR, SAND, BRICK]:
		_materials[paint].set_shader_parameter("court_half_extent", Vector2(56, 64))
	_sea()
	_aprons()
	_home()
	_west()
	_east()
	_belfry()
	_spine()
	_side_exit(Vector3(16, 0, 44.25), 0, REEF)
	_strip(Vector3(16, 0, 46), Vector3(16, 0, 44.5), REEF)
	_batch(BoxMesh.new(), _trim)
	_batch(_drum(0.5), _bands)
	add_child(Furnaces.new())


func _floor_slab(x1: int, x2: int, z1: int, z2: int, top := 0) -> void:
	_rock_block(x1, x2, z1, z2, top + 2.0, FLOOR if not top else SAND, -2)


func _aprons() -> void:
	_lower_floor(Rect2(-56, 34, 112, 30), [
			Vector2(-49, 50), Vector2(-41, 50), Vector2(-21, 50), Vector2(-21, 44),
			Vector2(9, 44), Vector2(9, 56), Vector2(33, 56), Vector2(41, 56)],
			Rect2(-15, 37, 18, 14), Gallery.Style.REEF, 2, _sea_surface)
	_floor_slab(-56, 56, -64, -34)
	_floor_slab(-56, -28, -34, 34)
	_floor_slab(28, 56, -34, 34, 6)
	_floor_slab(-9, 9, -34, 34)
	_floor_slab(-28, -9, -2, 10)
	_floor_slab(9, 14, -14, -6)
	_steps(Vector3(14, 0, -10), EAST, REEF)
	_rim(Vector3(-56, 0, -64), Vector3(56, 0, -64))
	_rim(Vector3(-56, 0, -64), Vector3(-56, 0, 64))
	_rim(Vector3(56, 6, -34), Vector3(56, 6, 34))
	for s in [-1, 1]:
		_rim(Vector3(56, 0, 34*s), Vector3(56, 0, 64*s))
		_rim(Vector3(10*s, 0, 64), Vector3(56*s, 0, 64))
		_rim(Vector3(9*s, 0, -34), Vector3(28*s, 0, -34))
		_rim(Vector3(9*s, 0, 34), Vector3(28*s, 0, 34))
	# Closed curbs intercept the ground wave. High player limits keep
	# boosted jumps out of the molten channels while leaving shots clear.
	for x in [-28, -9]:
		_rim(Vector3(x, 0, -34), Vector3(x, 0, -2))
		_rim(Vector3(x, 0, 10), Vector3(x, 0, 34))
	for z in [-2, 10]:
		_rim(Vector3(-28, 0, z), Vector3(-9, 0, z))
	for x in [9, 28]:
		var y := 0 if x == 9 else 6
		_rim(Vector3(x, y, -34), Vector3(x, y, -14))
		_rim(Vector3(x, y, -6), Vector3(x, y, 34))
	for z in [-14, -6]:
		_rim(Vector3(9, 0, z), Vector3(14, 0, z))
		_jump_limit(_limits, Vector3(21, 16, z), Vector3(14, 32, 0.18))


func _home() -> void:
	$ExitGate.position = Vector3(0, 0, 64)
	_floor_slab(-2, 2, 64, 66)
	_rock_block(-2, 2, 66, 67, 5, TAR)
	_rock_block(-10, 10, 64, 65, 6, BRICK, 3)
	_arch(Vector3(0, 3.2, 64), 2.46, 0.74)
	_jump_limit(_limits, Vector3(0, 19, 64.5), Vector3(20, 30, 1))
	for s in [-1, 1]:
		_block(Vector3(5.7*s, 1.5, 64.5), Vector3(8.6, 3, 1), BRICK, true)
		_block(Vector3(1.7*s, 1.5, 65.5), Vector3(0.6, 3, 1), OIL, true)
		_banner(Vector3(5*s, 7.6, 63.84), 2.25, POOL, -1)
		_lantern(Vector3(2.6*s, 2.6, 63.6))
		_portal(Vector3(19*s, 0, 49), 5.5, POOL if s < 0 else REEF, PI/2)
		_buttress(16*s, 0, 38, 8, 8, 7, POOL if s < 0 else REEF)
		_wall(21*s, 60, 6, 8, 6, SLATE)
		_strip(Vector3(10*s, 0, 49), Vector3(34*s, 0, 49), POOL if s < 0 else REEF)
		_capstan(Vector3(11*s, 0, 59))
	_rose(Vector3(0, 0, 46), 7.1, GILT)
	_buttress(-39, 0, 57, 8, 8, 8, POOL)
	_buttress(33, 0, 39, 6, 10, 6, REEF)
	_wall(49, 56, 8, 5, 4, SLATE)
	_crate(&"Ore", Vector3(-9, 0, 52), 1.6)
	_crate(&"Fuel", Vector3(9, 0, 43), 1.59)
	_crate(&"Mould", Vector3(-44, 0, 55), 1.56)
	_crate(&"Sieve", Vector3(46, 0, 50), 1.6)


func _west() -> void:
	# Two ways through the west works. A covered aisle under the timber
	# gallery rejoins the open pit edge at the transverse bridge.
	_steps(Vector3(-47, 0, 33), NORTH, POOL)
	_steps(Vector3(-47, 0, -29), -NORTH, POOL)
	_deck(-55, -39, -15, 19, 6, POOL)
	for x in [-55, -39]:
		_guardrail(Vector3(x, 6, -15), Vector3(x, 6, 19), POOL)
		for z in [-13, -2, 10, 17]:
			_prop(Vector3(x, 0, z), 5.5)
	for z in [-15, 19]:
		_guardrail(Vector3(-55, 6, z), Vector3(-51, 6, z), POOL)
		_guardrail(Vector3(-43, 6, z), Vector3(-39, 6, z), POOL)
		_lantern(Vector3(-47, 4.6, z))
	_wall(-55, -29, 2, 12, 7, SLATE)
	_wall(-50, 7, 6, 4, 3, POOL, 6)
	_capstan(Vector3(-43, 6, -9))
	_buttress(-32, 0, 20, 8, 6, 7, POOL)
	_buttress(-33, 0, -17, 10, 6, 8, SLATE)
	_buttress(-47, 0, -44, 8, 12, 8, POOL)
	_wall(-37, -60, 8, 8, 5, SLATE)
	_portal(Vector3(-23, 0, 4), 4.7, POOL, PI/2)
	_strip(Vector3(-32, 0, 4), Vector3(-12, 0, 4), POOL)
	_strip(Vector3(-39, 0, 41), Vector3(-39, 0, 22), POOL)
	_strip(Vector3(-41, 0, -14), Vector3(-41, 0, -39), POOL)
	_rose(Vector3(-34, 0, 4), 4.6, POOL)
	_crate(&"Sand", Vector3(-30, 0, 25), 1.5)
	_crate(&"Quench", Vector3(-51, 6, 1), 1.63)
	_crate(&"Dust", Vector3(-51, 0, -8), 1.55)
	_crate(&"Ash", Vector3(-31, 0, -21.5), 1.49)


func _east() -> void:
	for s in [-1, 1]:
		_steps(Vector3(41, 0, 48*s), NORTH*s, REEF)
		_guardrail(Vector3(28, 6, 34*s), Vector3(37, 6, 34*s), REEF)
		_guardrail(Vector3(45, 6, 34*s), Vector3(56, 6, 34*s), REEF)
		_portal(Vector3(41, 6, 32*s), 5.35, REEF)
		_banner(Vector3(32, 5.5, 34.1*s), 2.2, REEF, s)
		_banner(Vector3(51, 5.5, 34.1*s), 2.2, REEF, s)
	_wall(55, 17, 2, 12, 8, REEF, 6)
	_buttress(34, 6, 15, 12, 6, 6, REEF)
	_buttress(49, 6, -1, 14, 8, 8, SLATE)
	_buttress(33, 6, -23, 10, 8, 8, REEF)
	_rose(Vector3(39, 6, -10), 6.1, REEF)
	_strip(Vector3(42, 6, 29), Vector3(42, 6, 14), REEF)
	_strip(Vector3(36, 6, 7), Vector3(36, 6, -6), REEF)
	_strip(Vector3(43, 6, -15), Vector3(43, 6, -30), REEF)
	_wall(49, -55, 10, 6, 4, REEF)
	_buttress(26, 0, -56, 8, 12, 9, SLATE)
	_strip(Vector3(41, 0, -48), Vector3(18, 0, -48), REEF)
	_crate(&"Flux", Vector3(34, 6, 22), 1.52)
	_crate(&"Plate", Vector3(49, 6, 6), 1.5)
	_crate(&"Ingot", Vector3(52, 6, -8), 1.61)
	_crate(&"Dies", Vector3(20, 0, -57), 1.53)


func _belfry() -> void:
	var bell := Bell.new()
	bell.name = "GreatBell"
	bell.position = Vector3(0, 0, -51)
	add_child(bell)
	$ExitGate.unlocked_tick.connect(bell.advance)
	# The second flight passes under the lip and climbs into the bell.
	_steps(Vector3(-32, 0, -51), EAST, GILT)
	_deck(-18, -14, -55, -47, 6, GILT)
	_steps(Vector3(-14, 6, -51), EAST, GILT)
	_deck(0, 5, -55, -47, 12, GILT)
	for z in [-55, -47]:
		_guardrail(Vector3(-18, 6, z), Vector3(-14, 6, z), GILT)
		_guardrail(Vector3(0, 12, z), Vector3(5, 12, z), GILT)
	_guardrail(Vector3(5, 12, -55), Vector3(5, 12, -47), GILT)
	_rose(Vector3(0, 0, -45), 4.5, GILT)
	_strip(Vector3(-30, 0, -39), Vector3(-14, 0, -39), POOL)
	_crate(&"Yoke", Vector3(-17, 0, -59), 1.61)


func _spine() -> void:
	var door := Shutter.new()
	door.name = "ReturnGate"
	door.position.z = 30
	add_child(door)
	$ExitGate.unlocked_tick.connect(door.advance)
	# The shutter slides between the twin towers. Keep the bell in
	# view over the shutter from the start of the level.
	for s in [-1, 1]:
		_block(Vector3(6.75*s, 3.5, 30), Vector3(4.5, 7, 4), BRICK, true)
		for y in [0.42, 4.95, 6.65]:
			_slat(Vector3(6.75*s, y, 30), Vector3(4.67, 0.46, 4.18), SLATE)
			_slat(Vector3(6.75*s, y+0.29, 30), Vector3(4.69, 0.12, 4.19), GILT)
		_banner(Vector3(6.75*s, 4.66, 32.07), 2.0, REEF)
		_lantern(Vector3(5.17*s, 3.75, 27.64))
		_lantern(Vector3(5.17*s, 3.75, 32.36))
	_block(Vector3(0, 5.28, 30), Vector3(9, 0.56, 1.28), SLATE, true)
	_slat(Vector3(0, 5.66, 30), Vector3(10, 0.22, 1.33), GILT)
	_jump_limit(_limits, Vector3(0, 21, 30), Vector3(18, 28, 0.7))
	_buttress(-6, 0, -21, 6, 8, 5, SLATE)
	_buttress(6, 0, 0, 6, 6, 5, SLATE)
	_buttress(-6, 0, 18, 6, 8, 5, SLATE)
	# Low rails break the straight run between the key and the shutter.
	# Keep both gaps open to a sidestep and leave sight lines over the brass.
	_guardrail(Vector3(-3, 0, -22.5), Vector3(0.18, 0, -22.5), GILT)
	_guardrail(Vector3(3, 0, -2.5), Vector3(-1.65, 0, -2.5), GILT)
	_strip(Vector3(0, 0, -37), Vector3(0, 0, 27), GILT)
	_rose(Vector3(0, 0, -10), 4, REEF)
	_rose(Vector3(0, 0, 5), 4, POOL)
	_crate(&"Pin", Vector3(6.8, 0, -26), 1.56)
	_crate(&"Cast", Vector3(-6, 0, 11), 1.5)
