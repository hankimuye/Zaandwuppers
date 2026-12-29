extends StaticBody3D
## The cylinder ends at the waterline. Only the wooden lip extends above it.
const RADIUS := 0.64
const INNER_RADIUS := 0.56
const WATER_Y := 1.06
const RIM_Y := 1.12
const STAVES := 20
const INK := Color("183541")
const GOLD := Color("e49d38")
const WOOD := [Color("c27740"), Color("d98c4b"), Color("b76b37"), Color("d47c3d")]
var _ripple: MeshInstance3D


func _ready() -> void:
	collision_layer = 1
	var body := CylinderShape3D.new()
	body.radius = RADIUS
	body.height = WATER_Y
	_shape(body, Transform3D(Basis.IDENTITY, Vector3.UP * WATER_Y / 2))
	var lip := BoxShape3D.new()
	lip.size = Vector3(2 * RADIUS * tan(PI / STAVES), RIM_Y - WATER_Y, RADIUS - INNER_RADIUS)
	for i in STAVES:
		var turn := Basis(Vector3.UP, i * TAU / STAVES)
		var center := Vector3(0, (RIM_Y + WATER_Y) / 2, (RADIUS + INNER_RADIUS) / 2)
		_shape(lip, Transform3D(turn, turn * center))

	# Faceted wooden staves widen around the belly. Keep the rim open.
	var timber := ImmediateMesh.new()
	var grain := StandardMaterial3D.new()
	grain.vertex_color_use_as_albedo = true
	timber.surface_begin(Mesh.PRIMITIVE_TRIANGLES, grain)
	_band(timber, 0.0, 0.59, 0.56, RADIUS)
	_band(timber, 0.56, RADIUS, RIM_Y, 0.615)
	_band(timber, RIM_Y, 0.615, RIM_Y, INNER_RADIUS)
	_band(timber, RIM_Y, INNER_RADIUS, WATER_Y - 0.01, INNER_RADIUS)
	timber.surface_end()
	_visual(timber, Vector3.ZERO)
	for y in [0.14, 0.97]:
		var radius := 0.626 if y < 0.5 else RADIUS
		_disk(Vector3.UP * y, radius, 0.105, INK)
		_disk(Vector3.UP * y, radius + 0.002, 0.017, GOLD)

	_disk(Vector3.UP * (WATER_Y - 0.01), INNER_RADIUS + 0.012, 0.02, Color("138cd3"))
	for p in [Vector2(-0.25, -0.21), Vector2(-0.12, -0.27), Vector2(0.31, 0.13)]:
		var glint := _disk(Vector3(p.x, WATER_Y + 0.001, p.y), 0.065, 0.001, Color("9ae7fb"))
		glint.scale.z = 0.22
		glint.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_badge()
	var ring := TorusMesh.new()
	ring.inner_radius = 0.084
	ring.outer_radius = 0.095
	var foam := StandardMaterial3D.new()
	foam.albedo_color = Color("d3faff")
	ring.material = foam
	_ripple = _visual(ring, Vector3.ZERO)
	_ripple.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ripple.visible = false


func show_contact(submerged: bool, tip: Vector3) -> void:
	_ripple.visible = submerged
	if submerged:
		_ripple.position = to_local(tip)
		_ripple.position.y = WATER_Y + 0.003


func _band(mesh: ImmediateMesh, y0: float, r0: float, y1: float, r1: float) -> void:
	for i in STAVES:
		var angle := TAU * i / STAVES
		var left := Vector3.BACK.rotated(Vector3.UP, angle - PI / STAVES)
		var right := Vector3.BACK.rotated(Vector3.UP, angle + PI / STAVES)
		var a := left * r0 + Vector3.UP * y0
		var b := left * r1 + Vector3.UP * y1
		var c := right * r1 + Vector3.UP * y1
		var d := right * r0 + Vector3.UP * y0
		mesh.surface_set_normal((d - a).cross(b - a).normalized())
		mesh.surface_set_color(WOOD[i % WOOD.size()])
		for v in [a, b, c, a, c, d]:
			mesh.surface_add_vertex(v)


func _badge() -> void:
	_disk(Vector3(0, 0.56, 0.635), 0.267, 0.04, GOLD).rotation.x = PI / 2
	_disk(Vector3(0, 0.56, 0.654), 0.24, 0.024, INK).rotation.x = PI / 2
	var drop := ImmediateMesh.new()
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color("4de6ff")
	drop.surface_begin(Mesh.PRIMITIVE_TRIANGLES, paint)
	drop.surface_set_normal(Vector3.BACK)
	for degrees in range(30, -210, -10):
		drop.surface_add_vertex(Vector3(0, 0.185, 0))
		for angle in [deg_to_rad(degrees), deg_to_rad(degrees - 10)]:
			drop.surface_add_vertex(Vector3(cos(angle), sin(angle), 0) * 0.119 + Vector3.DOWN * 0.04)
	drop.surface_end()
	_visual(drop, Vector3(0, 0.56, 0.669))


func _shape(shape: Shape3D, pose: Transform3D) -> void:
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.transform = pose
	add_child(collider)


func _disk(at: Vector3, radius: float, height: float, color: Color) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.radial_segments = 40
	mesh.bottom_radius = radius
	mesh.top_radius = radius
	mesh.height = height
	var paint := StandardMaterial3D.new()
	paint.albedo_color = color
	paint.roughness = 1.0
	paint.metallic_specular = 0
	mesh.material = paint
	return _visual(mesh, at)


func _visual(mesh: Mesh, at: Vector3) -> MeshInstance3D:
	var visual := MeshInstance3D.new()
	visual.mesh = mesh
	visual.position = at
	add_child(visual)
	return visual


func contains_tip(world_point: Vector3) -> bool:
	var p := to_local(world_point)
	return p.y < WATER_Y and p.y > 0.0 and Vector2(p.x, p.z).length() < INNER_RADIUS - 0.1
