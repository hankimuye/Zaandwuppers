extends "res://campaign/sand_guard_view.gd"
## Seven articulated walking segments between a head shield and a tail
## shield. Locomotion, attack and recovery all use the encounter clock.
const Sculpt := preload("res://campaign/beddezeiker_sculpt.gd")
const TURN := TAU / 9.0
const STEP := 0.235
var _shell: Array[Node3D] = []
var _feelers: Array[Node3D] = []
var _mask := Node3D.new()
var _soft: Node3D
var _clock := 0.0
var _last_stride := 0.0
var _kick := 0.0
var _opening := 0.0
var _righting := false


func _ready() -> void:
	_assemble(Sculpt.new().meshes())
	_head.add_child(_mask)
	_mask.add_child(hand)
	_open.reparent(_mask, false)
	_closed.reparent(_mask, false)
	_piece(_mask, &"face")
	_piece(_closed, &"closed")
	for s in [-1, 1]:
		var whisker := _piece(_mask, &"feeler")
		whisker.position = Vector3(s * 0.265, 0.188, 0.121)
		_feelers.append(whisker)
	_soft = _piece(_body, &"belly")
	for i in 9:
		_shell.append(_piece(_body, &"shield"))
	for i in 14:
		_arms.append(_piece(_body, &"leg"))
		_feet.append(_piece(_body, &"claw"))
	_blob(_pool, Vector3(0, 0.012, 0), Vector3(2.26, 0.018, 2.56), Color("46848d"))
	animate(0.0, 0.0, 0.0, 0.0, 0.0)


func head_pose() -> Transform3D:
	return (_body.transform * _head.transform * _mask.transform).orthonormalized()


func belly_pose() -> Transform3D:
	var frame := _body.transform * _soft.transform
	frame.origin -= frame.basis.y * 0.127
	return frame.orthonormalized()


func glance() -> void:
	# A splash on the hard shell shivers the shields without darkening the sand.
	_hit_phase = 0.0
	_hit_weight = 0.57
	_hit_side *= -1.0


func advance_hit(delta: float) -> void:
	_hit_phase = minf(1.0, _hit_phase + delta / HIT_SECONDS)
	_kick = _hit_weight * sin(_hit_phase * TAU) * (1.0 - _hit_phase)


func _span(part: Node3D, a: Vector3, b: Vector3, side: int) -> void:
	var axis := b - a
	# Follow the transverse hinge through a vertical step. Switching up
	# vectors at the bottom of the stride used to twist the knee cap.
	var up := Vector3.BACK.cross(axis) * side
	if up.length_squared() < 0.000001:
		up = Vector3.UP
	var frame := Basis.looking_at(axis, up, true)
	part.transform = Transform3D(frame.scaled_local(Vector3(1, 1, axis.length())), a)


# Each hinge follows a circular arc of fixed pitch. As the two ends of the
# spine meet underneath, the overlapping lips slide apart to fill the rim.
func _curve(i: int, tuck: float) -> Transform3D:
	var pitch := lerpf(0.106, TURN, tuck)
	var radius := lerpf(STEP / pitch, Sculpt.HINGE, tuck * tuck)
	var axis := Basis(Vector3.RIGHT, i * pitch)
	var shift := Vector3.UP * lerpf(0.0, Sculpt.HINGE, tuck)
	return Transform3D(axis, shift + (axis.y - Vector3.UP) * radius)


func _plates(tuck: float, relax: float) -> void:
	for i in _shell.size():
		var j := i - 4
		var end := float(j * j) / 16.0
		var frame := _curve(j, tuck)
		var pulse := _kick * (0.023 + 0.032 * sin(i * 1.8))
		var w := lerpf(0.94 - 0.321 * end, 1.0, tuck)
		var h := lerpf(1.0 - 0.295 * end, 1.0, tuck)
		var l := lerpf(0.545 - 0.133 * end, 1.0, tuck)
		frame.origin += frame.basis.y * (pulse + 0.02 * end * (1.0 - tuck))
		frame.basis = frame.basis.scaled_local(Vector3(w, h - 0.19 * relax, l))
		_shell[i].transform = frame


func _face_pose(time: float, tuck: float, relax: float) -> void:
	var fold := smoothstep(0.22, 0.91, tuck)
	_mask.position = Vector3(0, -0.061 - 0.098 * relax, 0.888 - 0.29 * fold)
	_mask.position.y += (0.024 * sin(time * 4.7) - 0.12 * fold) * (1.0 - relax)
	_mask.rotation = Vector3(-0.2 + 0.64 * fold + relax * 0.57 - _kick * 0.26,
			0.054 * sin(time * 3.4) + _kick * _hit_side * 0.17, _kick * 0.12)
	_mask.scale = Vector3.ONE * (1.0 - 0.74 * fold)
	_mask.visible = tuck < 0.82
	for i in 2:
		var s := i * 2 - 1
		var flick := sin(time * 5.2 + 2.6 * i)
		var sweep := Vector3(s * (0.54 + 0.19 * flick), 0.61 - 0.26 * flick, 0.36)
		sweep = sweep.lerp(Vector3(0.31 * s, 0.02, -1), fold)
		sweep = sweep.lerp(Vector3(0.82 * s, -1.05, -0.33), _opening)
		sweep = sweep.lerp(Vector3(0.83 * s, -0.43, 0.42), relax)
		_feelers[i].basis = Basis.looking_at(sweep, Vector3.UP, true)


func _walk(time: float, stride: float, tuck: float, open: float, rest: float) -> void:
	var folded := smoothstep(0.22, 0.64, tuck)
	if folded >= 1.0:
		if _feet[0].visible:
			for i in 14:
				_feet[i].hide()
				_arms[i].hide()
		return
	var walking := not is_equal_approx(stride, _last_stride)
	var kick := open * (1.0 - rest)
	for i in 14:
		var j := (i >> 1) - 3
		var side := (i % 2) * 2 - 1
		var phase := stride * TAU / 0.55 + j * 2.36 + PI * (i % 2)
		var reach := -cos(phase) * 0.124 if walking else 0.0
		var lift := maxf(sin(phase), 0.0) * 0.135 if walking else 0.0
		var twitch := sin(time * 14.0 + phase)
		var foot := Vector3(side * (0.858 - 0.015 * j * j), -_body.position.y, j * 0.285 + reach)
		foot.y += lift + kick * (0.096 * twitch + 0.186)
		foot.x += side * (0.13 * twitch * kick - 0.18 * rest)
		var knee := Vector3(side * (0.751 - 0.013 * j * j), -0.221 + lift, j * 0.24 + 0.38 * reach)
		knee.y += 0.159 * twitch * kick + 0.042 * rest
		var hinge := _curve(j, tuck)
		var hip := hinge * Vector3(0.376 * side, -0.072, 0)
		knee = knee.lerp(hinge * Vector3(0.382 * side, -0.161, 0), folded)
		foot = foot.lerp(hinge * Vector3(0.177 * side, -0.249, 0.04), folded)
		_span(_arms[i], hip, knee, side)
		_span(_feet[i], knee, foot, side)
		if not _feet[i].visible:
			_feet[i].show()
			_arms[i].show()
	_last_stride = stride


func animate(time: float, stride: float, curl: float, spin: float, opening: float) -> void:
	_clock = time
	var flip := smoothstep(0.0, 0.61, opening)
	var spread := smoothstep(0.34, 0.96, opening)
	var tuck := curl * (1.0 - spread)
	var fidget := sin(time * 9.0) * opening
	# Roll through the shortest arc onto the back, then wave the legs.
	if opening != _opening:
		_righting = opening < _opening
	_opening = opening
	# On the way back the guard resets the underlying wheel angle. Always
	# return to upright, even if its resting angle was nearly a half turn.
	var start := 0.0 if _righting and opening > 0 else spin
	var angle := lerp_angle(start, PI - 0.41, flip)
	_body.position = Vector3(0, 0.67 + 0.17 * curl - 0.16 * spread - 0.068 * sin(spread * PI), 0)
	_body.position.y += 0.015 * sin(time * 6.1) * (1.0 - curl) + 0.047 * _kick + 0.039 * sin(tuck * PI)
	_body.rotation = Vector3(angle + 0.025 * fidget - 0.083 * _kick, 0,
			0.105 * fidget + 0.151 * _hit_side * _kick)
	_sand.set_shader_parameter("brace", tuck + maxf(_kick, 0.0) * 2.8)
	_soft.visible = tuck < 0.92
	_soft.scale = Vector3(1, 1, 1.0 - 0.6 * tuck)
	_soft.position = Vector3(0, 0.026 * fidget - 0.125 * spread, 0)
	_plates(tuck, 0.0)
	_walk(time, stride, tuck, opening, 0.0)
	_face_pose(time, tuck, 0.0)


func doze() -> void:
	_open.hide()
	_closed.show()
	_sand.set_shader_parameter("brace", 0.0)
	for part in [_body, _soft, _mask] + _shell + _arms + _feet + _feelers:
		_last_pose[part] = part.transform


func settle(time: float) -> void:
	var rest := smoothstep(0.0, 0.55, time)
	# Sleep shell-up, visibly different from the brief kicking recovery.
	_sand.set_shader_parameter("wet", lerpf(_wet, 1.0, rest))
	_body.position = Vector3(0, 0.415 + 0.012 * sin(time * 3.4), 0)
	_body.rotation = Vector3(0, 0, 0.12)
	_mask.show()
	_soft.show()
	_soft.scale = Vector3.ONE
	_soft.position.y = 0.0
	_plates(0.0, 1.0)
	_walk(_clock, _last_stride, 0, 0, 1.0)
	_face_pose(_clock, 0.0, 1.0)
	_fold_from_pose(rest)
	_pool.visible = time > 0.17
