extends StaticBody3D
## One reserve per placed vat. The renewable practice barrel stays at full height.
@export_enum("Renewable:0", "Small:3", "Medium:6", "Large:12") var capacity := 0

# Radius and full water height in metres. All collision shapes use these dimensions.
const SIZE := {0: Vector2(0.64, 1.06), 3: Vector2(0.43, 0.76),
		6: Vector2(0.55, 0.93), 12: Vector2(0.72, 1.19)}
const DROP := 0.09
const DEPTH := 0.06  # Keep the submerged nozzle above the wooden bottom.
const STAVES := 20
const INK := Color("183541")
const GOLD := Color("e49d38")
const WOOD := [Color("c27740"), Color("d98c4b"), Color("b76b37"), Color("d47c3d")]

# Renewable water has a painted wave all the way around the barrel. The
# numbered vats keep bare timber, even when their badge faces away.
const BLUE := [Color("075699"), Color("064577"), Color("0860a3"), Color("084f88")]
const TEAL := [Color("099697"), Color("087780"), Color("109890"), Color("0d838a")]

var remaining := -1
var water_y: float
var _opening: float
var _body: CollisionShape3D
var _water: MeshInstance3D
var _ripple: MeshInstance3D
var _counter: Label3D
var _drops: Array[MeshInstance3D] = []
var _splash_time := 0.0


func _ready() -> void:
	collision_layer = 1
	var radius: float = SIZE[capacity].x
	water_y = SIZE[capacity].y
	remaining = capacity if capacity > 0 else -1
	_opening = radius * 0.875
	var rim := water_y + 0.06
	var base := water_y - DROP - DEPTH
	var body := CylinderShape3D.new()
	body.radius = radius
	body.height = water_y
	_body = _shape(body, Transform3D(Basis.IDENTITY, Vector3.UP * water_y / 2))
	var lip := BoxShape3D.new()
	lip.size = Vector3(2 * radius * tan(PI / STAVES), rim - base, radius - _opening)
	for i in STAVES:
		var turn := Basis(Vector3.UP, i * TAU / STAVES)
		var center := Vector3(0, (rim + base) / 2, (radius + _opening) / 2)
		_shape(lip, Transform3D(turn, turn * center))

	var timber := ImmediateMesh.new()
	var grain := StandardMaterial3D.new()
	grain.vertex_color_use_as_albedo = true
	timber.surface_begin(Mesh.PRIMITIVE_TRIANGLES, grain)
	if capacity == 0:
		_band(timber, 0.0, radius * 0.92, rim * 0.46, radius, BLUE, 0.0, 0.08)
		_band(timber, rim * 0.46, radius, rim * 0.54, radius, [Color("c4f5eb")], 0.08, 0.08)
		_band(timber, rim * 0.54, radius, rim, radius * 0.96, TEAL, 0.08, 0.0)
	else:
		_band(timber, 0.0, radius * 0.92, rim * 0.5, radius)
		_band(timber, rim * 0.5, radius, rim, radius * 0.96)
	_band(timber, rim, radius * 0.96, rim, _opening)
	_band(timber, rim, _opening, base - 0.01, _opening)
	timber.surface_end()
	_visual(timber, Vector3.ZERO)
	for y in [rim * 0.125, rim * 0.865]:
		var hoop := radius * (0.975 if y < rim * 0.5 else 1.0)
		_disk(Vector3.UP * y, hoop, rim * 0.094, INK, false)
		_disk(Vector3.UP * y, hoop + 0.002, 0.017, GOLD, false)
	_disk(Vector3.UP * (base - 0.01), _opening + 0.01, 0.02, Color("81472d"))
	_water = _disk(Vector3.UP * (water_y - 0.01), _opening + 0.01, 0.02, Color("138cd3"))
	for p in [Vector2(-0.45, -0.38), Vector2(-0.21, -0.48), Vector2(0.55, 0.23)]:
		var at := Vector3(p.x * _opening, water_y + 0.001, p.y * _opening)
		var glint := _disk(at, radius * 0.1, 0.001, Color("9ae7fb"))
		glint.scale.z = 0.22
		glint.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		glint.reparent(_water)
	_badge(radius, rim * 0.5)
	var ring := TorusMesh.new()
	ring.inner_radius = 0.084
	ring.outer_radius = 0.095
	var foam := StandardMaterial3D.new()
	foam.albedo_color = Color("d3faff")
	ring.material = foam
	_ripple = _visual(ring, Vector3.ZERO)
	_ripple.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ripple.hide()


func take_water(requested: int) -> int:
	if requested <= 0 or remaining == 0:
		return 0
	if capacity == 0:
		return requested
	var amount := mini(requested, remaining)
	remaining -= amount
	_counter.text = str(remaining)
	water_y = SIZE[capacity].y - DROP * (1.0 - float(remaining) / capacity)
	if remaining == 0:
		water_y -= DEPTH
		_water.hide()
		_counter.modulate = Color("ffb483")
	_water.position.y = water_y - 0.01
	_body.shape.height = water_y
	_body.position.y = water_y * 0.5
	return amount


func contains_tip(world_point: Vector3) -> bool:
	var p := to_local(world_point)
	return remaining != 0 and p.y < water_y and p.y > 0.0 and Vector2(p.x, p.z).length() < _opening - 0.1


# Small splashes above usable water catch the eye on approach. They have no hitboxes.
func show_splashes(delta: float, active: bool) -> void:
	if not active or remaining == 0:
		for drop in _drops:
			drop.hide()
		return
	if _drops.is_empty():
		var foam := StandardMaterial3D.new()
		foam.albedo_color = Color("2ccafa")
		foam.emission_enabled = true
		foam.emission = Color("158fe8")
		foam.emission_energy_multiplier = 0.4
		var ball := SphereMesh.new()
		ball.material = foam
		ball.radial_segments = 8
		ball.rings = 4
		for i in 4:
			var drop := _visual(ball, Vector3.ZERO)
			drop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_drops.append(drop)
	_splash_time = fmod(_splash_time + delta, 1.6)
	for i in _drops.size():
		var t := fmod(_splash_time + i * 0.4, 1.6) / 0.94
		var drop := _drops[i]
		drop.visible = t < 1.0
		if drop.visible:
			var arc := 4.0 * t * (1.0 - t)
			drop.position = Vector3((t - 0.5) * _opening * (1 if i % 2 else -1),
					water_y + arc * (0.86 if i % 2 else 0.52), 0.1 * sin(2.4 * i))
			drop.scale = Vector3(0.16, 0.23, 0.16) * (0.1 + 0.9 * arc)


func show_contact(submerged: bool, tip: Vector3) -> void:
	_ripple.visible = submerged and remaining != 0
	if _ripple.visible:
		_ripple.position = to_local(tip)
		_ripple.position.y = water_y + 0.003


func _band(mesh: ImmediateMesh, y0: float, r0: float, y1: float, r1: float,
		paint := WOOD, low := 0.0, high := 0.0) -> void:
	for i in STAVES:
		var angle := TAU * i / STAVES
		var left := Vector3.BACK.rotated(Vector3.UP, angle - PI / STAVES)
		var right := Vector3.BACK.rotated(Vector3.UP, angle + PI / STAVES)
		var l := sin((angle - PI / STAVES) * 4.0)
		var r := sin((angle + PI / STAVES) * 4.0)
		var a := left * r0 + Vector3.UP * (y0 + low * l)
		var b := left * r1 + Vector3.UP * (y1 + high * l)
		var c := right * r1 + Vector3.UP * (y1 + high * r)
		var d := right * r0 + Vector3.UP * (y0 + low * r)
		mesh.surface_set_normal((d - a).cross(b - a).normalized())
		mesh.surface_set_color(paint[i % paint.size()])
		for v in [a, b, c, a, c, d]:
			mesh.surface_add_vertex(v)


func _badge(radius: float, y: float) -> void:
	var size := radius * 0.45
	_disk(Vector3(0, y, radius - 0.005), size, 0.04, GOLD).rotation.x = PI / 2
	_disk(Vector3(0, y, radius + 0.014), size * 0.91, 0.024, INK).rotation.x = PI / 2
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
	var icon := _visual(drop, Vector3(0, y, radius + 0.029))
	if capacity == 0:
		return
	icon.scale *= size * 1.52
	icon.position.y += size * 0.49
	_counter = Label3D.new()
	_counter.position = Vector3(0, y - 0.19 * size, radius + 0.031)
	_counter.text = str(remaining)
	_counter.font_size = 100
	_counter.pixel_size = size * 0.0108
	_counter.outline_size = 3
	_counter.outline_modulate = Color.WHITE
	_counter.double_sided = false
	add_child(_counter)


func _shape(shape: Shape3D, pose: Transform3D) -> CollisionShape3D:
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.transform = pose
	add_child(collider)
	return collider


func _disk(at: Vector3, radius: float, height: float, color: Color,
		capped := true) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.radial_segments = 40
	mesh.cap_top = capped
	mesh.cap_bottom = capped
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
