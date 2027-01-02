extends "res://campaign/sand_guard_view.gd"
## Leg reach is measured from the hip to a planted ankle. The knees swing out
## when the jumper sinks, then draw up under the chest in flight.
const Sculpt := preload("res://campaign/zaandwupper_sculpt.gd")
const LEG := 0.497
const STRIDE := 0.69
static var _cloth: StandardMaterial3D
var _thighs: Array[Node3D] = []
var _shins: Array[Node3D] = []
var _forearms: Array[Node3D] = []
var _fists: Array[Node3D] = []
var _phase := 0.0
var _previous_time := 0.0


func _ready() -> void:
	_assemble(Sculpt.new().meshes())
	_piece(_body, &"chest")
	_piece(_head, &"hood")
	_piece(_crest, &"vanes")
	if not _cloth:
		_cloth = StandardMaterial3D.new()
		_cloth.vertex_color_use_as_albedo = true
		_cloth.roughness = 0.93
	_piece(_body, &"scarf").material_override = _cloth
	for i in 2:
		_thighs.append(_piece(self, &"link"))
		_shins.append(_piece(self, &"shin"))
		_feet.append(_piece(self, &"foot"))
		_arms.append(_piece(self, &"link"))
		_forearms.append(_piece(self, &"link"))
		var fist := hand if i else Node3D.new()
		add_child(fist)
		_fists.append(fist)
		_piece(fist, &"fist").scale = Vector3.ONE * 1.12
	_blob(_pool, Vector3(0,0.011,0), Vector3(1.78,0.018,1.41), Color("52686a"))
	animate(0, Vector3.ZERO, 0, -1, -1)


func head_height() -> float:
	return (_body.transform * _head.position).y


func body_height() -> float:
	return _body.position.y


func foot_clearance() -> float:
	# A tucked toe hangs lower than its ankle. Leave the gap below it open to jets.
	return maxf(0.0, minf(_feet[0].position.y, _feet[1].position.y) - 0.26)


func _bone(part: Node3D, base: Vector3, end: Vector3, width: float, length := 0.322) -> void:
	var axis := end - base
	var up := Vector3.BACK if absf(axis.normalized().z) < 0.96 else Vector3.UP
	var frame := Basis.looking_at(axis, up, true)
	part.transform = Transform3D(frame.scaled_local(Vector3(width, width, axis.length()/length)), base)


func _leg(i: int, ankle: Vector3, pitch: float) -> void:
	var s := 2 * i - 1
	var hip := _body.transform * Vector3(s * 0.185,-0.146,-0.061)
	var reach := ankle - hip
	var bend := Vector3(0.51*s,0,0.86).slide(reach.normalized()).normalized()
	var knee := hip.lerp(ankle,0.5) + bend * sqrt(maxf(0.0,LEG*LEG - 0.25*reach.length_squared()))
	_bone(_thighs[i],hip,knee,1.31)
	_bone(_shins[i],knee,ankle,1.0,LEG)
	_feet[i].position = ankle
	_feet[i].rotation = Vector3(pitch,0.23*s,0)


func _arm(i: int, draw: float, reach: float, impact: float, swing: float) -> void:
	var s := 2 * i - 1
	var shoulder := _body.transform * Vector3(s*0.38,0.292,0)
	var wrist := shoulder + Vector3(s*(0.19+0.156*draw+0.24*reach),
			-0.46+0.34*draw+0.58*reach-0.035*impact,0.268-0.78*draw+0.193*reach+swing)
	var elbow := shoulder.lerp(wrist,0.5) + Vector3(s*0.14,-0.084,-0.183+0.197*draw)
	_bone(_arms[i],shoulder,elbow,1.29)
	_bone(_forearms[i],elbow,wrist,1.08)
	_fists[i].position = wrist
	_fists[i].rotation = Vector3(0.78-0.8*reach+0.65*draw,-s*0.25,0.84*s)


func animate(time: float, motion: Vector3, crouch: float, flight: float, landing: float) -> void:
	var step := motion.slide(Vector3.UP)
	var moving := flight < 0 and landing < 0 and crouch <= 0 and step.length_squared() > 0.001
	if moving:
		_phase = fposmod(_phase + step.length() * maxf(0,time-_previous_time) / STRIDE,2.0)
	_previous_time = time
	var beat := sin(_phase*PI) if moving else 0.0
	var tuck := sin(PI * clampf(flight,0,1))
	var draw := 1.0 - smoothstep(0.0,0.19,flight) if flight >= 0 else crouch
	var impact := smoothstep(0,0.15,landing) * (1.0-smoothstep(0.31,0.96,landing))
	var sink := 0.56*draw + 0.64*impact
	var lean := 0.171*draw + 0.197*tuck + 0.241*impact
	var rise := 0.013*sin(5.4*time) + 0.038*beat*beat
	_body.position = Vector3(0.043*beat,1.16+rise-sink,-0.09*draw)
	_body.rotation = Vector3(lean,0,0.049*beat)
	_head.position = Vector3(0,0.74,0)
	_crest.rotation.x = 0.31*draw - 0.15*tuck - 0.16*impact
	_sand.set_shader_parameter("brace", draw)
	for i in 2:
		var s := 2 * i - 1
		var ankle := Vector3(s*(0.312+0.08*tuck),0.156+0.49*tuck,0.035-0.27*tuck+0.176*tuck*s)
		var swing := 0.0
		if moving:
			var phase := fposmod(_phase + i, 2.0)
			var lift := maxf(0.0,phase-1.0)
			swing = (0.5-phase + 2*smoothstep(0,1,lift)) * STRIDE
			ankle += step.normalized()*swing
			ankle.y += 0.169*sin(PI*lift)
		_leg(i,ankle,0.89*tuck)
		_arm(i,draw,tuck,impact,-0.47*swing)


func doze() -> void:
	_open.hide()
	_sand.set_shader_parameter("brace",0.0)
	for part in [_body,_head,_crest] + _thighs + _shins + _feet + _arms + _forearms + _fists:
		_last_pose[part] = part.transform


func settle(time: float) -> void:
	var t := smoothstep(0,0.47,time)
	_sand.set_shader_parameter("wet",lerpf(_wet,1.0,t))
	_body.position = Vector3(0,0.285+0.012*sin(3.5*time),-0.061)
	_body.rotation = Vector3(0.44,0,0)
	_body.scale = Vector3(1.13,0.56,1.04)
	_head.rotation = Vector3(0.24,0,0.095)
	_crest.rotation.x = -0.63
	for i in 2:
		var s := 2 * i - 1
		_leg(i,Vector3(s*0.448,0.159,0.49),-0.46)
		_arm(i,0,0.243,0,-0.37)
	_fold_from_pose(t)
	_pool.visible = time > 0.21
