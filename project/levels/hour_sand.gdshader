shader_type spatial;
render_mode specular_disabled;
varying vec3 point;

void vertex() {
	point = VERTEX;
}

float grit(vec3 p) {
	vec3 grain = fract(floor(p) * vec3(0.183, 0.457, 0.812));
	return fract(dot(grain, grain.zxy + 21.31));
}

void fragment() {
	float stream = smoothstep(6.47, 6.84, point.y) * (1.0 - smoothstep(12.91, 13.55, point.y));
	float ridge = 0.5 + 0.5 * sin(7.0 * point.y + 1.3 * cos(point.x * 2.0) + point.z);
	float dune = 0.17 + 0.27 * grit(point * 23.0) + 0.09 * ridge;
	vec3 falling = point + vec3(0.0, TIME * 5.2, 0.0);
	float shade = mix(dune, grit(falling * vec3(16.0, 5.0, 16.0)), stream);
	ALBEDO = mix(vec3(0.97, 0.30, 0.025), vec3(1.0, 0.91, 0.37), shade);
	EMISSION = vec3(0.27, 0.089, 0.008) * (0.69 + stream);
	ROUGHNESS = 1.0;
}
