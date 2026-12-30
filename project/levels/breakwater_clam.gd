@tool
extends StaticBody3D
## A fluted upper valve and a shallow cup share a single hinge. The exit
## clock drives the pearl and the travelling light on all thirteen ribs.
const FLUTES := 13
const COLUMNS := 10 * FLUTES
const ROWS := 20
const RISE := 1.65
const PEARL := 1.67

var open_amount := 0.0
var _clock := 0.0
var _finish := ShaderMaterial.new()
var _pearl := MeshInstance3D.new()


func _ready() -> void:
	_finish.shader = preload("res://levels/breakwater_clam.gdshader")
	var fixed := MeshInstance3D.new()
	fixed.mesh = _scallop(COLUMNS, ROWS, 64)
	fixed.material_override = _finish
	add_child(fixed)

	# Follow the plinth and the flared rim so one can pass close around
	# the sides. Sample the crests and troughs only for static collision.
	var hull := CollisionShape3D.new()
	hull.shape = _scallop(2 * FLUTES, 5, 24).create_trimesh_shape()
	hull.shape.backface_collision = true
	add_child(hull)

	var gem := SphereMesh.new()
	gem.radius = PEARL
	gem.height = 2.0 * PEARL
	gem.radial_segments = 48
	gem.rings = 24
	_pearl.mesh = gem
	_pearl.material_override = _finish
	add_child(_pearl)
	advance(0.0)


func advance(delta: float) -> void:
	_clock += delta
	open_amount = smoothstep(0.0, RISE, _clock)
	_pearl.position = Vector3(0, 4.12 + 6.12 * open_amount, -2.14)
	_finish.set_shader_parameter("opened", open_amount)
	_finish.set_shader_parameter("glint", _clock * 2.9)


func _scallop(columns: int, rows: int, edges: int) -> ArrayMesh:
	var shell := SurfaceTool.new()
	shell.begin(Mesh.PRIMITIVE_TRIANGLES)
	_valve(shell, false, columns, rows)
	_valve(shell, true, columns, rows)
	_foot(shell, 4 * (rows + 1) * (columns + 1), edges)
	shell.generate_normals()
	return shell.commit()


func _rib(u: float, t: float, cup: bool) -> Vector3:
	var a := u * 1.78
	var crest := 0.5 + 0.5 * cos(u * PI * FLUTES)
	var lip := Vector3((7.14 + 0.55 * crest) * sin(a), 9.27 + (5.85 + 0.82 * crest) * cos(a),
			-4.58 + 0.40 * crest + u * u * 0.74)
	var hinge := Vector3(2.42 * u, 2.32, -4.65)
	if cup:
		lip.y = 3.18 + 0.32 * u * u + 0.23 * crest
		lip.z = -2.58 + (2.12 + 0.26 * crest) * cos(a)
	var p := hinge.lerp(lip, t)
	var belly := sin(PI * t) * (1.0 - 0.82 * u * u)
	p.x += 1.0 * sin(t * PI) * u
	if cup:
		p.y -= 0.88 * belly + 0.25 * sin(t * PI) * (1.0 - crest)
	else:
		p.z -= 1.27 * belly + 0.56 * sin(t * PI) * (1.0 - crest)
	return p


func _quad(tool: SurfaceTool, a: int, b: int, c: int, d: int) -> void:
	for i in [a, b, c, a, c, d]:
		tool.add_index(i)


func _valve(tool: SurfaceTool, cup: bool, columns: int, rows: int) -> void:
	var start := 2 * (rows + 1) * (columns + 1) if cup else 0
	var stride := columns + 1
	var plane := (rows + 1) * stride
	for face in 2:
		for i in rows + 1:
			var t := float(i) / rows
			for j in stride:
				var u := 2.0 * j / columns - 1.0
				# Reverse longitude on the lower valve so both inside faces
				# have the same winding and their rolled edges meet cleanly.
				var p := _rib(-u if cup else u, t, cup)
				if face == 1:
					p += (Vector3.DOWN if cup else Vector3.FORWARD) * 0.38
				tool.set_uv(Vector2(u, t))
				tool.set_uv2(Vector2(FLUTES, face))
				tool.add_vertex(p)
				var n := start + i * stride + j + face * plane
				if i and j:
					var a := n - 1 if face == 0 else n - stride
					var b := n - stride if face == 0 else n - 1
					_quad(tool, n - stride - 1, a, n, b)
				if face == 1:
					if i == 0 and j:
						_quad(tool, n - 1, n - plane - 1, n - plane, n)
					if i == rows and j:
						_quad(tool, n, n - plane, n - plane - 1, n - 1)
					if j == 0 and i:
						_quad(tool, n, n - plane, n - plane - stride, n - stride)
					if j == columns and i:
						_quad(tool, n - stride, n - plane - stride, n - plane, n)


func _foot(tool: SurfaceTool, start: int, edges: int) -> void:
	# Oval brass footing and a band of vitreous tiles on the plinth.
	const PROFILE := [
		Vector2(0, 1.0), Vector2(0.33, 1.0), Vector2(0.51, 0.95),
		Vector2(0.61, 0.91), Vector2(1.54, 0.88), Vector2(1.66, 0.96),
		Vector2(1.82, 0.96), Vector2(1.91, 0.86), Vector2(2.25, 0.69),
		Vector2(2.27, 0.01)]
	for j in PROFILE.size():
		var ring: Vector2 = PROFILE[j]
		for i in edges + 1:
			var u := float(i) / edges
			var n := start + j * (edges + 1) + i
			tool.set_uv(Vector2(u, ring.x))
			tool.set_uv2(Vector2(2, 0))
			tool.add_vertex(Vector3(6.21 * sin(TAU * u) * ring.y, ring.x, -3.64 + 3.15 * cos(TAU * u) * ring.y))
			if i and j:
				_quad(tool, n - edges - 2, n - 1, n, n - edges - 1)
