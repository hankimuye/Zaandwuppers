extends "res://player/barrel_model.gd"
## The upper jet sits at the grip's muzzle origin every third of a turn.
const Pistol := preload("res://player/water_pistol.gd")
const HUB := Vector3.DOWN * Pistol.ROTOR_RADIUS
const INK := Color("103554")
const ORANGE := Color("ff661e")
const GOLD := Color("ffbd28")
const CREAM := Color("fff5d5")
const LIME := Color("a4df1b")
const CORAL := Color("f33459")
const BLUE := Color("0085d6")
const WATER := Color("18dbea")
const START := 0.239
const END := 0.339
var _rotor := Node3D.new()


func _ready() -> void:
	_rotor.position = HUB
	add_child(_rotor)
	# The three bright jackets make a single step visible even in a short burst.
	var colours := [LIME, CORAL, BLUE]
	for i in 3:
		var offset := Pistol.rotary_tip(i) - HUB
		_part(_jet(colours[i]), offset).reparent(_rotor, false)

	var axle := _shell([
		[0.047, 0.001, GOLD], [0.047, 0.010, ORANGE], [0.054, 0.016, CREAM],
		[0.062, 0.019, INK], [0.197, 0.019, INK]
	])
	_part(axle, HUB)
	# The wide bearing tapers into a stationary tank above the trigger.
	var casing := _shell([
		[0.192, 0.001, INK], [0.192, 0.088, INK], [0.199, 0.098, CREAM],
		[0.209, 0.098, CREAM], [0.214, 0.094, INK], [0.220, 0.093, LIME],
		[0.231, 0.076, LIME], [0.234, 0.071, CREAM], [START, 0.062, INK],
		[END, 0.062, INK], [0.342, 0.073, CREAM], [0.352, 0.075, CREAM],
		[0.356, 0.077, LIME], [0.376, 0.077, LIME], [0.382, 0.070, INK],
		[0.382, 0.057, INK], [0.387, 0.054, ORANGE], [0.392, 0.046, GOLD],
		[0.392, 0.034, ORANGE], [0.389, 0.030, CREAM], [0.389, 0.001, INK]
	])
	_part(casing, HUB)
	_tank(START, END, 0.068, WATER, [HUB])


func _jet(jacket: Color) -> ArrayMesh:
	# Recessed water port, rolled safety lip and narrow ribs at the bearing.
	return _shell([
		[0.019, 0.001, INK], [0.019, 0.010, INK], [0.018, 0.014, WATER],
		[0.018, 0.022, INK], [0.003, 0.025, INK], [0.000, 0.029, GOLD],
		[0.000, 0.040, ORANGE], [0.006, 0.045, GOLD], [0.031, 0.045, ORANGE],
		[0.036, 0.041, CREAM], [0.040, 0.035, INK], [0.050, 0.035, INK],
		[0.055, 0.036, jacket], [0.142, 0.036, jacket], [0.147, 0.040, CREAM],
		[0.154, 0.040, CREAM], [0.158, 0.036, INK], [0.164, 0.036, INK],
		[0.168, 0.043, jacket], [0.188, 0.043, jacket], [0.203, 0.038, INK]
	])


func set_phase(angle: float) -> void:
	_rotor.rotation.z = angle
