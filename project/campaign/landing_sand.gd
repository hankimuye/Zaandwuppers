extends Node3D
## Two batches at the committed landing point. The attack owns both clocks.
const RADIUS := 1.65
const COUNT := 156
const COLORS := [Color("b55218"), Color("f49b24"), Color("ffce60"), Color("ffe699")]
var _grains := MultiMesh.new()
var _wake := MeshInstance3D.new()
var _dust := StandardMaterial3D.new()


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var grain := SphereMesh.new()
	grain.radial_segments = 5
	grain.rings = 2
	var ochre := StandardMaterial3D.new()
	ochre.vertex_color_use_as_albedo = true
	ochre.vertex_color_is_srgb = true
	ochre.roughness = 1.0
	grain.material = ochre
	_grains.transform_format = MultiMesh.TRANSFORM_3D
	_grains.use_colors = true
	_grains.mesh = grain
	_grains.instance_count = COUNT
	for i in COUNT:
		_grains.set_instance_color(i, COLORS[i % COLORS.size()])
	var cloud := MultiMeshInstance3D.new()
	cloud.multimesh = _grains
	_dust.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_dust.cull_mode = BaseMaterial3D.CULL_DISABLED
	_dust.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_dust.vertex_color_use_as_albedo = true
	_dust.vertex_color_is_srgb = true
	_wake.material_override = _dust
	_wake.mesh = _wisps()
	for part in [cloud, _wake]:
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(part)
	gather(0.0)


# Curl the thinner end of each streak upwards. Feather both edges into the air.
func _wisps() -> ImmediateMesh:
	var mesh := ImmediateMesh.new()
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 19:
		var arc := 0.69 + 0.31 * sin(2.4 * i)
		var rise := 0.65 + 0.34 * cos(4.3 * i)
		for j in 12:
			for v in [0, 1, 3, 3, 1, 4, 1, 2, 4, 4, 2, 5]:
				var t := (j + int(v >= 3)) / 12.0
				var across: int = v % 3
				var angle := 2.4 * i + arc * t
				var r := 0.95 - 0.14 * t - 0.05 * cos(3.2 * i) - 0.09 * (across - 1)
				var height := rise * (t * t + 0.6 * across) * 0.5
				var weight := sin(PI * t) if across == 1 else 0.0
				mesh.surface_set_color(Color(Color("f2a133").lerp(Color("ffdf91"), t), weight))
				mesh.surface_add_vertex(Vector3(cos(angle) * r, height, sin(angle) * r))
	mesh.surface_end()
	return mesh


func _drift(radius: float, height: float, angle: float, opacity: float) -> void:
	_wake.rotation.y = -angle
	_wake.scale = Vector3(radius, height, radius)
	_dust.albedo_color = Color(Color.WHITE, opacity)


func _scatter(i: int, angle: float, r: float, height: float, amount: float) -> void:
	var size := maxf(0.001, amount * (0.026 + 0.008 * (i % 6)))
	var p := Vector3(r * cos(angle), maxf(size * 0.5, height), r * sin(angle))
	_grains.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * size), p))


func gather(progress: float) -> void:
	var phase := progress * (1.8 + 2.4 * progress)
	var strength := smoothstep(0.0, 0.12, progress)
	_drift(RADIUS, 0.13 + 0.21 * progress, phase, 0.60 * strength)
	for i in COUNT:
		var t := fposmod(0.41421 * i + progress * 1.65, 1.0)
		var lift := sin(PI * t)
		var r := RADIUS - (0.08 + 0.26 * t) * (0.65 + 0.35 * sin(i))
		var height := lift * (0.17 + 0.13 * cos(i * 1.9)) * (0.6 + progress)
		_scatter(i, i * 2.4 + phase + 0.67 * t, r, height, strength * lift)


func burst(progress: float) -> void:
	var spread := 1.0 - (1.0 - progress) * (1.0 - progress)
	var fade := 1.0 - smoothstep(0.32, 1.0, progress)
	_drift(0.52 + 1.65 * spread, 0.13 + 0.53 * sin(PI * spread), 4.2 + spread, fade * 0.78)
	for i in COUNT:
		# Stagger the landings of the heavier clumps and the fine grains.
		var t := minf(1.0, progress * (1.0 + 0.09 * (i % 8)))
		var r := 0.38 + t * (1.32 + 0.43 * cos(i * 2.1))
		var height := 4.0 * t * (1.0 - t) * (0.39 + 0.24 * sin(i * 4.2))
		_scatter(i, 2.4 * i + 0.18 * t, r, height, 1.26 * (1.0 - t * t))
