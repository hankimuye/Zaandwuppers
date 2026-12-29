extends Node3D
## The ground mark stays fixed. Only the session advances the wind and grains.
const COUNT := 180
const COLORS := [Color("d55a12"), Color("ff9825"), Color("ffc03f"), Color("ffe694")]
var _dust := MultiMesh.new()
var _mark := MeshInstance3D.new()
var _wind := MeshInstance3D.new()
var _mist := StandardMaterial3D.new()


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var grain := SphereMesh.new()
	grain.radial_segments = 6
	grain.rings = 3
	var paint := StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo = true
	paint.vertex_color_is_srgb = true
	paint.roughness = 1.0
	grain.material = paint
	_dust.transform_format = MultiMesh.TRANSFORM_3D
	_dust.use_colors = true
	_dust.mesh = grain
	_dust.instance_count = COUNT
	for i in COUNT:
		_dust.set_instance_color(i, COLORS[i % COLORS.size()])
	var cloud := MultiMeshInstance3D.new()
	cloud.multimesh = _dust
	for part in [cloud, _mark, _wind]:
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(part)
	_make_mark(_mesh(_mark, StandardMaterial3D.new()))
	_make_wind(_mesh(_wind, _mist))


func _mesh(part: MeshInstance3D, paint: StandardMaterial3D) -> ImmediateMesh:
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.vertex_color_use_as_albedo = true
	paint.vertex_color_is_srgb = true
	paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	part.material_override = paint
	var mesh := ImmediateMesh.new()
	part.mesh = mesh
	return mesh


func _make_mark(mesh: ImmediateMesh) -> void:
	# Raised rim is visible even when the player's gaze is close to horizontal.
	var profile := [Vector2(0.0, 0.018), Vector2(0.88, 0.018), Vector2(0.92, 0.024),
			Vector2(1.0, 0.025), Vector2(1.0, 0.28)]
	var paint := [Color("f687191f"), Color("ff881961"), Color("ffec72"),
			Color("df4810"), Color("f8660500")]
	for j in profile.size() - 1:
		mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for i in 73:
			var angle := TAU * i / 72.0
			var out := Vector3(cos(angle), 0, sin(angle))
			for k in range(j, j + 2):
				mesh.surface_set_color(paint[k])
				mesh.surface_add_vertex(out * profile[k].x + Vector3.UP * profile[k].y)
		mesh.surface_end()


func _make_wind(mesh: ImmediateMesh) -> void:
	# Tapered curls share a helix. The narrow, pale tips catch the light.
	for j in 6:
		mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for i in 73:
			var t := i / 72.0
			var h := (float(j) + 2.75 * t) / 7.75
			var angle := 16.0 * h + j * 2.4
			var out := Vector3(cos(angle), 0, sin(angle))
			var center := out * (0.145 + 0.53 * h * h) + Vector3.UP * h
			var edge := (Vector3.UP * 0.05 - out * 0.048) * sin(PI * t)
			mesh.surface_set_color(Color("c7490879"))
			mesh.surface_add_vertex(center - edge)
			mesh.surface_set_color(Color("ffea85d8"))
			mesh.surface_add_vertex(center + edge)
		mesh.surface_end()


func warn(progress: float, radius: float) -> void:
	_mark.show()
	_mark.scale = Vector3(radius, 1.0, radius)
	_wind.hide()
	var phase := progress * (1.3 + progress)
	for i in COUNT:
		# Four streams sweep inward while stray grains dance above the rim.
		var t := fposmod(i * 0.618 + phase, 1.0)
		var angle := i * PI * 0.5 + t * 3.5 + phase * 3.0
		var r := 1.0 - t * (0.32 + 0.58 * progress)
		var y := 0.07 + sin(t * PI) * (0.15 + 0.38 * progress) * (0.4 + 0.6 * sin(i * 2.6))
		if i % 3 == 0:
			angle = i * 2.4 + phase * 2.5
			r = 0.95 + 0.04 * sin(angle * 5.0)
			y = 0.1 + sin(t * PI) * (0.45 + 0.44 * progress + 0.16 * cos(i))
		_grain(i, angle, radius * r, maxf(y, 0.05), sin(t * PI))


func erupt(progress: float, radius: float) -> void:
	_mark.hide()
	var lift := smoothstep(0.0, 0.24, progress)
	var spread := smoothstep(0.56, 1.0, progress)
	var width := radius * (1.0 + spread * 0.4)
	var height := 0.36 + lift * 2.44
	_wind.visible = progress < 1.0
	_wind.scale = Vector3(width, height, width)
	_wind.rotation.y = -progress * 10.0
	_mist.albedo_color = Color(Color.WHITE, 1.0 - spread)
	for i in COUNT:
		var t := fposmod(i * 0.414 + progress * 1.3, 1.0)
		var angle := 16.0 * t + i * 2.4 + progress * 10.0
		var r := 0.15 + 0.54 * t * t + 0.11 * sin(3.1 * i)
		r = lerpf(0.96 - t * 0.68, r, lift) + spread * 0.24
		_grain(i, angle, r * width, t * height, sin(t * PI) * (1.0 - spread))


func _grain(i: int, angle: float, radius: float, y: float, weight: float) -> void:
	var size := (0.03 + 0.012 * (i % 7)) * weight
	var point := Vector3(cos(angle) * radius, y, sin(angle) * radius)
	_dust.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * size), point))
