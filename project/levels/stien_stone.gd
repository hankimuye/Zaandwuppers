@tool
extends RefCounted
## A glacial erratic in a bronze tide basin. The water and engraved wave
## use only the gate clock, so the stone stays still at rest or during pause.
const GRANITE := """
shader_type spatial;
uniform sampler2D grain : filter_linear_mipmap, repeat_enable;
uniform float tide;
varying vec3 p;
varying vec3 blend;

void vertex() {
	p = VERTEX;
	blend = pow(abs(NORMAL),vec3(3.0));
	blend /= dot(blend,vec3(1.0));
}

float mottling(vec3 v) {
	return dot(blend, vec3(texture(grain,v.yz).r,texture(grain,v.zx).r,texture(grain,v.xy).r));
}

// Four copies around the stone, each with a curling crest and twin wakes.
float curl(vec2 q) {
	vec2 v = q - vec2(0.74,0.15);
	float r = length(v);
	float t = atan(v.x,-v.y) / 6.283185 + 0.5;
	float arc = r - (1.84 - 1.25*t);
	float line = min(abs(arc),abs(arc-sign(v.x)*1.25));
	if (v.x < 0.0 && v.y < 0.0) {
		float wake = v.y + 2.47 - smoothstep(0.0,6.1,-v.x)*1.57;
		line = min(abs(arc),min(abs(wake),abs(wake+0.63)+0.22*smoothstep(3.6,6.24,-v.x)));
	}
	line = min(line, length(v+vec2(0.29,0.0))-0.16);
	line = min(line, length(v+vec2(0.0,3.10)));
	return min(line, abs(length(q-vec2(-2.0,0.67))-0.41));
}

void fragment() {
	float patch = mottling(p*0.041);
	float split = mottling(p*0.189);
	float grit = mottling(p*1.35);
	vec3 rock = mix(vec3(0.12,0.18,0.26),vec3(0.55,0.60,0.66),patch);
	rock += vec3(0.22,0.20,0.18)*(split-0.5);
	rock += vec3(0.25,0.22,0.18)*(grit-0.5);
	rock += vec3(0.20,0.15,0.11)*smoothstep(0.65,0.81,grit);
	rock *= 0.77 + 0.23*smoothstep(0.20,0.36,grit);
	float fault = p.y - 0.49*p.x + 0.22*p.z + patch*2.36 + split*0.53 + grit*0.11;
	float quartz = min(abs(fault-12.8),abs(fault-12.15)*2.1);
	quartz = min(quartz,abs(fault-5.2)*1.71);
	rock = mix(rock,vec3(0.84,0.86,0.83),0.62*(1.0-smoothstep(0.034,0.22,quartz)));
	rock *= mix(vec3(0.49,0.64,0.74),vec3(1.0),smoothstep(1.7,7.8,p.y));

	float arc = mod(atan(p.x,p.z)+0.785398,1.570796)-0.785398;
	vec2 q = vec2(arc*10.1,p.y-8.22 + arc*0.58);
	float width = curl(q);
	float end = smoothstep(4.5,8.1,abs(q.x));
	float ring = 1.0-smoothstep(0.23,0.29,width+end);
	float rim = 1.0-smoothstep(0.12,0.17,width+end);
	rock = mix(rock,vec3(0.13,0.071,0.054),ring);
	vec3 bronze = mix(vec3(0.86,0.38,0.065),vec3(1.0,0.84,0.36),smoothstep(0.22,0.66,split));
	vec3 enamel = mix(bronze,vec3(0.24,0.95,1.0),tide*(1.0-smoothstep(0.03,0.11,width)));
	vec3 paint = max(mix(rock,enamel,rim),vec3(0.01));
	ALBEDO = OUTPUT_IS_SRGB ? paint : pow(paint,vec3(2.2));
	EMISSION = ALBEDO*(0.23 + rim*(0.31+0.75*tide));
	ROUGHNESS = 0.92 - rim*0.54;
}
"""
const WATER := """
shader_type spatial;
render_mode unshaded, cull_disabled;
uniform float elapsed;
uniform float tide;
void vertex() {
	// Blue channel marks free spray. Each droplet has its own ballistic phase.
	float beat = elapsed*2.95 + COLOR.r*6.283185;
	float lift = 0.12 + tide*(0.87 + 0.12*sin(beat));
	float age = fract(beat*0.18);
	if (COLOR.b > 0.5) {
		// Vanish at launch and on landing.
		VERTEX -= NORMAL * UV.x * (1.0-tide*sin(3.14159*age));
		VERTEX.y += 8.4*age*(1.0-age) - 2.4*age;
	}
	VERTEX.y = 1.23 + lift*VERTEX.y;
	VERTEX.xz += vec2(VERTEX.z,-VERTEX.x) * tide * (0.047*sin(beat+UV.y) + COLOR.b*0.14*age);
}
void fragment() {
	float swell = UV.x + 0.034*sin(14.0*UV.y - 4.2*elapsed + COLOR.r*6.28);
	float lip = UV.y + 0.17*UV.x + 0.054*sin(24.0*swell + 1.52*elapsed);
	float white = smoothstep(0.61,0.67,lip);
	white = max(white,1.0-smoothstep(0.013,0.031,abs(swell-0.85)));
	white = max(white,0.56*(1.0-smoothstep(0.006,0.015,abs(swell-0.63))));
	vec3 blue = mix(vec3(0.015,0.19,0.48),vec3(0.04,0.78,0.94),swell);
	blue += vec3(0.06,0.14,0.11)*smoothstep(0.53,0.56,swell);
	blue += vec3(0.08,0.17,0.19)*smoothstep(0.40,0.57,lip);
	vec3 sea = mix(blue,vec3(0.91,1.0,1.0),max(white,COLOR.b));
	ALBEDO = OUTPUT_IS_SRGB ? sea : pow(sea,vec3(2.2));
}
"""


class Stone extends Node3D:
	var time := 0.0
	var open_amount := 0.0
	var rock := ShaderMaterial.new()
	var water := ShaderMaterial.new()

	func advance(delta: float) -> void:
		time += delta
		open_amount = smoothstep(0.0, 1.74, time)
		rock.set_shader_parameter("tide", open_amount)
		water.set_shader_parameter("tide", open_amount)
		water.set_shader_parameter("elapsed", time)


var _mesh := SurfaceTool.new()
var _random := RandomNumberGenerator.new()


func build(host: Node3D, at: Vector3) -> void:
	var stone := Stone.new()
	stone.name = &"Stone"
	stone.position = at
	host.add_child(stone)
	_random.seed = 1984
	stone.rock.shader = Shader.new()
	stone.rock.shader.code = GRANITE
	var noise := FastNoiseLite.new()
	noise.frequency = 0.057
	noise.fractal_octaves = 4
	var texture := noise.get_seamless_image(256, 256)
	texture.generate_mipmaps()
	stone.rock.set_shader_parameter("grain", ImageTexture.create_from_image(texture))
	_boulder()
	_mount(stone, stone.rock)
	_basin()
	var brass := StandardMaterial3D.new()
	brass.vertex_color_use_as_albedo = true
	brass.roughness = 0.38
	_mount(stone, brass)
	stone.water.shader = Shader.new()
	stone.water.shader.code = WATER
	_surf()
	var surf := _mount(stone, stone.water)
	surf.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	surf.extra_cull_margin = 4.0
	stone.advance(0.0)
	host.get_node("ExitGate").unlocked_tick.connect(stone.advance)


func _mount(parent: Node3D, paint: Material) -> MeshInstance3D:
	_mesh.set_material(paint)
	_mesh.index()
	var piece := MeshInstance3D.new()
	piece.mesh = _mesh.commit()
	parent.add_child(piece)
	return piece


# Offset courses, unevenly spaced scars and a slanted crown. Keep angular
# breaks where one exposed plane of granite meets another.
func _boulder() -> void:
	_mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Height, radius multiplier, east and south offset.
	var rings := [
		[0.58, 0.69, 0.0, 0.0], [2.79, 0.88, -0.34, 0.13], [5.34, 0.98, -0.43, 0.35],
		[8.21, 1.00, 0.02, -0.12], [10.81, 0.88, 0.64, -0.28], [12.85, 0.68, 1.12, -1.2],
		[14.08, 0.38, 2.17, -1.74], [14.49, 0.11, 3.01, -1.42]]
	var last: Array[Vector3] = []
	for k in rings.size():
		var row: Array[Vector3] = []
		var band: Array = rings[k]
		for j in 16:
			var a := TAU * (j + _random.randf_range(-0.29, 0.29)) / 16.0
			var r: float = band[1] * (1.0 + 0.058*sin(a*3.0) + 0.047*cos(a*5.0+k*0.4))
			var x: float = 11.21*r*sin(a) + band[2]
			var z: float = 9.61*r*cos(a) + band[3]
			var y: float = band[0] + (0.135*x - 0.07*z + _random.randf_range(-0.63, 0.63)) * minf(1.0, k*0.32)
			row.append(Vector3(x, y, z))
		if k > 0:
			for j in 16:
				_facet(last[j - 1], row[j - 1], row[j])
				_facet(last[j - 1], row[j], last[j])
		last = row
	for j in 16:
		_facet(last[j - 1], Vector3(3.0, 15.37, -1.4), last[j])


func _facet(a: Vector3, b: Vector3, c: Vector3) -> void:
	var face := (c-a).cross(b-a).normalized()
	for point: Vector3 in [a, b, c]:
		var radial := ((point - Vector3(0, 7, 0))*Vector3(0.62, 1, 0.78)).normalized()
		_mesh.set_normal(face.lerp(radial, 0.29).normalized())
		_mesh.add_vertex(point)


func _basin() -> void:
	_mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Radius, height and colour of the band above. The final ring
	# tucks under the stone, leaving the invisible centre open.
	var profile := [[13.1, 0.0, Color("a74b22")], [13.1, 0.25, Color("ffcb6c")],
			[12.83, 0.31, Color("153143")], [12.76, 0.88, Color("b75326")],
			[13.04, 1.02, Color("ed9f3c")], [13.04, 1.19, Color("ffe49c")],
			[12.85, 1.28, Color("12648d")], [4.0, 1.28]]
	for i in 96:
		var a := Vector3.BACK.rotated(Vector3.UP, TAU*i/96)
		var b := a.rotated(Vector3.UP, TAU/96)
		for j in profile.size()-1:
			var lo: Array = profile[j]
			var hi: Array = profile[j+1]
			_mesh.set_color(Color("fbb543") if (j == 2 and i%3 == 0) else lo[2])
			var start: Vector3 = a*lo[0] + Vector3.UP*lo[1]
			var end: Vector3 = b*hi[0] + Vector3.UP*hi[1]
			for p: Vector3 in [start, a*hi[0]+Vector3.UP*hi[1], end, start, end, b*lo[0]+Vector3.UP*lo[1]]:
				_mesh.add_vertex(p)
	_mesh.generate_normals()


func _surf() -> void:
	_mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var heights := [6.4, 4.35, 7.1, 3.8, 6.9, 4.3, 6.0, 3.7]
	for i in heights.size():
		var angle := TAU * (i + 0.52) / heights.size()
		_breaker(angle, heights[i], fposmod(i * 0.618, 1.0))
		_spray(angle, heights[i])


func _breaker(angle: float, rise: float, phase: float) -> void:
	# Each pair traces the dark trailing edge and the white leading edge
	# of one curling breaker, measured along the circumference of the basin.
	var edges := [[-8.8, 0.0, 1.65, 0.0], [-5.3, 0.24, 0.45, 0.18], [-2.5, 0.59, 0.3, 0.41],
			[-0.5, 0.88, 1.01, 0.63], [1.52, 1.0, 1.81, 0.81], [2.85, 0.99, 2.51, 0.86],
			[3.66, 0.88, 3.21, 0.8], [3.90, 0.73, 3.65, 0.74], [3.59, 0.62, 3.52, 0.65]]
	var last: Array[Vector3] = []
	for j in edges.size():
		var edge: Array = edges[j]
		var row: Array[Vector3] = []
		for k in 7:
			var v := k/6.0
			var h := lerpf(edge[1], edge[3], v)
			var arc := lerpf(edge[0], edge[2], v)/12.0
			var r := 12.11 + h*0.76 - 0.56*sin(PI*v)
			row.append(Vector3.BACK.rotated(Vector3.UP, angle+arc)*r + Vector3.UP*h*rise)
		if j > 0:
			for k in range(1, 7):
				for ix in [0, 1, 2, 0, 2, 3]:
					var u: int = k if ix >= 2 else k - 1
					var top: bool = ix == 1 or ix == 2
					_mesh.set_normal(Vector3.UP)
					_mesh.set_uv(Vector2(u/6.0, (j if top else j - 1)/8.0))
					_mesh.set_color(Color(phase, 0, 0))
					_mesh.add_vertex(row[u] if top else last[u])
		last = row


func _spray(angle: float, rise: float) -> void:
	for j in 24:
		var a := angle + _random.randf_range(-0.01, 0.40)
		var base := Vector3.BACK.rotated(Vector3.UP, a) * _random.randf_range(11.97, 13.04)
		base.y = rise * _random.randf_range(0.77, 1.14)
		var size := _random.randf_range(0.06, 0.28)
		_mesh.set_color(Color(_random.randf(), 0, 1))
		for k in 4:
			var left := Vector3.BACK.rotated(Vector3.UP, k*PI/2)
			var right := left.rotated(Vector3.UP, PI/2)
			for p: Vector3 in [left, right, Vector3.UP*1.3, right, left, Vector3.DOWN*1.3]:
				_mesh.set_normal(p.normalized())
				_mesh.set_uv(Vector2(p.length()*size, 1))
				_mesh.add_vertex(base + p*size)
