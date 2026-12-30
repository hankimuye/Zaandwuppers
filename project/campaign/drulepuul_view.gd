extends "res://campaign/korrel_view.gd"
## A little sand crab under an upturned beach bucket. Local +Z faces the player.
const ORANGE := Color("ed5223")
const APRICOT := Color("ff9035")
const SHELL := Color("fff4d3")
const INK := Color("312034")

var _pail := StandardMaterial3D.new()
var _bail := Node3D.new()
var _stars := Node3D.new()
var _claws: Array[Node3D] = []
var _thumbs: Array[Node3D] = []
var _shins: Array[Node3D] = []


func _ready() -> void:
	_sand.shader = preload("res://campaign/grains.gdshader")
	_palette[GRAIN] = _sand
	_sphere.radial_segments = 16
	_sphere.rings = 8
	add_child(_body)
	_body.add_child(_open)
	_body.add_child(_closed)
	_body.add_child(_crest)
	_closed.hide()
	_blob(_body, Vector3(0, 0.44, 0), Vector3(1.00, 0.76, 0.86))
	_face()
	_limbs()
	_bucket()
	_effects()
	animate(0, 0, false, 0, false, 0, Color("00a3aa"))


func _face() -> void:
	for side in [-1.0, 1.0]:
		var eye := Vector3(side * 0.17, 0.59, 0.35)
		_blob(_body, eye, Vector3(0.315, 0.34, 0.21), SHELL)
		var gaze := eye + Vector3(-side * 0.018, 0.018, 0.074)
		_blob(_open, gaze, Vector3(0.205, 0.239, 0.125), INK)
		_blob(_open, gaze + Vector3(-0.032, 0.055, 0.056), Vector3.ONE * 0.065, Color.WHITE)
		_blob(_open, gaze + Vector3(0.033, -0.041, 0.055), Vector3.ONE * 0.034, HONEY)
		for k in [-1.0, 1.0]:
			var lid := _blob(_closed, eye + Vector3(k * 0.051, 0.005, 0.102),
					Vector3(0.138, 0.044, 0.038), INK)
			lid.rotation.z = 0.35 * k
		var cheek := _blob(_body, Vector3(side * 0.304, 0.395, 0.34),
				Vector3(0.149, 0.068, 0.054), ORANGE)
		cheek.rotation.y = side * 0.51
	_blob(_open, Vector3(0, 0.359, 0.406), Vector3(0.275, 0.182, 0.067), COCOA)
	_blob(_open, Vector3(0, 0.315, 0.432), Vector3(0.14, 0.057, 0.023), Color("ff7665"))
	_blob(_open, Vector3(0, 0.445, 0.429), Vector3(0.304, 0.108, 0.046))
	_blob(_closed, Vector3(0, 0.354, 0.417), Vector3(0.093, 0.10, 0.038), COCOA)


func _limbs() -> void:
	for side in [-1.0, 1.0]:
		for index in 3:
			var leg := Node3D.new()
			add_child(leg)
			_feet.append(leg)
			leg.position = Vector3(side * 0.33, 0.24, (index - 1) * 0.20)
			_blob(leg, Vector3(side * 0.101, 0.039, 0), Vector3(0.31, 0.135, 0.13),
					APRICOT).rotation.z = side * 0.34
			var shin := Node3D.new()
			leg.add_child(shin)
			_shins.append(shin)
			shin.position = Vector3(side * 0.21, 0.08, 0)
			_blob(shin, Vector3(side * 0.061, -0.147, 0), Vector3(0.118, 0.367, 0.125),
					ORANGE).rotation.z = side * 0.37
		var arm := Node3D.new()
		_body.add_child(arm)
		_arms.append(arm)
		arm.position = Vector3(side * 0.376, 0.37, 0.116)
		_blob(arm, Vector3(side * 0.083, 0.048, 0.065), Vector3(0.25, 0.166, 0.246))
		var claw := hand if side > 0 else Node3D.new()
		arm.add_child(claw)
		_claws.append(claw)
		claw.position = Vector3(side * 0.197, 0.071, 0.162)
		_blob(claw, Vector3.ZERO, Vector3(0.304, 0.265, 0.256), ORANGE)
		_blob(claw, Vector3(side * 0.087, 0.103, 0), Vector3(0.158, 0.246, 0.176), ORANGE)
		_blob(claw, Vector3(side * 0.063, 0.20, 0), Vector3(0.106, 0.156, 0.121),
				APRICOT).rotation.z = side * 0.53
		_blob(claw, Vector3(side * 0.074, 0.041, 0.104), Vector3(0.055, 0.077, 0.034), HONEY)
		var thumb := Node3D.new()
		claw.add_child(thumb)
		_thumbs.append(thumb)
		thumb.position = Vector3(-side * 0.072, 0.058, 0.028)
		_blob(thumb, Vector3(0, 0.060, 0), Vector3(0.107, 0.21, 0.135), APRICOT)


func _band(y: float, height: float, bottom: float, top: float, paint: Material) -> void:
	var shape := CylinderMesh.new()
	shape.radial_segments = 24
	shape.top_radius = top
	shape.bottom_radius = bottom
	shape.height = height
	shape.material = paint
	var ring := MeshInstance3D.new()
	ring.mesh = shape
	ring.position.y = y
	_crest.add_child(ring)


func _bucket() -> void:
	_crest.position = Vector3(0, 0.768, -0.025)
	_pail.roughness = 0.42
	_band(0.18, 0.36, 0.394, 0.318, _pail)
	_band(0.015, 0.069, 0.43, 0.43, _pail)
	_band(0.084, 0.048, 0.387, 0.377, _palette[SHELL])
	_band(0.36, 0.038, 0.332, 0.332, _pail)
	for i in 5:
		var a := i * TAU / 5
		var petal := _blob(_crest, Vector3(sin(a) * 0.068, 0.22 + cos(a) * 0.068,
				0.347 - cos(a) * 0.014), Vector3(0.064, 0.114, 0.041), SHELL)
		petal.rotation.z = -a
	_blob(_crest, Vector3(0, 0.22, 0.371), Vector3.ONE * 0.095, HONEY)
	_crest.add_child(_bail)
	_bail.position.y = 0.087
	for side in [-1.0, 1.0]:
		_blob(_crest, Vector3(side * 0.407, 0.087, 0), Vector3(0.11, 0.13, 0.13), HONEY)
	# The bail pivots on two brass studs. It hangs behind the brim when resting.
	var wire := ImmediateMesh.new()
	wire.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP, _palette[HONEY])
	for i in 21:
		var a := PI * i / 20
		var dir := Vector3(cos(a), sin(a), 0)
		for radius in [0.421, 0.457]:
			wire.surface_set_normal(Vector3.BACK)
			wire.surface_add_vertex(dir * radius)
	wire.surface_end()
	_palette[HONEY].cull_mode = BaseMaterial3D.CULL_DISABLED
	var handle := MeshInstance3D.new()
	handle.mesh = wire
	_bail.add_child(handle)
	_blob(_bail, Vector3(0, 0.438, 0), Vector3(0.203, 0.065, 0.065), SHELL)


func _effects() -> void:
	add_child(_pool)
	_pool.hide()
	_blob(_pool, Vector3(0, 0.018, 0), Vector3(1.77, 0.029, 1.26), Color("249fb8"))
	for i in 6:
		var a := TAU * i / 6
		_blob(_pool, Vector3(cos(a) * 0.76, 0.022, sin(a) * 0.56),
				Vector3(0.31, 0.035, 0.235), Color("74e8f7"))
	add_child(_sign)
	_sign.text = "!"
	_sign.font_size = 96
	_sign.pixel_size = 0.0056
	_sign.outline_size = 24
	_sign.modulate = Color("fff352")
	_sign.outline_modulate = Color("9b3419")
	_sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(_stars)
	_stars.position.y = 1.26
	var gold := StandardMaterial3D.new()
	gold.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	gold.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	gold.albedo_color = Color("ffdf39")
	gold.cull_mode = BaseMaterial3D.CULL_DISABLED
	var star := ImmediateMesh.new()
	star.surface_begin(Mesh.PRIMITIVE_TRIANGLES, gold)
	for i in 10:
		star.surface_add_vertex(Vector3.ZERO)
		for k in [i, i + 1]:
			var a := float(k) * PI / 5
			star.surface_add_vertex(Vector3(sin(a), cos(a), 0) * (0.056 if k % 2 else 0.134))
	star.surface_end()
	for i in 3:
		var sparkle := MeshInstance3D.new()
		sparkle.mesh = star
		sparkle.position = Vector3(cos(i * TAU / 3) * 0.43, 0.055 * i, sin(i * TAU / 3) * 0.39)
		sparkle.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_stars.add_child(sparkle)


func animate(time: float, stride: float, moving: bool, wind: float, rushing: bool,
		dazed: float, paint: Color) -> void:
	if _pail.albedo_color != paint:
		_pail.albedo_color = paint
	var brace := smoothstep(0, 0.82, wind)
	var dash := 1.0 if rushing else 0.0
	var sway := sin(stride) if moving else 0.0
	var wobble := sin(19 * time) * dazed
	var recoil := smoothstep(0.82, 1.0, dazed)
	var lift := sin(time * 4.9) * 0.009 + absf(sway) * 0.024
	_body.position.y = lift - 0.054 * brace
	_body.scale = Vector3(1 + 0.07 * brace, 1 - 0.045 * brace, 1)
	_body.rotation.z = -0.032 * sway + 0.077 * wobble
	_crest.rotation = Vector3(-0.08 + 0.21 * dash - 0.19 * recoil, 0,
			0.078 + 0.087 * sway - 0.19 * wobble)
	_bail.rotation.x = -1.96 + 1.95 * brace + 0.19 * sway - 0.3 * wobble
	_sign.visible = wind > 0
	_sign.position.y = 1.56 + 0.047 * sin(time * 19)
	_stars.visible = dazed > 0
	_stars.rotation.y = 6.7 * time
	for i in 2:
		var side := float(2 * i - 1)
		_arms[i].position.y = 0.37 + 0.15 * brace
		_arms[i].rotation = Vector3(0, side * (0.82 * recoil - 0.53 * dash),
				side * (-0.14 + 0.112 * sin(time * 5 + i) + 0.85 * brace - 0.42 * dazed))
		_claws[i].rotation.z = -side * 0.78 * brace
		_thumbs[i].rotation.z = side * (0.15 + brace * 0.66 + 0.21 * sin(14 * time))
	for i in 6:
		var side := -1.0 if i < 3 else 1.0
		var step := stride + (i % 2) * PI
		var swing := sin(step) if moving else 0.0
		var raise := maxf(0, swing)
		_feet[i].rotation.y = side * (0.47 * (1 - i % 3) + (0.32 * cos(step) if moving else 0.0))
		_feet[i].rotation.z = side * (0.3 * raise - 0.19 * brace)
		_shins[i].rotation.z = side * (0.31 * raise + 0.36 * brace)


func doze() -> void:
	_open.hide()
	_closed.show()
	_stars.hide()
	_sign.hide()
	_sign.text = "z Z"
	_sign.modulate = Color("b8efff")
	_sign.outline_modulate = Color("185173")
	_sign.pixel_size = 0.003


func settle(time: float) -> void:
	var t := smoothstep(0.0, 0.38, time)
	var breathe := sin(3.4 * time)
	_sand.set_shader_parameter("wet", lerpf(_wet, 1.0, t))
	_body.scale = Vector3.ONE.lerp(Vector3(1.13, 0.58 + 0.021 * breathe, 1.07), t)
	_body.position.y = 0
	_body.rotation.z = 0
	_crest.rotation.z = 0.08 + t * 0.33
	_bail.rotation.x = -2.15
	for i in 2:
		_arms[i].position.y = 0.37
		_arms[i].rotation = Vector3(0, 0, (1 - 2 * i) * 0.64 * t)
		_claws[i].rotation.z = 0
	for leg in _feet:
		leg.scale.y = 1.0 - 0.58 * t
		leg.position.y = 0.24 * leg.scale.y
	_pool.visible = time > 0.09
	_sign.visible = t > 0.84
	_sign.position = Vector3(0.38, 0.97 + breathe * 0.051, 0)
