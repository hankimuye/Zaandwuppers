extends "res://campaign/sand_guard_view.gd"
## The brow frames the eye line. A raised fist, flared crest and crouch signal the throw.
const Sculpt := preload("res://campaign/korrel_sculpt.gd")
const STRIDE := 1.20
var _legs: Array[Node3D] = []
var _shins: Array[Node3D] = []
var _wrists: Array[Node3D] = []
var _palms: Array[Node3D] = []
var _grip: MeshInstance3D
var _step_phase := 0.0
var _airborne := false
var _gather := 0.0


func _ready() -> void:
	_assemble(Sculpt.new().meshes())
	_piece(_body, &"body")
	_piece(_head, &"hood")
	_crest.position = Vector3(0,1.227,0.189)
	_piece(_crest, &"plume")
	for i in 2:
		_arms.append(_piece(_body, &"upper_arm"))
		_wrists.append(_piece(_body, &"forearm"))
		_legs.append(_piece(_body, &"haunch"))
		_shins.append(_piece(_body, &"shin"))
		_feet.append(_piece(_body, &"foot"))
		var palm := hand if i == 1 else Node3D.new()
		_body.add_child(palm)
		_palms.append(palm)
		var grip := _piece(palm, &"fist_left" if i == 0 else &"fist_right")
		if palm == hand:
			_grip = grip
	_pinch = _piece(hand, &"pinch")
	_pinch.position = Vector3(0,0.138,0.166)
	_blob(_pool, Vector3(0,0.011,0), Vector3(1.72,0.019,1.44), Color("52686a"))
	animate(0.0, Vector3.ONE)


func set_veteran(enabled: bool) -> void:
	_sand.set_shader_parameter("copper_crest", enabled)


func _arm(i: int, palm: Vector3, pitch: float, turn: float) -> void:
	var side := i * 2 - 1
	_palms[i].position = palm
	_palms[i].rotation = Vector3(pitch,side*turn,-side*0.22)
	_bend_arm(i)


func _bend_arm(i: int) -> void:
	var side := i * 2 - 1
	var palm := _palms[i].position
	var shoulder := Vector3(side * 0.476,0.767,0.014)
	var span := palm - shoulder
	var hinge := Vector3(side * 0.84,-0.08,-0.87).cross(span).normalized()
	var bend := span.normalized().cross(hinge)
	var elbow := shoulder.lerp(palm,0.49) + bend * sqrt(maxf(0.012,0.109-0.19*span.length_squared()))
	_place_segment(_arms[i],shoulder,elbow,hinge,0.35)
	_place_segment(_wrists[i],elbow,palm,hinge,0.35)


func _foot(i: int, reach: float, lift: float, pitch: float, lateral := 0.0) -> void:
	var side := i * 2 - 1
	var foot := _feet[i]
	# The torso can twist over the planted sole without dragging it.
	var at := Vector3(side * 0.324 + lateral, 0.153 * _body.scale.y + lift, 0.081 + reach)
	foot.position = _body.transform.affine_inverse() * at
	foot.rotation = Vector3(pitch, side * 0.19 - _body.rotation.y, 0.0)
	_bend_knee(i)


func _bend_knee(i: int) -> void:
	var side := i * 2 - 1
	var foot := _feet[i]
	# The knees part around the belly on the upstroke. Keep the rear
	# knee above the ankle as the foot rolls through the end of a step.
	var hip := Vector3(side * 0.279,0.431,-0.055)
	var span := foot.position - hip
	var hinge := Vector3(side * 0.62,0,0.86).cross(span).normalized()
	var bend := span.normalized().cross(hinge)
	var knee := hip.lerp(foot.position,0.51) + bend * sqrt(maxf(0.008,0.061-0.20*span.length_squared()))
	knee.y = maxf(knee.y,foot.position.y+0.053)
	hinge = (knee - hip).cross(span).normalized()
	_place_segment(_legs[i],hip,knee,hinge,0.25)
	_place_segment(_shins[i],knee,foot.position,hinge,0.25)


func animate(time: float, pose_scale: Vector3, crouch := 0.0, wind := 0.0,
		flight := 0.0, release_at := 0.0) -> void:
	var leap := 4 * flight * (1.0 - flight)
	_airborne = flight > 0.0
	var warning := wind > 0 and wind < 1.0
	var holding := wind > 0 and flight < release_at
	# Lead with the hip, unwind for the release tick, then follow the
	# throwing hand across the chest. The release socket stays on its arc.
	_gather = smoothstep(0.0, 0.49, wind)
	var wind_back := _gather * (1.0 - smoothstep(0.0, release_at, flight)) if release_at > 0 else 0.0
	var follow := smoothstep(release_at + 0.05, release_at + 0.29, flight) * (1.0 - smoothstep(0.73, 1.0, flight))
	var twist := wind_back - follow
	_body.transform = Transform3D(Basis(Vector3.UP, 0.29 * twist).scaled_local(pose_scale),
			Vector3(0.083 * twist, 0, -0.07 * wind_back + 0.10 * follow))
	_crest.rotation.x = 0.35*crouch + 0.135*leap
	_crest.rotation.z = sin(time*5.7)*0.056 + 0.16 * twist
	_pinch.visible = holding
	_sand.set_shader_parameter("brace", 0.45+0.55*crouch if warning else 0.0)
	# Draw back through the crouch. The sand leaves this fist on the guard's release tick.
	var load_up := smoothstep(0.0,0.68,wind) * (1.0 - smoothstep(release_at,1.0,flight))
	# Supinate the throwing wrist without moving the release pivot.
	_grip.rotation.z = 2.85 * load_up
	var sweep := 0.0
	if release_at > 0.0:
		sweep = smoothstep(release_at * 0.48, release_at, flight) * (1.0 - smoothstep(0.55, 1.0, flight))
	var idle := sin(time * 4.1) * 0.028
	var palm := Vector3(0.692, 0.428 + idle, 0.237)
	palm += Vector3(0.133, 0.84, -0.412) * load_up
	palm += Vector3(-0.267, 0, 0.71) * sweep
	_arm(1,palm,0.87-1.61*load_up+1.09*sweep,-0.29+0.39*load_up)
	_arm(0, Vector3(-0.706 - 0.28 * leap, 0.399 - idle + 0.26 * leap + 0.16 * wind_back,
			0.257 + 0.257 * crouch - 0.28 * follow), 0.84, -0.19)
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
	# Blend into the existing crouch as the guard plants its feet to throw.
	_stride(_step_phase, dir, half_stride, 1.0 - _gather)


func _stride(phase: float, dir: Vector3, length: float, drive: float) -> void:
	var beat := sin(PI * phase)
	var push := sin(PI * (phase - 0.12))
	_body.position += Vector3(-0.066 * beat, 0.084 * push * push, 0.027 * push) * drive
	_body.rotation.y -= 0.16 * cos(PI * phase) * drive
	_crest.rotation.z += 0.24 * push * drive
	for i in 2:
		var side := 2 * i - 1
		var step := fposmod(phase + i, 2.0)
		var arc := _step_arc(step, 0.94)
		var spread := side * 0.105 * absf(dir.x) * drive
		var reach := arc.x * length * drive
		_foot(i, dir.z * reach, 0.205 * arc.y * drive, -0.55 * arc.y * drive, dir.x * reach + spread)
		# Pump opposite the advancing foot. Leave the gathering hand free.
		var swing := cos(PI * step)
		var palm := Vector3(side * 0.703, 0.40 + 0.10 * swing * swing, 0.18 - swing * 0.32)
		var grip := _palms[i]
		_arm(i, grip.position.lerp(palm, drive), lerpf(grip.rotation.x, 0.95 + swing * 0.55, drive),
				lerpf(side * grip.rotation.y, -0.29, drive))


func march(phase: float) -> void:
	_body.transform = Transform3D.IDENTITY
	_crest.rotation = Vector3.ZERO
	_grip.rotation.z = 0
	_pinch.hide()
	_sand.set_shader_parameter("brace", 0.0)
	_stride(phase / PI, Vector3.BACK, STRIDE * 0.5, 1.0)


func release_point() -> Vector3:
	return _pinch.global_position


func doze() -> void:
	_open.hide()
	_pinch.hide()
	for part in [_body, _crest, _grip] + _feet + _palms:
		_last_pose[part] = part.transform


func settle(time: float) -> void:
	var t := smoothstep(0.0,0.46,time)
	_sand.set_shader_parameter("wet",lerpf(_wet,1.0,t))
	_body.scale = Vector3(1.16,0.373+0.014*sin(time*3.2),1.11)
	if not _last_pose.is_empty():
		_body.position = Vector3.ZERO
		_body.rotation = Vector3.ZERO
		_grip.rotation.z = 0
		_crest.rotation = Vector3(0.79,0,0.29)
		for i in 2:
			var side := 2*i - 1
			_palms[i].position = Vector3(side*0.543,0.235,0.414)
			_palms[i].rotation = Vector3(0.275,-side*0.68,-side*0.22)
			_feet[i].position = Vector3(side*0.324,0.153,0.161)
			_feet[i].rotation = Vector3(0,side*0.19,0)
		# Interpolate only the targets. Independent bone rotations could
		# pull the elbow apart when the creature dozes in mid-throw.
		_fold_from_pose(t)
		for i in 2:
			_bend_arm(i)
			_bend_knee(i)
	_pool.visible = time > 0.18
