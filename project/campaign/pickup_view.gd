extends Node3D
## Static pickup art. The session owns collection and effects.
const INK := Color("103349")
const PEARL := Color("fff9de")
const TRIM := Color("ffc044")
const SHELLS := [Color("02acac"), Color("fb5240"), Color("f69a16")]


func setup(tier: int, relief: int) -> void:
	var face := Node3D.new()
	add_child(face)
	if relief > 0:
		_drink(face, relief)
		return
	if tier == 0:
		_token(face)
	else:
		_shell(face, tier)
	var back := face.duplicate() as Node3D
	back.rotation.y = PI
	add_child(back)


func _drink(face: Node3D, relief: int) -> void:
	# The can is modelled at 90 cm. Its centre stays on the pickup's bobbing pivot.
	face.scale = Vector3.ONE * lerpf(0.58, 1.0, (relief - 20.0) / 40.0)
	var can := Node3D.new()
	can.rotation.x = -PI / 2
	face.add_child(can)
	var silver := Color("c4d7de")
	_disc(can, Vector3.BACK * -0.405, 0.28, 0.81, Color("08cb88"))
	_disc(can, Vector3.BACK * -0.45, 0.266, 0.05, silver)
	_disc(can, Vector3.BACK * 0.4, 0.265, 0.05, silver)
	_disc(can, Vector3.BACK * 0.45, 0.226, 0.003, Color("7299a9"))
	_disc(can, Vector3.BACK * -0.37, 0.292, 0.065, PEARL)
	_disc(can, Vector3.BACK * -0.308, 0.292, 0.02, TRIM)
	var tab := MeshInstance3D.new()
	var ring := TorusMesh.new()
	ring.inner_radius = 0.045
	ring.outer_radius = 0.068
	tab.mesh = ring
	tab.position = Vector3(0, 0.458, -0.044)
	tab.scale.z = 1.52
	face.add_child(tab)

	# A sunrise above the number marks a wake-up drink.
	_disc(face, Vector3(0, 0.168, 0.247), 0.122, 0.03, TRIM)
	var gold := StandardMaterial3D.new()
	gold.albedo_color = TRIM
	var box := BoxMesh.new()
	box.size = Vector3(0.025, 0.067, 0.02)
	box.material = gold
	for i in range(-2, 3):
		var ray := MeshInstance3D.new()
		ray.mesh = box
		ray.rotation.z = i * 0.67
		ray.position = Vector3(0, 0.168, 0.271) + ray.basis.y * 0.18
		face.add_child(ray)
	_disc(face, Vector3(0, -0.045, 0.229), 0.238, 0.057, PEARL)
	_disc(face, Vector3(0, -0.045, 0.285), 0.208, 0.018, INK)
	var amount := Label3D.new()
	amount.text = str(relief)
	amount.font_size = 112
	amount.pixel_size = 0.0024
	amount.outline_size = 5
	amount.outline_modulate = Color.WHITE
	amount.position = Vector3(0, -0.045, 0.308)
	amount.double_sided = false
	face.add_child(amount)


func _waterpack(face: Node3D, units: int) -> void:
	# One painted surface for the reservoir, straps, handle and front pocket.
	var body := SurfaceTool.new()
	body.begin(Mesh.PRIMITIVE_TRIANGLES)
	var paint := StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo = true
	paint.vertex_color_is_srgb = true
	paint.roughness = 0.32
	body.set_material(paint)
	var coral := Color("ff532f")
	var aqua := Color("17dcfa")
	_pack_pad(body, Vector3(0, 0.46, -0.04), Vector3(0.33, 0.08, 0.10), 0.035, TRIM)
	_pack_pad(body, Vector3(0, -0.06, 0), Vector3(0.73, 0.81, 0.26), 0.17, INK)
	_pack_pad(body, Vector3(0, -0.06, 0.08), Vector3(0.68, 0.74, 0.24), 0.14, aqua)
	for side in [-1.0, 1.0]:
		var x: float = side * 0.30
		_pack_pad(body, Vector3(x * 0.4, 0.37, -0.04), Vector3(0.09, 0.20, 0.09), 0.04, coral)
		_pack_pad(body, Vector3(x, -0.05, 0.04), Vector3(0.125, 0.78, 0.39), 0.062, coral)
		_pack_pad(body, Vector3(x, -0.16, 0.23), Vector3(0.15, 0.12, 0.06), 0.03, TRIM)
		_pack_pad(body, Vector3(x, -0.16, 0.26), Vector3(0.096, 0.05, 0.02), 0.018, INK)
	_pack_pad(body, Vector3(0, -0.06, 0.21), Vector3(0.425, 0.555, 0.07), 0.15, PEARL)
	_pack_pad(body, Vector3(0, -0.06, 0.24), Vector3(0.383, 0.513, 0.04), 0.13, INK)
	# Match the teardrop on the refill barrels.
	body.set_color(aqua)
	for degrees in range(30, -210, -15):
		body.add_vertex(Vector3(0, 0.16, 0.266))
		for angle in [deg_to_rad(degrees), deg_to_rad(degrees - 15)]:
			body.add_vertex(Vector3(0, 0.042, 0.266) + Vector3(cos(angle), sin(angle), 0) * 0.077)
	body.generate_normals()
	var visual := MeshInstance3D.new()
	visual.mesh = body.commit()
	face.add_child(visual)
	var badge := Label3D.new()
	badge.text = "+%d" % units
	badge.font_size = 100
	badge.pixel_size = 0.00235
	badge.outline_size = 4
	badge.outline_modulate = Color.WHITE
	badge.position = Vector3(0, -0.15, 0.27)
	badge.double_sided = false
	face.add_child(badge)


func _pack_pad(body: SurfaceTool, at: Vector3, size: Vector3, radius: float, tint: Color) -> void:
	# Trace four rounded corners, joining each rim to a bevel on the front.
	var half := size * 0.5
	var inset := Vector3(half.x - radius, half.y - radius, 0)
	var lip := minf(0.024, minf(half.z, radius * 0.65))
	var depth := Vector3.BACK * half.z
	var a: Vector3
	var b: Vector3
	var c: Vector3
	body.set_color(tint)
	for i in 21:
		var turn := floorf(i / 5.0) * PI / 2
		var corner := at + Vector3(1, 1, 0).rotated(Vector3.BACK, turn) * inset
		var radial := Vector3.RIGHT.rotated(Vector3.BACK, turn + (i % 5) * PI / 8)
		var edge := corner + radial * radius
		var back := edge - depth
		var rim := edge + depth - Vector3.BACK * lip
		var front := edge + depth - radial * lip
		if i > 0:
			for point in [a, b, rim, a, rim, back, b, c, front, b, front, rim,
					at - depth, a, back, at + depth, front, c]:
				body.add_vertex(point)
		a = back
		b = rim
		c = front


func _shell(face: Node3D, tier: int) -> void:
	var tint: Color = SHELLS[tier - 1]
	var fan := ImmediateMesh.new()
	var paint := StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo = true
	paint.roughness = 0.46
	fan.surface_begin(Mesh.PRIMITIVE_TRIANGLES, paint)
	# Nine flutes run from the hinge into the lobes of the scalloped edge.
	var rings := [0.0, 0.15, 0.34, 0.54, 0.73, 0.88, 0.94, 0.98, 1.0]
	for i in 54:
		var left := i / 27.0 - 1
		var right := (i + 1) / 27.0 - 1
		var crest := 0.5 + 0.5 * cos((left + right) * 4.5 * PI)
		var rib := tint.darkened(0.29).lerp(tint.lightened(0.24), crest)
		for j in rings.size() - 1:
			var a := _point(left, rings[j])
			var b := _point(left, rings[j + 1])
			var c := _point(right, rings[j + 1])
			var d := _point(right, rings[j])
			fan.surface_set_normal((d - b).cross(c - a).normalized())
			fan.surface_set_color(PEARL if j == 6 else rib)
			for point in [a, b, c, a, c, d]:
				fan.surface_add_vertex(point)
	fan.surface_end()
	var visual := MeshInstance3D.new()
	visual.mesh = fan
	face.add_child(visual)

	# Outline each pearl so the strength stays readable against every shell.
	for i in tier:
		var centre := Vector3((i - (tier - 1) * 0.5) * 0.144, -0.115, 0.103)
		_disc(face, centre, 0.068, 0.069, INK)
		_disc(face, centre + Vector3.BACK * 0.068, 0.049, 0.017, PEARL)


func _point(u: float, r: float) -> Vector3:
	var rib := 0.5 + 0.5 * cos(u * 9 * PI)
	var radius := r * (0.93 + 0.07 * sqrt(rib))
	var arch := sqrt(maxf(0, sin(PI * r))) * minf(1, (1 - absf(u)) * 10)
	return Vector3((0.09 + 0.39 * radius) * sin(1.30 * u),
			-0.355 + 0.76 * radius * cos(1.17 * u), arch * (0.098 + 0.053 * rib))


func _token(face: Node3D) -> void:
	_disc(face, Vector3.ZERO, 0.43, 0.041, Color("4b2287"))
	_disc(face, Vector3.BACK * 0.04, 0.411, 0.025, TRIM)
	_disc(face, Vector3.BACK * 0.064, 0.363, 0.019, Color("8738da"))
	var mark := Label3D.new()
	mark.text = "2×"
	mark.font_size = 104
	mark.pixel_size = 0.0042
	mark.outline_size = 10
	mark.outline_modulate = Color("38185c")
	mark.position.z = 0.087
	mark.double_sided = false
	face.add_child(mark)


func _disc(face: Node3D, at: Vector3, radius: float, depth: float, tint: Color) -> void:
	var disc := CylinderMesh.new()
	disc.radial_segments = 16
	disc.rings = 0
	disc.bottom_radius = radius
	disc.top_radius = radius * 0.96
	disc.height = depth
	var paint := StandardMaterial3D.new()
	paint.albedo_color = tint
	disc.material = paint
	var node := MeshInstance3D.new()
	node.mesh = disc
	node.position = at + Vector3.BACK * depth * 0.5
	node.rotation.x = PI / 2
	face.add_child(node)
