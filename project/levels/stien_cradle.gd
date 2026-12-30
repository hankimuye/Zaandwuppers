@tool
extends RefCounted
## A carved oak cradle. The empty bed leaves the pearl visible from the steps.
const OAK := Color("984424")
const DARK := Color("572318")
const HONEY := Color("c7682b")
const GILT := Color("ffc150")
const LIGHT := Color("ffe69d")
const BLUE := Color("12495a")
const LINEN := Color("ffe6bf")
const FINISH := """
shader_type spatial;
render_mode cull_disabled;
varying vec3 p;
void vertex() { p = VERTEX; }
void fragment() {
	vec3 tint = COLOR.rgb;
	float grain = 233.0 * p.y + sin(p.x * 9.0 + p.z * 6.0) + 2.0 * sin(p.x * 5.0 - p.z * 9.0);
	float wood = 1.0 - (0.061 * sin(grain) + 0.026 * sin(2.7 * grain)) / (1.0 + fwidth(grain));
	if (UV.x > 0.5) {
		vec2 thread = vec2(p.x, p.z - p.y);
		vec2 grid = abs(fract(thread * 7.6) - 0.5);
		float border = min(grid.x, grid.y);
		if (UV.x > 1.5) {
			float dist = grid.x + grid.y;
			float stitch = 1.0 - smoothstep(0.03, 0.07, abs(dist - 0.29));
			float mask = max(stitch, 1.0 - smoothstep(0.02, 0.05, border));
			float fade = smoothstep(0.008, 0.026, length(fwidth(thread)));
			tint = mix(tint, vec3(0.96, 0.88, 0.73), mix(mask, 0.22, fade));
		}
		tint *= 0.96 + 0.04 * sin(420.0 * thread.x) * cos(420.0 * thread.y);
	} else if (UV.x > -0.5) {
		tint *= wood;
	}
	ALBEDO = OUTPUT_IS_SRGB ? tint : pow(tint, vec3(2.2));
	EMISSION = ALBEDO * (UV.x < -0.5 ? 0.56 : 0.15);
	ROUGHNESS = UV.x < -0.5 ? 0.32 : 0.81;
}
"""
var _mesh: SurfaceTool


func build(host: Node3D, at: Vector3) -> void:
	_mesh = SurfaceTool.new()
	_mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	_mesh.set_smooth_group(-1)
	for s in [-1, 1]:
		_side(s)
		_end(s)
		for t in [-1, 1]:
			_post(Vector3(s * 0.928, 0, t * 0.425), 1.06 if s < 0 else 0.84)
	_bed()
	_mesh.generate_normals()
	_mesh.index()
	var finish := ShaderMaterial.new()
	finish.shader = Shader.new()
	finish.shader.code = FINISH
	_mesh.set_material(finish)
	var cradle := MeshInstance3D.new()
	cradle.name = "Cradle"
	cradle.mesh = _mesh.commit()
	_mesh = null
	cradle.position = at
	host.add_child(cradle)


func _face(a: Vector3, b: Vector3, c: Vector3, d: Vector3, tint: Color, cloth := 0) -> void:
	_mesh.set_color(tint)
	_mesh.set_uv(Vector2(-1 if tint == GILT or tint == LIGHT else cloth, 0))
	if not b.is_equal_approx(c):
		_mesh.add_vertex(a)
		_mesh.add_vertex(b)
		_mesh.add_vertex(c)
	if not c.is_equal_approx(d) and not a.is_equal_approx(d):
		_mesh.add_vertex(c)
		_mesh.add_vertex(d)
		_mesh.add_vertex(a)


# Sweep a moulding along a curved rail, over a crown or around a turned post.
# Each section is a list of [depth, height, finish up to the next step].
func _strip(a: Vector3, b: Vector3, u: Vector3, v: Vector3, profile: Array) -> void:
	var prev_a := Vector3.ZERO
	var prev_b := Vector3.ZERO
	for i in profile.size():
		var p: Vector3 = a + u * profile[i][0] + Vector3.UP * profile[i][1]
		var q: Vector3 = b + v * profile[i][0] + Vector3.UP * profile[i][1]
		if i > 0:
			_face(prev_a, p, q, prev_b, profile[i-1][2], 1 if profile[i-1][2] == LINEN else 0)
		prev_a = p
		prev_b = q


func _post(at: Vector3, h: float) -> void:
	var spindle := [[0.062, 0.24, OAK], [0.074, 0.34, HONEY], [0.079, 0.37, DARK],
		[0.074, 0.40, OAK], [0.069, h - 0.094, GILT], [0.077, h - 0.078, HONEY],
		[0.076, h - 0.05, DARK], [0.04, h, GILT], [0.056, h + 0.023, HONEY],
		[0.071, h + 0.07, OAK], [0.048, h + 0.116, GILT], [0, h + 0.156]]
	for i in 12:
		var axis := Vector3.BACK.rotated(Vector3.UP, i*TAU/12)
		_strip(at, at, axis, axis.rotated(Vector3.UP, TAU/12), spindle)


func _side(s: int) -> void:
	var out := Vector3.BACK * s
	var rocker := [[-0.057, 0.10, DARK], [-0.04, 0, DARK], [0.042, 0, HONEY],
		[0.058, 0.022, OAK], [0.058, 0.064, GILT], [0.058, 0.074, OAK],
		[0.058, 0.124, HONEY], [0.04, 0.143, OAK], [-0.057, 0.10]]
	var rail := [[-0.06, -0.07, DARK], [-0.080, 0, HONEY], [0.032, 0, GILT],
		[0.041, -0.017, OAK], [0.038, -0.045, DARK], [0.005, -0.064]]
	var base := [[-0.062, 0.10, OAK], [-0.052, 0, DARK], [0.024, 0, HONEY],
		[0.038, 0.024, GILT], [0.038, 0.035, OAK], [0.03, 0.059, DARK], [0.005, 0.074]]
	var prev := Vector3.ZERO
	var low := Vector3.ZERO
	var high := Vector3.ZERO
	for i in 33:
		var k := (i-16)/16.0
		var r := Vector3(1.183*k, 0.245*k*k, 0.415*s)
		var a := Vector3(0.93*k, 0.266, 0.425*s)
		var b := Vector3(0.93*k, 0.625 + 0.166*pow(k, 6), 0.425*s)
		if i > 0:
			_strip(prev, r, out, out, rocker)
			_strip(low, a, out, out, base)
			_strip(high, b, out, out, rail)
			for offset in [0, -0.061]:
				var z: Vector3 = out * offset
				_face(low+z, high+z, b+z, a+z, OAK)
		if i == 0 or i == 32:
			var middle := r + Vector3.UP*0.068
			for j in rocker.size()-1:
				var edge: Vector3 = r + out*rocker[j][0] + Vector3.UP*rocker[j][1]
				var next: Vector3 = r + out*rocker[j+1][0] + Vector3.UP*rocker[j+1][1]
				_face(edge, next, middle, middle, DARK)
			_star(r + out*0.06 + Vector3.UP*0.072 - Vector3.RIGHT*k*0.069, out, 0.05)
		prev = r
		low = a
		high = b
	_star(Vector3(-0.25, 0.451, s*0.428), out, 0.15)
	for side in [-1, 1]:
		_sprig(Vector3(-0.25+side*0.13, 0.439, s*0.43), out, side)


func _end(s: int) -> void:
	var out := Vector3.RIGHT * s
	var height := 1.31 if s < 0 else 1.055
	var crown := [[-0.064, -0.079, OAK], [-0.064, -0.03, GILT], [-0.049, 0, HONEY],
		[0.049, 0, GILT], [0.064, -0.022, HONEY], [0.064, -0.063, DARK], [0.038, -0.08]]
	var prev := Vector3.ZERO
	for i in 33:
		var k := (i-16)/16.0
		var h := height - 0.26 * smoothstep(0.12, 0.91, absf(k)) + 0.025*cos(3*PI*k)
		var p := Vector3(s*0.926, h, k*0.428)
		if i > 0:
			_strip(prev, p, out, out, crown)
			for offset in [-0.049, 0.049]:
				var z: Vector3 = out * offset
				_face(prev+z, p+z, Vector3(p.x, 0.28, p.z)+z,
					Vector3(prev.x, 0.28, prev.z)+z, OAK)
		prev = p
	for dir in [-1, 1]:
		_star(Vector3(s*0.926, height-0.285, 0) + out*dir*0.053, out*dir, 0.18)


func _star(p: Vector3, axis: Vector3, radius: float) -> void:
	for i in 16:
		var a := Vector3.UP.rotated(axis, i*PI/8) * radius
		var b := Vector3.UP.rotated(axis, (i+1)*PI/8) * radius
		var lift := axis*radius*0.056
		_face(p+a, p+b, p+b*0.9+lift, p+a*0.9+lift, GILT)
		_face(p+a*0.9+lift, p+b*0.9+lift, p+lift, p+lift, BLUE)
		var x := a*(0.82 if i%2 else 0.35)
		var y := b*(0.35 if i%2 else 0.82)
		_face(p+x+lift*1.1, p+y+lift*1.1, p+lift*5, p+lift*5, LIGHT if i%2 else GILT)


func _sprig(at: Vector3, out: Vector3, side: int) -> void:
	var prev := at
	for i in 13:
		var t := i/12.0
		var p := at + Vector3(side*0.374*t, 0.06*sin(PI*t*1.87), 0)
		if i:
			_face(prev, p, p+Vector3.UP*0.009, prev+Vector3.UP*0.009, GILT)
		if i%2 and i > 1:
			var stem := p + out*0.002
			var leaf := Vector3(side*0.077, 0.066 if i%4 == 1 else -0.06, 0)
			var offset := Vector3.UP * 0.027
			_face(stem, stem+leaf*0.5+offset, stem+leaf, stem+leaf*0.5-offset, LIGHT)
		prev = p
	# Gilt-veined tulip at the end of the tendril.
	var flower := prev + out*0.004
	for j in [-1, 0, 1]:
		var tip := Vector3(0.036*j, 0.087-absf(j)*0.012, 0)
		var w := Vector3.RIGHT*0.018
		var centre := flower + out*0.002 + tip*0.51
		_face(flower, centre+w, flower+tip, centre-w, BLUE if j == 0 else GILT)


func _bed() -> void:
	var prev: Array[Vector3] = []
	for i in 31:
		var row: Array[Vector3] = []
		var x := 0.9*(i-15)/15
		for j in 13:
			var z := 0.06*(j-6)
			var y := 0.541 + 0.021*sin(PI*x/0.18)*sin(PI*z/0.18)
			row.append(Vector3(x, y, z))
			if i and j:
				_face(prev[j-1], prev[j], row[j], row[j-1], LINEN, 1)
		prev = row
	_face(Vector3(-0.92,0.29,-0.4), Vector3(0.92,0.29,-0.4),
			Vector3(0.92,0.29,0.4), Vector3(-0.92,0.29,0.4), DARK)
	# Piped linen bolster, tucked into the high end.
	var shape := [[0.0, 0.49, LINEN], [0.87, 0.53, LINEN], [1.0, 0.62, BLUE],
		[1.0, 0.634, LINEN], [0.89, 0.683, LINEN], [0.52, 0.696, LINEN], [0, 0.694]]
	var centre := Vector3(-0.62, 0, 0)
	var last := Vector3.ZERO
	for i in 25:
		var a := i*TAU/24
		var p := Vector3(signf(cos(a))*sqrt(absf(cos(a)))*0.232, 0,
				signf(sin(a))*sqrt(absf(sin(a)))*0.34)
		if i:
			_strip(centre, centre, last, p, shape)
		last = p
	_blanket()


func _blanket() -> void:
	# Depth, height, how far the folds turn down over the near rail.
	var hem := [[-0.36, 0.576, 0], [-0.21, 0.599, 0], [0.06, 0.583, 0],
		[0.24, 0.597, 0], [0.33, 0.646, 0], [0.386, 0.677, 0.2], [0.46, 0.679, 0.45],
		[0.503, 0.649, 0.81], [0.524, 0.592, 1], [0.524, 0.39, 1],
		[0.53, 0.351, 1], [0.53, 0.33, 1], [0.534, 0.316, 1], [0.54, 0.291, 1]]
	var prev: Array[Vector3] = []
	for i in 33:
		var row: Array[Vector3] = []
		var t := i/32.0
		var wave := sin(TAU*4.75*t) * 0.016
		for j in hem.size():
			var k: float = hem[j][2]
			var y: float = hem[j][1] + wave*(1-k) + 0.109*pow(t, 6) - k*0.031*t
			var z: float = hem[j][0] + wave*k
			var p := Vector3(0.162+0.64*t, y, z)
			row.append(p)
			if i and j:
				var border := i in [1, 32] or j in [11, 13]
				var stripe := i in [2, 31] or j == 12
				var tint := LINEN if border else BLUE if stripe else Color("1c668c")
				_face(prev[j-1], prev[j], p, row[j-1], tint, 1 if border or stripe else 2)
		# Fold both edges down on to the mattress.
		if i == 0 or i == 32:
			for j in 5:
				var a := row[j]
				var b := row[j+1]
				var offset := Vector3.RIGHT * (0.012 if i else -0.012)
				_face(a, b, Vector3(b.x, 0.521, b.z)+offset,
						Vector3(a.x, 0.521, a.z)+offset, BLUE, 1)
		if i%2:
			var tip := row[-1] - Vector3(0.011, 0.042 + 0.009*sin(i), 0.008)
			var width := Vector3.RIGHT*0.007
			_face(row[-1]+width, row[-1]-width, tip-width, tip+width, LINEN, 1)
		prev = row
