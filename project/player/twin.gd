extends "res://player/barrel_model.gd"
## Two rolled nozzles share a low central grip. The origin lies between their lips.
const HALF_GAP := preload("res://player/water_pistol.gd").HALF_GAP
const INK := Color("142c34")
const ORANGE := Color("c4602a")
const CORAL := Color("793621")
const GOLD := Color("c79a58")
const CREAM := Color("a18d6b")
const TEAL := Color("235a5c")
const WATER := Color("158fbc")
const START := 0.182
const END := 0.303


func _ready() -> void:
	# Each row ends a band of the turned shell at [depth, radius, colour].
	# The first few bands turn outwards from the recessed jet to the orange lip.
	var barrel := _shell([
		[0.024, 0.001, INK], [0.024, 0.013, INK], [0.023, 0.016, WATER],
		[0.022, 0.031, INK], [0.004, 0.035, INK], [0.000, 0.038, GOLD],
		[0.000, 0.050, ORANGE], [0.006, 0.055, GOLD], [0.038, 0.055, ORANGE],
		[0.047, 0.052, CORAL], [0.052, 0.045, CREAM], [0.113, 0.045, TEAL],
		[0.113, 0.049, INK], [0.126, 0.049, INK], [0.142, 0.059, CREAM],
		[0.159, 0.059, CREAM], [0.169, 0.059, CORAL], [0.177, 0.059, CREAM],
		[START, 0.048, INK], [END, 0.048, INK], [0.309, 0.059, CREAM],
		[0.319, 0.059, CREAM], [0.325, 0.060, TEAL], [0.356, 0.060, TEAL],
		[0.363, 0.055, INK], [0.363, 0.047, INK], [0.368, 0.044, CORAL],
		[0.374, 0.041, ORANGE], [0.374, 0.031, GOLD], [0.371, 0.027, INK],
		[0.371, 0.001, TEAL]
	])
	var offset := Vector3.RIGHT * HALF_GAP
	_part(barrel, -offset)
	_part(barrel, offset)
	_tank(START, END, 0.052, WATER, [-offset, offset])
	# The bridge holds the two barrels together and sits above the trigger.
	var bridge := _shell([
		[0.133, 0.001, INK], [0.144, 0.041, INK], [0.168, 0.064, CREAM],
		[0.202, 0.064, CREAM], [0.217, 0.064, CORAL], [0.337, 0.064, CREAM],
		[0.367, 0.065, INK], [0.389, 0.053, INK], [0.389, 0.001, INK]
	])
	_part(bridge, Vector3(0, -0.036, 0))
