extends Node3D
## Static, double-sided pickup art. The session owns collection and effects.
const INK := Color("103349")
const PEARL := Color("fff9de")
const TRIM := Color("ffc044")
const SHELLS := [Color("02acac"), Color("fb5240"), Color("f69a16")]


func setup(tier: int) -> void:
	var face := Node3D.new()
	add_child(face)
	if tier == 0:
		_token(face)
	else:
		_shell(face, tier)
	var back := face.duplicate() as Node3D
	back.rotation.y = PI
	add_child(back)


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
