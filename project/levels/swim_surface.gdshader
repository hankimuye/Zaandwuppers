shader_type spatial;
render_mode cull_disabled, unshaded, blend_mix, depth_draw_never;

varying vec2 world_xz;

void vertex() {
	world_xz = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
	vec2 p = world_xz;
	float t = TIME * 0.9;
	float a = sin(p.y * 6.4 + sin(p.x * 2.8 + t) + t * 1.4);
	float b = sin(p.x * 3.2 + p.y * 3.8 - t * 1.2 + 0.65 * a);
	float c = sin(dot(p, vec2(-2.2, 8.3)) + t + b * 1.2);
	float crest = smoothstep(1.7, 2.35, a + 0.68*b + c);
	float grazing = pow(1.0 - abs(dot(VIEW, NORMAL)), 3.0);
	vec3 water = mix(vec3(0.012, 0.32, 0.42), vec3(0.06, 0.71, 0.71), 0.5 + 0.25*b + 0.2*c);
	water = mix(water, vec3(0.29, 0.73, 1.0), grazing);
	ALBEDO = mix(water, vec3(0.82, 1.0, 0.98), crest * 0.86);
	ALPHA = 0.43 + 0.30*grazing + 0.22*crest;
}
