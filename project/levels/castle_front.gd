extends "res://levels/courtyard.gd"
## The castle is seen first across the water, then from beneath its gate.
## The approach owns the door and the ground. The clear opening is 5 m square.
const HONEY := Color("f2b457")
const SHELL := Color("fff1ba")
const OCHRE := Color("ce762d")
const AZURE := Color("079eae")
const INK := Color("153954")
const SUN := Color("ffda39")
const RED := Color("ed493a")

var _trim: ImmediateMesh


func _ready() -> void:
	# Separate the near and distant silhouettes so the renderer can cull each.
	_begin()
	for side in [-1, 1]:
		_block(Vector3(side * 17.25, 3.5, -42), Vector3(29.5, 11, 1), SAND, true)
		_box(Vector3(side * 17.25, 0.45, -41.48), Vector3(29.5, 0.9, 0.15), CLAY)
		_box(Vector3(side * 17.25, 8.35, -42), Vector3(29.5, 0.5, 1.16), TEAL)
		_box(Vector3(side * 17.25, 8.91, -42), Vector3(29.5, 0.64, 1.48), CREAM)
		for i in range(2, 16):
			_box(Vector3(side * i * 2, 9.69, -42), Vector3(1.06, 1.1, 1.1), HONEY)
		_turret(side * 8, -38.8, 3.36, 11.4, RED, 0, true)
		_turret(side * 16.5, -38.35, 4.05, 12.8, TEAL, 4.1, true)
		_turret(side * 28.5, -37.3, 5, 10, AZURE, 0, true)
		_bunting(Vector3(side * 8, 11.1, -35.1), Vector3(side * 16.5, 12.6, -33.9))
		_bunting(Vector3(side * 16.5, 12.6, -33.9), Vector3(side * 28.5, 9.9, -31.95))
	_gatehouse()
	_finish()
	_begin()
	for side in [-1, 1]:
		_turret(side * 33, -65, 6, 17, RED, 5.6)
		_turret(side * 18.5, -91, 5.8, 24, TEAL, 7.4)
		_box(Vector3(11 * side, 10, -91), Vector3(12, 20, 9), HONEY)
	_turret(0, -91, 9, 27, AZURE, 0)
	_turret(0, -91, 5, 34.5, TEAL, 6.5)
	_finish()


func _gatehouse() -> void:
	_block(Vector3(0, 8.62, -42), Vector3(5, 7.24, 1), SAND, true)
	for side in [-1, 1]:
		_box(Vector3(3.85 * side, 10.62, -42), Vector3(2.7, 3.24, 1), SAND)
		_box(Vector3(3.06 * side, 2.5, -41.28), Vector3(0.92, 5, 0.68), TEAL)
		for i in 6:
			_box(Vector3(2.89 * side, 0.42 + i * 0.83, -41.03),
					Vector3(0.72, 0.8, 0.55), CREAM if i % 2 else SHELL)
		_box(Vector3(3.06 * side, 5.23, -41.12), Vector3(1.48, 0.46, 1), GOLD)
		_box(Vector3(4.34 * side, 8.62, -40.99), Vector3(0.13, 6.36, 0.12), AZURE)
		for y in [6.21, 8.62, 11.03]:
			_box(Vector3(3.69 * side, y, -40.98), Vector3(0.48, 0.48, 0.12), GOLD,
					Basis(Vector3.BACK, PI / 4))
	_box(Vector3(0, 5.28, -41.19), Vector3(4.64, 0.56, 0.52), CREAM)
	_box(Vector3(0, 8.86, -41.4), Vector3(9.2, 6.7, 0.75), INK)
	for i in range(-2, 3):
		_box(Vector3(i * 2.02, 12.8, -42), Vector3(1.13, 1.34, 1.2), HONEY)
	_box(Vector3(0, 12.16, -41.73), Vector3(10.7, 0.54, 1.96), SHELL)
	_box(Vector3(0, 11.83, -41.06), Vector3(10.58, 0.24, 0.44), GOLD)
	var centre := Vector3(0, 8.62, -40.95)
	for i in 16:
		var basis := Basis(Vector3.BACK, i * TAU / 16)
		var tip := centre + basis.y * (3.06 if i % 2 == 0 else 2.4)
		var base := centre + basis.y * 1.78
		_facet(base - basis.x * 0.25, tip, base + basis.x * 0.25, SUN if i % 2 == 0 else CREAM)
	_disc(centre + Vector3.BACK * 0.02, 1.67, OCHRE)
	_disc(centre + Vector3.BACK * 0.04, 1.53, SUN)
	# A sleepy smile under the high crown.
	for i in [-1, 0, 1]:
		var at := centre + Vector3(i * 0.62, 0.25 if i else -0.19, 0.08)
		var radius := 0.34 if i else 0.7
		for step in range(-4, 4):
			var p := Vector3(sin(step * 0.25), -cos(step * 0.25), 0)
			var q := Vector3(sin(step * 0.25 + 0.25), -cos(step * 0.25 + 0.25), 0)
			_quad(at + p * radius, at + p * (radius - 0.1), at + q * (radius - 0.1),
					at + q * radius, INK)


func _turret(x: float, z: float, r: float, h: float, paint: Color, roof: float,
		solid := false) -> void:
	var foot := Vector3(x, 0, z)
	var top := foot + Vector3.UP * h
	if solid:
		var body := CylinderShape3D.new()
		body.radius = r
		body.height = h + 2
		_collision(foot + Vector3.UP * (h / 2 - 1), body)
	_drum(foot + Vector3.DOWN * 2, r, r, h + 0.6, HONEY)
	_drum(foot, r * 1.015, r * 1.015, 0.86, OCHRE)
	_drum(foot + Vector3.UP * 0.86, r * 1.02, r, 0.24, CREAM)
	_drum(top + Vector3.DOWN * 1.4, r, r * 1.11, 0.58, OCHRE)
	_drum(top + Vector3.DOWN * 0.82, r * 1.11, r * 1.11, 0.51, paint)
	_drum(top + Vector3.DOWN * 0.31, r * 1.13, r * 1.13, 0.31, SHELL)
	for i in 10:
		var basis := Basis(Vector3.UP, i * TAU / 10)
		var at := top + basis.z * r
		_box(at + Vector3.UP * 0.55, Vector3(r * 0.33, 1.14, r * 0.22), HONEY, basis)
		var window := at + Vector3.DOWN * 3.45
		_box(window, Vector3(0.63, 1.79, 0.09), INK, basis)
		_box(window + Vector3.UP * 0.86, Vector3(0.62, 0.62, 0.08), INK,
				basis.rotated(basis.z, PI / 4))
		_box(window + Vector3.DOWN * 0.94, Vector3(1.06, 0.19, 0.46), SHELL, basis)
	if solid:
		var at := foot + Vector3(0, h - 5.38, r + 0.1)
		_box(at + Vector3.DOWN * 1.6, Vector3(2.2, 3.2, 0.08), paint)
		_facet(at + Vector3(-1.1, -3.19, 0), at + Vector3(1.1, -3.19, 0),
				at + Vector3.DOWN * 4.1, paint)
		_box(at, Vector3(2.64, 0.13, 0.16), TIMBER)
		_box(at + Vector3(0, -1.82, 0.06), Vector3(1, 1, 0.06), SHELL, Basis(Vector3.BACK, PI/4))
		_disc(at + Vector3(0, -1.82, 0.11), 0.29, GOLD)
	if roof > 0:
		_drum(top, r * 0.88, r * 0.5, roof * 0.34, CREAM)
		_drum(top + Vector3.UP * roof * 0.34, r * 0.57, r * 0.08, roof * 0.66, paint)
		_drum(top + Vector3.UP * roof * 0.34, r * 0.58, r * 0.56, 0.32, GOLD)
	if roof > 0 or solid:
		_flag(top + Vector3.UP * roof, RED if paint != RED else TEAL)


func _flag(at: Vector3, paint: Color) -> void:
	_box(at + Vector3.UP * 1.9, Vector3(0.16, 3.8, 0.16), TIMBER)
	_box(at + Vector3.UP * 3.8, Vector3(0.42, 0.42, 0.42), SUN, Basis(Vector3.BACK, PI/4))
	var start := at + Vector3.UP * 3.5
	var fold := start + Vector3(2.2, 0.3, -0.4)
	var tail := start + Vector3(5.6, 0.16, 0.35)
	var notch := fold + Vector3(1.92, -0.82, 0.08)
	_quad(start, fold, fold + Vector3.DOWN * 1.7, start + Vector3.DOWN * 1.7, paint)
	_facet(fold, tail, notch, paint)
	_facet(fold, notch, fold + Vector3.DOWN * 1.7, paint)
	_facet(fold + Vector3.DOWN * 1.7, notch, tail + Vector3.DOWN * 1.7, paint)


func _bunting(left: Vector3, right: Vector3) -> void:
	var a := left
	for i in 9:
		var t := (i + 1) / 9.0
		var b := left.lerp(right, t) + Vector3.DOWN * (6 * t * (1 - t))
		var rope := Basis.looking_at(b - a)
		_box((a + b) * 0.5, Vector3(0.05, 0.05, a.distance_to(b)), TIMBER, rope)
		_facet(a.lerp(b, 0.08), a.lerp(b, 0.92), (a + b) * 0.5 + Vector3.DOWN * 1.12,
				[RED, AZURE, SUN, SHELL][i % 4])
		a = b


# Batch all trim, tower profiles and pennants into two flat-shaded surfaces.
func _begin() -> void:
	var paint := StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo = true
	paint.vertex_color_is_srgb = true
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	paint.roughness = 1.0
	_trim = ImmediateMesh.new()
	_trim.surface_begin(Mesh.PRIMITIVE_TRIANGLES, paint)


func _finish() -> void:
	_trim.surface_end()
	var part := MeshInstance3D.new()
	part.mesh = _trim
	add_child(part)


func _facet(a: Vector3, b: Vector3, c: Vector3, tint: Color) -> void:
	_trim.surface_set_normal((c - a).cross(b - a).normalized())
	_trim.surface_set_color(tint)
	_trim.surface_add_vertex(a)
	_trim.surface_add_vertex(b)
	_trim.surface_add_vertex(c)


func _quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, tint: Color) -> void:
	_facet(a, b, c, tint)
	_facet(a, c, d, tint)


func _box(at: Vector3, size: Vector3, tint: Color, basis := Basis.IDENTITY) -> void:
	var axes := [basis.x * size.x / 2, basis.y * size.y / 2, basis.z * size.z / 2]
	for i in 3:
		var u: Vector3 = axes[(i + 1) % 3]
		var v: Vector3 = axes[(i + 2) % 3]
		var p: Vector3 = at + axes[i]
		var q: Vector3 = at - axes[i]
		_quad(p - u - v, p - u + v, p + u + v, p + u - v, tint)
		_quad(q + u - v, q + u + v, q - u + v, q - u - v, tint)


func _drum(at: Vector3, lower: float, upper: float, h: float, tint: Color) -> void:
	var lid := at + Vector3.UP * h
	for i in 20:
		var a := Vector3.BACK.rotated(Vector3.UP, TAU * (i - 0.5) / 20)
		var b := Vector3.BACK.rotated(Vector3.UP, TAU * (i + 0.5) / 20)
		_quad(at + a * lower, lid + a * upper, lid + b * upper, at + b * lower, tint)
		_facet(lid, lid + b * upper, lid + a * upper, tint)


func _disc(at: Vector3, radius: float, tint: Color) -> void:
	for i in 32:
		var a := Vector3.UP.rotated(Vector3.BACK, TAU * i / 32) * radius
		var b := Vector3.UP.rotated(Vector3.BACK, TAU * (i + 1) / 32) * radius
		_facet(at, at + b, at + a, tint)
