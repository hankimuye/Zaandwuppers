@tool
extends "res://levels/breakwater_stone.gd"
## A horseshoe around an open harbour. The outer wall rises twice, the inner
## passages wind through the foundations, and the drawbridge closes the loop.
const Drawbridge := preload("res://levels/breakwater_bridge.gd")
const Clam := preload("res://levels/breakwater_clam.gd")


func _ready() -> void:
	_paving()
	_materials[FLOOR].set_shader_parameter("tint", Color("cdb99a"))
	_materials[SAND].set_shader_parameter("tint", Color("d3b089"))
	for paint in [FLOOR, SAND]:
		_materials[paint].set_shader_parameter("court_half_extent", Vector2(62, 63))
	_sea()
	_foundations()
	_entrance()
	_sea_wall()
	_cistern()
	_court()
	_batch(BoxMesh.new(), _trim)
	_batch(_drum(0.5), _bands)


func _platform(x1: int, x2: int, z1: int, z2: int, top := 0) -> void:
	_rock_block(x1, x2, z1, z2, top + 2.0, FLOOR if not top else SAND, -2)


func _foundations() -> void:
	_platform(-40, 40, -58, 15)
	_platform(-62, -24, 15, 63)
	_platform(24, 62, 15, 63)
	_platform(-24, -10, 41, 53)
	_platform(10, 24, 41, 53)
	_platform(-62, -40, -18, 15, 6)
	_platform(40, 62, -18, 15, 6)
	_platform(-62, -40, -58, -18, 12)
	_platform(40, 62, -58, -18, 12)
	# The vaulted gallery has its own floor beneath the 12 m wall.
	_rock_block(-40, 40, -58, -36, 1.15, SAND, 10.85)
	_rim(Vector3(-62, 12, -58), Vector3(62, 12, -58))
	_rim(Vector3(-40, 0, -58), Vector3(40, 0, -58))
	_rim(Vector3(-24, 0, 15), Vector3(24, 0, 15))
	_rim(Vector3(-62, 0, 63), Vector3(-56, 0, 63))
	_rim(Vector3(-36, 0, 63), Vector3(-24, 0, 63))
	_rim(Vector3(24, 0, 63), Vector3(62, 0, 63))
	for s in [-1, 1]:
		_rim(Vector3(62*s, 12, -58), Vector3(62*s, 12, -18))
		_rim(Vector3(62*s, 6, -18), Vector3(62*s, 6, 15))
		_rim(Vector3(62*s, 0, 15), Vector3(62*s, 0, 63))
		_rim(Vector3(24*s, 0, 15), Vector3(24*s, 0, 41))
		_rim(Vector3(24*s, 0, 53), Vector3(24*s, 0, 63))
		for z in [41, 53]:
			_rim(Vector3(24*s, 0, z), Vector3(10*s, 0, z))
		for z in [15, -18]:
			var h := 6 if z == 15 else 12
			_guardrail(Vector3(40*s, h, z), Vector3(46*s, h, z), REEF)
			_guardrail(Vector3(54*s, h, z), Vector3(62*s, h, z), REEF)
			_steps(Vector3(50*s, h-6, z+14), NORTH, REEF)
			for k in [43, 58]:
				_banner(Vector3(k*s, h-0.65, z+0.12), 2.6, REEF)
		_guardrail(Vector3(40*s, 12, -36), Vector3(40*s, 12, -18), REEF)
	_guardrail(Vector3(-40, 6, -18), Vector3(-40, 6, 3), REEF)
	_guardrail(Vector3(-40, 6, 13), Vector3(-40, 6, 15), REEF)
	_guardrail(Vector3(40, 6, -18), Vector3(40, 6, 15), REEF)
	_guardrail(Vector3(-40, 12, -36), Vector3(24, 12, -36), REEF)
	_guardrail(Vector3(32, 12, -36), Vector3(40, 12, -36), REEF)


func _entrance() -> void:
	$ExitGate.position = Vector3(-46, 0, 63)
	_platform(-48, -44, 63, 65)
	_rock_block(-48, -44, 65, 66, 5, SLATE)
	_rock_block(-56, -36, 63, 64, 8, SAND, 3)
	_arch(Vector3(-46, 3.2, 63), 2.55, 0.75)
	for s in [-1, 1]:
		_block(Vector3(-46+5.7*s, 1.5, 63.5), Vector3(8.6, 3, 1), SAND, true)
		_block(Vector3(-46+1.7*s, 1.5, 64.5), Vector3(0.6, 3, 1), TAR, true)
		_banner(Vector3(-46+5*s, 8.6, 62.78), 2.5, REEF, -1)
		_beacon(Vector3(-46+9.4*s, 12.5, 66.6), 2.7)
	_slat(Vector3(-46, 11, 63), Vector3(20, 0.5, 1.45), SLATE)
	_portal(Vector3(-46, 0, 39), 6.3, REEF)
	_buttress(-37, 0, 33, 6, 10, 8, POOL)
	_buttress(-59, 0, 26, 6, 10, 7, REEF)
	_buttress(-30, 0, 56, 8, 6, 5, SLATE)
	_rose(Vector3(-46, 0, 48), 5, REEF)
	_strip(Vector3(-50, 0, 38), Vector3(-50, 0, 29), REEF)
	_strip(Vector3(-30, 0, 39), Vector3(-30, 0, 14), POOL)
	_capstan(Vector3(-54, 0, 44))
	_capstan(Vector3(-34, 0, 43))
	_crate(&"Port", Vector3(-56, 0, 50), 1.68)
	_crate(&"Net", Vector3(-27, 0, 29), 1.62)
	_crate(&"Davit", Vector3(-40, 0, 57), 1.54)


func _sea_wall() -> void:
	for s in [-1, 1]:
		_portal(Vector3(s*50, 6, 13), 5.85, REEF)
		_rose(Vector3(s*50, 6, 5), 4.25, REEF)
		_strip(Vector3(50*s, 12, -18), Vector3(50*s, 12, -42), REEF)
		_capstan(Vector3(57*s, 6, 0))
		_wall(59*s, -11, 6, 10, 6, REEF, 6)
		_wall(43*s, -12, 6, 12, 6, REEF, 6)
		_capstan(Vector3(45*s, 12, -25))
		_capstan(Vector3(56*s, 12, -36))
		_guardrail(Vector3(40*s, 6, -4), Vector3(46*s, 6, -4), SLATE)
		_guardrail(Vector3(54*s, 6, -4), Vector3(62*s, 6, -4), SLATE)
	_buttress(-59, 12, -42, 6, 12, 6, SLATE)
	_buttress(-31, 12, -51, 10, 14, 8, REEF)
	_buttress(-9, 12, -41, 10, 10, 7, SLATE)
	_buttress(18, 12, -51, 10, 14, 9, REEF)
	_buttress(51, 12, -54, 14, 8, 6, SLATE)
	_portal(Vector3(0, 12, -51), 5.6, SLATE, PI/2)
	_rose(Vector3(31, 12, -45), 5, REEF)
	_strip(Vector3(-47, 12, -40), Vector3(-20, 12, -40), REEF)
	_strip(Vector3(-19, 12, -51), Vector3(7, 12, -51), REEF)
	_strip(Vector3(7, 12, -41), Vector3(46, 12, -41), REEF)
	_capstan(Vector3(-21, 12, -54))
	_capstan(Vector3(4, 12, -42))
	_capstan(Vector3(35, 12, -53))
	_crate(&"Fluke", Vector3(-58, 6, 8), 1.62)
	_crate(&"Beacon", Vector3(-54, 12, -54), 1.55)
	_crate(&"Braid", Vector3(-17, 12, -38), 1.72)
	_crate(&"Watch", Vector3(8, 12, -55), 1.62)
	_crate(&"Rudder", Vector3(58, 12, -25), 1.6)


func _cistern() -> void:
	# Two connections to the outer parapet. The inner route stays at sea level.
	_deck(-40, -8, 3, 13, 6, POOL)
	_steps(Vector3(-12, 0, -11), Vector3.BACK, POOL)
	_guardrail(Vector3(-40, 6, 3), Vector3(-16, 6, 3), POOL)
	_guardrail(Vector3(-40, 6, 13), Vector3(-8, 6, 13), POOL)
	_guardrail(Vector3(-8, 6, 3), Vector3(-8, 6, 13), POOL)
	for x in [-38, -20]:
		for z in [3.55, 12.45]:
			_prop(Vector3(x, 0, z), 5.4)
	_deck(20, 36, -22, -11, 6, POOL)
	_steps(Vector3(28, 0, 3), NORTH, POOL)
	_steps(Vector3(28, 6, -22), NORTH, POOL)
	for x in [20, 36]:
		_guardrail(Vector3(x, 6, -22), Vector3(x, 6, -11), POOL)
		for z in [-21, -12]:
			_prop(Vector3(x, 0, z), 5.4)
	_buttress(-24, 0, -8, 12, 16, 9, POOL)
	# Stagger the piers to break the straight run and give the player
	# a sheltered way around the bearer's shield.
	_buttress(-37, 0, -16, 6, 4, 5, SLATE)
	_buttress(-29, 0, -21, 8, 2, 5, POOL)
	_buttress(-1, 0, -26, 12, 20, 10, SLATE)
	_buttress(14, 0, -12, 12, 20, 8, POOL)
	_buttress(20, 0, 12, 8, 6, 6, REEF)
	_buttress(36, 0, 10, 8, 10, 8, SLATE)
	_wall(-23, -35, 8, 2, 11, SLATE)
	_wall(18, -35, 6, 2, 11, SLATE)
	for x in [-32, -13, 10, 30]:
		_arch(Vector3(x, 5.1, -35.95), 5.45, 1.18)
		for k in [-1, 1]:
			_prop(Vector3(x + k * 5.5, 0, -36), 10.9)
		_lantern(Vector3(x, 9.3, -36))
	_hollow()
	_rose(Vector3(-32, 0, -24), 5, POOL)
	_rose(Vector3(2, 0, -8), 4.2, POOL)
	_strip(Vector3(-34, 0, 10), Vector3(-34, 0, -11), POOL)
	_strip(Vector3(-33, 0, -24), Vector3(-12, 0, -24), POOL)
	_strip(Vector3(-12, 0, -9), Vector3(2, 0, -9), POOL)
	_strip(Vector3(2, 0, 5), Vector3(28, 0, 5), POOL)
	_capstan(Vector3(-31, 0, -30))
	_capstan(Vector3(2, 0, 10))
	_capstan(Vector3(-17, 0, -48))
	_capstan(Vector3(21, 0, -48))
	_crate(&"Low", Vector3(-37, 0, -12), 1.52)
	_crate(&"Chalk", Vector3(-12, 0, -30), 1.58)
	_crate(&"Cask", Vector3(-4, 0, 12), 1.62)
	_crate(&"Stave", Vector3(32, 0, -28), 1.52)


func _court() -> void:
	_buttress(39, 0, 28, 8, 14, 8, SLATE)
	_buttress(58, 0, 37, 8, 12, 8, REEF)
	_rose(Vector3(46, 0, 44), 5.05, POOL)
	_portal(Vector3(35, 0, 47), 5.04, POOL, PI/2)
	_capstan(Vector3(30, 0, 39))
	_crate(&"Starboard", Vector3(57, 0, 54), 1.55)
	_crate(&"Arch", Vector3(30, 0, 55), 1.63)
	# Leave the walk directly below the key clear on both approaches.
	var clam := Clam.new()
	clam.name = "Clam"
	clam.position = Vector3(46, 0, 50)
	clam.rotation.y = PI
	add_child(clam)
	$ExitGate.unlocked_tick.connect(clam.advance)
	var bridge := Drawbridge.new()
	bridge.name = "Bridge"
	bridge.position = Vector3(0, 0, 47)
	add_child(bridge)
	$ExitGate.unlocked_tick.connect(bridge.advance)
