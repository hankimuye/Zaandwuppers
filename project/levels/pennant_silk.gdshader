shader_type spatial;
render_mode cull_disabled, specular_disabled;
// UV runs from the fixed seam to the tails and across the cloth.
// UV2.x selects the stitching, UV2.y gives the free end's travel in metres.
varying float fold;

void vertex() {
	float u = UV.x;
	float phase = 7.8 * u - 2.85 * TIME + 0.93 * UV.y + UV2.x;
	float ripple = sin(phase) + 0.28 * sin(phase * 1.92 - TIME);
	float weight = UV2.y * u * u;
	VERTEX += NORMAL * ripple * weight;
	VERTEX.y += weight * (0.19 * cos(phase * 1.4));
	fold = 0.90 + 0.10 * cos(phase) - 0.06 * cos(phase * 1.92 - TIME);
}

void fragment() {
	vec2 p = UV - vec2(0.39, 0.5);
	float edge = min(min(UV.y, 1.0 - UV.y), (1.0 - UV.x) * 1.6);
	float seam = abs(edge - 0.075) - 0.022;
	float mark = abs(p.x * 1.46) + abs(p.y) - 0.195;
	if (UV2.x > 1.5) {
		// Twelve rays around the sun, with a separate central medallion.
		p.x *= 1.92;
		float r = length(p);
		float ray = 0.5 + 0.5 * cos(12.0 * atan(p.y, p.x));
		mark = min(r - 0.139, max(0.174 - r, r - (0.196 + 0.154 * ray * ray)));
	} else if (UV2.x > 0.5) {
		// Tower standards hang behind solid brass reliefs.
		mark = abs(abs(p.x - 0.24) * 1.86 + abs(p.y) - 0.18) - 0.036;
	}
	float width = clamp(fwidth(UV.y), 0.004, 0.035);
	float gilded = 1.0 - smoothstep(-width, width, min(mark, seam));
	ALBEDO = mix(COLOR.rgb, vec3(1.0, 0.745, 0.249), gilded) * fold;
	EMISSION = vec3(0.075, 0.039, 0.003) * gilded;
	ROUGHNESS = 0.85;
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}
}
