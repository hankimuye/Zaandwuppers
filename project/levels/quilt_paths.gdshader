shader_type spatial;
render_mode specular_disabled;
// Rose and teal runners join the two switches. Below their crossing
// a separate indigo ribbon turns north to find the loom.
varying vec3 world_p;
uniform vec3 indigo : source_color = vec3(0.25, 0.21, 0.46);
uniform vec3 rose : source_color = vec3(0.64, 0.20, 0.32);
uniform vec3 teal : source_color = vec3(0.075, 0.48, 0.42);
uniform vec3 linen : source_color = vec3(0.70, 0.55, 0.51);
uniform vec3 thread : source_color = vec3(1.0, 0.82, 0.49);

void vertex() {
	world_p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float line(float d, float half_width, float aa) {
	return 1.0 - smoothstep(half_width - aa, half_width + aa, abs(d));
}

float band(vec2 p, vec2 center, vec2 span) {
	vec2 q = abs(p - center) - span;
	return length(max(q, vec2(0.0))) + min(0.0, max(q.x, q.y));
}

void fragment() {
	vec2 p = world_p.xz;
	float aa = clamp(length(fwidth(p)) * 0.42, 0.006, 0.11);
	float high = step(5.5, world_p.y);
	float wing = p.x < 0.0 ? -34.0 : 37.0;
	vec3 wool = mix(rose, teal, smoothstep(-11.0, 1.0, p.x));

	// The large embroidered stars mark the fork and the two switch courts.
	vec2 rel = abs(p - vec2(wing, 0.0));
	float radius = min(length(rel), length(p - vec2(0.0, 33.0)));
	float edge = min(radius - 6.0, band(p, vec2(1.5, 33.0), vec2(35.5, 0.0)) - 2.8);
	edge = min(edge, band(p, vec2(wing, 1.0), vec2(0, 32.0)) - 2.75);
	edge = min(edge, band(p, vec2(1.5, -31.0), vec2(35.5, 0.0)) - 2.3);
	if (high > 0.5 || p.x >= 0.0) {
		edge = min(edge, band(p, vec2(1.5, 0.0), vec2(35.5, 0.0)) - 2.7);
	}
	float path = band(p, vec2(0, 44), vec2(0, 11)) - 2.9;
	if (high < 0.5) {
		path = min(path, band(p, vec2(-9, 9), vec2(0, 24)) - 2.3);
		path = min(path, band(p, vec2(-4.5, -15), vec2(4.5, 0)) - 2.3);
	}
	path = min(path, band(p, vec2(0, -34), vec2(0, 19)) - 2.3);
	path = min(path, band(p, vec2(19, -53), vec2(19, 0)) - 2.3);
	path = min(path, band(p, vec2(38, -57), vec2(0, 4)) - 2.3);
	wool = mix(wool, indigo, smoothstep(-2.2, 2.2, edge - path));
	edge = min(edge, path);

	// Stars made of eight paired pieces, with a second smaller star inset.
	rel = radius < length(rel) ? abs(p - vec2(0.0, 33.0)) : rel;
	vec2 diag = vec2(rel.x + rel.y, abs(rel.x - rel.y)) * 0.707107;
	float star = min(max(rel.x, rel.y) + 1.6*min(rel.x, rel.y), diag.x + 1.6*diag.y);
	vec3 petals = mix(indigo, wool, rel.x > rel.y ? 0.90 : 0.66);
	petals = mix(petals, thread, 0.63 * line(star - 5.0, 0.07, aa));
	wool = mix(wool, petals, line(star, 5.07, aa));
	wool = mix(wool, thread, 0.58 * line(star - 2.9, 0.24, aa));

	vec2 tile = p / 2.0;
	vec2 offset = abs(fract(tile) - 0.5);
	float seam = 0.5 - max(offset.x, offset.y);
	float square = step(0.5, mod(dot(floor(tile), vec2(1)), 2.0));
	float fold = step(0.5, offset.x + offset.y);
	vec3 cloth = linen * (0.82 + 0.13*square - 0.07*fold);
	wool *= 0.89 + 0.08*square + 0.035*fold;
	vec3 fabric = mix(wool, cloth, smoothstep(-aa, aa, edge));
	fabric = mix(fabric, indigo * 0.62, line(edge, 0.30, aa));
	fabric = mix(fabric, thread, line(abs(edge) - 0.28, 0.035, aa));
	float stitch = smoothstep(-0.54, 0.06, cos((p.x + p.y) * TAU * 2.1));
	fabric = mix(fabric, thread, stitch * line(edge, 0.048, aa));
	fabric *= 0.76 + 0.24 * smoothstep(0.0, 0.04, seam);
	ALBEDO = fabric;
	ROUGHNESS = 0.96;
}
