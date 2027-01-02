@tool
extends "res://levels/breakwater_stone.gd"
## A raised aqueduct cuts across a drained bowl. The lower path passes
## under the crossing and the high path can descend into the bowl early.
const Shutter := preload("res://levels/foundry_gate.gd")
const Pump := preload("res://levels/funnel_pump.gd")


func _ready() -> void:
	_paving()
	_materials[FLOOR].set_shader_parameter("tint", Color("cbb596"))
	for paint in [FLOOR, SAND, BRICK]:
		_materials[paint].set_shader_parameter("court_half_extent", Vector2(50, 64))
	_sea()
	_lower_floor(Rect2(-50, -64, 100, 128), [
			Vector2(-24, 27), Vector2(-24, 19), Vector2(-24, 7), Vector2(-38, 7),
			Vector2(-38, -17), Vector2(-30, -17), Vector2(-30, -31), Vector2(-30, -39)],
			Rect2(-45, -15, 14, 20), Gallery.Style.REEF, 2, _sea_surface)
	_rim(Vector3(-50, 0, -64), Vector3(50, 0, -64))
	for s in [-1, 1]:
		_rim(Vector3(50*s, 0, -64), Vector3(50*s, 0, 64))
		_rim(Vector3(9*s, 0, 64), Vector3(50*s, 0, 64))
	_home()
	_west()
	_aqueduct()
	_spillway()
	_bowl()
	_station()
	_tide_marks()
	_batch(BoxMesh.new(), _trim)
	_batch(_drum(0.5), _bands)


func _home() -> void:
	$ExitGate.position = Vector3(0, 0, 64)
	_rock_block(-2, 2, 64, 66, 2, FLOOR, -2)
	_rock_block(-2, 2, 66, 67, 5, SLATE)
	_rock_block(-9, 9, 64, 65, 5, SAND, 3)
	_arch(Vector3(0, 3.2, 64), 2.46, 0.74)
	_jump_limit(_limits, Vector3(0, 19, 64.5), Vector3(18, 30, 1))
	for s in [-1, 1]:
		_block(Vector3(5.2*s, 1.5, 64.5), Vector3(7.6, 3, 1), BRICK, true)
		_block(Vector3(1.7*s, 1.5, 65.5), Vector3(0.6, 3, 1), OIL, true)
		_lantern(Vector3(2.6*s, 2.6, 63.6))
		_banner(Vector3(5.5*s, 7.3, 63.82), 2.5, GILT, -1)
		_buttress(15*s, 0, 60, 6, 8, 8, SLATE)
		_capstan(Vector3(22*s, 0, 58))
	_rose(Vector3(0, 0, 46), 7, POOL)
	_strip(Vector3(-8, 0, 49), Vector3(-25, 0, 49), REEF)
	_strip(Vector3(8, 0, 49), Vector3(25, 0, 49), POOL)
	_crate(&"Hook", Vector3(-9, 0, 53), 1.48)
	_crate(&"Nail", Vector3(9, 0, 53), 1.48)
	_crate(&"Chain", Vector3(-32, 0, 57), 1.57)
	_crate(&"Keg", Vector3(41, 0, 57), 1.61)


func _west() -> void:
	_steps(Vector3(-25, 0, 44), NORTH, REEF)
	_steps(Vector3(-34, 0, -23), -NORTH, REEF)
	_deck(-42, -16, -9, 30, 6, REEF)
	_guardrail(Vector3(-42, 6, -9), Vector3(-42, 6, 30), REEF)
	_guardrail(Vector3(-42, 6, 30), Vector3(-29, 6, 30), REEF)
	_guardrail(Vector3(-21, 6, 30), Vector3(-16, 6, 30), REEF)
	_guardrail(Vector3(-16, 6, 30), Vector3(-16, 6, 2), REEF)
	_guardrail(Vector3(-42, 6, -9), Vector3(-38, 6, -9), REEF)
	_guardrail(Vector3(-30, 6, -9), Vector3(-16, 6, -9), REEF)
	_portal(Vector3(-25, 6, 28), 5, REEF)
	_strip(Vector3(-25, 6, 27), Vector3(-25, 6, -3), REEF)
	# Lookout over the bridge, with room to pass beneath the second flight.
	_steps(Vector3(-35, 6, 8), NORTH, GILT)
	_deck(-42, -28, -15, -6, 12, GILT)
	_guardrail(Vector3(-42, 12, -6), Vector3(-39, 12, -6), GILT)
	_guardrail(Vector3(-31, 12, -6), Vector3(-28, 12, -6), GILT)
	_guardrail(Vector3(-42, 12, -15), Vector3(-28, 12, -15), GILT)
	for x in [-42, -28]:
		_guardrail(Vector3(x, 12, -15), Vector3(x, 12, -6), GILT)
		_prop(Vector3(x, 6, -7), 5.4)
	_wall(-40, 16, 2, 12, 8, REEF, 6)
	_buttress(-19, 6, 13, 6, 8, 5, REEF)
	_crate(&"Salt", Vector3(-35, 6, 24), 1.7)
	_crate(&"Cord", Vector3(-40, 12, -12), 1.5)
	# The arcade continues around the ground floor of the aqueduct.
	_rock_block(-42, -28, 12, 23, 5.3, BRICK)
	_rock_block(-26, -16, -5, 7, 5.3, SAND)
	for x in [-41, -17]:
		for z in [-8, 10, 29]:
			_prop(Vector3(x, 0, z), 5.4)
	_buttress(-37, 0, 38, 8, 10, 9, REEF)
	_wall(-49, -10, 2, 14, 8, REEF)
	_buttress(-19, 0, -23, 8, 12, 8, SLATE)
	_buttress(-40, 0, -38, 12, 8, 9, POOL)
	_capstan(Vector3(-30, 0, 5))
	_crate(&"Well", Vector3(-34, 0, 10), 1.51)
	_crate(&"Canvas", Vector3(-44, 0, -26), 1.55)
	_crate(&"Reed", Vector3(-14, 0, 9), 1.51)


func _aqueduct() -> void:
	_deck(-16, 22, -9, 2, 6, REEF)
	for z in [-9, 2]:
		_guardrail(Vector3(-16, 6, z), Vector3(22, 6, z), REEF)
		for x in [-11, 11]:
			_block(Vector3(x, 2.65, z), Vector3(2, 5.3, 2), SAND, true)
			for y in [0.4, 3.9, 5.1]:
				_slat(Vector3(x, y, z), Vector3(2.16, 0.45, 2.16), POOL)
			_lantern(Vector3(x, 3.3, z + (1.2 if z == 2 else -1.2)))
		for i in range(-9, 10):
			_slat(Vector3(i, 5.14 - 1.85 * pow(i / 10.0, 4), z),
					Vector3(1.03, 0.64, 1.34), GILT if i == 0 else SLATE)
	_strip(Vector3(-24, 6, -3.5), Vector3(27, 6, -3.5), REEF)
	_deck(22, 34, -34, 2, 6, REEF)
	_guardrail(Vector3(22, 6, 2), Vector3(34, 6, 2), REEF)
	_guardrail(Vector3(34, 6, 2), Vector3(34, 6, -34), REEF)
	_guardrail(Vector3(22, 6, -9), Vector3(22, 6, -19), REEF)
	_guardrail(Vector3(22, 6, -27), Vector3(22, 6, -34), REEF)
	_guardrail(Vector3(30, 6, -34), Vector3(34, 6, -34), REEF)
	_steps(Vector3(26, 0, -48), -NORTH, REEF)
	_steps(Vector3(8, 0, -23), EAST, POOL)
	_strip(Vector3(27, 6, -4), Vector3(27, 6, -33), REEF)
	_crate(&"Pitch", Vector3(13, 6, -7), 1.47)


func _spillway() -> void:
	_portal(Vector3(25, 0, 38), 5.7, POOL)
	_buttress(16, 0, 32, 8, 8, 9, POOL)
	_buttress(34, 0, 38, 8, 12, 6, REEF)
	_buttress(25, 0, 12, 12, 10, 6, SLATE)
	_buttress(45, 0, 8, 10, 12, 8, POOL)
	_wall(49, 25, 2, 14, 9, POOL)
	_capstan(Vector3(43, 0, 44))
	_strip(Vector3(25, 0, 48), Vector3(25, 0, 24), POOL)
	_strip(Vector3(35, 0, 18), Vector3(35, 0, 2), POOL)
	_strip(Vector3(40, 0, -5), Vector3(40, 0, -33), POOL)
	_rose(Vector3(34, 0, 23), 5.6, POOL)
	_rock_block(22, 34, -13, -4, 5.3, BRICK)
	_rock_block(22, 26, -34, -13, 5.3, BRICK)
	_rock_block(31, 34, -26, -18, 5.3, BRICK)
	_rock_block(26, 34, -34, -31, 5.3, BRICK)
	# Two openings lead into the same spill pipe under the upper deck.
	for z in [-15.5, -28.5]:
		_hoop(Vector3(34.15, 2.45, z), 2.46, PI/2)
		_strip(Vector3(28, 0, z), Vector3(34, 0, z), POOL)
		_lantern(Vector3(26.25, 3.3, z))
	for z in [-19, -22, -25]:
		_hoop(Vector3(28.5, 2.45, z), 2.47, 0.0)
	_buttress(46, 0, -24, 8, 8, 8, SLATE)
	_buttress(36, 0, -40, 8, 8, 6, REEF)
	_crate(&"Chalk", Vector3(44, 0, 34), 1.55)
	_crate(&"Oar", Vector3(22, 0, 4), 1.52)
	_crate(&"Brine", Vector3(45, 0, -8), 1.55)
	_crate(&"Fan", Vector3(48, 0, -37), 1.55)


func _bowl() -> void:
	var gate := Shutter.new()
	gate.name = "Sluice"
	gate.position.z = 37
	add_child(gate)
	$ExitGate.unlocked_tick.connect(gate.advance)
	for s in [-1, 1]:
		_block(Vector3(7.25*s, 3.5, 29), Vector3(5.5, 7, 18), BRICK, true)
		for y in [0.48, 4.81, 6.6]:
			_slat(Vector3(7.25*s, y, 29), Vector3(5.66, 0.4, 18.18), SLATE)
		_banner(Vector3(7.25*s, 6.5, 38.14), 2.7, POOL)
		_banner(Vector3(7.25*s, 6.5, 19.86), 2.7, GILT, -1)
		for z in [21, 28, 35]:
			_lantern(Vector3(s*4.23, 3.6, z))
		_lantern(Vector3(s*5, 3.5, 38.35))
	_block(Vector3(0, 6, 29), Vector3(9, 2, 18), SLATE, true)
	for z in [20, 24, 28, 32, 36, 38]:
		_slat(Vector3(0, 5, z), Vector3(10, 0.15, 0.23), BRASS)
	_jump_limit(_limits, Vector3(0, 22, 37), Vector3(20, 30, 0.5))
	_guardrail(Vector3(-4.5, 0, 24), Vector3(0.6, 0, 24), GILT)
	_guardrail(Vector3(4.5, 0, 32), Vector3(-0.6, 0, 32), GILT)
	_buttress(-6, 0, -31, 8, 8, 5, POOL)
	_buttress(10, 0, -13, 6, 6, 4, REEF)
	_buttress(-13, 0, 15, 6, 6, 6, POOL)
	_buttress(15, 0, 7, 6, 6, 7, POOL)
	_guardrail(Vector3(-2, 0, -31), Vector3(1, 0, -31), GILT)
	_guardrail(Vector3(7, 0, -13), Vector3(-1, 0, -13), GILT)
	_strip(Vector3(0, 0, -42), Vector3(0, 0, -17), GILT)
	_strip(Vector3(0, 0, 17), Vector3(0, 0, 36), GILT)
	_vortex(Vector3(0, 0, 6), 10.1)
	_crate(&"Copper", Vector3(-7, 0, -16), 1.6)
	_crate(&"Gauge", Vector3(9, 0, 13), 1.51)


func _station() -> void:
	var pump := Pump.new()
	pump.name = "SpiralPump"
	pump.position.z = -66
	add_child(pump)
	$ExitGate.unlocked_tick.connect(pump.advance)
	for s in [-1, 1]:
		_buttress(12*s, 0, -46, 6, 8, 8, SLATE)
		_buttress(36*s, 0, -59, 8, 10, 10, POOL)
		_capstan(Vector3(s*21, 0, -60))
		_lantern(Vector3(12*s, 3.6, -50.46))
		_strip(Vector3(24*s, 0, -53), Vector3(6*s, 0, -53), REEF)
		# Outfall pipes flank the wheel and repeat the drain's copper rim.
		for z in [-42, -4, 36]:
			var center := Vector3(53*s, 3.8, z)
			_slat(center, Vector3(2.5, 11, 12), SLATE)
			_hoop(center + Vector3(-1.36*s, 0, 0), 4.1, PI/2)
			for i in range(-4, 5):
				_slat(center + Vector3(-1.3*s, 0, 0.84*i),
						Vector3(0.19, 2 * sqrt(16 - 0.71*i*i), 0.28), OIL)
	_vortex(Vector3(0, 0, -54), 6.8)
	_crate(&"Flask", Vector3(19, 0, -58), 1.43)
	_crate(&"Spike", Vector3(-45, 0, -54), 1.61)


func _hoop(center: Vector3, radius: float, yaw: float) -> void:
	var across := EAST.rotated(Vector3.UP, yaw)
	for i in 32:
		var a := TAU * i / 32
		var ray := cos(a) * Vector3.UP + sin(a) * across
		_slat(center + ray * radius, Vector3(radius * 0.2, 0.31, 0.38), OIL, -a, 0, yaw)
		_slat(center + ray * radius, Vector3(radius * 0.191, 0.22, 0.47),
				BRASS if i % 4 else REEF, -a, 0, yaw)


# Broken spirals in the floor repeat the pump blades and the caster's weak point.
func _vortex(center: Vector3, radius: float) -> void:
	_rose(center, radius, POOL)
	_rose(center, radius * 0.44, SLATE)
	for arm in 9:
		for i in 22:
			var u := i / 22.0
			var a := TAU * arm / 9 + 1.7 * u
			var at := center + Vector3(sin(a), 0, cos(a)) * radius * (0.17 + u * 0.74)
			_slat(at + Vector3.UP * 0.012, Vector3(radius * (0.035 + u * 0.06), 0.018, 0.21 + u * 0.15),
					POOL if i % 5 else GILT, 0, 0, a + 0.46)


# Beyond the sea rails the old water line runs between the six outfalls.
# The same glazed bands appear on the spill pipe and the sluice jambs.
func _tide_marks() -> void:
	for s in [-1, 1]:
		for ends in [[-64, -48], [-36, -10], [2, 30], [42, 64]]:
			var mid: float = (ends[0] + ends[1]) / 2.0
			var length: float = ends[1] - ends[0]
			_slat(Vector3(53*s, 1.65, mid), Vector3(2.4, 7.3, length), SHALE)
			for row in [[1.12, 4.0, PATINA], [3.15, 0.12, AZURE],
					[3.43, 0.14, POOL], [4.93, 0.48, SLATE], [5.26, 0.21, GLAZE]]:
				_slat(Vector3(51.76*s, row[0], mid), Vector3(0.18, row[1], length), row[2])
			for z in range(ends[0]+2, ends[1], 6):
				_slat(Vector3(51.4*s, 2.3, z), Vector3(0.55, 6.6, 0.61), INK)
				_slat(Vector3(51.4*s, 5.48, z), Vector3(0.74, 0.32, 0.84), BRASS)
				for k in 6:
					_slat(Vector3(51.1*s, 0.75+k*0.5, z), Vector3(0.03, 0.085, 0.44 if k%2 else 0.23), SALT)
		for y in [2.91, 3.16]:
			_slat(Vector3(7.25*s, y, 37.995), Vector3(5.5, 0.12, 0.06), POOL)
			_slat(Vector3(7.25*s, y, 20.005), Vector3(5.5, 0.12, 0.06), POOL)
	for edge in [[-34, -31], [-26, -18], [-13, -4]]:
		for y in [2.91, 3.16]:
			_slat(Vector3(34, y, (edge[0]+edge[1])*0.5), Vector3(0.08, 0.12, edge[1]-edge[0]), POOL)
