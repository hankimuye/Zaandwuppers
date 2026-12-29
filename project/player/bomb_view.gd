extends Node3D
## Cosmetic only. The session supplies the flight path, contact and elapsed time.
const LIFE := 0.48
const DROPS := 48
const BLUE := Color("098df6")
const AQUA := Color("25dbff")
const FOAM := Color("e2ffff")
const PALETTE := [FOAM, BLUE, AQUA]
var _beads := MultiMesh.new()
var _ripple := MeshInstance3D.new()
var _trail := 0.0
var _time := 0.0


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	# One instanced mesh serves the flying orb, its wake and the burst.
	var water := StandardMaterial3D.new()
	water.vertex_color_use_as_albedo = true
	water.roughness = 0.18
	water.disable_receive_shadows = true
	var bead := SphereMesh.new()
	bead.radius = 1.0
	bead.height = 2.0
	bead.radial_segments = 16
	bead.rings = 8
	bead.material = water
	_beads.transform_format = MultiMesh.TRANSFORM_3D
	_beads.use_colors = true
	_beads.mesh = bead
	_beads.instance_count = DROPS
	_beads.visible_instance_count = 0
	var spray := MultiMeshInstance3D.new()
	spray.multimesh = _beads
	spray.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(spray)

	var ring := TorusMesh.new()
	ring.inner_radius = 0.94
	ring.outer_radius = 1.0
	var foam := StandardMaterial3D.new()
	foam.albedo_color = FOAM
	foam.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ring.material = foam
	_ripple.mesh = ring
	_ripple.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ripple.hide()
	add_child(_ripple)


func _drop(i: int, offset: Vector3, size: Vector3, tint: Color) -> void:
	_beads.set_instance_transform(i, Transform3D(Basis.from_scale(size), offset))
	_beads.set_instance_color(i, tint)


func fly(point: Vector3, velocity: Vector3) -> void:
	# Grow the tail only after the nozzle is clear of the camera.
	if _beads.visible_instance_count > 0:
		_trail = minf(1.0, _trail + global_position.distance_to(point))
	global_position = point
	if not velocity.is_zero_approx():
		basis = Basis(Quaternion(Vector3.FORWARD, velocity.normalized()))
	_drop(0, Vector3.ZERO, Vector3.ONE * 0.14, BLUE)
	_drop(1, Vector3(-0.049, 0.054, 0.098), Vector3(0.046, 0.035, 0.031), FOAM)
	_drop(2, Vector3(0.012, 0.088, 0.100), Vector3.ONE * 0.016, FOAM)
	var count := int(_trail * 10.0)
	for i in count:
		var s := (i + 1) * 0.1
		var offset := Vector3(cos(i * 2.4) * s * 0.08, sin(i * 2.4) * s * 0.08, s)
		var size := Vector3(0.080, 0.080, 0.116) * (1.0 - 0.83 * s)
		_drop(i + 3, offset, size, FOAM if i % 3 == 2 else AQUA)
	_beads.visible_instance_count = 3 + count


func burst(point: Vector3, normal: Vector3) -> void:
	var out := Vector3.UP if normal.is_zero_approx() else normal.normalized()
	global_position = point + out * 0.025
	basis = Basis(Quaternion(Vector3.UP, out))
	_beads.visible_instance_count = DROPS
	_ripple.show()
	fade(0.0)


func fade(delta: float) -> bool:
	_time += delta
	if _time >= LIFE:
		return true
	var t := _time / LIFE
	var radius := 0.15 + 1.75 * t * (2.0 - t)
	_ripple.scale = Vector3(radius, 0.60, radius)
	_ripple.mesh.material.albedo_color = Color(FOAM, 1.0 - t)
	# Throw a crown of water and finer spray into the open half-space.
	var gravity := basis.inverse() * Vector3.DOWN * (4.9 * _time * _time)
	var crest := 1.0 + 1.8 * (1.0 - smoothstep(0.0, 0.45, t))
	for i in DROPS:
		var angle := i * 2.4
		var radial := Vector3(cos(angle), 0.0, sin(angle))
		var speed := 1.8 + (i % 7) * 0.62
		var lift := 2.2 + (i % 5) * 0.72
		var offset := radial * (0.09 + speed * _time) + Vector3.UP * lift * _time + gravity
		var size := (0.047 + (i % 3) * 0.039) * (1.0 - t)
		offset.y = maxf(size * crest, offset.y)
		_drop(i, offset, Vector3(1.0, crest, 1.0) * size, PALETTE[i % 3])
	return false
