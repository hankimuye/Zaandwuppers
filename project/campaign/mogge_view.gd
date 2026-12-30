extends "res://campaign/sand_guard_view.gd"
## Short, fast wing strokes give way to a high held V as the siphon unfolds.
## The two moving water targets use precisely the same hinges as the wings.
const Sculpt := preload("res://campaign/mogge_sculpt.gd")
var _wings: Array[Node3D] = []
var _glass := ShaderMaterial.new()
var _socket: Node3D
var _needle: Node3D
var _kick := 0.0


func _ready() -> void:
	_assemble(Sculpt.new().meshes())
	_piece(_body, &"thorax")
	_piece(_head, &"mask")
	_piece(_closed, &"closed")
	_socket = _piece(_head, &"socket")
	_needle = _piece(_socket, &"needle")
	_needle.add_child(hand)
	hand.position.z = 0.286
	_glass.shader = preload("res://campaign/mogge_glass.gdshader")
	_open.get_child(0).material_override = _glass
	for i in 2:
		var wing := _piece(_body, StringName("wing%d" % i))
		wing.material_override = _glass
		_wings.append(wing)
		for j in 3:
			_arms.append(_piece(_body, &"thigh"))
			_feet.append(_piece(_body, &"shin"))
	_blob(_pool, Vector3(0,-0.241,-0.087), Vector3(1.38,0.021,1.90), Color("398697"))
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
	part.transform = Transform3D(frame.scaled_local(Vector3(1,1,axis.length())), a)


func _tuck(time: float, warn: float, thrust: float, tired: float, rest: float) -> void:
	var reach := maxf(warn,thrust)
	_socket.position = Vector3(0,-0.11,0.19)
	_socket.rotation.x = lerpf(0.88+0.27*tired,0.0,reach) + 0.18*_kick
	_socket.rotation.x = lerpf(_socket.rotation.x,0.23,rest)
	_needle.position.z = 0.035 + 0.183*reach
	for i in 2:
		var s := i*2 - 1
		for row in 3:
			var index := 3*i+row
			var swing := sin(13.7*time + index*0.93)*0.044*(1.0-rest)
			var hip := Vector3(s*0.18,-0.126,0.174-0.171*row)
			var knee := Vector3(s*(0.38+0.064*row),-0.17+swing-0.08*tired,hip.z+0.15-0.155*row)
			var foot := Vector3(s*(0.28+0.177*row),-0.51+swing-0.08*tired,knee.z+0.201-0.181*row)
			foot.z += 0.15*warn - 0.37*thrust
			foot.y += 0.112*warn + 0.08*thrust
			knee.z -= 0.17*thrust
			knee.y = lerpf(knee.y,-0.042,rest)
			foot.y = lerpf(foot.y,-0.31,rest)
			foot.x += s*(0.17*rest+0.093*warn)
			_span(_arms[index],hip,knee)
			_span(_feet[index],knee,foot)


func _stroke(time: float, warn: float, thrust: float, tired: float, rest: float) -> void:
	var wave := sin(time*47.7)
	for i in 2:
		var s := i*2 - 1
		var beat := lerpf(0.215+0.38*wave,-0.067+0.133*wave,tired)
		beat = lerpf(beat,0.70+0.079*wave,warn)
		beat = lerpf(beat,0.13+0.16*wave,thrust) + s*_hit_side*_kick*0.31
		var sweep := 0.237 + 0.113*wave + 0.68*thrust
		var tilt := 0.64-0.31*warn + 0.38*thrust - 0.225*cos(time*47.7)
		var wing := _wings[i]
		wing.position = Vector3(s*0.241,0.126,0.018)
		var flutter := Basis(Vector3.BACK,beat*s) * Basis(Vector3.UP,sweep*s) * Basis(Vector3.RIGHT,tilt)
		var fold := Basis(Vector3.UP,s*1.35) * Basis(Vector3.RIGHT,1.48)
		wing.basis = flutter.slerp(fold,rest)


func animate(time: float, bank: float, pitch: float, warn: float, thrust: float, tired: float) -> void:
	var recoil := _kick*_hit_side
	_body.rotation = Vector3(pitch-0.19*_kick,0.11*recoil,bank+0.23*recoil)
	_body.position = Vector3(0,0.013*sin(time*23.85)+0.061*_kick,-0.104*_kick)
	_head.position = Vector3(0,0.032+0.011*sin(time*8.2),0.43)
	_head.rotation = Vector3(0.14*tired-0.18*_kick,0.069*sin(time*5.2)*(1.0-maxf(warn,thrust)),-0.55*bank)
	_tuck(time,warn,thrust,tired,0)
	_stroke(time,warn,thrust,tired,0)
	_sand.set_shader_parameter("brace",maxf(warn,absf(_kick)))
	_glass.set_shader_parameter("wet",_wet)
	_glass.set_shader_parameter("warning",maxf(maxf(warn,thrust),0.64*absf(_kick)))


func doze() -> void:
	_open.hide()
	_closed.show()
	_sand.set_shader_parameter("brace",0.0)
	_glass.set_shader_parameter("warning",0.0)
	for part in [_body,_head,_socket,_needle] + _wings + _arms + _feet:
		_last_pose[part] = part.transform


func settle(time: float) -> void:
	var rest := smoothstep(0.0,0.42,time)
	var wet := lerpf(_wet,1.0,rest)
	_glass.set_shader_parameter("wet",wet)
	_sand.set_shader_parameter("wet",wet)
	_body.transform = Transform3D(Basis.from_scale(Vector3(1,0.77,1)),Vector3.ZERO)
	_head.position = Vector3(0,0.012,0.43)
	_head.rotation = Vector3(0.071,-0.19,-0.12)
	_tuck(0,0,0,0,1)
	_stroke(0,0,0,0,1)
	_fold_from_pose(rest)


func landed() -> void:
	_pool.show()
