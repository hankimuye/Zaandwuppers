extends "res://player/barrel_model.gd"
## Long, single-bore pressure rifle. The two brass bands hold a marine telescope.
## The pump occupies the left side so its full stroke is visible to the shooter.
const INK := Color("102541")
const ENAMEL := Color("155270")
const BRASS := Color("e08b2d")
const LIGHT := Color("ffd97a")
const WHITE := Color("f5edd7")
const COPPER := Color("bf491d")
const EMERALD := Color("009f94")
const GLASS := Color("1ce6ed")
const RAIL := 0.109
var _pump: MeshInstance3D
var _needle: MeshInstance3D


func _ready() -> void:
	# A gold nozzle, dark rifled shroud and cyan reservoir with three sight marks.
	_part(_shell([
		[0.016,0.001,INK], [0.016,0.011,GLASS], [0.000,0.013,INK],
		[0.000,0.024,LIGHT], [0.004,0.028,BRASS], [0.023,0.028,BRASS],
		[0.026,0.032,INK], [0.038,0.032,ENAMEL], [0.042,0.022,INK],
		[0.061,0.022,ENAMEL], [0.065,0.028,WHITE], [0.079,0.028,EMERALD],
		[0.083,0.022,INK], [0.101,0.022,ENAMEL], [0.107,0.038,LIGHT],
		[0.121,0.043,BRASS], [0.126,0.045,INK], [0.132,0.035,WHITE],
		[0.238,0.035,INK], [0.244,0.051,WHITE], [0.257,0.051,ENAMEL],
		[0.261,0.055,LIGHT], [0.274,0.055,BRASS], [0.276,0.052,INK],
		[0.330,0.052,EMERALD], [0.332,0.053,WHITE], [0.351,0.053,ENAMEL],
		[0.361,0.056,INK], [0.408,0.056,ENAMEL], [0.414,0.054,WHITE],
		[0.424,0.042,INK], [0.424,0.039,LIGHT], [0.421,0.036,BRASS],
		[0.421,0.032,INK], [0.421,0.006,WHITE], [0.427,0.006,INK],
		[0.427,0.001,BRASS]
	]),Vector3.ZERO)
	_tank(0.132,0.238,0.039,GLASS,[Vector3.ZERO])
	var band := _shell([[-0.002,0.034,INK],[-0.002,0.04,WHITE],
			[0.002,0.04,WHITE],[0.002,0.034,WHITE]])
	for i in range(1,4):
		_part(band,Vector3.BACK*(0.132+0.0265*i))
	_part(_shell([[0.128,0.001,INK],[0.16,0.022,ENAMEL],[0.24,0.022,ENAMEL],
			[0.30,0.034,INK],[0.35,0.034,COPPER],[0.425,0.038,BRASS],
			[0.452,0.053,COPPER],[0.536,0.058,COPPER],[0.547,0.061,LIGHT],
			[0.566,0.061,INK],[0.57,0.001,INK]]),Vector3.DOWN*0.058)
	_scope()
	_action()
	_gauge()
	cycle(1.0)


func _scope() -> void:
	var axis := Vector3.UP*RAIL
	_part(_shell([
		[0.158,0.001,INK],[0.158,0.036,GLASS],[0.145,0.041,INK],
		[0.145,0.048,LIGHT],[0.151,0.051,BRASS],[0.177,0.051,ENAMEL],
		[0.181,0.052,LIGHT],[0.188,0.052,BRASS],[0.219,0.028,INK],
		[0.267,0.028,ENAMEL],[0.271,0.034,INK],[0.30,0.034,EMERALD],
		[0.305,0.028,INK],[0.343,0.028,ENAMEL],[0.356,0.038,INK],
		[0.362,0.042,BRASS],[0.396,0.042,ENAMEL],[0.403,0.044,WHITE],
		[0.412,0.044,BRASS],[0.418,0.048,INK],[0.43,0.048,INK],
		[0.434,0.044,ENAMEL],[0.434,0.037,LIGHT],[0.429,0.034,INK],
		[0.427,0.030,EMERALD],[0.43,0.024,Color("197792")],[0.432,0.0001,INK]
	]),axis)
	var mount := _shell([[0,0.001,INK],[0,0.021,ENAMEL],[0.055,0.021,ENAMEL],
			[0.06,0.024,BRASS],[0.077,0.024,INK],[0.077,0.001,INK]])
	var collar := _shell([[-0.008,0.027,INK],[-0.008,0.033,LIGHT],
			[0.008,0.033,BRASS],[0.008,0.027,LIGHT]])
	for z in [0.248,0.328]:
		_part(mount, Vector3(0,0.02,z)).rotation.x = -PI*0.5
		_part(collar, axis + Vector3.BACK*z)
	var dial := _shell([[0.027,0.014,INK],[0.041,0.014,INK],[0.041,0.018,LIGHT],
			[0.056,0.018,BRASS],[0.06,0.015,LIGHT],[0.06,0.001,INK]])
	_part(dial,axis+Vector3.BACK*0.285).rotation.x = -PI*0.5
	_part(dial,axis+Vector3.BACK*0.285).rotation.y = -PI*0.5
	var glint := _shell([[0.0,0.005,WHITE],[0.003,0.001,WHITE]])
	_part(glint,Vector3(-0.013,RAIL+0.014,0.432))


func _action() -> void:
	var axis := Vector3(-0.054,-0.009,0)
	_part(_shell([[0.247,0.001,INK],[0.252,0.014,INK],[0.410,0.014,WHITE],
			[0.410,0.001,BRASS]]),axis)
	_pump = _part(_shell([[0.262,0.014,INK],[0.269,0.020,LIGHT],
			[0.304,0.020,BRASS],[0.31,0.014,COPPER]]),axis)
	var lever := _part(_shell([[0.0,0.009,INK],[0.041,0.009,INK],
			[0.045,0.018,BRASS],[0.07,0.019,COPPER],
			[0.074,0.016,LIGHT],[0.074,0.001,EMERALD]]),Vector3(0,0,0.285))
	lever.reparent(_pump,false)
	lever.rotation.y = -PI*0.5


func _gauge() -> void:
	var tick := _shell([[0.0,0.0026,INK],[0.001,0.0026,INK],[0.001,0.0001,INK]])
	for i in range(-3,4):
		var mark := Vector3.UP.rotated(Vector3.BACK, i*0.68) * 0.027
		_part(tick, Vector3.BACK*0.421 + mark)
	var hand := BoxMesh.new()
	hand.size = Vector3(0.0048,0.026,0.002)
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color("e83219")
	hand.material = paint
	_needle = _part(hand,Vector3.ZERO)


func cycle(progress: float) -> void:
	var lift := smoothstep(0.08,0.21,progress) - smoothstep(0.78,0.94,progress)
	var stroke := smoothstep(0.22,0.42,progress) - smoothstep(0.57,0.78,progress)
	_pump.rotation.z = -lift
	_pump.position.z = 0.095*stroke
	_needle.rotation.z = lerpf(2.04,-2.04,progress)
	_needle.position = Vector3.BACK*0.424 + _needle.basis.y*0.013
