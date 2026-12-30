extends "res://campaign/korrel_view.gd"
## A sand crab shelters in a salvaged bucket. Local +Z faces the player.
const IRON := Color("26313a")
const BRASS := Color("c08e51")
const SHELL := Color("af4e29")
const RIDGE := Color("d37d40")
const TIP := Color("55322b")
const JOINT := Color("603523")
const EYE := Color("ffb332")

var _pail := ShaderMaterial.new()
var _enamel := Color.TRANSPARENT
var _eyes := StandardMaterial3D.new()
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
	_blob(_body, Vector3(0, 0.435, 0), Vector3(1.0, 0.77, 0.86))
	_face()
	_limbs()
	_bucket()
	add_child(_pool)
	_pool.hide()
	_blob(_pool, Vector3(0, 0.011, 0), Vector3(1.34, 0.018, 1.04), Color("365c62"))
	animate(0, 0, false, 0, false, 0, Color("1d605e"))


func _face() -> void:
	_eyes.albedo_color = EYE
	_eyes.emission_enabled = true
	_eyes.emission = EYE
	_palette[EYE] = _eyes
	for side in [-1.0, 1.0]:
		var eye := Vector3(side * 0.158, 0.641, 0.353)
		var slant: float = side * 0.23
		_blob(_body, eye, Vector3(0.30, 0.171, 0.165), IRON).rotation.z = slant
		_blob(_open, eye + Vector3(0, 0, 0.063), Vector3(0.197, 0.073, 0.068), EYE).rotation.z = slant
		_blob(_open, eye + Vector3(0, 0, 0.10), Vector3(0.034, 0.076, 0.026), JOINT)
		_blob(_closed, eye + Vector3(0, -0.012, 0.073), Vector3(0.20, 0.021, 0.034), BRASS)
		# Ridge above the eye and two interlocking plates below it.
		_blob(_body, eye + Vector3(0, 0.078, 0), Vector3(0.34, 0.10, 0.17)).rotation.z = slant
		_blob(_body, Vector3(side * 0.166, 0.423, 0.372),
				Vector3(0.285, 0.124, 0.126), SHELL).rotation.z = side * 0.60
		_blob(_body, Vector3(side * 0.202, 0.355, 0.323),
				Vector3(0.271, 0.096, 0.147), RIDGE).rotation.z = side * 0.58


# Tapered pieces meet at hinge points. The shorter moving jaw pivots independently.
func _segment(parent: Node3D, a: Vector3, b: Vector3, start: float, end: float, tint: Color) -> void:
	var mesh := CylinderMesh.new()
	mesh.radial_segments = 8
	mesh.rings = 0
	mesh.bottom_radius = start
	mesh.top_radius = end
	mesh.height = a.distance_to(b)
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = _palette[tint]
	part.position = (a + b) / 2
	part.basis = Basis(Quaternion(Vector3.UP, a.direction_to(b)))
	parent.add_child(part)


func _limbs() -> void:
	for side in [-1.0, 1.0]:
		for index in 3:
			var leg := Node3D.new()
			add_child(leg)
			_feet.append(leg)
			leg.position = Vector3(side * 0.32, 0.241, (index - 1) * 0.22)
			var shin := Node3D.new()
			leg.add_child(shin)
			_shins.append(shin)
			shin.position = Vector3(side * 0.236, 0.096, 0)
			_blob(leg, shin.position, Vector3(0.143, 0.146, 0.147), JOINT)
			_segment(leg, Vector3.ZERO, shin.position, 0.081, 0.057, SHELL)
			var ankle := Vector3(side * 0.097, -0.186, 0.016)
			_blob(shin, ankle, Vector3(0.129, 0.13, 0.121), TIP)
			_segment(shin, Vector3.ZERO, ankle, 0.082, 0.063, RIDGE)
			_segment(shin, ankle, Vector3(side * 0.137, -0.34, 0.05), 0.065, 0.009, TIP)

		var arm := Node3D.new()
		_body.add_child(arm)
		_arms.append(arm)
		arm.position = Vector3(side * 0.36, 0.36, 0.126)
		var claw := hand if side > 0 else Node3D.new()
		arm.add_child(claw)
		_claws.append(claw)
		claw.position = Vector3(side * 0.35, 0.116, 0.235)
		_segment(arm, Vector3.ZERO, claw.position, 0.108, 0.077, JOINT)
		claw.scale = Vector3.ONE * (1.12 if side > 0 else 0.94)
		_blob(claw, Vector3.ZERO, Vector3(0.391, 0.32, 0.302), SHELL)
		_blob(claw, Vector3(side * 0.11, 0.031, 0.034), Vector3(0.184, 0.33, 0.269), RIDGE)
		var bend := Vector3(side * 0.146, 0.234, 0.019)
		_segment(claw, Vector3(side * 0.083, 0.06, 0), bend, 0.121, 0.073, RIDGE)
		_segment(claw, bend, Vector3(side * 0.039, 0.397, 0.06), 0.078, 0.006, TIP)
		var thumb := Node3D.new()
		claw.add_child(thumb)
		_thumbs.append(thumb)
		thumb.position = Vector3(-side * 0.098, 0.076, 0.015)
		var knuckle := Vector3(-side * 0.026, 0.141, 0.04)
		_segment(thumb, Vector3.ZERO, knuckle, 0.089, 0.064, SHELL)
		_segment(thumb, knuckle, Vector3(side * 0.08, 0.276, 0.058), 0.066, 0.007, TIP)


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
	_crest.position = Vector3(0, 0.767, -0.024)
	_pail.shader = preload("res://campaign/bucket_enamel.gdshader")
	_palette[BRASS].metallic = 0.32
	_palette[BRASS].roughness = 0.43
	_band(0.18, 0.36, 0.406, 0.318, _pail)
	_band(0, 0.077, 0.463, 0.415, _palette[IRON])
	_band(0.035, 0.02, 0.433, 0.424, _palette[BRASS])
	_band(0.324, 0.036, 0.341, 0.336, _palette[IRON])
	_band(0.363, 0.032, 0.339, 0.334, _palette[BRASS])
	_band(0.38, 0.009, 0.303, 0.295, _palette[IRON])
	for i in 10:
		var a := (i + 0.5) * TAU / 10
		_blob(_crest, Vector3(sin(a) * 0.39, 0.084, cos(a) * 0.39),
				Vector3.ONE * 0.045, BRASS)
	for side in [-1.0, 1.0]:
		_blob(_crest, Vector3(side * 0.387, 0.14, 0), Vector3(0.11, 0.135, 0.135), IRON)
		_blob(_crest, Vector3(side * 0.43, 0.14, 0), Vector3.ONE * 0.077, BRASS)


func animate(time: float, stride: float, moving: bool, wind: float, rushing: bool,
		dazed: float, paint: Color) -> void:
	if _enamel != paint:
		_enamel = paint
		_pail.set_shader_parameter("enamel", paint)
	# Raise both pincers early, hold them apart and draw back just before release.
	var brace := smoothstep(0.0, 0.48, wind)
	var draw := smoothstep(0.52, 0.96, wind)
	var dash := 1.0 if rushing else 0.0
	var sway := sin(stride) if moving else 0.0
	var wobble := sin(16 * time) * dazed
	var recoil := smoothstep(0.82, 1.0, dazed)
	var lift := sin(time * 4.9) * 0.009 + absf(sway) * 0.022
	_eyes.emission_energy_multiplier = 0.18 + 1.35 * brace
	_body.position = Vector3(0, lift - 0.058 * brace, -0.10 * draw + 0.075 * dash)
	_body.rotation.z = -0.032 * sway + 0.11 * wobble
	_crest.rotation = Vector3(-0.135 + 0.08 * draw + 0.16 * dash - 0.22 * recoil, 0,
			0.055 + 0.066 * sway - 0.23 * wobble)
	for i in 2:
		var side := float(2 * i - 1)
		_arms[i].position.y = 0.32 + 0.36 * brace - 0.13 * dazed
		_arms[i].rotation = Vector3(0, side * (0.86 * recoil - 0.61 * dash),
				side * (-0.11 + 0.086 * sin(time * 5 + i) + 0.65 * brace - 0.30 * dazed))
		_claws[i].rotation.z = side * (0.41 - 1.26 * brace + 0.40 * dash)
		_thumbs[i].rotation.z = side * (0.08 + 0.42 * brace + 0.13 * sin(12 * time))
	for i in 6:
		var side := -1.0 if i < 3 else 1.0
		var step := stride + (i % 2) * PI
		var swing := sin(step) if moving else 0.0
		var raise := maxf(0, swing)
		_feet[i].rotation.y = side * (0.56 * (1 - i % 3) + 0.34 * swing)
		_feet[i].rotation.z = side * (0.27 * raise - 0.12 * brace)
		_shins[i].rotation.z = side * (0.33 * raise + 0.28 * brace)


func doze() -> void:
	_open.hide()
	_closed.show()


func settle(time: float) -> void:
	var t := smoothstep(0.0, 0.42, time)
	var breathe := sin(3.4 * time)
	_sand.set_shader_parameter("wet", lerpf(_wet, 1.0, t))
	_body.scale = Vector3.ONE.lerp(Vector3(1.08, 0.57 + 0.016 * breathe, 1.07), t)
	_body.position = Vector3.ZERO
	_body.rotation.z = 0
	_crest.rotation = Vector3(-0.12 + 0.39 * t, 0, 0.055 + t * 0.26)
	for i in 2:
		var side := float(2 * i - 1)
		_arms[i].position.y = 0.36
		_arms[i].rotation = Vector3(0, 0, -side * 0.44 * t)
		_claws[i].rotation.z = side * 1.27 * t
		_thumbs[i].rotation.z = 0
	for leg in _feet:
		leg.scale.y = 1.0 - 0.58 * t
		leg.position.y = 0.241 * leg.scale.y
	_pool.visible = time > 0.09
