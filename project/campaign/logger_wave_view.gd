extends Node3D
## A swept rim, the sand it kicks up, and a short spray from the hammer marks.
## All three use the attack's clock and its radial samples of solid cover.
const SECTORS := 64
const STEPS := 4 * SECTORS
const RINGS := 8
static var _mesh: ArrayMesh
var _dust := ShaderMaterial.new()


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_dust.shader = preload("res://campaign/logger_wave.gdshader")
	if not _mesh:
		_mesh = _make_wave()
	var wave := MeshInstance3D.new()
	wave.mesh = _mesh
	wave.material_override = _dust
	wave.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(wave)


func set_limits(limits: PackedFloat32Array) -> void:
	assert(limits.size() == SECTORS)
	_dust.set_shader_parameter("limits", limits)


func warn(progress: float, reach: float) -> void:
	_dust.set_shader_parameter("phase", Vector3(-1, reach, progress))


func burst(age: float, radius: float, reach: float) -> void:
	_dust.set_shader_parameter("phase", Vector3(age, radius, radius / reach))


# XZ stores the unit spoke. Y distinguishes the crest, grit and central spray.
# UV stores turn fraction and either cross-section position or a grain seed.
func _make_wave() -> ArrayMesh:
	var batch := SurfaceTool.new()
	batch.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in STEPS + 1:
		var turn := float(i) / STEPS
		var spoke := Vector3(sin(TAU * turn), 0, cos(TAU * turn))
		for j in RINGS + 1:
			batch.set_uv(Vector2(turn, float(j) / RINGS))
			batch.set_uv2(Vector2.ZERO)
			batch.add_vertex(spoke)
			if i and j:
				var n := i * (RINGS + 1) + j
				for at in [n, n - 1, n - RINGS - 1, n - RINGS - 1, n - 1, n - RINGS - 2]:
					batch.add_index(at)
	var start := (STEPS + 1) * (RINGS + 1)
	for i in 432:
		var turn := fposmod(0.618034 * i, 1.0)
		var spoke := Vector3(sin(TAU * turn), 1 if i < 320 else 2, cos(TAU * turn))
		for corner in [Vector2.LEFT, Vector2.UP, Vector2.RIGHT, Vector2.DOWN]:
			batch.set_uv(Vector2(turn, i))
			batch.set_uv2(corner)
			batch.add_vertex(spoke)
		for index in [0, 1, 2, 0, 2, 3]:
			batch.add_index(start + index)
		start += 4
	var mesh := batch.commit()
	mesh.custom_aabb = AABB(Vector3(-6, -0.1, -6), Vector3(12, 2.2, 12))
	return mesh
