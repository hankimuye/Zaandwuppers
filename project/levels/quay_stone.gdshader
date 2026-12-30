shader_type spatial;
render_mode specular_disabled;
// Worn limestone for the market. Grain and shallow mortar stay fixed to the stones.
uniform vec3 tint : source_color = vec3(0.61, 0.57, 0.50);
uniform vec2 court_half_extent = vec2(10.0, 14.0);
varying vec3 pos;
varying vec3 axis;

void vertex() {
	pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	axis = abs(MODEL_NORMAL_MATRIX * NORMAL);
}

float hash(vec2 p) {
	vec3 v = fract(p.xyx * vec3(0.1031, 0.1030, 0.0973));
	v += dot(v, v.yzx + 33.33);
	return fract((v.x + v.y) * v.z);
}

float noise_at(vec2 p) {
	vec2 base = floor(p);
	vec2 a = smoothstep(0.0, 1.0, fract(p));
	return mix(mix(hash(base), hash(base + vec2(1.0, 0.0)), a.x),
			mix(hash(base + vec2(0.0, 1.0)), hash(base + 1.0), a.x), a.y);
}

void fragment() {
	bool horizontal = axis.y > 0.5;
	vec2 plane = horizontal ? pos.xz : (axis.x > 0.5 ? pos.zy : pos.xy);
	vec2 uv = plane / (horizontal ? vec2(1.45, 0.81) : vec2(1.13, 0.48));
	float weather = noise_at(plane * 1.4);
	float pits = noise_at(plane * 21.0);
	uv += 0.018 * (pits - 0.5);
	uv.x += floor(uv.y) * 0.5;
	float bed = hash(floor(uv));
	vec2 edge = 0.5 - abs(fract(uv) - 0.5);
	float seam = min(edge.x, edge.y);
	float w = clamp(fwidth(seam), 0.002, 0.032);
	float mortar = smoothstep(0.008 - w, 0.015 + w, seam);
	float bevel = smoothstep(0.002, 0.041, seam);
	float fleck = hash(floor(plane * 116.0));
	float grain = mix(0.94, 1.04, fleck) * mix(0.88, 1.08, pits);
	vec3 stone = tint * mix(0.84, 1.08, bed) * mix(0.81, 1.10, weather);
	vec3 joint = mix(stone * 0.64, stone * (1.13 - 0.13 * bevel), mortar);
	float fade = horizontal ? min(court_half_extent.y - abs(pos.z), court_half_extent.x - abs(pos.x)) : pos.y;
	ALBEDO = joint * grain * mix(0.74, 1.0, smoothstep(0.0, 1.2, fade));
	ROUGHNESS = 0.94;
}
