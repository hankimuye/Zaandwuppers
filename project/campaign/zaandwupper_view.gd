extends "res://campaign/sand_guard_view.gd"
## Leg reach is measured from the hip to a planted ankle. The knees swing out
## when the jumper sinks, then draw up under the chest in flight.
const Sculpt := preload("res://campaign/zaandwupper_sculpt.gd")
const LEG := 0.497
const ARM := 0.370
const STRIDE := 0.69
static var _cloth: StandardMaterial3D
var _thighs: Array[Node3D] = []
var _shins: Array[Node3D] = []
var _forearms: Array[Node3D] = []
var _fists: Array[Node3D] = []
var _phase := 0.0
var _previous_time := 0.0
var _last_pull := Vector2.ZERO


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
		_thighs.append(_piece(self, &"thigh"))
		_shins.append(_piece(self, &"shin"))
		_feet.append(_piece(self, &"foot"))
		_arms.append(_piece(self, &"upper_arm"))
		_forearms.append(_piece(self, &"forearm"))
		var fist := hand if i else Node3D.new()
		add_child(fist)
		_fists.append(fist)
		_piece(fist, &"fist_right" if i else &"fist_left").scale = Vector3.ONE * 1.06
	_blob(_pool, Vector3(0,0.011,0), Vector3(1.78,0.018,1.41), Color("52686a"))
	animate(0, Vector3.ZERO, 0, -1, -1)


func head_height() -> float:
	return (_body.transform * _head.position).y


func body_height() -> float:
	return _body.position.y


func foot_clearance() -> float:
	# A tucked toe hangs lower than its ankle. Leave the gap below it open to jets.
	return maxf(0.0, minf(_feet[0].position.y, _feet[1].position.y) - 0.26)


func _bend_knee(i: int) -> void:
	var s := 2 * i - 1
	var hip := _body.transform * Vector3(s * 0.185,-0.146,-0.061)
	_joint(_thighs[i],_shins[i],hip,_feet[i].position,Vector3(0.51*s,0,0.86),LEG,1.0)


func _arm(i: int, draw: float, reach: float, impact: float, swing: float, brace := 0.0) -> void:
	var s := 2 * i - 1
	var shoulder := _body.transform * Vector3(s*0.38,0.292,0)
	var wrist := shoulder + Vector3(s*(0.19+0.156*draw+0.24*reach),
			-0.46+0.34*draw+0.58*reach-0.035*impact,0.268-0.78*draw+0.193*reach+swing)
	# Extend to break the fall, then let the knuckles skim the floor
	# while the knees compress. Both shoulders stay free to turn.
	var catch := Vector3(s * 0.72, 0.318 + 0.27 * (1.0 - impact), 0.41)
	_fists[i].position = wrist.lerp(catch, brace)
	_bend_arm(i,draw,reach)


func _bend_arm(i: int, draw: float, reach: float) -> void:
	var s := 2 * i - 1
	var shoulder := _body.transform * Vector3(s*0.38,0.292,0)
	# Turn the elbows out as the fists draw back, without shortening the
	# forearms when a wrist passes close to its shoulder during takeoff.
	var pole := Vector3(s, 2.2*draw+0.3*reach, -0.5+1.5*reach)
	_joint(_arms[i],_forearms[i],shoulder,_fists[i].position,pole,ARM,-1.0)
	# The knuckles track the forearm, then tip down and roll in for impact.
	var curl := Basis.from_euler(Vector3(0.15-0.41*reach,s*(0.12-0.48*reach),s*(-1.34-0.21*reach)))
	_fists[i].basis = _forearms[i].basis.orthonormalized() * curl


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
	# Y and the head arc drive the live water targets. Use horizontal
	# counter-rotation and staggered arm timing for the follow-through.
	var air := clampf(flight, 0, 1)
	var extension := smoothstep(0.50, 0.98, air) if flight >= 0 else 0.0
	var brace := 0.17 * extension
	if landing >= 0:
		brace = (0.17 + 0.83 * smoothstep(0, 0.16, landing)) * (1.0 - smoothstep(0.22, 0.56, landing))
	var rock := sin(PI * clampf(landing / 0.53, 0, 1))
	var turn := 0.19 * beat + 0.18 * tuck - 0.11 * rock
	_body.position = Vector3(-0.078 * beat, 1.16 + rise - sink, -0.09 * draw + 0.17 * rock)
	_body.rotation = Vector3(lean, turn, 0.049 * beat)
	_head.position = Vector3(0,0.74,0)
	var flick := sin(TAU * clampf(landing / 0.46, 0, 1)) * (1.0 - smoothstep(0, 0.46, landing))
	_crest.rotation = Vector3(0.31 * draw - 0.26 * tuck - 0.16 * impact + 0.34 * flick, 0, -turn)
	# Throw the arms up after the legs start extending, then sweep
	# them down before the feet strike. The legs tuck independently.
	var pull := 1.0 - smoothstep(0.06, 0.28, air) if flight >= 0 else draw
	var reach := smoothstep(0.12, 0.41, air) * (1.0 - smoothstep(0.48, 0.92, air))
	_sand.set_shader_parameter("brace", draw)
	_last_pull = Vector2(pull, reach)
	for i in 2:
		var s := 2 * i - 1
		var ankle := Vector3(s*(0.312+0.08*tuck),0.156+0.49*tuck,0.035-0.27*tuck+0.176*tuck*s)
		ankle.z += 0.16 * s * sin(TAU * air)
		var swing := 0.0
		if moving:
			var phase := fposmod(_phase + i, 2.0)
			var arc := _step_arc(phase, 1.0)
			swing = arc.x * STRIDE
			ankle += step.normalized() * swing
			ankle.y += 0.169 * arc.y
		_feet[i].position = ankle
		_feet[i].rotation = Vector3(0.89 * tuck + 0.39 * sin(TAU * air), 0.23 * s, 0)
		_bend_knee(i)
		_arm(i, pull, reach, impact, -0.72 * swing, brace)


func doze() -> void:
	_open.hide()
	_sand.set_shader_parameter("brace",0.0)
	for part in [_body,_head,_crest] + _feet + _fists:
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
		_feet[i].position = Vector3(s*0.448,0.159,0.49)
		_feet[i].rotation = Vector3(-0.46,0.23*s,0)
		_arm(i,0,0.243,0,-0.37)
	# Solve from the blended wrists and ankles, including mid-leap hits.
	_fold_from_pose(t)
	var pull := _last_pull.lerp(Vector2(0,0.243),t)
	for i in 2:
		_bend_knee(i)
		_bend_arm(i,pull.x,pull.y)
	_pool.visible = time > 0.21
