shader_type spatial;
// Fine stipple on the calcified surface fades to warm pigment at distance.
varying vec3 local;

void vertex() {
	local = VERTEX;
}

float fleck(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

void fragment() {
	vec3 base = COLOR.rgb;
	float detail = 1.0 - smoothstep(0.012, 0.075, length(fwidth(local)));
	vec3 cells = local * 9.0;
	float stipple = fleck(floor(cells * 7.0));
	float mottling = sin(cells.y * 1.8 + sin(cells.x + cells.z)) * cos(cells.z * 1.4 - cells.x);
	float pore = 1.0 - smoothstep(0.12, 0.3, length(fract(cells) - 0.5));
	base *= 0.98 + 0.085 * mottling + (0.28 * (stipple - 0.5) - 0.37 * pore) * detail;
	ALBEDO = base;
	EMISSION = base * 0.065;
	ROUGHNESS = 0.93;
}
