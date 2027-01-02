extends "res://campaign/zaandkieper_view.gd"
## Heavy steps between lobs. Only the fan and visor recoil.
const Sculpt := preload("res://campaign/kiln_keeper_sculpt.gd")
const HALF_STRIDE := 0.36
var _step_phase := 0.0
var _braced := false
var _thighs: Array[Node3D] = []
var _shins: Array[Node3D] = []


func _ready() -> void:
	_assemble(Sculpt.new().meshes())
	_piece(_body, &"body").scale.x = 1.11
	_piece(_head, &"visor")
	_crest.position = Vector3(-0.04, 1.01, -0.37)
	_piece(_crest, &"fan")
	for i in 2:
		var side := 2 * i - 1
		_thighs.append(_piece(_body, &"haunch"))
		_shins.append(_piece(_body, &"shin"))
		var foot := _piece(_body, &"foot")
		foot.rotation.y = 0.21 * side
		foot.scale = Vector3(1.31, 1.24, 1.21)
		_feet.append(foot)
		var arm := _piece(_body, &"bracer")
		arm.position = Vector3(0.47 * side, 0.66, 0)
		_arms.append(arm)
		var palm := hand if i == 1 else Node3D.new()
		arm.add_child(palm)
		palm.position = Vector3(0, -0.46, 0)
		var fist := _piece(palm, &"fist_left" if i == 0 else &"fist_right")
		fist.rotation.x = PI / 2
		fist.scale = Vector3.ONE * 1.09
	_pinch = _piece(hand, &"ball")
	_pinch.position.y = -0.315
	_blob(_pool, Vector3(0, 0.011, 0), Vector3(1.94, 0.019, 1.52), Color("52686a"))
	pose(0.0, Vector3.ONE, 0.0, 0.0, false, false)


func _foot(i: int, offset: Vector3, pitch: float) -> void:
	var side := 2*i - 1
	_feet[i].position = Vector3(0.349 * side, 0.19, 0.05) + offset
	_feet[i].rotation.x = pitch
	_bend_knee(i)


func _bend_knee(i: int) -> void:
	var side := 2*i - 1
	var hip := Vector3(side * 0.305, 0.483, -0.084)
	_joint(_thighs[i], _shins[i], hip, _feet[i].position, Vector3(0.79*side,0,0.61),
			0.25, 1.0, 1.16)


func _plant() -> void:
	_body.position = Vector3.ZERO
	for i in 2:
		_foot(i, Vector3.ZERO, 0.0)


func pose(time: float, pose_scale: Vector3, crouch: float, leap: float, warning: bool, holding: bool) -> void:
	_plant()
	_braced = warning or holding
	super.pose(time, pose_scale, crouch, leap, warning, holding)
	# Counterbalance the raised fist. Keep the throwing side of the lip behind it.
	_crest.rotation.z = 0.065 + 0.10 * crouch + 0.014 * sin(time * 5.5)
	_crest.rotation.x = -0.17 * crouch
	_sand.set_shader_parameter("brace", 0.42 + 0.58 * crouch if warning else 0.0)


func combat_step(local_motion: Vector3, delta: float) -> void:
	local_motion.y = 0.0
	var travel := local_motion.length()
	if _braced or travel <= delta * 0.01:
		return
	var dir := local_motion / travel
	_step_phase = fposmod(_step_phase + travel / HALF_STRIDE, 2.0)
	# Shift the heavy crest over the supporting foot. Subtract the torso
	# motion at each ankle so the planted sole stays at floor height.
	var beat := sin(PI * _step_phase)
	_body.position = Vector3(-0.047 * beat, 0.035 * beat * beat, 0)
	_crest.rotation.z += 0.115 * beat
	for i in 2:
		var step := fposmod(_step_phase + i, 2.0)
		var swing := maxf(0.0, step - 1.0)
		var lift := sin(PI * swing)
		var reach := (0.5 - step + 2.0 * smoothstep(0.0, 1.0, swing)) * HALF_STRIDE
		var spread := (2*i - 1) * 0.11 * absf(dir.x)
		_foot(i, dir * reach + Vector3(spread, 0.116 * lift, 0) - _body.position, -0.26 * lift)


func doze() -> void:
	_open.hide()
	_pinch.hide()
	for part in [_body, _crest] + _arms + _feet:
		_last_pose[part] = part.transform


func settle(time: float) -> void:
	var t := smoothstep(0.0, 0.40, time)
	_sand.set_shader_parameter("wet", lerpf(_wet, 1.0, t))
	_body.scale = Vector3(1.16, 0.41 + 0.017 * sin(time * 3.4), 1.12)
	if not _last_pose.is_empty():
		_plant()
		_crest.rotation = Vector3(-1.14, 0, 0.23)
		for i in 2:
			_arms[i].position.y = 0.66
			_arms[i].rotation = Vector3(-0.68, 0, (i * 2 - 1) * 0.38)
		_fold_from_pose(t)
		for i in 2:
			_bend_knee(i)
	_pool.visible = time >= 0.20
