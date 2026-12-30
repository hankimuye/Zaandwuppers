shader_type spatial;
// A ripple spreads in both directions from the first clapper strike.
// The chamber retains the turquoise reflection after the peal fades.
uniform float peal = 0.0;
varying vec3 surface;

void vertex() {
	surface = VERTEX;
}

float fleck(vec3 v) {
	v = fract(v * vec3(0.1031, 0.11369, 0.13787));
	v += dot(v, v.yzx + 19.19);
	return fract((v.x + v.y) * v.z);
}

float stripe(float d, float width, float feather) {
	return 1.0 - smoothstep(width, width + feather, abs(d));
}

void fragment() {
	float u = UV.x * TAU;
	float h = UV.y;
	float id = UV2.x;
	float near = 1.0 - smoothstep(0.010, 0.10, length(fwidth(surface)));
	float grain = (fleck(floor(surface*53.0)) - 0.5) * near;
	float wear = sin(17.0*u + h) * sin(39.0*u - h*1.1 + 1.22*sin(14.0*u + h*0.52));
	wear += grain*0.66 + 0.36*sin(7.0*u + 0.34*h);
	float gleam = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0);
	vec3 gold = vec3(1.0, 0.59, 0.087);
	vec3 bronze = vec3(0.48, 0.168, 0.047);
	vec3 sea = vec3(0.013, 0.44, 0.43);
	vec3 shadow = vec3(0.009, 0.031, 0.047);
	vec3 colour;
	float gilding = 0.0;
	float light = 0.0;
	if (id < 0.5) {
		colour = mix(vec3(0.009, 0.113, 0.123), sea, 0.36 + 0.21*wear);
		colour = mix(colour, bronze, 0.65*smoothstep(0.92, 1.56, wear));
		// Two strands of gold inlay follow the tide above the sound bow.
		float wave = h - 15.92 - 0.21*sin(u*16.0);
		float edge = fwidth(wave) + 0.01;
		gilding = stripe(wave, 0.044, edge) + stripe(wave - 0.24, 0.018, edge);
		colour = mix(colour, gold, clamp(gilding, 0.0, 1.0));
	} else if (id < 3.5) {
		colour = id < 1.5 ? gold : (id < 2.5 ? bronze : shadow);
		gilding = id < 1.5 ? 1.0 : 0.0;
	} else if (id < 4.5) {
		float rib = abs(sin(12.0*u));
		float edge = fwidth(rib) + 0.001;
		gilding = stripe(rib - 0.16, 0.032, edge);
		float gild = stripe(h - 17.99 - 0.60*rib, 0.08, fwidth(h));
		gilding = max(gild, gilding);
		colour = mix(shadow, sea, 0.17 + 0.56 * rib * rib);
		colour = mix(colour, bronze, 1.0 - smoothstep(0.10, 0.17, rib));
		colour = mix(colour, gold, gilding);
		light = 0.31 + 0.17 * gilding;
	} else {
		colour = mix(gold, vec3(0.10, 0.99, 0.97), smoothstep(0.50, 0.90, peal));
		light = 1.20;
	}
	float pulse = stripe(abs(h - 20.5) - 19.0*(peal - 0.50), 0.31, 1.62) * smoothstep(0.48, 0.55, peal);
	colour *= 0.96 + 0.11*wear + 0.11*grain;
	ALBEDO = colour * (1.0 + 0.39*gleam);
	EMISSION = colour * (0.12 + light + 0.19*gilding) + pulse * vec3(0.29, 1.0, 0.90);
	METALLIC = 0.29 + 0.19*gilding;
	ROUGHNESS = 0.49 - 0.19*gilding + 0.11*grain;
}
