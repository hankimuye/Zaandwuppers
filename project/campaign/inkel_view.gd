extends "res://campaign/sand_guard_view.gd"
## An articulated crab carries the scallop by its hinge. Only the guard's
## simulation advances the warning, scuttle, water deflections and collapse.
const Sculpt := preload("res://campaign/inkel_sculpt.gd")
var _shell := Node3D.new()
var _valve := ShaderMaterial.new()
var _stalks: Array[Node3D] = []
var _sockets: Array[Node3D] = []
var _grips: Array[Node3D] = []
var _droplets: Array[Node3D] = []
var _kick := 0.0
var _splash := 0.0


func _ready() -> void:
	_assemble(Sculpt.new().meshes())
	_piece(_body,&"abdomen")
	_piece(_head,&"face")
	add_child(_shell)
	_shell.add_child(hand)
	hand.position = Vector3(0,-0.41,0.31)
	_valve.shader = preload("res://campaign/inkel_shell.gdshader")
	_piece(_shell,&"fan").material_override = _valve
	_piece(_shell,&"hinge").material_override = _valve
	for i in 2:
		var s := i*2 - 1
		_stalks.append(_piece(_head,&"stalk"))
		var socket := _piece(_head,&"socket")
		_sockets.append(socket)
		if i == 0:
			_open.reparent(socket,false)
			_closed.reparent(socket,false)
			_piece(_closed,&"closed")
		else:
			_piece(socket,&"eyes")
			_piece(socket,&"closed").hide()
		_grips.append(_piece(_shell,StringName("grip%d" % s)))
		_grips[i].position = Vector3(s*0.749,-0.565,-0.062)
		for j in 5:
			_arms.append(_piece(self,&"thigh"))
			_feet.append(_piece(self,&"shin"))
	for i in 10:
		var drop := _blob(_shell,Vector3.ZERO,Vector3.ONE,Color("56d8f8") if i%2 else Color("cefaff"))
		drop.hide()
		_droplets.append(drop)
	_blob(_pool,Vector3(0,0.014,0.0),Vector3(2.4,0.024,2.1),Color("46848d"))
	animate(0.0,0.0,Vector3.ZERO,0.0,0.0,0.0)


func body_pose() -> Transform3D:
	return _body.transform.orthonormalized()


func head_pose() -> Transform3D:
	return (_body.transform * _head.transform).orthonormalized()


func shield_pose() -> Transform3D:
	return _shell.transform


func shield_hull() -> PackedVector3Array:
	return Sculpt.hull


func glance() -> void:
	_splash = 1.0


func advance_hit(delta: float) -> void:
	_hit_phase = minf(1.0,_hit_phase + delta / HIT_SECONDS)
	_kick = _hit_weight * sin(_hit_phase*TAU) * (1.0-_hit_phase)
	if _splash > 0.0:
		_splash = maxf(0.0,_splash-delta*3.4)
		_valve.set_shader_parameter("splash",_splash)
		var t := 1.0-_splash
		for i in _droplets.size():
			var a := i*TAU/_droplets.size()
			var drop := _droplets[i]
			var launch := Vector3(cos(a),sin(a)+0.49,0.53+0.24*sin(3*a))
			drop.visible = _splash > 0.0
			drop.position = Vector3(0,-0.09,0.22)+launch*(0.104+1.18*t)-Vector3.UP*t*t*0.61
			drop.basis = Basis.looking_at(launch-Vector3.UP*t,Vector3.UP,true)
			drop.scale = Vector3(0.094,0.092,0.26)*sqrt(_splash)


func _span(part: Node3D, a: Vector3, b: Vector3, radius := 1.0) -> void:
	var axis := b-a
	var up := Vector3.BACK if absf(axis.normalized().y) > 0.96 else Vector3.UP
	var frame := Basis.looking_at(axis,up,true)
	part.transform = Transform3D(frame.scaled_local(Vector3(radius,radius,axis.length())),a)


func _legs(travel: float, velocity: Vector3, warn: float, open: float, rest: float) -> void:
	var pace := minf(1.0,velocity.length()*0.49)
	for i in 2:
		var s := i*2 - 1
		for j in 4:
			var index := 5*i+j
			var a := PI*(j+i)+travel*TAU/0.85
			var lift := maxf(sin(a),0.0)*0.194*pace
			var shift := velocity.normalized()*0.19*cos(a)*pace
			var hip := _body.transform * Vector3(s*0.47,0.0,0.264-0.174*j)
			var knee := Vector3(s*(0.912+0.12*sin(j*1.07)),0.746+lift*0.68,0.45-0.387*j)
			knee += shift*0.4
			knee.y -= 0.147*warn+0.067*open+0.442*rest
			var foot := Vector3(s*(1.056+0.113*sin(j*1.07)),lift,0.57-0.52*j)+shift
			foot.x += s*(0.085*warn-0.229*rest)
			_span(_arms[index],hip,knee)
			_span(_feet[index],knee,foot)
		var elbow := Vector3(s*0.89,0.678-0.216*open+0.024*warn,0.18)
		var shoulder := _body.transform * Vector3(s*0.468,0.104,0.225)
		var wrist := _shell.transform * _grips[i].position
		_span(_arms[5*i+4],shoulder,elbow,1.45)
		_span(_feet[5*i+4],elbow,wrist,1.69)


func _eyes(time: float, tuck: float, rest: float) -> void:
	for i in 2:
		var s := i*2-1
		var point := Vector3(s*(0.693-0.291*tuck),0.61-0.334*tuck,0.085)
		point.y += 0.029*sin(time*4.8+i*2.1)*(1.0-rest)
		point.z += 0.119*tuck
		_span(_stalks[i],Vector3(0.269*s,0.169,0.127),point)
		_sockets[i].position = point
		_sockets[i].rotation = Vector3(0.031+0.19*rest,s*0.246,s*(0.29-0.17*tuck))


func animate(time: float, travel: float, local_velocity: Vector3, windup: float, shove: float, opening: float) -> void:
	var warning := maxf(windup,shove)
	var breathe := 0.021*sin(time*4.8)
	var block := sin(_splash*PI*2.0)*_splash
	_body.position = Vector3(0,0.65+breathe-0.1*warning-0.05*opening,-0.12-0.079*_kick)
	_body.rotation = Vector3(-0.109*_kick,0.083*_kick*_hit_side,0.123*_kick*_hit_side)
	_head.position = Vector3(0,0.55+breathe,0.12+0.09*opening)
	_head.rotation = Vector3(0.18*opening-0.17*_kick,0.053*sin(3.0*time),0.09*_kick)
	_eyes(time,warning+0.53*opening,0.0)
	var tilt := opening*1.464-0.07*windup+0.057*block
	_shell.rotation = Vector3(tilt,0.066*block,0.023*sin(3.0*time)+0.08*block)
	_shell.position = Vector3(0,0.16+breathe-0.075*warning,0.78-0.087*windup+0.089*shove)
	_shell.position += _shell.basis.y*0.86
	_legs(travel,local_velocity,warning,opening,0.0)
	_sand.set_shader_parameter("brace",warning)
	_valve.set_shader_parameter("warning",warning)


func doze() -> void:
	_open.hide()
	_closed.show()
	_sockets[1].get_child(0).hide()
	_sockets[1].get_child(1).show()
	_sand.set_shader_parameter("brace",0.0)
	_valve.set_shader_parameter("warning",0.0)
	for part in [_body,_head,_shell]+_stalks+_sockets+_arms+_feet:
		_last_pose[part] = part.transform


func settle(time: float) -> void:
	var rest := smoothstep(0.0,0.5,time)
	_sand.set_shader_parameter("wet",lerpf(_wet,1.0,rest))
	_body.position = Vector3(0,0.325+0.013*sin(3.4*time),-0.12)
	_body.rotation = Vector3(0.06,0.0,0.08)
	_body.scale = Vector3(1.08,0.66,1.0)
	_head.position = Vector3(0,0.401,0.19)
	_head.rotation = Vector3(0.38,0.16,-0.25)
	_shell.rotation = Vector3(1.48,-0.38,0)
	_shell.position = Vector3(-0.27,0.221,1.18)
	_eyes(time,1.0,1.0)
	_legs(0,Vector3.ZERO,0,1,1)
	_fold_from_pose(rest)
	_pool.visible = time >= 0.17
