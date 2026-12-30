extends "res://campaign/sand_guard_view.gd"
## The brow frames the eye line. A raised fist, flared crest and crouch signal the throw.
const Sculpt := preload("res://campaign/korrel_sculpt.gd")
const STRIDE := 1.20
var _legs: Array[Node3D] = []
var _wrists: Array[Node3D] = []
var _palms: Array[Node3D] = []
var _step_phase := 0.0
var _airborne := false


func _ready() -> void:
	_assemble(Sculpt.new().meshes())
	_piece(_body, &"body")
	_piece(_head, &"hood")
	_crest.position = Vector3(0,1.227,0.189)
	_piece(_crest, &"plume")
	for i in 2:
		_arms.append(_piece(_body, &"link"))
		_wrists.append(_piece(_body, &"link"))
		_legs.append(_piece(_body, &"link"))
		_feet.append(_piece(_body, &"foot"))
		var palm := hand if i == 1 else Node3D.new()
		_body.add_child(palm)
		_palms.append(palm)
		_piece(palm, &"fist")
	_pinch = _piece(hand, &"pinch")
	_pinch.position = Vector3(0,0.138,0.166)
	_blob(_pool, Vector3(0,0.011,0), Vector3(1.72,0.019,1.44), Color("52686a"))
	animate(0.0, Vector3.ONE)


func set_veteran(enabled: bool) -> void:
	_sand.set_shader_parameter("copper_crest", enabled)


func _link(part: Node3D, base: Vector3, tip: Vector3, width: float) -> void:
	var axis := tip - base
	var x := Vector3.BACK.cross(axis).normalized()
	var y := axis.normalized().cross(x)
	part.transform = Transform3D(Basis(x * width, y * width, axis / 0.322), base)


func _arm(i: int, palm: Vector3, pitch: float, turn: float, lift := 0.0) -> void:
	var side := i * 2 - 1
	var shoulder := Vector3(side * 0.435,0.807,0.033)
	var elbow := shoulder.lerp(palm,0.52) + Vector3(side*0.169,0.05 + lift*0.116,-0.125)
	_link(_arms[i],shoulder,elbow,1.14)
	_link(_wrists[i],elbow,palm,0.96)
	_palms[i].position = palm
	_palms[i].rotation = Vector3(pitch,side*turn,-side*0.22)


func _foot(i: int, reach: float, lift: float, pitch: float, lateral := 0.0) -> void:
	var side := i * 2 - 1
	var foot := _feet[i]
	foot.position = Vector3(side * 0.324 + lateral,0.153 + lift,0.081 + reach)
	foot.rotation = Vector3(pitch,side*0.19,0.0)
	_link(_legs[i],Vector3(side*0.243,0.411,-0.012),foot.position,1.47)


func animate(time: float, pose_scale: Vector3, crouch := 0.0, wind := 0.0,
		flight := 0.0, release_at := 0.0) -> void:
	var leap := 4 * flight * (1.0 - flight)
	_airborne = flight > 0.0
	var warning := wind > 0 and wind < 1.0
	var holding := wind > 0 and flight < release_at
	_body.position = Vector3.ZERO
	_body.scale = pose_scale
	_crest.rotation.x = 0.35*crouch + 0.135*leap
	_crest.rotation.z = sin(time*5.7)*0.056
	_pinch.visible = holding
	_sand.set_shader_parameter("brace", 0.45+0.55*crouch if warning else 0.0)
	# Draw back through the crouch. The sand leaves this fist on the guard's release tick.
	var load_up := smoothstep(0.0,0.68,wind) * (1.0 - smoothstep(release_at,1.0,flight))
	var sweep := 0.0
	if release_at > 0.0:
		sweep = smoothstep(release_at * 0.48, release_at, flight) * (1.0 - smoothstep(0.55, 1.0, flight))
	var idle := sin(time * 4.1) * 0.028
	var palm := Vector3(0.692, 0.428 + idle, 0.237)
	palm += Vector3(0.133, 0.84, -0.412) * load_up
	palm += Vector3(-0.267, 0, 0.71) * sweep
	_arm(1,palm,0.87-1.61*load_up+1.09*sweep,-0.29+0.39*load_up,load_up)
	_arm(0,Vector3(-0.706-0.28*leap,0.399-idle+0.26*leap,0.257+0.257*crouch),0.84,-0.19)
	_foot(0,0.179*leap,0.107*leap,-0.81*leap)
	_foot(1,-0.242*leap,0.115*leap,0.87*leap)


func combat_step(local_motion: Vector3, delta: float) -> void:
	# Keep the throwing pose above the waist. Follow the swept distance, even
	# while strafing face-on, and leave the two tucked feet alone in flight.
	local_motion.y = 0.0
	var travel := local_motion.length()
	if _airborne or travel <= delta * 0.01:
		return
	var dir := local_motion / travel
	var half_stride := lerpf(STRIDE * 0.5, 0.42, absf(dir.x))
	_step_phase = fposmod(_step_phase + travel / half_stride, 2.0)
	var beat := sin(PI * _step_phase)
	var bob := 0.059 * beat * beat
	_body.position.y = bob
	_crest.rotation.z += 0.145 * beat
	for i in 2:
		var step := fposmod(_step_phase + i, 2.0)
		var swing := maxf(0.0, step - 1.0)
		var lift := sin(PI * swing)
		var reach := (0.5 - step + 2.0 * smoothstep(0.0, 1.0, swing)) * half_stride
		var spread := (2*i - 1) * 0.105 * absf(dir.x)
		_foot(i, dir.z * reach, 0.18 * lift - bob, -0.40 * lift, dir.x * reach + spread)


func march(phase: float) -> void:
	_body.scale = Vector3.ONE
	_crest.rotation.x = 0
	_pinch.hide()
	_sand.set_shader_parameter("brace", 0.0)
	var bounce := 0.043 * sin(phase) * sin(phase)
	_body.position.y = bounce
	_crest.rotation.z = 0.173 * sin(phase - 0.4)
	for i in 2:
		# The planted foot travels backwards at ground speed. Its partner swings past.
		var step := fposmod(phase / PI + i, 2.0)
		var swing := maxf(0.0, step - 1.0)
		var reach := 0.5 - step + 2.0 * smoothstep(0.0,1.0,swing)
		var lift := sin(PI * swing)
		_foot(i,reach*STRIDE*0.5,0.174*lift-bounce,-0.47*lift)
		var arc := cos(PI*step)
		_arm(i,Vector3((i*2-1)*0.703,0.403+absf(arc)*0.062,0.172-arc*0.324),0.95+arc*0.55,-0.29)


func release_point() -> Vector3:
	return _pinch.global_position


func doze() -> void:
	_open.hide()
	_pinch.hide()
	for part in [_body, _crest] + _feet + _legs + _arms + _wrists + _palms:
		_last_pose[part] = part.transform


func settle(time: float) -> void:
	var t := smoothstep(0.0,0.46,time)
	_sand.set_shader_parameter("wet",lerpf(_wet,1.0,t))
	_body.scale = Vector3(1.16,0.373+0.014*sin(time*3.2),1.11)
	if not _last_pose.is_empty():
		_body.position = Vector3.ZERO
		_crest.rotation = Vector3(0.79,0,0.29)
		for i in 2:
			_arm(i,Vector3((i*2-1)*0.543,0.235,0.414),0.275,-0.68)
			_foot(i,0.08,0.0,0.0)
		_fold_from_pose(t)
	_pool.visible = time > 0.18
