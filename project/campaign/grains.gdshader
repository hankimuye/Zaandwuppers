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
	vec3 sand = mix(vec3(0.69, 0.302, 0.071), vec3(1.0, 0.662, 0.225), local.y + 0.55);
	float fleck = 0.86 + noise * 0.22 + step(0.95, noise) * 0.32;
	ALBEDO = sand * fleck * mix(1.0, 0.55, wet);
	ROUGHNESS = mix(0.96, 0.33, wet);
}
