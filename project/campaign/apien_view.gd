extends "res://campaign/sand_guard_view.gd"
## Four diagonal contacts, a curling counterweight and a free throwing hand.
const Sculpt := preload("res://campaign/apien_sculpt.gd")
const LINKS := Sculpt.TAIL_LINKS
var _mask := Node3D.new()
var _bones: Array[Node3D] = []
var _tail := Skeleton3D.new()
var _curve := PackedVector3Array()
var _shade := MeshInstance3D.new()
var _stride := 0.0
var _clock := 0.0
var _last_cast := -1.0
var _reach := Vector3.ZERO
var _dust: Array[Node3D] = []


func _ready() -> void:
	_assemble(Sculpt.new().meshes())
	_piece(_body, &"chest")
	_head.add_child(_mask)
	_open.reparent(_mask, false)
	_closed.reparent(_mask, false)
	_piece(_mask, &"head")
	_piece(_closed, &"closed")
	for side in 2:
		var arm := hand if side == 1 else Node3D.new()
		var foot := Node3D.new()
		add_child(arm)
		add_child(foot)
		_arms.append(arm)
		_feet.append(foot)
		var grip := StringName("grip%d" % (2 * side - 1))
		_piece(arm, grip)
		_piece(foot, grip).scale = Vector3(0.82,0.98,0.88)
		for id in [&"arm", &"forearm", &"thigh", &"calf"]:
			_bones.append(_piece(self, id))
	_pinch = _piece(hand, &"pinch")
	_pinch.position.y = 0.18
	for i in 8:
		_dust.append(_blob(self, Vector3.ZERO, Vector3.ONE * 0.05, Color("f5ac37")))
	add_child(_tail)
	_curve.resize(LINKS + 1)
	for i in LINKS + 1:
		_tail.add_bone("Curl%d" % i)
	var plume := _piece(_tail, &"tail")
	plume.skeleton = ^".."
	plume.skin = Sculpt.tail_skin
	# Include the extended curl and its collapsed pose on the ground.
	plume.custom_aabb = AABB(Vector3(-2.2,-0.5,-0.86),Vector3(2.85,3.0,1.66))
	_blob(_pool, Vector3(0, 0.016, 0.12), Vector3(2.15, 0.024, 1.15), Color("4598a7"))
	_floor_shadow()
	cling(0.0, Vector3.BACK, Vector3.ZERO, 0.0)


func chest_pose() -> Transform3D:
	return _body.transform


func head_pose() -> Transform3D:
	return _body.transform * _head.transform * _mask.transform


func release_point() -> Vector3:
	return _pinch.global_position


func _floor_shadow() -> void:
	# The diffuse spot follows the climber even in shade under a brace.
	var plane := PlaneMesh.new()
	plane.size = Vector2(1.9, 1.02)
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode unshaded, shadows_disabled;
void fragment() {
	ALBEDO = vec3(0.065, 0.04, 0.022);
	ALPHA = 0.52 * (1.0 - smoothstep(0.01, 0.5, length(UV - 0.5)));
}
"""
	var shade := ShaderMaterial.new()
	shade.shader = shader
	_shade.mesh = plane
	_shade.material_override = shade
	_shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_shade)


func shadow(height: float) -> void:
	_shade.position.y = 0.012 - height
	_shade.scale = Vector3.ONE * (0.9 + 0.05 * height)


func _span(index: int, from: Vector3, to: Vector3, pole: Vector3) -> void:
	var axis := to - from
	var frame := Basis.looking_at(axis, pole, true)
	frame.z = axis
	_bones[index].transform = Transform3D(frame, from)


func _bend(index: int, from: Vector3, to: Vector3, bend: Vector3) -> void:
	# Splay the elbow or knee away from the contact line. Projecting
	# the bend first keeps one half from vanishing on a long reach.
	var axis := from.direction_to(to)
	var outward := bend.slide(axis)
	if outward.length_squared() < 0.0001:
		outward = Vector3.UP.slide(axis)
	var flex := sqrt(maxf(0.012, bend.length_squared() + 0.106 - 0.195 * from.distance_squared_to(to)))
	var offset := outward.normalized() * flex
	var joint := from.lerp(to, 0.5) + offset
	var pole := axis.cross(offset)
	_span(index, from, joint, pole)
	_span(index + 1, joint, to, pole)


func _join(fold: float) -> void:
	for i in 2:
		var s := i * 2 - 1
		var shoulder := _body.transform * Vector3(0.29 * s, 0.16, 0)
		var hip := _body.transform * Vector3(0.18 * s, -0.22, 0)
		_bend(i * 4, shoulder, _arms[i].position, Vector3(0.21 * s, -0.12, 0.15))
		_bend(i * 4 + 2, hip, _feet[i].position, Vector3(0.23 * s, 0.164, 0.319))
	var start := _body.transform * Vector3(-0.15, -0.21, -0.13)
	_curve[0] = start
	for i in LINKS:
		var t := (i + 1.0) / LINKS
		var sway := sin(_clock * 4.6 - t * 3.2)
		var loop := Vector3(-1.48, 0.81, -0.07)
		var curl := Vector3.ZERO.bezier_interpolate(Vector3(-0.74, -0.23, -0.05),
				Vector3(-1.5, 0.15, -0.14), loop, t / 0.60)
		if t > 0.60:
			curl = loop.bezier_interpolate(Vector3(-1.46, 1.35, -0.02),
					Vector3(-0.89, 1.32, 0.05), Vector3(-0.96, 0.9, 0.03), (t - 0.60) / 0.40)
		curl += Vector3(0.13, 0.12, 0.07) * sway * t
		var low := Vector3(-1.25 * sin(t * 2.1), -0.07 * sin(t * 3.0), 0.36 * sin(t * 5.3))
		_curve[i+1] = start + curl.lerp(low, fold)
	# Transport the normal around the bend instead of choosing a new
	# up axis at every section. Adjacent rings share their vertices.
	var up := Vector3.BACK
	for i in LINKS + 1:
		var tangent := _curve[mini(LINKS,i+1)] - _curve[maxi(0,i-1)]
		var frame := Basis.looking_at(tangent, up, true)
		_tail.set_bone_pose(i, Transform3D(frame, _curve[i]))
		up = frame.y


func cling(time: float, toward: Vector3, step: Vector3, draw: float) -> void:
	_clock = time
	_stride += step.length() * TAU / 1.68
	var sway := sin(_stride) if not step.is_zero_approx() else 0.0
	var lift := sin(_stride * 2.0) * 0.036 + sin(time * 6.0) * 0.022
	_body.position = Vector3(sway * 0.08, 0.75 + lift, -0.08)
	_body.rotation = Vector3(0.09, -0.18 * draw, -0.11 * sway + 0.14 * draw)
	_mask.position = Vector3(0, 0.63, 0.105)
	var gaze := (toward - head_pose().origin).normalized()
	_mask.rotation = Vector3(clampf(-asin(gaze.y), -0.2, 0.92),
			clampf(atan2(gaze.x, gaze.z), -0.85, 0.85), sin(time * 3.4) * 0.075)
	for i in 2:
		var s := i * 2 - 1
		var beat := _stride + PI * i
		var grip := step.normalized() * cos(beat) * 0.29
		grip.z += maxf(0.0, -s * sway) * 0.18
		_arms[i].position = Vector3(s * 0.78, 1.17, -0.58) + grip
		_arms[i].rotation = Vector3(0.0, 0.0, -0.34 * s)
		_feet[1-i].position = Vector3(-s * 0.46, 0.31, -0.58) + grip
		_feet[1-i].rotation = Vector3(0.0, 0.0, s * 1.79)
	_throw(draw, toward)
	_join(0.0)


func _throw(draw: float, toward: Vector3) -> void:
	var cock := smoothstep(0.0, 0.45, draw)
	var snap := smoothstep(0.83, 1.0, draw)
	var raised := Vector3(0.91, 1.68 + 0.11 * cock, 0.05)
	var shoulder := Vector3(0.42, 0.99, 0.1)
	var push := shoulder + shoulder.direction_to(toward) * 0.98
	hand.position = hand.position.lerp(raised, cock).lerp(push, snap)
	hand.rotation.x = snap * 1.65
	_pinch.visible = draw > 0.0 and draw < 1.0
	_pinch.scale = Vector3.ONE * (0.35 + cock * 1.27)
	if draw >= 1.0:
		_last_cast = _clock
		_reach = push
	var recover := smoothstep(0.0, 0.24, _clock - _last_cast)
	hand.position = _reach.lerp(hand.position, recover)
	hand.rotation.x = lerpf(1.65, hand.rotation.x, recover)
	for i in _dust.size():
		var t := fmod(_clock * 2.1 + i * 0.38, 1.0)
		_dust[i].visible = draw > 0.27 and draw < 0.99
		_dust[i].position = hand.position + Vector3(0.13 * cos(i * 3.8), -1.4 * t * t, 0.09 * sin(i))
		_dust[i].scale = Vector3.ONE * 0.065 * (1.0 - t)


func doze() -> void:
	_open.hide()
	_closed.show()
	_sand.set_shader_parameter("wet", 1.0)


func remember_pose() -> void:
	for part: Node3D in [_body, _mask, _arms[0], _arms[1], _feet[0], _feet[1]]:
		_last_pose[part] = part.transform


func tumble(age: float) -> void:
	_pinch.hide()
	for grain in _dust:
		grain.hide()
	_body.position = Vector3(0, 0.78, 0.03)
	_body.rotation = Vector3(-0.26, 0.15, 0.48 * sin(age * 6.0))
	_mask.rotation = Vector3(-0.15, 0.0, 0.0)
	for i in 2:
		var s := i * 2 - 1
		_arms[i].position = Vector3(0.88 * s, 1.49 + 0.2 * sin(age * 16.0 + i), 0.06)
		_feet[i].position = Vector3(0.43 * s, 0.21, 0.28)
	_fold_from_pose(smoothstep(0.0, 0.12, age))
	_join(0.0)


func land(age: float, asleep: bool) -> void:
	var rest := smoothstep(0.0, 0.38, age)
	var breath := 0.025 * sin(age * 3.6)
	var height := 0.46 + breath - 0.13 * sin(rest * PI)
	_body.position = Vector3(0, height, 0)
	_body.rotation = Vector3(0.07, 0.0, (1.33 if asleep else 0.16) * rest)
	_mask.rotation = Vector3(0.15, 0.07, 0.0)
	for i in 2:
		var s := i * 2 - 1
		_arms[i].position = Vector3(0.67 * s, 0.17, 0.4)
		_arms[i].rotation = Vector3(1.55, s * 0.47, 0)
		_feet[i].position = Vector3(0.46 * s, 0.14, 0.13)
	_pool.visible = asleep
	_fold_from_pose(smoothstep(0.0, 0.12, age))
	_join(rest)
