extends "res://campaign/sand_guard_view.gd"
## The shell tilts toward the throwing hand. Feet stay planted through the lob.
const TILT := -0.23


func _face() -> void:
	super._face()
	for side in [-1, 1]:
		var brow := _blob(_open, Vector3(side * 0.21, 1.095, 0.426),
				Vector3(0.31, 0.092, 0.115))
		brow.rotation = Vector3(0, side * 0.36, side * 0.41)


func _tuft() -> void:
	_crest.position = Vector3(0.11, 1.23, -0.015)
	_crest.rotation.z = TILT
	var paint := StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo = true
	paint.vertex_color_is_srgb = true
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	var shell := ImmediateMesh.new()
	# Raised coral ribs fan out from the crown to a scalloped ivory lip.
	for ring in 6:
		shell.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP, paint)
		for i in 97:
			var angle := TAU * i / 96.0
			var outward := Vector3(cos(angle), 0, sin(angle))
			var ridge := sin(8.0 * angle)
			ridge *= ridge
			for j in range(ring, ring + 2):
				var t := j / 6.0
				var r := sin(t * 1.3) * (0.50 + 0.038 * ridge)
				var h := 0.31 * (cos(t * 1.3) - 0.27) + 0.025 * ridge * t
				var pink := Color("bd4652").lerp(Color("ffb29c"), ridge)
				shell.surface_set_color(pink.lerp(Color("ffe4b9"), smoothstep(0.69, 1.0, t)))
				shell.surface_set_normal((outward * t + Vector3.UP * (1.3 - t)).normalized())
				shell.surface_add_vertex(outward * r + Vector3.UP * h)
		shell.surface_end()
	var cap := MeshInstance3D.new()
	cap.mesh = shell
	_crest.add_child(cap)


func _limbs() -> void:
	super._limbs()
	_pinch.position.y = -0.315
	_pinch.scale = Vector3.ONE * 0.46
	_pinch.material_override.albedo_color = Color("f58212")
	var flecks := [Color("ffbb32"), Color("d7580e"), Color("ffdf73")]
	for i in 22:
		var y := (i + 0.5) / 11.0 - 1.0
		var r := sqrt(1.0 - y * y)
		var at := Vector3(cos(i * 2.4) * r, y, sin(i * 2.4) * r)
		_blob(_pinch, at * 0.49, Vector3.ONE * 0.085, flecks[i % 3])


func pose(time: float, pose_scale: Vector3, crouch: float, leap: float, warning: bool, holding: bool) -> void:
	super.pose(time, pose_scale, crouch, leap, warning, holding)
	var lift := smoothstep(1.8, 2.46, time)
	var swing := smoothstep(2.78, 3.18, time)
	var reach := lift * (1.0 - smoothstep(3.16, 3.81, time))
	_arms[1].position.y = 0.69 + reach * 0.16
	_arms[1].rotation.z = lerpf(0.99, 2.70 + 0.37 * swing, reach)
	_arms[1].rotation.x = lift * lerpf(-0.41, 1.73, swing) * (1.0 - smoothstep(3.43, 3.8, time))
	_arms[0].rotation = Vector3(-0.41, 0.49 * reach, -0.58 - reach * (1.22 - 0.81 * swing))
	_crest.rotation.z = TILT - crouch * 0.105 + 0.024 * sin(time * 5.5)


func release_point() -> Vector3:
	return _pinch.global_position


func settle(time: float) -> void:
	super.settle(time)
	_arms[1].position.y = 0.66
	_crest.rotation.z = TILT - 0.16 * smoothstep(0.0, 0.40, time)
