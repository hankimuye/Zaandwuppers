@tool
extends RefCounted
## Two-sided enamel lanterns. Each silhouette shares a single mesh and material.
## UV.x selects the glass, UV.y measures brightness across its faceted surface.
const BRONZE := Color("884126")
const GOLD := Color("e39835")
const EDGE := Color("ffdb8b")
const BLUE := Color("123547")
const METAL := """
shader_type spatial;
render_mode cull_disabled;
void fragment() {
	vec3 tint = COLOR.rgb;
	float normal_glint = abs(dot(NORMAL, VIEW));
	if (UV.x > 0.5) {
		vec3 rim = UV.x < 1.5 ? vec3(1.0, 0.31, 0.015) : vec3(0.01, 0.55, 0.61);
		vec3 flame = UV.x < 1.5 ? vec3(1.0, 0.99, 0.68) : vec3(0.52, 1.0, 0.93);
		float light = UV.y * (0.84 + normal_glint * 0.16);
		tint = mix(rim, flame, smoothstep(0.04, 1.0, light));
		tint += vec3(0.13 * smoothstep(0.97, 1.0, normal_glint));
		ALBEDO = vec3(0.0);
		EMISSION = OUTPUT_IS_SRGB ? tint : pow(tint, vec3(2.2));
	} else {
		ALBEDO = OUTPUT_IS_SRGB ? tint : pow(tint, vec3(2.2));
		EMISSION = ALBEDO * 0.30;
	}
	ROUGHNESS = 0.32;
}
"""
static var _meshes := {}
static var _finish: ShaderMaterial
var _tool: SurfaceTool


func place(host, at: Vector3, yaw: float, size: float, star: bool, ceiling_y: float) -> void:
	if not _meshes.has(star):
		_tool = SurfaceTool.new()
		_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		_tool.set_smooth_group(-1)
		if star:
			_star()
		else:
			_crescent()
		_tool.generate_normals()
		_tool.index()
		if not _finish:
			_finish = ShaderMaterial.new()
			_finish.shader = Shader.new()
			_finish.shader.code = METAL
		_tool.set_material(_finish)
		_meshes[star] = _tool.commit()
		_tool = null
	var lamp := MeshInstance3D.new()
	lamp.mesh = _meshes[star]
	lamp.transform = Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * size), at)
	host.add_child(lamp)
	var stem: float = ceiling_y - at.y - 1.8 * size
	if stem > 0.0:
		host._ring(Vector3(at.x, ceiling_y - stem * 0.5, at.z), 0.079 * size, stem, BRONZE)
		host._ring(Vector3(at.x, ceiling_y - 0.06 * size, at.z), 0.56 * size, 0.12 * size, GOLD)
	if not star:
		# Suspend the prism inside the open part of the crescent.
		var drop := at + Vector3.RIGHT.rotated(Vector3.UP, yaw) * 0.59 * size
		host._ring(drop + Vector3.UP * 0.78 * size, 0.036 * size, 0.96 * size, GOLD)
		for y in [0.34, 0.43, 1.11, 1.20]:
			host._ring(drop + Vector3.UP * y * size, 0.115 * size, 0.056 * size, BRONZE)
	for end in [-1, 1]:
		for trim in [[1.56, 0.42, 0.10, GOLD], [1.65, 0.31, 0.09, BLUE],
				[1.72, 0.37, 0.06, EDGE], [1.82, 0.20, 0.15, BRONZE],
				[1.94, 0.13, 0.10, GOLD]]:
			host._ring(at + Vector3.UP * trim[0] * end * size, trim[1]*size, trim[2]*size, trim[3])


func _band(a: Vector3, b: Vector3, c: Vector3, d: Vector3, paint: Color,
		glass := 0, left := 0.0, right := 0.0) -> void:
	_tool.set_color(paint)
	# The horns and prism facets taper to a single point.
	if not a.is_equal_approx(c):
		for point in [a, b, c]:
			_tool.set_uv(Vector2(glass, right if point == c else left))
			_tool.add_vertex(point)
	if not b.is_equal_approx(d) and not c.is_equal_approx(d):
		for point in [b, d, c]:
			_tool.set_uv(Vector2(glass, left if point == b else right))
			_tool.add_vertex(point)


func _stud(at: Vector3, radius: float, depth: float) -> void:
	for i in 4:
		var a := Vector3.UP.rotated(Vector3.BACK, i * PI/2) * radius
		var b := Vector3.UP.rotated(Vector3.BACK, (i + 1) * PI/2) * radius
		for side in [-1, 1]:
			var pivot: Vector3 = at + Vector3.BACK * side * depth
			var tip: Vector3 = pivot + Vector3.BACK * side * radius
			_band(pivot+a, pivot+b, tip, tip, EDGE if i < 2 else GOLD)


# Sections run from the outer rim to the inner edge. At a seam the lead
# strip sits above both panes. The back is built from the same sections.
func _section(a: Vector3, b: Vector3, c: Vector3, d: Vector3, profile: Array,
		glass: int, highlight: float, seam: bool) -> void:
	var thickness := Vector3.BACK * 0.16
	var trim := Vector3.BACK * 0.035
	_band(a - thickness, b - thickness, a - trim, b - trim, BRONZE)
	_band(a - trim, b - trim, a + trim, b + trim, GOLD)
	_band(a + trim, b + trim, a + thickness, b + thickness, BRONZE)
	for face in [-1, 1]:
		var z: Vector3 = Vector3.BACK * face
		for i in profile.size() - 1:
			var l: Array = profile[i]
			var r: Array = profile[i+1]
			var p: Vector3 = a.lerp(c, l[0]) + z * l[1]
			var q: Vector3 = b.lerp(d, l[0]) + z * l[1]
			var u: Vector3 = a.lerp(c, r[0]) + z * r[1]
			var v: Vector3 = b.lerp(d, r[0]) + z * r[1]
			if l[2] is Color:
				_band(p, q, u, v, l[2])
			else:
				var last: float = 0.06 if r[2] is Color else r[2] * highlight
				_band(p, q, u, v, Color.WHITE, glass, l[2] * highlight, last)
				if seam:
					var run := (q-p).normalized() * 0.031
					var lift := z * 0.021
					_band(p+lift, p+run+lift, u+lift, u+run+lift, BRONZE)


func _star() -> void:
	var rim := [[0, 0.16, GOLD], [0.047, 0.21, EDGE], [0.073, 0.21, BLUE],
			[0.137, 0.21, GOLD], [0.166, 0.23, EDGE], [0.181, 0.19, 0.06],
			[0.47, 0.30, 0.79], [0.70, 0.33, 1.0], [1, 0.35, 1.0]]
	for i in 16:
		var a := Vector3.UP.rotated(Vector3.BACK, i * PI/8)
		var b := Vector3.UP.rotated(Vector3.BACK, (i+1) * PI/8)
		var tip := i % 2 == 0
		var outer := a * (1.56 if tip else 0.87)
		var next := b * (0.87 if tip else 1.56)
		_stud(a * (1.414 if tip else 0.80), 0.042 if tip else 0.027, 0.21)
		_section(outer, next, a*0.26, b*0.26, rim, 1, 0.76 if tip else 1.0, not tip)
	_gem(Vector3.ZERO, 0.37, 0.46, 1)


func _crescent() -> void:
	# The outer and inner arcs meet at the two horns.
	var profile := [[0, 0.16, GOLD], [0.034, 0.215, EDGE], [0.058, 0.215, BLUE],
			[0.092, 0.213, GOLD], [0.12, 0.20, 0.02], [0.27, 0.27, 0.58],
			[0.44, 0.31, 1.0], [0.74, 0.26, 0.62], [0.89, 0.20, EDGE],
			[0.93, 0.22, BLUE], [0.96, 0.22, GOLD], [1, 0.16, GOLD]]
	var previous := Vector3.ZERO
	var previous_inner := Vector3.ZERO
	var centre := Vector3.RIGHT * 0.18
	var horn := Vector3(cos(0.88), sin(0.88), 0) * 1.58
	var inner := horn - Vector3.RIGHT * 0.79
	var start := atan2(inner.y, inner.x)
	for i in 65:
		var a := lerpf(0.88, TAU - 0.88, i/64.0)
		var b := lerpf(start, TAU - start, i/64.0)
		var outer := centre + Vector3(cos(a), sin(a), 0) * 1.58
		var inset := centre + Vector3.RIGHT * 0.79 + Vector3(cos(b), sin(b), 0) * inner.length()
		if i > 0:
			_section(previous, outer, previous_inner, inset, profile, 2,
					0.88 + 0.12 * sin(PI*(i - 0.5)/4), i % 4 == 1 and i > 1)
			var depth := Vector3.BACK * 0.16
			_band(previous_inner-depth, inset-depth, previous_inner+depth, inset+depth, BRONZE)
		if i % 4 == 0 and i > 4 and i < 60:
			_stud(outer.lerp(inset, 0.074), 0.026, 0.215)
		previous = outer
		previous_inner = inset
	_gem(Vector3(0.59, 0, 0), 0.33, 0.22, 2)


func _gem(at: Vector3, radius: float, depth: float, glass: int) -> void:
	for i in 8:
		var a := Vector3.UP.rotated(Vector3.BACK, i*PI/4) * radius
		var b := Vector3.UP.rotated(Vector3.BACK, (i+1)*PI/4) * radius
		for s in [-1, 1]:
			var tip: Vector3 = Vector3.BACK * s * depth
			var bezel: Vector3 = tip * 0.77
			_band(at+a, at+b, at+a+bezel, at+b+bezel, BRONZE)
			_band(at+a+bezel, at+b+bezel, at+a*0.76+tip*0.85, at+b*0.76+tip*0.85, EDGE)
			_band(at+a*0.76+tip*0.85, at+b*0.76+tip*0.85, at+tip, at+tip,
					Color.WHITE, glass, 0.15 if i%2 else 0.63, 1.0)
