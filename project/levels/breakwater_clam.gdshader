shader_type spatial;
// Use the same coordinates on both faces so the growth rings wrap the rim.
uniform float opened = 0.0;
uniform float glint = 0.0;

float band(float x, float center, float width, float feather) {
	return 1.0 - smoothstep(width, width + feather, abs(x - center));
}

void fragment() {
	vec3 coral = vec3(0.92, 0.24, 0.14);
	vec3 cream = vec3(1.0, 0.86, 0.62);
	vec3 gold = vec3(1.0, 0.59, 0.13);
	vec3 teal = vec3(0.01, 0.47, 0.44);
	vec3 indigo = vec3(0.033, 0.107, 0.203);
	float view = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float edge = pow(1.0 - view, 1.7);
	float u = UV.x;
	float t = UV.y;
	float m = 0.5 + 0.5 * cos(13.0 * view + glint * opened + 2.0 * NORMAL.y);
	if (UV2.x > 8.0) {
		float rib = 0.5 + 0.5 * cos(u * UV2.x * 3.141593);
		float ring = t + 0.057 * u * u + 0.006 * cos(26.0 * u);
		float detail = 1.0 - smoothstep(0.003, 0.018, fwidth(ring));
		float grain = sin(452.0 * ring + 1.3 * cos(76.0 * u));
		float pigment = 0.5 + 0.5 * sin(ring * 44.0 + rib + u * 3.0);
		float glow = band(t, opened * 1.5 - 0.2, 0.04, 0.16);
		float rim = mix(ring, t, smoothstep(0.58, 0.93, t));
		float feather = fwidth(t) + 0.001;
		vec3 nacre = mix(vec3(0.19, 0.75, 0.73), vec3(0.91, 0.66, 0.75), m);
		nacre = mix(nacre, cream, 0.2 + 0.58 * rib);
		vec3 face = mix(nacre, coral, smoothstep(0.53, 0.83, ring - 0.12 * rib));
		face = mix(face, mix(indigo, teal, 0.15 + 0.33 * pigment + rib * 0.44), UV2.y);
		face *= 0.72 + 0.24 * rib + 0.07 * pigment + 0.09 * grain * detail;
		face = mix(face, indigo, band(rim, 0.87, 0.053, feather));
		face = mix(face, gold, band(rim, 0.81, 0.011, feather) + band(rim, 0.93, 0.010, feather));
		face = mix(face, teal, band(rim, 0.87, 0.032, feather));
		face = mix(face, cream, band(rim, 0.87, 0.028, feather) * smoothstep(0.58, 0.94, rib));
		face = mix(face, gold, smoothstep(0.966, 0.99, t));
		face = mix(face, indigo, 1.0 - smoothstep(0.08, 0.19, t));
		ALBEDO = face + edge * vec3(0.08, 0.12, 0.17);
		EMISSION = face * 0.10 + teal * 1.6 * (glow + 0.24 * opened) * rib;
		ROUGHNESS = 0.28 + 0.28 * (1.0 - rib);
		METALLIC = 0.16;
	} else if (UV2.x > 1.0) {
		float tile = abs(fract(40.0 * u) - 0.5) * 2.0 + abs(t - 1.08) * 2.65;
		float line = band(tile, 0.86, 0.065, fwidth(tile));
		vec3 foot = mix(indigo, teal, 1.0 - smoothstep(0.0, 0.75, tile));
		float trim = band(t, 0.48, 0.11, 0.015) + band(t, 1.68, 0.09, 0.03);
		ALBEDO = mix(foot, gold, max(line, trim));
		ROUGHNESS = 0.39;
		METALLIC = 0.34;
	} else {
		// A bright crescent traced on the pearl by the moving sea light.
		float tide = dot(NORMAL, normalize(vec3(0.65, 0.7, 0.85)));
		float flash = pow(max(tide, 0.0), 24.0);
		vec3 lustre = mix(vec3(0.35, 0.90, 0.89), vec3(1.0, 0.68, 0.85), m);
		vec3 gem = mix(cream, lustre, 0.2 + 0.67 * edge);
		ALBEDO = gem;
		EMISSION = gem * (0.18 + 0.39 * opened) + vec3(flash + 0.28 * edge * m);
		ROUGHNESS = 0.17;
		METALLIC = 0.18;
	}
}
