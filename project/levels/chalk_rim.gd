@tool
extends RefCounted
## The uncut rock above the mine. Each bedding plane continues around the
## same daylight opening, from a square excavation to a scalloped lip.
const COLUMNS := 224
const SLATE := Color("426572")
const FLINT := Color("293c4b")
const LIME := Color("dfd2b3")
const MARL := Color("94a8a2")
const OCHRE := Color("ad8058")
const CALCITE := Color("79c3c4")

# Height, fraction of the distance from the wall to the lip, colour of
# the exposed surface to the next ring. Narrow recesses separate the beds.
const BEDS := [
	[22.5, 0.0, SLATE], [24.7, 0.0, SLATE], [27.9, 0.0, FLINT],
	[29.2, 0.05, MARL], [29.9, 0.23, LIME], [31.3, 0.26, OCHRE],
	[31.5, 0.22, FLINT], [32.0, 0.19, SLATE], [32.2, 0.43, MARL],
	[32.6, 0.51, LIME], [34.5, 0.55, MARL], [35.1, 0.51, FLINT],
	[35.3, 0.47, SLATE], [35.5, 0.72, MARL], [36.2, 0.78, LIME],
	[38.5, 0.80, OCHRE], [38.9, 0.77, FLINT], [39.2, 0.75, SLATE],
	[39.5, 0.96, MARL], [40.3, 1.0, LIME], [43.0, 0.96, MARL],
	[44.0, 0.86, SLATE], [44.5, -0.15, SLATE]
]

# World-space bands run across the facets and follow the curve under
# the cornices. The mesh colours carry the larger layers and fissures.
const VEINS := """
shader_type spatial;
render_mode specular_disabled;
varying vec3 p;
void vertex() {
	p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	float fold = 0.35*sin(0.73*p.x + 0.47*p.z) + 0.69*sin(p.z*0.52 - p.x*0.28);
	float height = p.y * 1.65 + fold + 0.018 * sin(p.x*7.0 + p.z*4.0);
	float seam = 1.0 - smoothstep(0.015, 0.05 + fwidth(height), abs(fract(height)-0.5));
	float speck = fract(52.982 * fract(dot(floor(p*9.0), vec3(0.06711,0.00584,0.0182))));
	float split = fract(0.42*p.x + 0.3*p.z + floor(height)*0.41 + 0.08*height);
	float crack = 1.0 - smoothstep(0.0, 0.02, split);
	vec3 stone = COLOR.rgb * (0.95 + 0.08*speck - 0.21*seam - 0.18*crack);
	ALBEDO = OUTPUT_IS_SRGB ? stone : pow(stone,vec3(2.2));
}
"""

var _mesh := SurfaceTool.new()
var _rng := RandomNumberGenerator.new()


func build(host: Node3D) -> void:
	_rng.seed = 120731
	_mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings: Array[PackedVector3Array] = []
	for i in COLUMNS:
		rings.append(_column(TAU * (i + _rng.randf_range(-0.27, 0.27)) / COLUMNS))
	for i in COLUMNS:
		var a := rings[i]
		var b := rings[(i + 1) % COLUMNS]
		var weather := _rng.randf_range(0.82, 1.05)
		for j in BEDS.size() - 1:
			var paint: Color = BEDS[j][2] * weather
			_triangle(a[j], b[j], a[j + 1], paint)
			_triangle(b[j], b[j + 1], a[j + 1], paint)
		if _rng.randf() < 0.16:
			_teeth(a, b, 13 if i % 2 else 18)
	var rock := MeshInstance3D.new()
	var chalk := ShaderMaterial.new()
	chalk.shader = Shader.new()
	chalk.shader.code = VEINS
	rock.mesh = _mesh.commit()
	rock.material_override = chalk
	host.add_child(rock)
	_braces(host)


func _column(angle: float) -> PackedVector3Array:
	var radial := Vector3(sin(angle), 0, -cos(angle))
	var face := maxf(absf(radial.x), absf(radial.z))
	var wall := 48.0 / face
	var lip := 34.0 + 2.92 * sin(angle * 5.0) + 2.12 * cos(angle * 9.0 + 1.3)
	lip = maxf(30.0 / face, lip + 0.81 * sin(angle * 17.0))
	var fault := _rng.randf_range(-1, 1)
	var fold := 1.55 * sin(angle * 4.0) + 0.73 * cos(angle * 11.0) + 0.46 * fault
	var notch := 0.04 * sin(23.0 * angle) + 0.032 * fault
	var column := PackedVector3Array()
	for i in BEDS.size():
		var bed: Array = BEDS[i]
		var height: float = bed[0]
		var influence := smoothstep(28.0, 42.0, height)
		var radius := lerpf(wall, lip, bed[1] + influence * notch)
		if i < 3:
			# The raw seam emerges gradually from the flat excavated walls.
			radius = wall + (0.45 if i == 0 else -0.48 + 0.18 * fault)
		var y := height + fold * (0.4 + influence) + fault * influence
		column.append(radial * radius + Vector3.UP * y)
	return column


func _triangle(a: Vector3, b: Vector3, c: Vector3, paint: Color) -> void:
	_mesh.set_color(paint)
	_mesh.set_normal((b - a).cross(c - a).normalized())
	_mesh.add_vertex(a)
	_mesh.add_vertex(c)
	_mesh.add_vertex(b)


# Pendent clusters form under the two broad shelves, above the timber caps.
func _teeth(a: PackedVector3Array, b: PackedVector3Array, row: int) -> void:
	var size := _rng.randf_range(1.7, 4.2)
	for i in 4:
		var root := a[row].lerp(b[row], 0.2 * i)
		var length := size * _rng.randf_range(0.35, 1.0)
		var tip := root + Vector3(_rng.randf_range(-0.25, 0.25), -length, 0.0)
		var paint := CALCITE if i == 1 else MARL
		for j in 5:
			var rim := Vector3.RIGHT * (0.13 * length)
			var left := rim.rotated(Vector3.UP, j * TAU / 5.0)
			var right := rim.rotated(Vector3.UP, (j + 1) * TAU / 5.0)
			_triangle(root + right, root + left, tip, paint)


# Remnants of the old working level stay above the two playable flanks.
func _braces(host: Node3D) -> void:
	for side: int in [-1, 1]:
		var start := Vector3(side * 47.7, 25.2, -28 if side < 0 else 8)
		var face := Vector3.LEFT * side
		for i in 6:
			var p := start + Vector3.BACK * i * 4.5
			var reach := 2.3 if i == 5 else 3.8
			host._beam(p - face, p + face * reach, 0.42, 0.49, host.OIL)
			host._beam(p - Vector3.UP * 2.15, p + face * (reach - 0.65), 0.34, 0.32, host.OAK)
			host._slat(p + face * (reach - 0.28), Vector3(0.2, 0.56, 0.48), host.BRASS)
			if i < 4:
				host._slat(p + face * 2.9 + Vector3(0, 0.32, 2.25), Vector3(0.39, 0.35, 4.6), host.PATINA)
		for j in 35:
			if j % 8 == 3:
				continue
			var at := start + Vector3.BACK * (j * 0.51) + Vector3.UP * 0.58
			var span := 3.9 - _rng.randf_range(0.0, 0.64)
			host._slat(at + face * span / 2, Vector3(span, 0.21, 0.48), host.OAK, 0.04 * sin(j))
