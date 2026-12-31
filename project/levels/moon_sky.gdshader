shader_type sky;
// Stars on a stereographic projection. No seam as the player turns.
float hash(vec2 p) {
	vec3 v = fract(p.xyx * vec3(0.1031, 0.1030, 0.0973));
	v += dot(v, v.yzx + 33.33);
	return fract((v.x + v.y) * v.z);
}

void sky() {
	float h = max(EYEDIR.y, 0.0);
	vec3 sky = mix(vec3(0.51, 0.33, 0.58), vec3(0.115, 0.165, 0.39), smoothstep(-0.02, 0.37, h));
	sky = mix(sky, vec3(0.034, 0.035, 0.145), smoothstep(0.32, 0.92, h));
	vec2 uv = EYEDIR.xz / (1.0 + h) * 32.0;
	vec2 cell = floor(uv);
	float v = hash(cell);
	vec2 st = abs(fract(uv) - 0.23 - vec2(v, hash(cell + 23.6)) * 0.54);
	float r = length(st);
	float star = 1.0 - smoothstep(0.004, 0.027 + v * v * 0.055, r);
	if (v > 0.94) {
		star += (1.0 - smoothstep(0.0, 0.24, r)) * (0.32 + 0.69 * exp(-50.0 * min(st.x, st.y)));
	}
	COLOR = sky + smoothstep(0.03, 0.23, h) * star * mix(vec3(0.47, 0.77, 1.0), vec3(1.0, 0.87, 0.68), v);
}
