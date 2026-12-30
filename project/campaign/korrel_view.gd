extends Node3D
## The model faces +Z. All poses follow session time so pausing freezes the warning.
const COCOA := Color("401b12")
const TURF := Color("869c30")
const GRAIN := Color("efaa2e")
const HONEY := Color("ffcf41")
const STRIDE := 1.20  # Metres per pair of steps.

var hand := Node3D.new()
var _body := Node3D.new()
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
var _marching := false
var _idle_sway := 0.0


func _ready() -> void:
	_sand.shader = preload("res://campaign/grains.gdshader")
	_palette[GRAIN] = _sand
	_sphere.radial_segments = 24
	_sphere.rings = 12
	add_child(_body)
	_body.add_child(_open)
	_body.add_child(_closed)
	_body.add_child(_crest)
	_closed.hide()
	_blob(_body, Vector3(0, 0.75, 0), Vector3(1.22, 1.32, 1.04))
	_blob(_body, Vector3(0, 0.50, -0.03), Vector3(1.30, 0.86, 1.10))
	_face()
	_limbs()
	_tuft()
	add_child(_pool)
	_pool.hide()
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
		var blush := _blob(_body, Vector3(side * 0.353, 0.797, 0.418),
				Vector3(0.168, 0.081, 0.038), Color("e9662a"))
		blush.rotation.y = side * 0.58
		for i in [-1, 1]:
			var lid := _blob(_closed, Vector3(x + i * 0.047, 0.97, 0.46 - side * i * 0.018),
					Vector3(0.14, 0.075, 0.065), COCOA)
			lid.rotation.z = i * 0.37
	_blob(_open, Vector3(0, 0.741, 0.518), Vector3(0.333, 0.206, 0.044), COCOA)
	_blob(_open, Vector3(0, 0.849, 0.527), Vector3(0.352, 0.133, 0.038))
	_blob(_open, Vector3(0, 0.694, 0.534), Vector3(0.168, 0.081, 0.025), Color("f97653"))
	_blob(_body, Vector3(0, 0.843, 0.549), Vector3(0.112, 0.076, 0.071))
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
	_end_march()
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
	_sign.visible = warning
	_sign.position.y = 2.2 - 0.48 * crouch + 0.057 * sin(time * 18.0)


# Apply after the resting pose. The phase follows distance travelled, including turns.
func march(phase: float, weight: float) -> void:
	var strength := clampf(weight, 0.0, 1.0)
	_marching = true
	var bounce := 0.045 * strength * sin(phase) * sin(phase)
	_body.position.y = bounce
	var ground := lerpf(0.19, (0.19 - bounce) / _body.scale.y, strength)
	_crest.rotation.z = lerpf(_idle_sway, 0.27 * sin(phase - 0.4), strength)
	for i in 2:
		# The planted foot retreats at ground speed. The other lifts and swings through.
		var step := fposmod(phase / PI + i, 2.0)
		var reach := 0.5 - step
		var lift := 0.0
		if step > 1.0:
			var swing := step - 1.0
			reach = 2.0 * smoothstep(0.0, 1.0, swing) - swing - 0.5
			lift = sin(PI * swing) * strength
		_feet[i].position.z = 0.15 + reach * STRIDE * 0.5 * strength
		_feet[i].position.y = ground + 0.19 * lift
		_feet[i].rotation.x = -0.47 * lift
		_arms[i].rotation.x = 0.88 * cos(PI * step) * strength


func _end_march() -> void:
	if not _marching:
		return
	_marching = false
	_body.position.y = 0.0
	_crest.rotation.z = _idle_sway
	for i in 2:
		_feet[i].position = Vector3((i * 2 - 1) * 0.35, 0.19, 0.15)
		_feet[i].rotation.x = 0.0
		_arms[i].rotation.x = 0.0


func release_point() -> Vector3:
	return hand.global_position


func dampen(fraction: float) -> void:
	_wet = fraction
	_sand.set_shader_parameter("wet", _wet)


func doze() -> void:
	_end_march()
	_open.hide()
	_pinch.hide()
	_closed.show()
	_sign.text = "z Z"
	_sign.modulate = Color("b8efff")
	_sign.outline_modulate = Color("185173")
	_sign.hide()


func settle(time: float) -> void:
	_end_march()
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
