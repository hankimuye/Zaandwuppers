extends Node3D
## Common pose and wetness interface for campaign guards.
const COCOA := Color("401b12")
const TURF := Color("869c30")
const GRAIN := Color("efaa2e")
const HONEY := Color("ffcf41")
const HIT_SECONDS := 0.24

var hand := Node3D.new()
var _body := Node3D.new()
var _head := Node3D.new()
var _hit_phase := 1.0
var _hit_side := 1.0
var _hit_weight := 1.0
var _hit_from := Transform3D.IDENTITY
var _sand := ShaderMaterial.new()
var _wet := 0.0
var _sphere := SphereMesh.new()
var _palette := {}
var _open := Node3D.new()
var _closed := Node3D.new()
var _arms: Array[Node3D] = []
var _feet: Array[Node3D] = []
var _crest := Node3D.new()
var _pinch: MeshInstance3D
var _sign: Label3D
var _pool := Node3D.new()
var _idle_sway := 0.0
var _meshes: Dictionary
var _last_pose: Dictionary[Node3D, Transform3D] = {}


# Recoil moves the face and headdress together, independent of the throwing hand.
func _rig() -> void:
	add_child(_body)
	_body.add_child(_head)
	_head.add_child(_open)
	_head.add_child(_closed)
	_head.add_child(_crest)
	_closed.hide()
	add_child(_pool)
	_pool.hide()


# Mesh data is shared between guards. Material and pose always belong to this guard.
func _assemble(meshes: Dictionary) -> void:
	_meshes = meshes
	_sand.shader = preload("res://campaign/sand_surface.gdshader")
	_rig()
	_piece(_open, &"eyes")


func _piece(parent: Node3D, id: StringName) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = _meshes[id]
	part.material_override = _sand
	parent.add_child(part)
	return part


# Both halves of a limb turn on the same hinge. Using the bend plane
# instead of a world up vector keeps the patella forward in a deep fold.
func _joint(upper: Node3D, lower: Node3D, start: Vector3, end: Vector3,
		pole: Vector3, length: float, flexion: float, upper_width := 1.0) -> void:
	var span := end - start
	var bend := pole.slide(span.normalized()).normalized()
	var joint := start.lerp(end,0.5) + bend * sqrt(maxf(0.0, length*length - 0.25*span.length_squared()))
	var hinge := bend.cross(span).normalized() * flexion
	_place_segment(upper, start, joint, hinge, length, upper_width)
	_place_segment(lower, joint, end, hinge, length)


func _place_segment(part: Node3D, base: Vector3, tip: Vector3, hinge: Vector3,
		length: float, width := 1.0) -> void:
	var axis := tip - base
	var y := axis.normalized().cross(hinge)
	part.transform = Transform3D(Basis(hinge * width, y * width, axis / length), base)


# A cycle spans two steps. The sole travels back at ground speed until
# toe-off. A stance longer than one step leaves both feet down briefly.
# X is reach in step lengths, Y is the fraction of peak clearance.
func _step_arc(phase: float, stance: float) -> Vector2:
	var swing := clampf((phase - stance) / (2.0 - stance), 0.0, 1.0)
	return Vector2(stance * 0.5 - phase + 2.0 * smoothstep(0, 1, swing), sin(PI * swing))


func _fold_from_pose(t: float) -> void:
	if t >= 1.0:
		_last_pose.clear()
		return
	for part in _last_pose:
		part.transform = _last_pose[part].interpolate_with(part.transform, t)


func _ready() -> void:
	_sand.shader = preload("res://campaign/grains.gdshader")
	_palette[GRAIN] = _sand
	_sphere.radial_segments = 24
	_sphere.rings = 12
	_rig()
	_blob(_head, Vector3(0, 0.75, 0), Vector3(1.22, 1.32, 1.04))
	_blob(_body, Vector3(0, 0.50, -0.03), Vector3(1.30, 0.86, 1.10))
	_face()
	_limbs()
	_tuft()
	_blob(_pool, Vector3(0, 0.013, 0), Vector3(2.00, 0.022, 1.54), Color("2397b1"))
	for i in 9:
		var at := Vector3(cos(2.4 * i), 0, sin(2.4 * i)) * (0.79 + 0.13 * sin(i))
		_blob(_pool, at, Vector3(0.40, 0.032, 0.41), Color("5dd2e0"))
	_sign = Label3D.new()
	add_child(_sign)
	_sign.text = "!"
	_sign.font_size = 96
	_sign.outline_size = 24
	_sign.pixel_size = 0.006
	_sign.modulate = Color("ffe76b")
	_sign.outline_modulate = Color("9b3419")
	_sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_sign.position.y = 2.18
	_sign.hide()


func _blob(parent: Node3D, at: Vector3, size: Vector3, color := GRAIN) -> MeshInstance3D:
	if not _palette.has(color):
		var paint := StandardMaterial3D.new()
		paint.albedo_color = color
		paint.roughness = 0.80
		_palette[color] = paint
	var shape := MeshInstance3D.new()
	shape.mesh = _sphere
	shape.material_override = _palette[color]
	shape.position = at
	shape.scale = size
	parent.add_child(shape)
	return shape


func _face() -> void:
	for side in [-1.0, 1.0]:
		var x: float = 0.214 * side
		_blob(_open, Vector3(x, 0.94, 0.472), Vector3(0.177, 0.235, 0.115), COCOA)
		_blob(_open, Vector3(x - 0.029, 0.987, 0.523), Vector3.ONE * 0.061, Color.WHITE)
		_blob(_open, Vector3(x + 0.031, 0.904, 0.525), Vector3.ONE * 0.027, HONEY)
		var brow := _blob(_open, Vector3(x, 1.13, 0.39), Vector3(0.185, 0.043, 0.062), COCOA)
		brow.rotation.z = side * 0.18 - 0.09
		var blush := _blob(_head, Vector3(side * 0.353, 0.797, 0.418),
				Vector3(0.168, 0.081, 0.038), Color("e9662a"))
		blush.rotation.y = side * 0.58
		for i in [-1, 1]:
			var lid := _blob(_closed, Vector3(x + i * 0.047, 0.97, 0.46 - side * i * 0.018),
					Vector3(0.14, 0.075, 0.065), COCOA)
			lid.rotation.z = i * 0.37
	_blob(_open, Vector3(0, 0.741, 0.518), Vector3(0.333, 0.206, 0.044), COCOA)
	_blob(_open, Vector3(0, 0.849, 0.527), Vector3(0.352, 0.133, 0.038))
	_blob(_open, Vector3(0, 0.694, 0.534), Vector3(0.168, 0.081, 0.025), Color("f97653"))
	_blob(_head, Vector3(0, 0.843, 0.549), Vector3(0.112, 0.076, 0.071))
	_blob(_closed, Vector3(0, 0.72, 0.521), Vector3(0.102, 0.131, 0.037), COCOA)


func _limbs() -> void:
	for side in [-1.0, 1.0]:
		var foot := Node3D.new()
		_body.add_child(foot)
		_feet.append(foot)
		foot.position = Vector3(0.35 * side, 0.19, 0.15)
		_blob(foot, Vector3.ZERO, Vector3(0.42, 0.37, 0.56))
		_blob(foot, Vector3(0, -0.03, 0.11), Vector3(0.46, 0.31, 0.44))
		var arm := Node3D.new()
		_body.add_child(arm)
		_arms.append(arm)
		arm.position = Vector3(0.47 * side, 0.66, 0)
		_blob(arm, Vector3(0, -0.2, 0), Vector3(0.249, 0.598, 0.26))
		var palm := hand if side > 0 else Node3D.new()
		palm.position = Vector3(0, -0.46, 0)
		arm.add_child(palm)
		_blob(palm, Vector3.ZERO, Vector3(0.291, 0.273, 0.262))
		for i in [-1, 0, 1]:
			var fingertip := Vector3(i * 0.091, -0.121 + 0.033 * absf(i), 0)
			_blob(palm, fingertip, Vector3(0.11, 0.169, 0.16)).rotation.z = i * 0.44
	_pinch = _blob(hand, Vector3(0, -0.148, 0), Vector3.ONE * 0.314, Color("e57e14"))
	_pinch.hide()


func _tuft() -> void:
	_crest.position.y = 1.36
	for i in 3:
		var stalk := ImmediateMesh.new()
		var paint := StandardMaterial3D.new()
		paint.albedo_color = [TURF, HONEY, Color("557c28")][i]
		paint.cull_mode = BaseMaterial3D.CULL_DISABLED
		stalk.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP, paint)
		for j in 13:
			var t := j / 12.0
			var arc := Vector3(-0.76 * pow(t, 1.6), 1.54 * t * (1.03 - t), t * (i - 1) * 0.27)
			var point: Vector3 = arc * [0.81, 1.12, 0.98][i]
			var edge := Vector3(1.03 - t * 2, 0.9 * t, 0.7) * (0.071 * (1.0 - t * t))
			stalk.surface_set_normal(Vector3.BACK)
			stalk.surface_add_vertex(point - edge)
			stalk.surface_add_vertex(point + edge)
		stalk.surface_end()
		var leaf := MeshInstance3D.new()
		leaf.mesh = stalk
		_crest.add_child(leaf)


func pose(time: float, pose_scale: Vector3, crouch: float, leap: float, warning: bool, holding: bool) -> void:
	_idle_sway = sin(time * 5.5) * 0.08
	_body.scale = pose_scale
	_arms[0].rotation.z = -0.45 - leap * 1.42 - crouch * 0.4
	_arms[1].rotation.z = 0.46 + leap * 1.94 + crouch * 1.65
	_arms[1].rotation.x = -0.62 * leap
	_feet[0].position.y = 0.19 + leap * 0.16
	_feet[0].rotation.x = -leap * 0.68
	_feet[1].rotation.x = leap * 0.94
	_crest.rotation.z = _idle_sway + crouch * 0.72 - leap * 0.21
	_pinch.visible = holding
	if _sign:
		_sign.visible = warning
		_sign.position.y = 2.2 - 0.48 * crouch + 0.057 * sin(time * 18.0)


func release_point() -> Vector3:
	return hand.global_position


# A closed shell can react to a jet without accumulating wetness.
func glance() -> void:
	pass


func set_wetness(fraction: float) -> void:
	_wet = fraction
	_sand.set_shader_parameter("wet", _wet)


func dampen(fraction: float, amount: int) -> void:
	set_wetness(fraction)
	_hit_from = _head.transform
	_hit_phase = 0.0
	_hit_side *= -1.0
	_hit_weight = minf(1.3, 1.0 + 0.2 * (amount - 1))


# The simulation clock freezes with pause. Blend rapid hits from the current
# tilt, rock back briefly, then overshoot a little before settling.
func advance_hit(delta: float) -> void:
	if _hit_phase >= 1.0:
		return
	_hit_phase = minf(1.0, _hit_phase + delta / HIT_SECONDS)
	var rise := smoothstep(0.0, 0.25, _hit_phase)
	var kick := 1.0 - smoothstep(0.25, 0.65, _hit_phase)
	kick -= 0.22 * (smoothstep(0.52, 0.74, _hit_phase) - smoothstep(0.74, 1.0, _hit_phase))
	kick *= _hit_weight
	var pivot := Vector3(0, 0.67, 0)
	var tilt := Basis.from_euler(Vector3(-0.16, -0.08 * _hit_side, 0.14 * _hit_side) * kick)
	var back := Vector3(0, 0.012, -0.04) * kick
	var recoil := Transform3D(tilt, pivot + back - tilt * pivot)
	_head.transform = _hit_from.interpolate_with(recoil, rise) if rise < 1.0 else recoil


func doze() -> void:
	_open.hide()
	_pinch.hide()
	_closed.show()
	_sign.text = "z Z"
	_sign.modulate = Color("b8efff")
	_sign.outline_modulate = Color("185173")
	_sign.hide()


func settle(time: float) -> void:
	var t := smoothstep(0.0, 0.40, time)
	var breathe := sin(time * 3.4)
	_sand.set_shader_parameter("wet", lerpf(_wet, 1.0, t))
	_body.scale = Vector3.ONE.lerp(Vector3(1.32, 0.48 + breathe * 0.028, 1.16), t)
	_crest.rotation.z = 0.93 * t
	for side in 2:
		_arms[side].rotation = Vector3(-0.58, 0, (side * 2 - 1) * 0.27)
		_feet[side].position.y = 0.19
		_feet[side].rotation = Vector3.ZERO
	_pool.visible = time >= 0.20
	_sign.visible = t >= 0.9
	_sign.position = Vector3(0.35, 1.08 + breathe * 0.065, 0.0)
	_sign.pixel_size = 0.003
