extends "res://campaign/sand_guard_view.gd"
## Charge with both hands. The bright rotating edge follows the original base.
const Sculpt := preload("res://campaign/funnel_skipper_sculpt.gd")
var _wrists: Array[Node3D] = []
var _tail: MeshInstance3D
var _rim := StandardMaterial3D.new()
var _spin := 0.0
var _lift := 0.0


func _ready() -> void:
	_assemble(Sculpt.new().meshes())
	_piece(_head, &"mask")
	_crest.position = Vector3(0, 0.987, -0.109)
	_piece(_crest, &"crown")
	for i in 2:
		var arm := _piece(_body, &"arm")
		arm.position = Vector3(0.61 * (i*2-1), 0.518, 0)
		_arms.append(arm)
		var claw := _piece(arm, &"claw")
		claw.position = Vector3(0, -0.414, 0)
		_wrists.append(claw)
	_wrists[1].add_child(hand)
	hand.position = Vector3(0, -0.6, 0.105)
	_tail = _piece(self, &"tail")
	_rim.emission_enabled = true
	_rim.emission = Color("ffad21")
	_piece(_tail, &"spiral").material_override = _rim
	_blob(_pool, Vector3(0, 0.013, 0), Vector3(2.07, 0.025, 1.8), Color("427f86"))
	pose(0.0, Vector3.ONE, 0.0, 0.0, false, false)


func _arm_motion(i: int, rise: float, sway: float) -> void:
	var side := 2*i - 1
	_arms[i].rotation = Vector3(0.19 - rise*0.39, 0, side*(0.84+1.092*rise) + sway*0.068)
	_wrists[i].rotation = Vector3(-0.86 + rise*0.58, -side*(0.162+0.15*rise), side*(1.41*rise-0.53))


# The combat clock can jump while a target is hidden or after an early
# interruption. Let the lift subside with the game ticks, so it freezes on pause.
func advance_hit(delta: float) -> void:
	super(delta)
	_spin = fposmod(_spin + delta * TAU * (0.2 + 0.21*_lift), TAU*2)
	_lift = move_toward(_lift, 0.0, delta*3.2)


func pose(_time: float, _scale: Vector3, wind: float, _leap: float, warning: bool, _holding: bool) -> void:
	var sway := sin(_spin*3)
	_lift = maxf(_lift, smoothstep(0.0, 0.61, wind))
	_body.position.y = 0.945 + sway*0.022 + 0.039*_lift
	_body.rotation.y = sway*0.084
	for i in 2:
		_arm_motion(i, _lift, sway)
	_crest.rotation = Vector3(-0.15, -_spin, 0.202)
	_tail.rotation.y = 4.0 * _spin
	_tail.scale.y = 1.0 + _lift*0.052
	var flare := 0.67 + 0.33*_lift if warning else 0.0
	_rim.albedo_color = Color("c15c18").lerp(Color("fffbd3"), flare)
	_rim.emission_energy_multiplier = 0.04 + 1.92*flare
	_sand.set_shader_parameter("brace", 0.48*flare)


func doze() -> void:
	_open.hide()
	_sand.set_shader_parameter("brace", 0.0)
	for part in [_body, _head, _tail] + _arms + _wrists:
		_last_pose[part] = part.transform


func settle(time: float) -> void:
	var rest := smoothstep(0.0, 0.51, time)
	_sand.set_shader_parameter("wet", lerpf(_wet, 1.0, rest))
	_body.position.y = 0.272 + 0.018 * sin(time*2.7)
	_body.scale = Vector3(1.09, 0.59, 1.06)
	_head.rotation = Vector3(0.29, 0, -0.13)
	_tail.scale.y = 0.04
	_tail.visible = rest < 1.0
	for i in 2:
		_arm_motion(i, 0.16, 0)
	_pool.visible = time >= 0.22
	_fold_from_pose(rest)
