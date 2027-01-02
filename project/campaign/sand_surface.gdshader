shader_type spatial;
// UV2 carries finish and exposure on each piece. Local detail moves with the joint.
uniform float wet : hint_range(0.0, 1.0) = 0.0;
uniform float brace : hint_range(0.0, 1.0) = 0.0;
uniform bool copper_crest = false;
varying vec3 pos;

void vertex() {
	pos = VERTEX;
}

// Sample a volume so a curved jaw or brow never stretches a grain into a stripe.
float hash(vec3 v) {
	vec3 a = fract(v * vec3(0.1031, 0.11369, 0.13787));
	a += dot(a, a.yzx + 19.19);
	return fract((a.x + a.y) * a.z);
}

float dune(vec3 p) {
	vec3 b = floor(p);
	vec3 f = smoothstep(0.0, 1.0, fract(p));
	vec3 x = vec3(1, 0, 0);
	vec3 y = vec3(0, 1, 0);
	vec3 z = vec3(0, 0, 1);
	float low = mix(mix(hash(b), hash(b+x), f.x), mix(hash(b+y), hash(b+y+x), f.x), f.y);
	float high = mix(mix(hash(b+z), hash(b+z+x), f.x), mix(hash(b+z+y), hash(b+1.0), f.x), f.y);
	return mix(low, high, f.z);
}

// The iris runs from the inner to the outer corner. Filter the slit away at
// gameplay distance, leaving the amber signal readable through the wind-up.
vec3 iris(vec2 uv) {
	float x = (uv.x - 0.47) * 2.0;
	float y = uv.y;
	float blur = max(fwidth(x), 0.015);
	float detail = 1.0 - smoothstep(0.13, 0.45, blur);
	float radial = length(vec2(x * 1.18, y * 0.77));
	vec3 glow = mix(vec3(1.0,0.65,0.115), vec3(0.73,0.247,0.024), smoothstep(0.08,0.94,radial));
	float slit = 1.0 - smoothstep(0.105, 0.105 + blur, abs(x) + 0.17*y*y);
	glow = mix(glow, vec3(0.035,0.015,0.007), slit * detail);
	float glint = length(vec2(x-0.09, (y-0.31)*0.44));
	glow += vec3(1.0,0.98,0.76) * detail * (1.0-smoothstep(0.034,0.091 + 0.2*blur,glint));
	return glow;
}

void fragment() {
	float detail = 1.0 - smoothstep(0.002, 0.014, length(fwidth(pos)));
	float grit = mix(0.5, hash(floor(pos * 293.0)), detail);
	float light = UV2.y;
	float rim = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float edge = rim * rim;
	if (UV2.x < 0.5) {
		// Subtle packed layers, shallow erosion pits and occasional quartz.
		// Keep the grain quieter than the relief of the face and limbs.
		float broad = dune(pos * 7.0);
		float crust = dune(pos * 42.0);
		float fold = pos.y * 112.0 + pos.x * 22.0 + 5.0 * broad + crust * 1.8;
		float layer = sin(fold) * (1.0 - smoothstep(0.45, 2.0, fwidth(fold)));
		float tone = smoothstep(0.16, 0.88, 0.70 * broad + 0.30 * crust);
		float pits = smoothstep(0.73, 0.94, crust + 0.18 * (grit - 0.5));
		vec3 sand = mix(vec3(0.768,0.535,0.281), vec3(0.984,0.817,0.53), tone);
		sand *= 1.0 + 0.204*(grit - 0.5) + 0.018*layer - 0.17*pits;
		sand += vec3(0.31,0.29,0.254) * smoothstep(0.963, 1.0, grit);
		// Warm contact shadows retain the pale, dry colour in ambient light.
		sand *= vec3(1.0, 0.86 + 0.14*light, 0.73 + 0.27*light);
		ALBEDO = sand * mix(0.16, 1.0, light) * mix(1.0, 0.57, wet);
		EMISSION = ALBEDO * (vec3(0.42, 0.373, 0.303) + edge*vec3(0.045,0.062,0.080));
		ROUGHNESS = mix(0.93, 0.41, wet);
		NORMAL = normalize(NORMAL + vec3(grit-0.5, crust-0.5, broad-0.5)*0.105*detail);
	} else if (UV2.x > 7.5) {
		ALBEDO = iris(UV);
		EMISSION = ALBEDO * light * (0.77 + 1.25 * brace);
		ROUGHNESS = 0.18;
	} else if (UV2.x < 1.5 || UV2.x > 6.5) {
		// Curved growth bands and an ivory lip on each mussel valve.
		float pattern = dune(pos * 26.0);
		float band = UV.x + 0.102*UV.y*UV.y + 0.015*pattern;
		float phase = band*92.0 + 1.4*sin(19.0*band);
		float lines = 1.0 - smoothstep(0.5, 2.2, fwidth(phase));
		float ridge = (0.5 + 0.5*cos(phase)) * lines;
		float lip = smoothstep(0.886, 0.976, band);
		vec3 shell = mix(vec3(0.057,0.068,0.113), vec3(0.142,0.211,0.28), pattern);
		if (UV2.x > 6.5) {
			lip = max(lip, smoothstep(0.932, 0.996, abs(UV.y) + 0.014*grit));
			shell += vec3(0.022,0.032,0.056);
			if (copper_crest) {
				shell = vec3(0.50,0.057,0.019) + shell*vec3(0.95,0.39,0.18);
			}
		}
		shell += vec3(0.062,0.135,0.141)*edge + vec3(0.055,0.063,0.066)*ridge*ridge;
		ALBEDO = mix(shell,vec3(0.735,0.602,0.407),lip) * light;
		EMISSION = ALBEDO * (0.18 + 0.26*edge);
		METALLIC = 0.29;
		ROUGHNESS = 0.34 + 0.065 * grit - 0.09*ridge;
	} else if (UV2.x < 2.5) {
		ALBEDO = vec3(0.097,0.043,0.019) * light;
		EMISSION = ALBEDO * 0.22;
		ROUGHNESS = 0.81;
	} else if (UV2.x < 3.5) {
		// Amber vents, antennae and warning lights have no pupil.
		ALBEDO = vec3(0.73, 0.39, 0.02);
		EMISSION = vec3(1.0, 0.54, 0.025) * light * (0.75 + 1.25 * brace);
		ROUGHNESS = 0.28;
	} else if (UV2.x < 4.5) {
		float fibre = mix(0.5, dune(pos * 139.0), detail);
		ALBEDO = mix(vec3(0.455,0.29,0.147), vec3(0.915,0.697,0.401), fibre) * light * (1.0 - 0.32 * wet);
		EMISSION = ALBEDO * 0.16;
		ROUGHNESS = 0.86;
	} else if (UV2.x < 5.5) {
		// Tarnish settles in recesses. Keep exposed fittings burnished.
		float stain = dune(pos * 25.0) + (grit - 0.5) * 0.14;
		float copper = smoothstep(0.18, 0.62, stain + 0.46*(light-0.84));
		ALBEDO = mix(vec3(0.112,0.385,0.352), vec3(0.91,0.554,0.233), copper) * light;
		EMISSION = ALBEDO * (0.15 + 0.13*edge);
		METALLIC = 0.24 + 0.44*copper;
		ROUGHNESS = mix(0.64, 0.29, copper);
	} else {
		ALBEDO = mix(vec3(0.71,0.252,0.06), vec3(1.0,0.65,0.17), grit);
		EMISSION = vec3(0.5,0.126,0.01);
		ROUGHNESS = 0.85;
	}
}
