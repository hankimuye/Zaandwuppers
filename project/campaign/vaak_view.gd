extends "res://campaign/sand_guard_view.gd"
## Joint poses are in local space. The same palm that lifts the sand
## gives the attack its release point. Recoil turns only the head.
const Sculpt := preload("res://campaign/vaak_sculpt.gd")
const FACE := Vector3(0, 5.55, 0.28)
var _palms: Array[Node3D] = []
var _kick := 0.0


func _ready() -> void:
	hand.free()
	_assemble(Sculpt.new().meshes())
	_sand.shader = preload("res://campaign/vaak_velvet.gdshader")
	_piece(_head, &"face")
	_piece(_closed, &"closed")
	_piece(_body, &"robe")
	for s in [-1, 1]:
		_arms.append(_piece(_body, &"arm"))
		_arms.append(_piece(_body, &"cuff"))
		_palms.append(_piece(_body, &"left" if s < 0 else &"right"))
	_blob(_pool, Vector3(0, 0.018, 0), Vector3(4.5, 0.034, 3.8), Color("427f92"))
	command(0, 0, 0, 1)


func head_center() -> Vector3:
	return _body.transform * _head.position


func splash_center() -> Vector3:
	return _body.transform * Vector3(0, 3.15, 0)


func hand_center(side: float) -> Vector3:
	return _body.transform * (_palms[int(side > 0)].position + Vector3(0, 0.76, 0.60))


func advance_hit(delta: float) -> void:
	_hit_phase = minf(1.0, _hit_phase + delta / HIT_SECONDS)
	_kick = _hit_weight * sin(_hit_phase * TAU) * (1.0 - _hit_phase)


func _span(part: Node3D, a: Vector3, b: Vector3) -> void:
	var axis := b - a
	var basis := Basis.looking_at(axis, Vector3.RIGHT, true)
	part.transform = Transform3D(basis.scaled_local(Vector3(1, 1, axis.length())), a)


func command(time: float, wind: float, release: float, side: float, rest := 0.0) -> void:
	var lift := smoothstep(0, 0.76, wind)
	var throw := smoothstep(0.76, 1, wind)
	var snap := sin(release * PI)
	if release > 0.0:
		lift = 1.0 - smoothstep(0.26, 1, release)
		throw = 1.0
	var breath := sin(time * 2.4)
	_sand.set_shader_parameter("charge", wind)
	_head.rotation = Vector3(0.14 + 0.035 * breath - 0.23 * _kick, 0.12 * _hit_side * _kick,
			0.04 * breath + 0.15 * _hit_side * _kick)
	_head.position = FACE + Vector3(0, 0.045 * breath, -0.22 * _kick - 0.08 * lift)
	for i in 2:
		var s := float(i * 2 - 1)
		var rise := lift if side == s else 0.0
		var follow := snap if side == s else 0.0
		var joint := Vector3(s * 1.34, 4.26, 0)
		var elbow := Vector3(s * 2, 3.28, 0.12)
		var palm := Vector3(s * 2.27, 3.17 + breath * 0.105, 1.29)
		var raised := Vector3(s * 2.49, 4.57, -0.28)
		var drawn := Vector3(s * 2.68, 5.73, -0.58)
		elbow = elbow.lerp(raised.lerp(Vector3(1.76 * s, 4.75, 1.10), throw), rise)
		palm = palm.lerp(drawn.lerp(Vector3(1.95 * s, 4.92, 2.38), throw), rise)
		elbow.y -= follow * 0.50 + rest * 0.10
		palm.y -= follow * 1.13 + rest * 0.75
		palm.z += sin(throw * PI) * rise * 0.50
		palm.y += sin(throw * PI) * rise * 0.73
		_span(_arms[i*2], joint, elbow)
		_span(_arms[i*2+1], elbow, palm)
		_palms[i].position = palm
		_palms[i].rotation = Vector3(0.13 + follow * 0.85 + rest * 0.7, 0.35 * s, -0.14 * s)


func doze() -> void:
	_open.hide()
	_closed.show()
	_kick = 0


func settle(time: float) -> void:
	var t := smoothstep(0, 1.25, time)
	command(time, 0, 0, 1, t)
	_head.rotation.x += t * (0.24 + sin(time * 2.6) * 0.055)
	_head.rotation.z += t * 0.28
	_head.position += Vector3(0, -0.22, 0.63) * t
	_body.scale.y = 1 - t * (0.31 + sin(time * 2.6) * 0.013)
	_pool.visible = time > 0.34
	_sand.set_shader_parameter("wet", lerpf(_wet, 1.0, t))
