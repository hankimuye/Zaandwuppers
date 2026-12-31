shader_type spatial;
render_mode specular_disabled;
// Running stitches around the runner and a pair of inlaid star quilts.
varying vec2 p;
uniform vec3 indigo : source_color = vec3(0.27, 0.27, 0.47);
uniform vec3 lapis : source_color = vec3(0.11, 0.5, 0.54);
uniform vec3 linen : source_color = vec3(0.72, 0.58, 0.52);
uniform vec3 thread : source_color = vec3(1.0, 0.83, 0.52);

void vertex() {
	p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

float line(float d, float half_width, float aa) {
	return 1.0 - smoothstep(half_width - aa, half_width + aa, abs(d));
}

void fragment() {
	vec2 rel = vec2(p.x, abs(p.y + 3.5) - 9.5);
	float r = length(rel);
	float a = atan(rel.y + 0.0001, rel.x);
	float aa = clamp(length(fwidth(p)) * 0.48, 0.004, 0.08);
	vec2 tile = p / 1.5;
	vec2 offset = abs(fract(tile) - 0.5);
	float seam = 0.5 - max(offset.x, offset.y);
	vec3 cloth = linen * (0.78 + 0.09 * cos(dot(floor(tile), vec2(3.2, 2.8))));
	float edge = min(abs(p.x) - 2.5, r - 6.1);
	vec3 stripe = mix(indigo, lapis, 0.54 + 0.13 * cos(p.y * 1.8));
	float angle = mod(a + PI / 8.0, PI / 4.0) - PI / 8.0;
	float point = r * cos(angle);
	float star = point + 1.2 * r * abs(sin(angle));
	stripe = mix(stripe, mix(indigo, lapis, 0.36 + 0.14 * sin(a * 8.0)), 1.0 - smoothstep(5.2 - aa, 5.2 + aa, star));
	stripe = mix(stripe, linen, 0.44 * line(star - 5.2, 0.045, aa * 1.5));
	stripe = mix(stripe, indigo, 1.0 - smoothstep(2.6 - aa, 2.6 + aa, r));
	vec3 fabric = mix(stripe, cloth, smoothstep(-aa, aa, edge));
	fabric = mix(fabric, indigo, line(edge, 0.31, aa));
	fabric = mix(fabric, thread, line(abs(edge) - 0.295, 0.035, aa));
	float coord = (r - 6.1 < abs(p.x) - 2.5) ? a * (96.0 / TAU) : p.y * 2.6;
	float stitch = smoothstep(-0.5, 0.0, cos(coord * TAU));
	fabric = mix(fabric, thread, stitch * line(edge, 0.044, aa));
	fabric *= 0.70 + 0.30 * smoothstep(0.0, 0.045, seam);
	ALBEDO = fabric;
	ROUGHNESS = 0.95;
}
