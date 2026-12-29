extends Node3D
## Two rolled nozzles share a low central grip. The origin lies between their lips.
const HALF_GAP := preload("res://player/water_pistol.gd").HALF_GAP
const INK := Color("073448")
const ORANGE := Color("ff7721")
const CORAL := Color("f4403b")
const GOLD := Color("ffc34d")
const CREAM := Color("fff1ce")
const TEAL := Color("009999")
const WATER := Color("18dbea")
const START := 0.182
const END := 0.303
const SIDES := 24
var _water: Array[MeshInstance3D] = []


func _ready() -> void:
	# Each row ends a band of the turned shell at [depth, radius, colour].
	# The first few bands turn outwards from the recessed jet to the orange lip.
	var barrel := _shell([
		[0.024, 0.001, INK], [0.024, 0.013, INK], [0.023, 0.016, WATER],
		[0.022, 0.031, INK], [0.004, 0.035, INK], [0.000, 0.038, GOLD],
		[0.000, 0.050, ORANGE], [0.006, 0.055, GOLD], [0.038, 0.055, ORANGE],
		[0.047, 0.052, CORAL], [0.052, 0.045, CREAM], [0.113, 0.045, TEAL],
		[0.113, 0.049, INK], [0.126, 0.049, INK], [0.142, 0.059, CREAM],
		[0.159, 0.059, CREAM], [0.169, 0.059, CORAL], [0.177, 0.059, CREAM],
		[START, 0.048, INK], [END, 0.048, INK], [0.309, 0.059, CREAM],
		[0.319, 0.059, CREAM], [0.325, 0.060, TEAL], [0.356, 0.060, TEAL],
		[0.363, 0.055, INK], [0.363, 0.047, INK], [0.368, 0.044, CORAL],
		[0.374, 0.041, ORANGE], [0.374, 0.031, GOLD], [0.371, 0.027, INK],
		[0.371, 0.001, TEAL]
	])
	var sleeve := CylinderMesh.new()
	sleeve.radial_segments = SIDES
	sleeve.rings = 0
	sleeve.top_radius = 0.052
	sleeve.bottom_radius = 0.052
	sleeve.height = END - START
	var gloss := StandardMaterial3D.new()
	gloss.albedo_color = WATER
	gloss.roughness = 0.16
	gloss.disable_receive_shadows = true
	gloss.emission_enabled = true
	gloss.emission = WATER
	gloss.emission_energy_multiplier = 0.18
	sleeve.material = gloss

	for side in [-1, 1]:
		var origin := Vector3(side * HALF_GAP, 0, 0)
		_part(barrel, origin)
		var liquid := _part(sleeve, origin)
		liquid.rotation.x = PI * 0.5
		_water.append(liquid)
	set_fill(1.0)
	# The bridge holds the two barrels together and sits above the trigger.
	var bridge := _shell([
		[0.133, 0.001, INK], [0.144, 0.041, INK], [0.168, 0.064, CREAM],
		[0.202, 0.064, CREAM], [0.217, 0.064, CORAL], [0.337, 0.064, CREAM],
		[0.367, 0.065, INK], [0.389, 0.053, INK], [0.389, 0.001, INK]
	])
	_part(bridge, Vector3(0, -0.036, 0))


func set_fill(fraction: float) -> void:
	var level := clampf(fraction, 0.0, 1.0)
	for liquid in _water:
		liquid.visible = level > 0.0
		liquid.scale.y = maxf(0.001, level)
		liquid.position.z = END - (END - START) * 0.5 * level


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
