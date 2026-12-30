shader_type spatial;
// Local coordinates keep chips, scratches and mineral stains attached to the metal.
// The mesh supplies ambient exposure and rubbed-edge wear in the two UV channels.
uniform vec3 enamel : source_color = vec3(0.224, 0.522, 0.478);
varying vec3 local;

void vertex() {
	local = VERTEX;
}

float hash(vec2 p) {
	vec3 q = fract(p.xyx * vec3(0.1031, 0.1137, 0.0973));
	q += dot(q, q.yzx + 31.31);
	return fract((q.x + q.y) * q.z);
}

float tarnish(vec2 p) {
	vec2 b = floor(p);
	vec2 t = smoothstep(0.0, 1.0, fract(p));
	return mix(mix(hash(b), hash(b + vec2(1, 0)), t.x),
			mix(hash(b + vec2(0, 1)), hash(b + 1.0), t.x), t.y);
}

void fragment() {
	vec2 a = local.xy + local.z * vec2(0.73, -0.38);
	vec2 b = local.zy + local.x * vec2(0.28, 0.85);
	float salt = tarnish(a * 11.0) * 0.48 + tarnish(b * 26.0) * 0.29
			+ tarnish(a * 64.0) * 0.15 + tarnish(b * 124.0) * 0.08;
	// Let subpixel grit fade at distance to avoid sparkling in motion.
	float sharp = 1.0 - smoothstep(0.002, 0.012, length(fwidth(local)));
	float fleck = mix(0.5, hash(floor((a + b * 0.61) * 247.0)), sharp);
	float wear = UV.y * 0.29 + (fleck - 0.5) * 0.14;
	float scratch = tarnish(vec2(a.x * 420.0, a.y * 17.0) + salt * 2.0);
	float bare = smoothstep(0.57, 0.67, salt + wear + sharp * 0.22 * smoothstep(0.78, 0.97, scratch));
	float polish = smoothstep(0.64, 0.98, UV.y + 0.41 * (fleck - 0.5));
	vec3 oxide = mix(enamel, vec3(0.48, 0.39, 0.32), 0.42) * (0.61 + 0.65 * salt + 0.15 * fleck)
			+ vec3(0.16, 0.18, 0.17) * smoothstep(0.50, 0.65, salt);
	vec3 copper = mix(vec3(0.34, 0.16, 0.078), vec3(0.97, 0.75, 0.46),
			clamp(polish + 0.48 * fleck, 0.0, 1.0));
	ALBEDO = mix(oxide, copper, bare) * UV.x;
	METALLIC = 0.13 + bare * 0.31;
	ROUGHNESS = mix(0.68, 0.33, bare) - 0.10 * polish;
}
