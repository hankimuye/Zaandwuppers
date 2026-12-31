shader_type spatial;
// Aged brass and turquoise enamel. Pale glass changes from warm ivory
// to cool foam when the player starts the wheel.
uniform float charge = 0.0;
varying vec3 local;

void vertex() {
	local = VERTEX;
}

void fragment() {
	vec3 base = COLOR.rgb;
	float glass = step(0.9, base.g) * step(0.8, base.b);
	float brass = step(0.74, base.r) * (1.0 - glass);
	float gleam = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0);
	vec3 p = local * 1.78;
	float tide = sin(p.z + 1.32 * sin(p.x)) * sin(p.y + 0.83 * cos(p.z + p.x));
	float stain = tide + 0.59 * sin(7.7 * p.x + 2.3 * p.y) * cos(p.z + 9.4 * p.y);
	base = mix(base, mix(vec3(1.0, 0.81, 0.34), vec3(0.15, 1.0, 0.90), charge), glass);
	ALBEDO = base * (0.95 + 0.075 * stain + 0.39 * gleam);
	EMISSION = base * (0.045 + 0.14 * brass + glass * (0.3 + 0.62*charge));
	ROUGHNESS = 0.73 - 0.3 * brass + 0.045 * stain;
	METALLIC = 0.21 + 0.17 * brass;
}
