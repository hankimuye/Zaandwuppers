extends "res://campaign/sand_guard_view.gd"
## Six legs in alternating tripods. The pincers ride the last abdominal segment,
## so changing the spinal arch sweeps both claws through a single continuous arc.
const Sculpt := preload("res://campaign/oorwurm_sculpt.gd")
const PITCH := 0.273
var _tail: Array[Node3D] = []
var _forceps: Array[Node3D] = []
var _feelers: Array[Node3D] = []
var _kick := 0.0
var _last_stride := 0.0


func _ready() -> void:
	_assemble(Sculpt.new().meshes())
	_piece(_body, &"thorax")
	_piece(_head, &"mask")
	_head.add_child(hand)
	_piece(_closed, &"closed")
	for i in 7:
		_tail.append(_piece(_body, &"ring"))
	for s in [-1, 1]:
		_forceps.append(_piece(_body, &"left" if s < 0 else &"right"))
		_feelers.append(_piece(_head, &"feeler"))
		for i in 3:
			_arms.append(_piece(_body, &"thigh"))
			_feet.append(_piece(_body, &"shin"))
	_blob(_pool, Vector3(0, 0.013, -0.59), Vector3(2.41, 0.022, 3.96), Color("46848d"))
	animate(0.0, 0.0, 0.0, 0.0, 0.0)


func body_pose() -> Transform3D:
	return _body.transform.orthonormalized()


func head_pose() -> Transform3D:
	return (_body.transform * _head.transform).orthonormalized()


func advance_hit(delta: float) -> void:
	_hit_phase = minf(1.0, _hit_phase + delta / HIT_SECONDS)
	_kick = _hit_weight * sin(_hit_phase * TAU) * (1.0 - _hit_phase)


func _span(part: Node3D, start: Vector3, end: Vector3) -> void:
	var offset := end - start
	var frame := Basis.looking_at(offset, Vector3.UP, true)
	part.transform = Transform3D(frame.scaled_local(Vector3(1, 1, offset.length())), start)


func _walk(stride: float, brace: float, rest: float) -> void:
	var walking := not is_equal_approx(stride, _last_stride)
	var to_body := _body.transform.affine_inverse()
	for i in 6:
		var s := -1.0 if i < 3 else 1.0
		var row := i % 3 - 1
		var phase := stride * TAU / 0.76 + (i % 2) * PI
		var reach := -0.186 * cos(phase) if walking else 0.0
		var lift := maxf(sin(phase), 0) * 0.172 if walking else 0.0
		var hip := Vector3(s * 0.34, -0.105, row * 0.303)
		var knee := Vector3(s * (0.763 + 0.12 * brace), 0.055, row * 0.588 + reach * 0.46)
		knee.y += lift * 0.63 + 0.08 * row + 0.062 * brace - 0.133 * rest
		var foot := Vector3(s * (1.16 - 0.145 * absf(row) + 0.13 * brace), 0.03, row * 0.925 + reach)
		foot.y += lift
		_span(_arms[i], hip, knee)
		_span(_feet[i], knee, to_body * foot)
	_last_stride = stride


func _arch(time: float, strike: float, snap: float, rest: float) -> void:
	var base := lerpf(181.0, 95.0, strike)
	var tip := lerpf(77.0, -2.0, strike)
	var swing := (1.0 - strike) * sin(time * 4.7)
	var pivot := Vector3(0, -0.02, -0.53)
	var frame := Basis.IDENTITY
	for i in 7:
		var t := i / 6.0
		var bend := lerpf(base, tip + 6.0 * swing, t)
		bend = lerpf(bend, 172.0, rest)
		frame = Basis(Vector3.RIGHT, -deg_to_rad(bend))
		var yaw := (0.104 * swing + 0.153 * _kick * _hit_side) * (1.0 - rest)
		frame = frame.rotated(Vector3.UP, yaw + 0.29 * rest * t)
		var size := 1.0 - 0.44 * t
		var shell := frame.scaled_local(Vector3(size, size, 1.0))
		_tail[i].transform = Transform3D(shell, pivot)
		pivot += frame.z * PITCH
	var spread := lerpf(0.27 + 0.063 * swing + 0.15 * strike, 0.0, snap)
	frame *= Basis(Vector3.RIGHT, deg_to_rad(29.0 - 9.0 * strike - 19.0 * rest))
	for i in 2:
		var s := 2 * i - 1
		var hinge := pivot + frame.x * s * 0.129
		_forceps[i].transform = Transform3D(frame * Basis(Vector3.UP, spread * s), hinge)


func _feel(time: float, attack: float, rest: float) -> void:
	var sway := sin(time * 5.1) * (1.0 - rest)
	_head.position = Vector3(0, 0.10 + 0.023 * sway - 0.062 * rest, 0.76)
	_head.rotation = Vector3(-0.15 + 0.22 * rest - 0.21 * _kick, 0.092 * sway, 0.147 * _hit_side * _kick)
	for i in 2:
		var s := i * 2 - 1
		var arc := sin(time * 7.4 + i * 2.35)
		var feeler := Vector3(s * (0.63 + 0.125 * arc + 0.267 * attack), 0.42 + 0.19 * arc, 0.51)
		feeler = feeler.lerp(Vector3(0.70 * s, -0.19, 0.17), rest)
		_feelers[i].position = Vector3(0.27 * s, 0.077, 0.195)
		_feelers[i].basis = Basis.looking_at(feeler, Vector3.UP, true)


func animate(time: float, stride: float, dive: float, strike: float, snap: float) -> void:
	_body.visible = dive < 1.0
	if not _body.visible:
		return
	_body.position = Vector3(0, 0.56 + 0.021 * sin(time * 7.7) - 0.065 * strike, 0.16 * strike)
	_body.position += Vector3(0, 0.072, -0.096) * _kick
	_body.rotation = Vector3(-0.104 * _kick, 0, _hit_side * 0.11 * _kick)
	_walk(stride, strike, 0.0)
	_arch(time, strike, snap, 0.0)
	_feel(time, strike, 0.0)
	_body.rotation.x += 0.37 * sin(dive * PI)
	_body.position.y -= 3.32 * dive
	_sand.set_shader_parameter("brace", maxf(strike, absf(_kick)))


func doze() -> void:
	_open.hide()
	_closed.show()
	_body.show()
	_sand.set_shader_parameter("brace", 0.0)
	for part in [_body, _head] + _tail + _forceps + _feelers + _arms + _feet:
		_last_pose[part] = part.transform


func settle(time: float) -> void:
	var rest := smoothstep(0.0, 0.54, time)
	_sand.set_shader_parameter("wet", lerpf(_wet, 1.0, rest))
	_body.position = Vector3(0, 0.316 + 0.013 * sin(time * 3.4), 0)
	_body.rotation = Vector3.ZERO
	_body.scale.y = 0.83
	_walk(_last_stride, 0.0, 1.0)
	_arch(0, 0, 1.0, 1.0)
	_feel(0, 0, 1.0)
	_fold_from_pose(rest)
	_pool.visible = time > 0.19
