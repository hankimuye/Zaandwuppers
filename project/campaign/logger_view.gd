extends "res://campaign/sand_guard_view.gd"
## Two foundry bells serve as fists. Lock their striking rims to the ground
## on impact and solve the elbows from the shoulders and bell handles.
const Sculpt := preload("res://campaign/logger_sculpt.gd")
var _metal := ShaderMaterial.new()
var _plates: Array[Node3D] = []
var _fists: Array[Node3D] = []
var _legs: Array[Node3D] = []
var _kick := 0.0
var _flash := 0.0


func _ready() -> void:
	_assemble(Sculpt.new().meshes())
	_metal.shader = preload("res://campaign/logger_metal.gdshader")
	_open.get_child(0).material_override = _metal
	_cast(_body, &"cuirass").scale.z = 0.83
	_cast(_head, &"crown")
	_piece(_head, &"beard")
	_piece(_closed, &"closed")
	for i in 2:
		_plates.append(_cast(self, &"plate"))
		_fists.append(_cast(self, &"hammer"))
		_feet.append(_piece(self, &"foot"))
		_cast(_feet[i], &"gaiter")
		for joint in 2:
			_arms.append(_piece(self, &"link"))
			_legs.append(_piece(self, &"link"))
	_body.add_child(hand)
	hand.position = Vector3(0,-0.93,1.65)
	_blob(_pool,Vector3(0,0.018,0),Vector3(3.21,0.03,2.52),Color("458991"))
	animate(0.0,0.0,Vector3.ZERO,0.0,0.0,0.0)


func _cast(parent: Node3D, id: StringName) -> MeshInstance3D:
	var part := _piece(parent,id)
	part.material_override = _metal
	return part


func body_pose() -> Transform3D:
	return _body.transform.orthonormalized()


func head_pose() -> Transform3D:
	return (_body.transform * _head.transform).orthonormalized()


func fist_pose(i: int) -> Transform3D:
	return _fists[i].transform


func glance() -> void:
	_flash = 1.0


func advance_hit(delta: float) -> void:
	_hit_phase = minf(1.0,_hit_phase + delta / HIT_SECONDS)
	_kick = _hit_weight * sin(_hit_phase*TAU) * (1.0-_hit_phase)
	_flash = maxf(0.0,_flash-5.8*delta)
	_metal.set_shader_parameter("flash",_flash*_flash)
	_metal.set_shader_parameter("wet",_wet)


func _link(part: Node3D, a: Vector3, b: Vector3, radius := 1.0) -> void:
	var axis := b-a
	var up := Vector3.BACK if absf(axis.normalized().y) > 0.94 else Vector3.UP
	var frame := Basis.looking_at(axis,up,true)
	part.transform = Transform3D(frame.scaled_local(Vector3(radius,radius,axis.length())),a)


func _hammer(i: int, step: float, lift: float, slam: float, rest := 0.0) -> void:
	var s := i*2 - 1
	var shoulder := _body.transform * Vector3(s*0.869,0.48,0.006)
	var plate := _plates[i]
	plate.position = shoulder
	plate.rotation.z = s * (-0.43 - lift*(1.0-slam)*0.82)
	var fist := _fists[i]
	var dropped := Vector3(s*1.354,0.843+absf(step)*0.13,0.52-step*0.288)
	var raised := Vector3(s*1.065,4.145,-0.05)
	var planted := Vector3(s*0.62,0.55,1.65)
	var reach := raised.lerp(planted, slam)
	# Sweep over the shoulder and carry the striking faces forward in arcs.
	reach.z += sin(slam*PI)*1.48
	reach.x += s*sin(slam*PI)*0.28
	fist.position = dropped.lerp(reach, lift)
	fist.position.x += s*sin(lift*PI)*0.587*(1.0-slam)
	fist.position.z += sin(lift*PI)*0.971*(1.0-slam)
	fist.position = fist.position.lerp(Vector3(1.18*s,0.545,0.73),rest)
	fist.rotation = Vector3(lerpf(-0.54-step*0.22,-2.81*(1.0-slam),lift),
			0.26*s,0.14*s*(1.0-lift))*(1.0-rest)
	var wrist := fist.transform * (Vector3.UP * 0.376)
	var mid := shoulder.lerp(wrist,0.52)
	var axis := shoulder.direction_to(wrist)
	var pole := Vector3(s*0.759,-0.13,-0.83).slide(axis).normalized()
	var elbow := mid + pole*sqrt(maxf(0.0,0.904*0.904-0.25*shoulder.distance_squared_to(wrist)))
	_link(_arms[i*2],shoulder,elbow)
	_link(_arms[i*2+1],elbow,wrist)


func _leg(i: int, stride: float, pace: float, heading: Vector3, braced: float) -> void:
	var s := i*2-1
	var foot := _feet[i]
	var shift := heading * clampf(sin(stride)*1.23,-1,1) * pace * 0.348
	var raise := maxf(0.0,cos(stride)) * pace
	foot.position = Vector3(s*(0.466+0.07*braced),0.17*raise,0.087*s)+shift
	foot.rotation = Vector3(0.23*raise*cos(stride+1.43),s*0.201,0)
	var hip := _body.transform * Vector3(s*0.387,-0.55,0.0)
	var ankle := foot.position + Vector3.UP*0.31
	var knee := hip.lerp(ankle,0.53) + Vector3(s*0.09,0.011,0.147+0.101*raise+0.22*braced)
	_link(_legs[2*i],hip,knee,0.77)
	_link(_legs[2*i+1],knee,ankle,0.91)


func animate(time: float, travel: float, motion: Vector3, lift: float, slam: float, exposed: float) -> void:
	var rise := lift * (1.0-slam)
	var low := lift * slam
	var pace := minf(1.0, motion.length()*0.59) * (1.0-lift)
	var phase := travel * TAU / 1.84
	var breathe := sin(3.4*time)*0.034
	var sway := sin(phase-0.85)*pace
	var hit := _kick + _flash * 0.26
	_body.rotation = Vector3(0.57*low-0.18*rise-0.16*hit,0.106*sway,
			0.071*sway+0.088*_hit_side*hit)
	_body.position = Vector3(0.078*sway,1.63+breathe+0.045*sin(2*phase)*pace+0.119*rise-0.42*low,
			-0.07+0.19*low-0.063*hit)
	_head.position = Vector3(0,0.87-0.054*rise,0.61+0.125*low-0.096*hit)
	_head.rotation = Vector3(0.09+0.33*rise-0.72*low-0.15*hit,
			-0.09*sway+0.059*sin(2.42*time),_hit_side*0.14*hit)
	for i in 2:
		var stride := phase + PI*i
		_leg(i,stride,pace,motion.normalized(),low)
		_hammer(i,sin(stride)*pace,lift,slam)
	_metal.set_shader_parameter("heat",rise)
	_metal.set_shader_parameter("cooling",exposed)


func doze() -> void:
	_open.hide()
	_closed.show()
	_metal.set_shader_parameter("heat",0.0)
	_metal.set_shader_parameter("flash",0.0)
	_metal.set_shader_parameter("cooling",0.0)
	for part in [_body,_head]+_plates+_fists+_arms+_legs+_feet:
		_last_pose[part] = part.transform


func settle(time: float) -> void:
	var rest := smoothstep(0.0,0.72,time)
	var wet := lerpf(_wet,1.0,rest)
	_sand.set_shader_parameter("wet",wet)
	_metal.set_shader_parameter("asleep",rest)
	_metal.set_shader_parameter("wet",wet)
	_body.position = Vector3(0,0.52+0.016*sin(time*3.1),-0.17)
	_body.scale = Vector3(1.0,0.52,1.0)
	_body.rotation = Vector3(0.11,0,0.03)
	_head.position = Vector3(0,0.95,0.63)
	_head.rotation = Vector3(0.32,0.08,-0.245)
	for i in 2:
		_leg(i,0,0,Vector3.ZERO,1.0)
		_hammer(i,0,0,0,1.0)
	_pool.visible = time >= 0.25
	_fold_from_pose(rest)
