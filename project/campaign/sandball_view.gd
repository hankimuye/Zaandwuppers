extends Node3D
## Cosmetic only. The parent points -Z along the throw, then +Y out of the impact.
const LIFE := 0.42
const COUNT := 40
const TRAIL := 12
const AMBER := Color("f58212")
const GRAINS := [Color("ffbb32"), Color("d7580e"), Color("ffdf73")]
var _sand := MultiMesh.new()
var _ring := MeshInstance3D.new()
var _paint := StandardMaterial3D.new()
var _path := PackedVector3Array()
var _time := 0.0
var _radius: float


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var grain := SphereMesh.new()
	grain.radial_segments = 12
	grain.rings = 6
	var sand := StandardMaterial3D.new()
	sand.vertex_color_use_as_albedo = true
	sand.vertex_color_is_srgb = true
	sand.roughness = 0.96
	sand.disable_receive_shadows = true
	grain.material = sand
	_sand.transform_format = MultiMesh.TRANSFORM_3D
	_sand.use_colors = true
	_sand.mesh = grain
	_sand.instance_count = COUNT
	_sand.visible_instance_count = 0
	var cloud := MultiMeshInstance3D.new()
	cloud.multimesh = _sand
	cloud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(cloud)

	var rim := TorusMesh.new()
	rim.rings = 36
	rim.ring_segments = 6
	rim.inner_radius = 0.95
	rim.outer_radius = 1.0
	_paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rim.material = _paint
	_ring.mesh = rim
	_ring.position.y = 0.03
	_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ring.hide()
	add_child(_ring)


func _grain(i: int, point: Vector3, diameter: float, color: Color) -> void:
	_sand.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * diameter), point))
	_sand.set_instance_color(i, color)


func fly(delta: float) -> void:
	if delta == 0.0:
		_ring.hide()
		_time = 0.0
		_path.clear()
	_time += delta
	_grain(0, Vector3.ZERO, 0.445, AMBER)
	# Loose clumps tumble on the surface of the packed ball.
	var spin := Basis(Vector3.RIGHT, 5.0 * _time)
	for i in 18:
		var y := (i - 8.5) / 9.0
		var point := Vector3(cos(i * 2.4), 0, sin(i * 2.4)) * sqrt(1.0 - y * y)
		point.y = y
		_grain(i + 1, spin * point * 0.208, 0.052 + (i % 3) * 0.012, GRAINS[i % 3])

	# Shed grains along the actual arc instead of swinging the trail with the ball.
	var inverse := global_transform.affine_inverse()
	for i in _path.size():
		var age := float(i + 1) / TRAIL
		var drift := Vector3(cos(2.4 * i), sin(2.4 * i) - age, 0) * (0.12 + 0.18 * age)
		_grain(19 + i, inverse * _path[i] + drift, 0.105 - 0.08 * age, GRAINS[i % 3])
	_sand.visible_instance_count = 19 + _path.size()
	_path.insert(0, global_position)
	if _path.size() > TRAIL:
		_path.resize(TRAIL)


func burst(radius: float) -> void:
	_radius = radius
	_time = 0.0
	_sand.visible_instance_count = COUNT
	_ring.show()
	fade(0.0)


func fade(delta: float) -> bool:
	_time += delta
	if _time >= LIFE:
		_ring.hide()
		_sand.visible_instance_count = 0
		return true
	var t := _time / LIFE
	var radius := lerpf(0.18, _radius, 1.0 - pow(1.0 - t, 3.0))
	_ring.scale = Vector3(radius, 0.5, radius)
	_paint.albedo_color = Color(AMBER, 1.0 - t * t)
	var gravity := global_basis.inverse() * Vector3.DOWN * (4.9 * _time * _time)
	for i in COUNT:
		var outward := Vector3(cos(i * 2.4), 0, sin(i * 2.4))
		var point := outward * (0.08 + _time * (1.7 + 0.39 * (i % 7)))
		point += Vector3.UP * _time * (1.5 + 0.62 * (i % 5)) + gravity
		var size := (0.09 + 0.035 * (i % 4)) * (1.0 - t * t)
		point.y = maxf(point.y, size * 0.5)
		_grain(i, point, size, GRAINS[i % 3])
	return false
