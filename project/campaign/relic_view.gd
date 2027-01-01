extends Node3D
## The pickup point stays fixed while the model floats and turns towards the viewer.
@export var is_key := false
@export var blue_diamond := false
const INK := Color("113348")
const GOLD := Color("ffad1d")
const BLUE := preload("res://levels/exit_gate.gd").BLUE
const LIGHT := Color("fff7c3")
const LIP := Color("ffd99c")
var _model := Node3D.new()
var _glint: MeshInstance3D
var _time := 0.0
var _paints := {}


func _ready() -> void:
	add_child(_model)
	if is_key:
		_key()
	else:
		_pearl()


func advance(delta: float, player_position: Vector3) -> void:
	_time += delta
	var offset := player_position - global_position
	_model.rotation.y = atan2(offset.x, offset.z) + 0.23 * sin(_time * 1.65)
	_model.position.y = 0.061 * sin(_time * 2.6)
	_glint.scale = Vector3.ONE * (0.76 + 0.38 * sin(_time * 4.2))


func _piece(mesh: Mesh, at: Vector3, tint: Color) -> MeshInstance3D:
	if not _paints.has(tint):
		var paint := StandardMaterial3D.new()
		paint.albedo_color = tint
		paint.roughness = 0.36
		paint.emission_enabled = true
		paint.emission = tint
		paint.emission_energy_multiplier = 0.40 if tint == LIGHT else 0.16
		_paints[tint] = paint
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = _paints[tint]
	part.position = at
	_model.add_child(part)
	return part


func _bar(at: Vector3, size: Vector3, tint: Color) -> MeshInstance3D:
	var box := BoxMesh.new()
	box.size = size
	return _piece(box, at, tint)


func _key() -> void:
	_model.rotation.z = 0.32
	# The back layer outlines both the key and the hole in its bow.
	for back in [true, false]:
		var tint := INK if back else (BLUE if blue_diamond else GOLD)
		var border := 0.060 if back else 0.0
		var z := -0.028 if back else 0.033
		var bow := TorusMesh.new()
		bow.inner_radius = 0.174 - border * 0.5
		bow.outer_radius = 0.30 + border * 0.5
		bow.rings = 4 if blue_diamond else 32
		bow.ring_segments = 10
		var grip := _piece(bow, Vector3(0, 0.337, z), tint)
		grip.rotation.x = PI / 2
		if blue_diamond:
			grip.scale = Vector3(1.25, 1, 1.25)
		_bar(Vector3(0, -0.253, z), Vector3(0.137 + border, 0.73 + border, 0.088), tint)
		for y in [-0.539, -0.31]:
			_bar(Vector3(0.18, y, z), Vector3(0.256 + border, 0.136 + border, 0.08), tint)
		_bar(Vector3(0, 0.015, z), Vector3(0.326 + border, 0.113 + border, 0.12), tint)
	_bar(Vector3(-0.036, -0.325, 0.079), Vector3(0.027, 0.53, 0.009), LIGHT)
	_bar(Vector3(0, 0.015, 0.096), Vector3(0.148, 0.148, 0.04), INK).rotation.z = PI / 4
	_bar(Vector3(0, 0.015, 0.124), Vector3(0.109, 0.109, 0.033), Color("0bdad1")).rotation.z = PI / 4
	_spark(Vector3(-0.179, 0.494, 0.117))


func _pearl() -> void:
	# Two fluted fans share a hinge. Face the lining towards the pearl.
	var fan := ImmediateMesh.new()
	var lining := StandardMaterial3D.new()
	lining.vertex_color_use_as_albedo = true
	lining.cull_mode = BaseMaterial3D.CULL_DISABLED
	fan.surface_begin(Mesh.PRIMITIVE_TRIANGLES, lining)
	for i in 54:
		var u := i / 27.0 - 1.0
		var v := (i + 1) / 27.0 - 1.0
		var coral := Color("bf3160").lerp(Color("ff8863"), 0.5 + 0.5 * cos((u + v) * 4.5 * PI))
		for j in 10:
			var a := _flute(u, j * 0.1)
			var b := _flute(u, (j + 1) * 0.1)
			var c := _flute(v, (j + 1) * 0.1)
			var d := _flute(v, j * 0.1)
			fan.surface_set_normal((d - b).cross(c - a).normalized())
			fan.surface_set_color(LIP if j == 9 else coral)
			for point in [a, b, c, a, c, d]:
				fan.surface_add_vertex(point)
	fan.surface_end()
	for top in [true, false]:
		var valve := MeshInstance3D.new()
		valve.mesh = fan
		valve.position = Vector3(0, -0.17, -0.205)
		valve.basis = Basis(Vector3.RIGHT, -0.19) if top else Basis(Vector3.RIGHT, 1.73) * Basis(Vector3.UP, PI)
		_model.add_child(valve)
	var gem := SphereMesh.new()
	gem.radial_segments = 24
	gem.rings = 12
	_piece(gem, Vector3(0, -0.022, 0.094), Color("cff5ff")).scale *= 0.395
	_spark(Vector3(-0.072, 0.049, 0.274))


func _flute(u: float, r: float) -> Vector3:
	var wave := 0.5 + 0.5 * cos(u * 9 * PI)
	var radius := r * (0.912 + wave * 0.088)
	return Vector3((0.04 + 0.438 * radius) * sin(1.22 * u), 0.598 * radius * cos(1.22 * u),
			-sin(PI * r) * (0.085 + wave * 0.041) * (1.0 - u * u))


func _spark(at: Vector3) -> void:
	var star := SphereMesh.new()
	star.radial_segments = 4
	star.rings = 1
	_glint = _piece(star, at, LIGHT)
	star.radius = 0.023
	star.height = 0.215
	var cross := _piece(star, at, LIGHT)
	cross.reparent(_glint)
	cross.rotation.z = PI / 2
	cross.scale *= 0.76
