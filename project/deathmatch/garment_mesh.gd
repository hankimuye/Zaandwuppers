extends RefCounted
## Build rings from top to bottom. UVs follow the cut of the fabric, with
## the seam at the back. Solid fittings share a vertex-coloured surface.
var _surfaces := {}
var _solid := StandardMaterial3D.new()


func _init() -> void:
	_solid.vertex_color_use_as_albedo = true
	_solid.vertex_color_is_srgb = true
	_solid.roughness = 0.56


func _surface(material: Material) -> SurfaceTool:
	if not _surfaces.has(material):
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		tool.set_material(material)
		_surfaces[material] = tool
	return _surfaces[material]


func finish() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	for tool: SurfaceTool in _surfaces.values():
		tool.index()
		tool.generate_normals()
		tool.commit(mesh)
	return mesh


## Each point gives a height and radius. A reduced arc makes an apron panel.
func cut(profile: Array, tint: Color, material: Material = null, origin := Vector3.ZERO,
		depth := 1.0, arc := TAU, folds := 0, segments := 48, axis := Basis.IDENTITY) -> void:
	var tool := _surface(_solid if material == null else material)
	var previous := PackedVector3Array()
	var last_v := 0.0
	for j in profile.size():
		var ring := PackedVector3Array()
		var v: float = inverse_lerp(profile[0].x, profile[-1].x, profile[j].x)
		for i in segments + 1:
			var a := (float(i) / segments - 0.5) * arc
			var radius: float = profile[j].y + sin(a * folds) * (0.004 + v * 0.005)
			ring.append(origin + axis * Vector3(sin(a)*radius, profile[j].x, cos(a)*radius*depth))
		if j > 0:
			tool.set_color(tint)
			for i in segments:
				var u := float(i) / segments
				var next := float(i + 1) / segments
				tool.set_uv(Vector2(u, last_v))
				tool.add_vertex(previous[i])
				tool.set_uv(Vector2(next, last_v))
				tool.add_vertex(previous[i+1])
				tool.set_uv(Vector2(u, v))
				tool.add_vertex(ring[i])
				tool.set_uv(Vector2(next, last_v))
				tool.add_vertex(previous[i+1])
				tool.set_uv(Vector2(next, v))
				tool.add_vertex(ring[i+1])
				tool.set_uv(Vector2(u, v))
				tool.add_vertex(ring[i])
		previous = ring
		last_v = v


func bead(at: Vector3, size: Vector3, tint: Color, sides := 12) -> void:
	var shape := []
	for i in 9:
		var t := PI * i / 8.0
		shape.append(Vector2(cos(t) * size.y, maxf(0.0001, sin(t) * size.x)))
	cut(shape, tint, null, at, size.z / size.x, TAU, 0, sides)


func cord(a: Vector3, b: Vector3, radius: float, tint: Color, cloth: Material = null,
		end_radius := 0.0) -> void:
	var h := a.distance_to(b) * 0.5
	var axis := Basis(Quaternion(Vector3.UP, b.direction_to(a)))
	cut([Vector2(h, radius), Vector2(-h, end_radius if end_radius else radius)],
			tint, cloth, (a+b)*0.5, 1, TAU, 0, 12 if radius < 0.04 else 24, axis)
