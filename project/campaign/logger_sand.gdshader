shader_type spatial;
// Finish and local occlusion use the same UV2 channels as the other sand guards.
uniform float wet : hint_range(0.0, 1.0) = 0.0;
uniform float charge : hint_range(0.0, 1.0) = 0.0;
uniform float exposed : hint_range(0.0, 1.0) = 0.0;
uniform float flash : hint_range(0.0, 1.0) = 0.0;
varying vec3 pos;

void vertex() {
	pos = VERTEX;
}

float grain(vec3 p) {
	p = fract(p * vec3(0.1031, 0.11369, 0.13787));
	p += dot(p, p.yzx + 19.19);
	return fract((p.x + p.y) * p.z);
}

float sand(vec3 p) {
	vec3 b = floor(p);
	vec3 f = smoothstep(0.0, 1.0, fract(p));
	vec3 x = vec3(1, 0, 0);
	vec3 y = vec3(0, 1, 0);
	vec3 z = vec3(0, 0, 1);
	float low = mix(mix(grain(b), grain(b+x), f.x), mix(grain(b+y), grain(b+y+x), f.x), f.y);
	float high = mix(mix(grain(b+z), grain(b+z+x), f.x), mix(grain(b+z+y), grain(b+1.0), f.x), f.y);
	return mix(low, high, f.z);
}

void fragment() {
	float id = UV2.x;
	float light = UV2.y;
	float detail = 1.0 - smoothstep(0.003, 0.022, length(fwidth(pos)));
	float grit = mix(0.50, grain(floor(pos * 188.0)), detail);
	float coarse = sand(pos * 8.0);
	float crust = sand(pos * 39.0);
	float pits = smoothstep(0.66, 0.85, crust + 0.21 * (grit - 0.5));
	float speck = 0.15 * (grit - 0.5) - 0.42 * pits;
	vec3 cyan = vec3(0.015, 0.84, 0.98);
	if (id < 0.5) {
		float dune = smoothstep(0.16, 0.82, 0.44*coarse + 0.34*crust + 0.22*grit);
		vec3 ochre = mix(vec3(0.73, 0.46, 0.18), vec3(1.0, 0.83, 0.48), dune);
		ochre *= vec3(1.0, 0.80 + 0.20*light, 0.66 + 0.34*light);
		ochre += vec3(0.33, 0.32, 0.30) * smoothstep(0.924, 0.99, grit);
		ALBEDO = ochre * (1.0 + speck) * mix(0.18, 1.0, light) * mix(1.0, 0.55, wet);
		EMISSION = ALBEDO * 0.3;
		ROUGHNESS = mix(0.93, 0.48, wet);
		NORMAL = normalize(NORMAL + 0.25 * detail * vec3(grit-0.5, crust-0.5, coarse-0.5));
	} else if (id < 2.5) {
		ALBEDO = vec3(0.073, 0.025, 0.009) * light;
		ROUGHNESS = 0.87;
	} else if (id < 3.5) {
		vec3 fire = mix(vec3(1.0, 0.32, 0.006), vec3(1.0, 0.105, 0.001), charge);
		ALBEDO = mix(fire, cyan, exposed);
		EMISSION = ALBEDO * light * (1.15 + 1.7 * charge + 1.5 * exposed);
		ROUGHNESS = 0.26;
	} else {
		// Chalky, fluted horn. Faint reflected colour picks out the ridges.
		vec3 ivory = mix(vec3(0.60, 0.33, 0.12), vec3(1.0, 0.93, 0.76), smoothstep(0.12, 0.62, coarse));
		ALBEDO = ivory * light * (1.0 + 0.47 * speck) * (1.0 - 0.21 * wet);
		EMISSION = ALBEDO * vec3(0.29, 0.24, 0.19) + light * (vec3(0.32, 0.075, 0.004) * charge + cyan * 0.42 * exposed);
		ROUGHNESS = 0.64;
	}
	EMISSION += vec3(0.10, 0.51, 0.84) * flash;
}
