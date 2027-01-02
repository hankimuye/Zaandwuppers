extends "res://campaign/sand_guard_view.gd"
## Four upright wings unfold into an amber warning or fan in a turquoise rush.
const Sculpt := preload("res://campaign/pinnevoegel_sculpt.gd")
const LANDING := 0.42
var _wings: Array[Node3D] = []
var _feelers: Array[Node3D] = []
var _silk := ShaderMaterial.new()
var _kick := 0.0
var _wing_time := 0.0
var _fan_motion := 0.0
var _aim_motion := 0.0


func _ready() -> void:
	_assemble(Sculpt.new().meshes())
	_piece(_body, &"thorax")
	_piece(_head, &"mask")
	_piece(_closed, &"closed")
	_head.add_child(hand)
	hand.position = Vector3(0, -0.17, 0.39)
	_silk.shader = preload("res://campaign/pinnevoegel_wing.gdshader")
	for i in 4:
		var wing := _piece(_body, StringName("wing%d" % i))
		wing.material_override = _silk
		_wings.append(wing)
	for i in 2:
		_feelers.append(_piece(_head, &"feeler"))
	_blob(_pool, Vector3(0, 0.009 - LANDING, -0.25), Vector3(2.45, 0.026, 1.73), Color("398697"))
	animate(0.0, 0.0, 0.0, 0.0, 0.0)


func body_pose() -> Transform3D:
	return _body.transform.orthonormalized()


func head_pose() -> Transform3D:
	return (_body.transform * _head.transform).orthonormalized()


func wing_pose(index: int) -> Transform3D:
	return (_body.transform * _wings[index].transform).orthonormalized()


func advance_hit(delta: float) -> void:
	_hit_phase = minf(1.0, _hit_phase + delta / HIT_SECONDS)
	_kick = _hit_weight * sin(_hit_phase * TAU) * (1.0 - _hit_phase)


func _stroke(time: float, fan: float, aim: float, tired: float, rest: float, bank := 0.0) -> void:
	# Alternate a broad sweep and a lighter recovery beat. The swallowtails
	# trail the forewings further during a turn, then close up when fanning.
	var rhythm := time*12.7
	var sweep := rhythm - 0.50*sin(rhythm) + 0.42*sin(rhythm*0.5)
	var width := 0.56 + 0.14*cos(0.5*rhythm)
	var turn := bank*(1.0-maxf(fan,aim))
	for i in 4:
		var s := i % 2 * 2 - 1
		var hind := i >= 2
		var lag := 0.65+0.62*absf(turn) if hind else 0.0
		var phase := sweep - lag + s*turn*0.62
		var beat := lerpf(sin(phase), sin(time*28.0 - lag*0.71), fan)
		var swing := 0.37 + beat*lerpf(width,0.76,fan) - 0.51*s*turn
		swing = lerpf(swing, 0.06 + 0.07 * beat, aim) + 0.26 * _kick * s * _hit_side
		swing = lerpf(swing, 0.81 + 0.12 * beat, tired)
		var tilt := 0.18*beat + 0.10*fan - 0.21*tired
		var pitch := -0.07 + 0.18*lerpf(cos(phase),beat,fan) - 0.25*aim
		var wing := _wings[i]
		wing.position = Vector3(s * 0.146, -0.058 if hind else 0.046, -0.18 if hind else -0.07)
		var flap := Basis(Vector3.BACK, s * tilt) * Basis(Vector3.UP, s * swing)
		flap *= Basis(Vector3.RIGHT, pitch)
		var fold := Basis(Vector3.UP, s * (0.19 if hind else -0.29))
		fold *= Basis(Vector3.RIGHT, 1.41 if hind else -1.42)
		wing.basis = flap.slerp(fold, rest)
	for i in 2:
		var s := i * 2 - 1
		var feeler := _feelers[i]
		feeler.position = Vector3(s * 0.128, 0.228, 0.045)
		feeler.rotation = Vector3(0.13*sin(rhythm-1.3) - 0.38*aim - 0.23*_kick, 0,
				0.53*turn + s*(0.055*sin(time*5.4) - 0.42*tired - 0.99*rest))
		feeler.scale.x = s


func animate(time: float, bank: float, fan: float, aim: float, tired: float) -> void:
	var recoil := _kick * _hit_side
	_body.rotation = Vector3(0.14 * fan - 0.21 * _kick, 0.11 * recoil,
			bank + 0.23 * recoil + 0.16 * tired * sin(time * 14))
	_body.position = Vector3(0, 0.048 * sin(12.7 * time) + 0.05 * _kick, -0.14 * _kick)
	_head.position = Vector3(0, 0.22 + 0.017 * sin(time * 7.2), 0.34)
	_head.rotation = Vector3(0.26 * tired - 0.23 * _kick - 0.12 * aim,
			0.05 * sin(time * 3.8), -0.54 * bank)
	# The gust and shot end in one tick. Let the wings carry through for
	# another tenth of a second without extending the warning or the cast.
	var release := maxf(time-_wing_time,0.0) * 10.0
	_wing_time = time
	_fan_motion = maxf(fan, _fan_motion-release)
	_aim_motion = maxf(aim, _aim_motion-release)
	_stroke(time, _fan_motion, _aim_motion, tired, 0.0, bank)
	_sand.set_shader_parameter("brace", maxf(aim, absf(_kick)))
	_silk.set_shader_parameter("wet", _wet)
	_silk.set_shader_parameter("fan", fan)
	_silk.set_shader_parameter("aim", aim)


func doze() -> void:
	_open.hide()
	_closed.show()
	_sand.set_shader_parameter("brace", 0.0)
	_silk.set_shader_parameter("fan", 0.0)
	_silk.set_shader_parameter("aim", 0.0)
	for part in [_body, _head] + _wings + _feelers:
		_last_pose[part] = part.transform


func settle(time: float) -> void:
	var rest := smoothstep(0.0, 0.42, time)
	var wet := lerpf(_wet, 1.0, rest)
	_sand.set_shader_parameter("wet", wet)
	_silk.set_shader_parameter("wet", wet)
	_body.transform = Transform3D(Basis.from_scale(Vector3(1, 0.49, 1)),
			Vector3(0, -0.052 + 0.008 * sin(time * 4.6), 0))
	_head.position = Vector3(0, -0.05, 0.39)
	_head.rotation = Vector3(0.23, -0.16, 0.09)
	_stroke(0, 0, 0, 0, 1.0)
	_fold_from_pose(rest)


func landed() -> void:
	_pool.show()
