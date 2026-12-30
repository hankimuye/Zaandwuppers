extends "res://campaign/sand_guard_view.gd"
## A broad, floating sand spirit. The two spiral ridges tighten as it charges.
const BUILD := Vector3(1.24, 1.10, 1.22)
var _funnel := Node3D.new()
var _rim := StandardMaterial3D.new()


func _ready() -> void:
	super._ready()
	_crest.scale = Vector3(1.39, 0.95, 1.0)
	_crest.rotation.y = PI
	for side in [-1, 1]:
		var brow := _blob(_open, Vector3(side * 0.23, 1.109, 0.426), Vector3(0.38, 0.10, 0.12))
		brow.rotation = Vector3(0, side * 0.39, side * 0.42)
		var arm := _arms[0 if side < 0 else 1]
		arm.position = Vector3(side * 0.48, 0.76, -0.06)
		arm.scale = Vector3(1.47, 1.35, 1.47)
		_blob(arm, Vector3(0, -0.088, 0), Vector3(0.31, 0.38, 0.32))
		_blob(arm, Vector3(0, -0.33, 0), Vector3(0.28, 0.32, 0.29))
		_blob(arm, Vector3(-side * 0.122, -0.46, 0.087),
				Vector3(0.115, 0.172, 0.114)).rotation.z = side * 0.38
	for foot in _feet:
		foot.hide()
	_make_funnel()
	pose(0.0, Vector3.ONE, 0.0, 0.0, false, false)


func _make_funnel() -> void:
	add_child(_funnel)
	var core := CylinderMesh.new()
	core.top_radius = 0.57
	core.bottom_radius = 0.18
	core.height = 1.08
	core.material = _sand
	var column := MeshInstance3D.new()
	column.mesh = core
	column.position.y = 0.54
	_funnel.add_child(column)

	_rim.emission_enabled = true
	_rim.emission = Color("ffb930")
	_rim.cull_mode = BaseMaterial3D.CULL_DISABLED
	var bands := ImmediateMesh.new()
	# Each strip curls back into the sand, with a narrow band of light along its lip.
	for edge in 3:
		bands.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP, _rim if edge == 1 else _sand)
		for i in 153:
			var t := i / 152.0
			var angle := 2.45 * TAU * t
			var outward := Vector3(cos(angle), 0.0, sin(angle))
			var flare := smoothstep(0.0, 0.12, t) * (1.0 - smoothstep(0.84, 1.0, t))
			for j in range(edge + 1, edge - 1, -1):
				var width: float = [-0.06, 0.13, 0.12, -0.06][j]
				var height: float = [-0.18, 0.0, 0.05, 0.15][j]
				var normal := (outward + Vector3.UP * (j - 1.6)).normalized()
				bands.surface_set_normal(normal)
				bands.surface_add_vertex(outward * (0.18 + 0.39 * t + width * flare)
						+ Vector3.UP * (1.08 * t + height * flare - 0.54))
		bands.surface_end()
	var spiral := MeshInstance3D.new()
	spiral.mesh = bands
	spiral.position.y = 0.54
	_funnel.add_child(spiral)
	for i in 15:
		var at := Vector3(cos(i * 2.4), 0.0, sin(i * 2.4)) * (0.38 + 0.021 * i)
		at.y = 0.055 + i * 0.062
		_blob(_funnel, at, Vector3.ONE * (0.038 + 0.021 * (i % 3)), HONEY)


func pose(time: float, _scale: Vector3, wind: float, _leap: float, warning: bool, _holding: bool) -> void:
	var lift := smoothstep(0.0, 0.6, wind)
	var sway := sin(time * TAU * 0.6)
	_body.position.y = 0.72 + 0.033 * sway + lift * 0.046
	_body.scale = BUILD
	for i in 2:
		var side := i * 2 - 1
		_arms[i].rotation = Vector3(-0.78 + 0.4 * lift, -side * 0.5,
				side * (1.12 + 1.31 * lift) + 0.085 * sway)
	_crest.rotation.z = -0.17 - 0.10 * sway - 0.24 * lift
	_sign.visible = warning
	_sign.position.y = 3.10 + 0.045 * sin(time * 18.0)
	_funnel.rotation.y = time * TAU * 0.8 + TAU * smoothstep(0.0, 1.0, wind)
	var width := 1.0 - 0.12 * lift
	_funnel.scale = Vector3(width, 1.0 + lift * 0.08, width)
	_rim.albedo_color = HONEY.lerp(Color("fffbd1"), lift)
	_rim.emission_energy_multiplier = 0.12 + 0.92 * lift


func settle(time: float) -> void:
	super.settle(time)
	var t := smoothstep(0.0, 0.4, time)
	_body.position.y = 0.72 * (1.0 - t)
	_body.scale = BUILD.lerp(Vector3(1.47, 0.55 + 0.03 * sin(time * 3.4), 1.32), t)
	_funnel.scale.y = maxf(0.01, 1.0 - t)
	_funnel.visible = t < 1.0
	_crest.rotation.z = -0.17 - 0.64 * t
