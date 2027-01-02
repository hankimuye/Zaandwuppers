extends "res://campaign/sand_guard_view.gd"
## Hinged fore- and hindwings trail the stroke at different phases. Their
## transforms also drive the four thin water targets on the living guard.
const Sculpt := preload("res://campaign/kraolesketer_sculpt.gd")
var _wings: Array[Node3D] = []
var _combs: Array[Node3D] = []
var _silk := ShaderMaterial.new()
var _kick := 0.0


func _ready() -> void:
	_assemble(Sculpt.new().meshes())
	_piece(_body, &"thorax")
	_piece(_head, &"mask")
	_piece(_closed, &"closed")
	_head.add_child(hand)
	_silk.shader = preload("res://campaign/kraolesketer_wing.gdshader")
	for i in 4:
		var wing := _piece(_body, StringName("wing%d" % i))
		wing.material_override = _silk
		_wings.append(wing)
	for i in 2:
		_combs.append(_piece(_head, &"comb"))
		for j in 3:
			_arms.append(_piece(_body, &"thigh"))
			_feet.append(_piece(_body, &"shin"))
	_blob(_pool, Vector3(0, -0.316, -0.33), Vector3(2.45, 0.022, 2.96), Color("398697"))
	animate(0.0, 0.0, 0.0, 0.0, 0.0, 0.0)


func body_pose() -> Transform3D:
	return _body.transform.orthonormalized()


func head_pose() -> Transform3D:
	return (_body.transform * _head.transform).orthonormalized()


func wing_pose(index: int) -> Transform3D:
	return (_body.transform * _wings[index].transform).orthonormalized()


func wing_hull(index: int) -> PackedVector3Array:
	return Sculpt.hulls[index]


func advance_hit(delta: float) -> void:
	_hit_phase = minf(1.0, _hit_phase + delta / HIT_SECONDS)
	_kick = _hit_weight * sin(_hit_phase * TAU) * (1.0 - _hit_phase)


func _span(part: Node3D, a: Vector3, b: Vector3) -> void:
	var axis := b-a
	var frame := Basis.looking_at(axis, Vector3.UP, true)
	part.transform = Transform3D(frame.scaled_local(Vector3(1, 1, axis.length())), a)


func _tuck(time: float, warning: float, dive: float, rest: float, bank := 0.0, flare := 0.0) -> void:
	for i in 2:
		var s := i*2 - 1
		var angle := sin(time*6.3 + i*1.2)*0.09 * (1.0 - rest) + 0.23*flare
		var comb := _combs[i]
		comb.position = Vector3(s*0.146, 0.211, 0.047)
		comb.rotation = Vector3(angle - 0.94*dive + 0.32*rest, 0,
				0.53*bank + s*(angle + 0.31*warning - 0.86*rest))
		comb.scale.x = s
		for row in 3:
			var index := 3*i+row
			var swing := 0.046*sin(time*14.0 + index*0.76) * (1.0 - rest)
			var hip := Vector3(s*0.19, -0.14, 0.29-row*0.25)
			var knee := Vector3(s*(0.53+0.041*row), -0.34+swing+0.23*rest, hip.z-0.03)
			var toe := Vector3(s*(0.36+0.15*row), -0.64+swing+0.36*rest, knee.z+0.34-0.27*row)
			toe.z += 0.21*warning - 0.36*dive + 0.24*flare
			toe.x += s * (0.26*rest+0.093*warning+0.11*flare) + bank*0.34
			toe.y += 0.14*dive
			knee.z -= 0.17*dive
			_span(_arms[index], hip, knee)
			_span(_feet[index], knee, toe)


func _stroke(time: float, warn: float, dive: float, tired: float, rest: float, bank := 0.0) -> void:
	var hold := maxf(warn, dive)
	# Two strong downstrokes then coast on spread wings. The tips trail
	# the turn and the rear pair opens wide to brake after a dive.
	var cycle := time*21.4
	var glide := smoothstep(-0.02,0.68,cos(cycle/3.0))
	for i in 4:
		var s := i%2*2 - 1
		var hind := i > 1
		var turn := s*bank*(1.0-hold)
		var phase := cycle - (0.82 if hind else 0.0)
		var wave := sin(phase-0.26*sin(phase))
		var amplitude := (0.49 if hind else 0.61) + 0.22*turn
		var beat := lerpf(0.16 + amplitude*wave, 0.13+0.024*wave, glide)
		beat = lerpf(beat, (-0.20 if hind else 0.21) + 0.10*wave, tired)
		beat = lerpf(beat, 0.17 + 0.034*wave, warn)
		beat = lerpf(beat, 0.13, dive) + s * _hit_side * _kick * 0.22
		var drive := (1.0-glide)*(1.0-maxf(hold,tired))
		var sweep := 0.15 + 0.17*wave*drive + 0.83*dive - 0.49*turn - 0.24*tired
		var tilt := lerpf(0.57, 0.18, warn) + 0.36*dive - 0.20*cos(phase)*drive - 0.40*tired
		var wing := _wings[i]
		wing.position = Vector3(s*0.19, 0.12, -0.11 if hind else 0.19)
		var flutter := Basis(Vector3.BACK, beat*s) * Basis(Vector3.UP, sweep*s) * Basis(Vector3.RIGHT, tilt)
		var fold := Basis(Vector3.UP, s * (0.41 if hind else 1.14)) * Basis(Vector3.RIGHT, 1.51)
		wing.basis = flutter.slerp(fold, rest)


func animate(time: float, bank: float, pitch: float, warn: float, dive: float, tired: float) -> void:
	var recoil := _kick*_hit_side
	_body.rotation = Vector3(pitch-0.133*_kick, 0.09*recoil, bank+0.16*recoil)
	_body.position = Vector3(0, 0.028*sin(time*21.4)+0.066*_kick, -0.13*_kick)
	_head.position = Vector3(0, 0.045+0.021*sin(time*8.8), 0.64)
	_head.rotation = Vector3(0.076*warn - 0.22*_kick, 0.046*sin(time*4.7), -0.51*bank-0.15*recoil)
	_tuck(time, warn, dive, 0, bank, tired)
	_stroke(time, warn, dive, tired, 0, bank)
	_sand.set_shader_parameter("brace", maxf(warn, absf(_kick)))
	_silk.set_shader_parameter("wet", _wet)
	_silk.set_shader_parameter("warning", maxf(warn, 0.58*absf(_kick)))


func doze() -> void:
	_open.hide()
	_closed.show()
	_sand.set_shader_parameter("brace", 0.0)
	_silk.set_shader_parameter("warning", 0.0)
	for part in [_body, _head] + _wings + _combs + _arms + _feet:
		_last_pose[part] = part.transform


func settle(time: float) -> void:
	var rest := smoothstep(0.0, 0.47, time)
	var wet := lerpf(_wet, 1.0, rest)
	_silk.set_shader_parameter("wet", wet)
	_sand.set_shader_parameter("wet", wet)
	_body.position = Vector3(0, 0.010 * sin(time*3.7), 0.0)
	_body.rotation = Vector3.ZERO
	_body.scale.y = 0.76
	_head.position = Vector3(0, 0.02, 0.62)
	_head.rotation = Vector3(0.13, -0.15, -0.09)
	_tuck(0, 0, 0, 1)
	_stroke(0, 0, 0, 0, 1)
	_fold_from_pose(rest)


func landed() -> void:
	_pool.show()
