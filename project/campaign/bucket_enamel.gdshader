shader_type spatial;
// Small chips collect at the rolled rims. Local space keeps the wear on the bucket.
uniform vec3 enamel : source_color;
varying vec3 local;

void vertex() {
	local = VERTEX;
}

float hash(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1137, 0.0973));
	p += dot(p, p.zyx + 31.31);
	return fract((p.x + p.y) * p.z);
}

void fragment() {
	float grain = hash(floor(local * 99.0));
	float tide = hash(floor(local * vec3(28.0, 14.0, 28.0)));
	float lip = smoothstep(0.095, 0.18, abs(local.y));
	float worn = smoothstep(1.28, 1.40, grain + 0.55 * lip + tide * 0.32);
	vec3 paint = enamel * (0.79 + 0.12 * grain + 0.22 * tide);
	ALBEDO = mix(paint, vec3(0.43, 0.24, 0.095), worn);
	METALLIC = 0.12 + 0.34 * worn;
	ROUGHNESS = 0.48 + 0.20 * tide;
}
