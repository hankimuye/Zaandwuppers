extends "res://campaign/zaandkieper_view.gd"
## Keep the planted thrower's timeline and hand pivot. Only the fan and visor recoil.
const Sculpt := preload("res://campaign/kiln_keeper_sculpt.gd")


func _ready() -> void:
	_assemble(Sculpt.new().meshes())
	_piece(_body, &"body").scale.x = 1.11
	_piece(_head, &"visor")
	_crest.position = Vector3(-0.04, 1.01, -0.37)
	_piece(_crest, &"fan")
	for i in 2:
		var side := 2 * i - 1
		var foot := _piece(_body, &"foot")
		foot.position = Vector3(0.349 * side, 0.19, 0.05)
		foot.rotation.y = 0.21 * side
		foot.scale = Vector3(1.31, 1.24, 1.21)
		_feet.append(foot)
		var arm := _piece(_body, &"bracer")
		arm.position = Vector3(0.47 * side, 0.66, 0)
		_arms.append(arm)
		var palm := hand if i == 1 else Node3D.new()
		arm.add_child(palm)
		palm.position = Vector3(0, -0.46, 0)
		var fist := _piece(palm, &"fist")
		fist.rotation.x = PI / 2
		fist.scale = Vector3.ONE * 1.09
	_pinch = _piece(hand, &"ball")
	_pinch.position.y = -0.315
	_blob(_pool, Vector3(0, 0.011, 0), Vector3(1.94, 0.019, 1.52), Color("52686a"))
	pose(0.0, Vector3.ONE, 0.0, 0.0, false, false)


func pose(time: float, pose_scale: Vector3, crouch: float, leap: float, warning: bool, holding: bool) -> void:
	super.pose(time, pose_scale, crouch, leap, warning, holding)
	# Counterbalance the raised fist. Keep the throwing side of the lip behind it.
	_crest.rotation.z = 0.065 + 0.10 * crouch + 0.014 * sin(time * 5.5)
	_crest.rotation.x = -0.17 * crouch
	_sand.set_shader_parameter("brace", 0.42 + 0.58 * crouch if warning else 0.0)


func doze() -> void:
	_open.hide()
	_pinch.hide()
	for part in [_body, _crest] + _arms:
		_last_pose[part] = part.transform


func settle(time: float) -> void:
	var t := smoothstep(0.0, 0.40, time)
	_sand.set_shader_parameter("wet", lerpf(_wet, 1.0, t))
	_body.scale = Vector3(1.16, 0.41 + 0.017 * sin(time * 3.4), 1.12)
	if not _last_pose.is_empty():
		_crest.rotation = Vector3(-1.14, 0, 0.23)
		for i in 2:
			_arms[i].position.y = 0.66
			_arms[i].rotation = Vector3(-0.68, 0, (i * 2 - 1) * 0.38)
		_fold_from_pose(t)
	_pool.visible = time >= 0.20
