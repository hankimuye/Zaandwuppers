extends Node3D
## Lathed plastic shell and moving water sleeves for single- or multi-bore toys.
const SIDES := 24
var _water: Array[MeshInstance3D] = []
var _tank_end: float
var _length: float


func _tank(start: float, end: float, radius: float, tint: Color, centres: Array[Vector3]) -> void:
	_tank_end = end
	_length = end - start
	var sleeve := CylinderMesh.new()
	sleeve.radial_segments = SIDES
	sleeve.rings = 0
	sleeve.top_radius = radius
	sleeve.bottom_radius = radius
	sleeve.height = _length
	var gloss := StandardMaterial3D.new()
	gloss.albedo_color = tint
	gloss.roughness = 0.16
	gloss.disable_receive_shadows = true
	gloss.emission_enabled = true
	gloss.emission = tint
	gloss.emission_energy_multiplier = 0.18
	sleeve.material = gloss

	for origin in centres:
		var liquid := _part(sleeve, origin)
		liquid.rotation.x = PI * 0.5
		_water.append(liquid)
	set_fill(1.0)


func set_fill(fraction: float) -> void:
	var level := clampf(fraction, 0.0, 1.0)
	for liquid in _water:
		liquid.visible = level > 0.0
		liquid.scale.y = maxf(0.001, level)
		liquid.position.z = _tank_end - _length * 0.5 * level


func _part(mesh: Mesh, at: Vector3) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.position = at
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(part)
	return part


func _shell(profile: Array) -> ArrayMesh:
	# Revolve the outline once so all the coloured bands use a single surface.
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var paint := StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo = true
	paint.vertex_color_is_srgb = true
	paint.disable_receive_shadows = true
	paint.roughness = 0.28
	surface.set_material(paint)
	for i in range(1, profile.size()):
		var a: Array = profile[i - 1]
		var b: Array = profile[i]
		var depth: float = b[0] - a[0]
		var taper: float = a[1] - b[1]
		var base := (i - 1) * SIDES * 2
		for j in SIDES:
			var radial := Vector3.RIGHT.rotated(Vector3.BACK, TAU * j / SIDES)
			surface.set_color(b[2])
			surface.set_normal((depth * radial + taper * Vector3.BACK).normalized())
			surface.add_vertex(radial * a[1] + Vector3.BACK * a[0])
			surface.add_vertex(radial * b[1] + Vector3.BACK * b[0])
			var first := base + j * 2
			var next := base + ((j + 1) % SIDES) * 2
			for index in [first, first + 1, next + 1, first, next + 1, next]:
				surface.add_index(index)
	return surface.commit()
