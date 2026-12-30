shader_type spatial;
render_mode specular_disabled;
uniform float half_width = 5.7;
varying vec2 bed;

void vertex() {
	bed = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

float fleck(vec2 p) {
	vec3 v = fract(p.xyx * vec3(0.1031, 0.1030, 0.0973));
	v += dot(v, v.yzx + 33.33);
	return fract((v.x + v.y) * v.z);
}

void fragment() {
	float wash = sin(1.8 * bed.y + 0.8 * sin(2.4 * bed.x)) + 0.5 * sin(4.7 * bed.x + bed.y);
	float ripple = sin(19.0 * bed.y + 4.6 * bed.x + 1.5 * wash);
	float grains = fleck(floor(bed * 97.0)) - 0.5;
	grains *= 1.0 - smoothstep(0.005, 0.035, length(fwidth(bed)));
	float edge = smoothstep(half_width - 2.1, half_width, abs(bed.x) + 0.12 * wash);
	vec3 sand = mix(vec3(0.78, 0.62, 0.395), vec3(0.62, 0.41, 0.28), edge);
	sand *= 0.98 + 0.034 * wash + 0.024 * ripple + 0.18 * grains;
	ALBEDO = OUTPUT_IS_SRGB ? sand : pow(sand, vec3(2.2));
}
