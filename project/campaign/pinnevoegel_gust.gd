extends MultiMeshInstance3D
## Two strands of wind travel towards the damp guard. On a completed fan,
## small flecks of water lift off in a ring. Only the guard advances the clock.
const STEPS := 24
const MINT := Color("71ffcc")
const FOAM := Color("f6ffdc")
const GOLD := Color("ffcb58")
const LIFT := 0.48
var _lift := 0.0
var _origin := Vector3.ZERO


func _ready() -> void:
	top_level = true
	global_transform = Transform3D.IDENTITY
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	var grain := SphereMesh.new()
	grain.radial_segments = 8
	grain.rings = 4
	grain.material = material
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.mesh = grain
	multimesh.instance_count = 2 * STEPS
	hide()


func stream(start: Vector3, end: Vector3, age: float, progress: float) -> void:
	show()
	var path := end - start
	var frame := Basis(Quaternion(Vector3.UP, path.normalized()))
	for i in 2 * STEPS:
		var t := fposmod(float(i % STEPS) / STEPS + age * 1.56, 1.0)
		var a := t * TAU + age * 6.0 + (PI if i >= STEPS else 0.0)
		var radial := frame * Vector3(cos(a), 0, sin(a))
		var radius := 0.28 + t * (0.50 - 0.38 * progress)
		var point := start + t * path + radial * radius + Vector3.UP * sin(PI * t) * 0.42
		var thick := 0.044 + 0.048 * t
		var basis := frame.scaled_local(Vector3(thick, 0.11 + 0.11 * sin(t * PI), thick))
		multimesh.set_instance_transform(i, Transform3D(basis, point))
		var tint := MINT if i < STEPS else GOLD
		multimesh.set_instance_color(i, tint.lerp(FOAM, 0.76 if i % 4 == 0 else 0.0))


func release(at: Vector3) -> void:
	_origin = at
	_lift = LIFT
	show()


func advance(delta: float) -> void:
	if _lift <= 0.0:
		return
	_lift = maxf(0.0, _lift - delta)
	if _lift == 0.0:
		hide()
		return
	var t := 1.0 - _lift / LIFT
	for i in 2 * STEPS:
		var a := i * 2.4 + t
		var p := _origin + Vector3(cos(a), 0, sin(a)) * (0.62 + 0.56 * t)
		p.y += sin(i * 1.17) * 0.32 + t * (1.15 + 0.5 * cos(i * 0.81))
		var size := Vector3(0.11, 0.18, 0.11) * (1.0 - t * t)
		multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(size), p))
		multimesh.set_instance_color(i, Color("47d9ff").lerp(FOAM, t))
