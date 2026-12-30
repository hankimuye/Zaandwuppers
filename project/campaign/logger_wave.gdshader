shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;

// x is seconds after impact, negative while raising the forepaws.
// y is the rim radius. z is the warning progress or fraction travelled.
uniform vec3 phase;
uniform float limits[64];
varying float strength;
varying vec3 tint;
varying vec2 floor_pos;
varying float ridge;

float random_seed(float x) {
	return fract(sin(x * 138.72 + 9.83) * 15737.192);
}

float grit(vec2 p) {
	vec3 v = fract(p.xyx * vec3(0.1031, 0.11369, 0.13787));
	v += dot(v, v.yzx + 19.19);
	return fract((v.x + v.y) * v.z);
}

void vertex() {
	float sector = UV.x * 64.0;
	int a = int(floor(sector)) % 64;
	float left = limits[a];
	float right = limits[(a + 1) % 64];
	// On a hard step prefer the nearer surface across the entire sector.
	float limit = abs(left - right) > 0.6 ? min(left, right) : mix(left, right, fract(sector));
	bool warning = phase.x < 0.0;
	float t = phase.z;
	float fade = warning ? smoothstep(0.0, 0.13, t) : 1.0 - smoothstep(0.34, 0.68, phase.x);
	vec2 spoke = VERTEX.xz;
	ridge = VERTEX.y;
	float r = phase.y;
	float h = 0.04;
	if (ridge < 0.5) {
		float angle = UV.x * TAU;
		float rough = 0.5 + 0.28 * sin(angle * 31.0 - t * 9.0) + 0.22 * sin(angle * 57.0 + t * 15.0);
		float u = UV.y;
		// Darken the foot of the ridge. Sweep a pale crest up the leading edge.
		float edge = smoothstep(0.0, 0.71, u) * (1.0 - smoothstep(0.71, 0.98, u));
		r -= (1.0 - u) * (warning ? 0.32 : 0.91 + 0.19 * rough);
		r += 0.023 * (rough - 0.5);
		h += warning ? edge * (0.008 + 0.065 * t * t) : edge * (0.27 + 0.19 * rough) * fade;
		tint = mix(vec3(0.34, 0.11, 0.025), vec3(0.98, 0.49, 0.062), edge);
		tint = mix(tint, vec3(1.0, 0.93, 0.51), smoothstep(0.75, 1.0, edge) * (warning ? t * t : 0.97));
		float opacity = warning ? 0.50 + 0.39 * t : 0.98;
		strength = opacity * fade * smoothstep(0.0, 0.52, u) * (1.0 - smoothstep(0.89, 1.0, u));
		strength *= 1.0 - smoothstep(limit - 0.06, limit + 0.005, r);
		r = max(r, 0.0);
	} else {
		float seed = UV.y;
		float mass = random_seed(seed);
		float scatter = random_seed(seed + 519.0);
		float hop = random_seed(seed + 135.0);
		float size = 0.012 + 0.043 * mass * mass;
		if (ridge > 1.5) {
			// A burst of heavy clumps between the two paw prints.
			float p = clamp(phase.x / (0.33 + 0.32 * hop), 0.0, 1.0);
			r = 0.10 + p * (0.76 + 1.57 * scatter);
			h += 4.0 * p * (1.0 - p) * (0.50 + 0.85 * hop);
			size *= warning ? 0.0 : 1.52 * (1.0 - p * p);
		} else if (warning) {
			float p = fract(hop + t * (1.15 + scatter));
			r -= 0.08 + scatter * scatter * (0.34 + 1.3 * p);
			h += 4.0 * p * (1.0 - p) * (0.05 + 0.29 * t * t) * (0.25 + 0.75 * hop);
			size *= (0.42 + 0.43 * t) * sin(p * PI);
		} else {
			float p = clamp((phase.x - 0.18 * scatter) * (1.8 + mass), 0.0, 1.0);
			r -= 0.04 + scatter * (0.43 + 0.78 * p);
			h += 4.0 * p * (1.0 - p) * (0.19 + 0.59 * hop);
			size *= 1.35 * (1.0 - p * p);
		}
		size *= fade * (1.0 - smoothstep(limit - 0.11, limit - 0.04, r));
		tint = mix(vec3(0.58, 0.22, 0.015), vec3(1.0, 0.92, 0.54), scatter);
		strength = 1.0;
		// Tilt shards along their flight while keeping the broad side visible.
		float spin = hop * TAU + (warning ? t : phase.x) * (6.0 + 13.0 * mass);
		vec2 grain = vec2(UV2.x, UV2.y * (0.95 + 0.84 * hop));
		vec2 offset = mat2(vec2(cos(spin), sin(spin)), vec2(-sin(spin), cos(spin))) * grain;
		POSITION = PROJECTION_MATRIX * (MODELVIEW_MATRIX * vec4(spoke.x * r, h, spoke.y * r, 1.0)
			+ vec4(offset * size, 0.0, 0.0));
	}
	floor_pos = spoke * r;
	if (ridge < 0.5) {
		POSITION = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(floor_pos.x, h, floor_pos.y, 1.0);
	}
}

void fragment() {
	float sand = grit(floor(floor_pos * 87.0));
	float variation = ridge < 0.5 ? (sand - 0.5) * 0.39 : 0.0;
	ALBEDO = tint * (1.0 + variation);
	ALPHA = strength * (1.0 + variation);
}
