extends "res://player/barrel_model.gd"
## A flared, single-mouth balloon launcher. Each band of water holds one shot.
const INK := Color("143654")
const VIOLET := Color("7740c8")
const PLUM := Color("472489")
const ORANGE := Color("ff7220")
const GOLD := Color("ffc443")
const CREAM := Color("fff3d4")
const WATER := Color("18dbea")
const START := 0.138
const END := 0.294


func _ready() -> void:
	# Wide recessed bore, rolled orange bell, then a rubber collar.
	var shell := _shell([
		[0.065, 0.001, INK], [0.065, 0.036, INK], [0.062, 0.040, WATER],
		[0.015, 0.068, INK], [0.004, 0.073, PLUM], [0.000, 0.081, GOLD],
		[0.002, 0.097, ORANGE], [0.010, 0.104, GOLD], [0.038, 0.104, ORANGE],
		[0.046, 0.097, ORANGE], [0.048, 0.091, CREAM], [0.063, 0.090, VIOLET],
		[0.095, 0.070, PLUM], [0.104, 0.070, INK], [0.114, 0.086, CREAM],
		[0.129, 0.086, CREAM], [START, 0.069, INK],
		# Two raised dividers reveal how many whole bombs are left.
		[0.187, 0.069, INK], [0.188, 0.078, PLUM], [0.192, 0.078, CREAM],
		[0.193, 0.069, PLUM], [0.239, 0.069, INK], [0.240, 0.078, PLUM],
		[0.244, 0.078, CREAM], [0.245, 0.069, PLUM], [END, 0.069, INK],
		# Rounded pressure cap.
		[0.299, 0.087, INK], [0.315, 0.087, CREAM], [0.322, 0.092, VIOLET],
		[0.351, 0.092, VIOLET], [0.362, 0.086, PLUM], [0.364, 0.082, INK],
		[0.370, 0.079, ORANGE], [0.376, 0.070, GOLD], [0.376, 0.057, ORANGE],
		[0.372, 0.052, PLUM], [0.372, 0.001, INK]
	])
	_part(shell, Vector3.ZERO)
	_tank(START, END, 0.074, WATER, [Vector3.ZERO])
	# A lower casing connects the barrel and rear cap to the pistol grip.
	var base := _shell([
		[0.116, 0.001, PLUM], [0.138, 0.044, VIOLET], [0.153, 0.044, GOLD],
		[0.165, 0.044, ORANGE], [0.292, 0.044, VIOLET], [0.352, 0.044, PLUM],
		[0.365, 0.032, INK], [0.365, 0.001, INK]
	])
	_part(base, Vector3.DOWN * 0.058)
