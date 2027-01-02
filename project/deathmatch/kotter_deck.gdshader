shader_type spatial;
render_mode specular_disabled;
varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = world.xz;
	float row = floor(p.y * 3.25);
	float seed = fract(sin(row*45.9) * 417.1);
	vec2 seam = abs(fract(vec2(p.x*0.25 + seed, p.y*3.25)) - 0.5);
	float plank = 1.0 - smoothstep(0.474, 0.499, max(seam.x, seam.y));
	float grain = sin(p.y*156.0 + sin(p.x*2.4) + seed*6.0);
	vec3 wood = mix(vec3(0.28,0.139,0.071), vec3(0.47,0.283,0.147),seed);
	ALBEDO = wood * (0.76 + 0.24 * plank + 0.035*grain);
}
