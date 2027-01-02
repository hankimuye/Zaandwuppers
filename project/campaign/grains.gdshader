shader_type spatial;
render_mode specular_schlick_ggx;

uniform float wet : hint_range(0.0, 1.0) = 0.0;
varying vec3 local;

void vertex() {
	local = VERTEX;
}

void fragment() {
	vec3 grain = floor(local * 41.0);
	float noise = fract(sin(dot(grain, vec3(18.1, 31.3, 4.7))) * 1513.37);
	vec3 sand = mix(vec3(0.75, 0.48, 0.21), vec3(1.0, 0.84, 0.50), clamp(local.y + 0.55, 0.0, 1.0));
	float fleck = 0.86 + noise * 0.22 + step(0.95, noise) * 0.32;
	ALBEDO = sand * fleck * mix(1.0, 0.58, wet);
	EMISSION = ALBEDO * 0.28;
	ROUGHNESS = mix(0.96, 0.33, wet);
}
