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

void fragment() {
	float near = 1.0 - smoothstep(0.003, 0.014, length(fwidth(pos)));
	float grit = hash(floor(pos * 212.0));
	float light = UV2.y;
	if (UV2.x < 0.5) {
		float broad = dune(pos * 12.0);
		float crust = dune(pos * 56.0);
		float flecks = mix(0.5, hash(floor(pos * 239.0)), near);
		float tone = broad * 0.41 + crust * 0.36 + flecks * 0.23;
		vec3 sand = mix(vec3(0.73,0.485,0.225), vec3(1.0,0.86,0.56), smoothstep(0.23,0.82,tone));
		float pits = smoothstep(0.61, 0.74, 0.68*crust + 0.32*mix(0.5, grit, near));
		sand *= 1.0 - 0.19*pits + (grit - 0.5) * 0.32 * near;
		sand += vec3(0.38,0.35,0.31) * smoothstep(0.927,1.0,flecks);
		// Warm reflected light keeps the face and limbs legible in shade.
		// Keep the wet state darker and leave armour and eyes independent.
		ALBEDO = sand * mix(0.28, 1.0, light) * mix(1.0, 0.58, wet);
		EMISSION = ALBEDO * vec3(0.46, 0.40, 0.32);
		ROUGHNESS = mix(0.93, 0.39, wet);
		NORMAL = normalize(NORMAL + near * 0.21 * vec3(grit-0.5, flecks-0.5, crust-0.5));
	} else if (UV2.x < 1.5 || UV2.x > 6.5) {
		float band = UV.x + 0.09 * UV.y * UV.y;
		float ridge = sin(band * 64.0 + 3.0 * grit * near) * 0.032;
		float lip = smoothstep(0.78, 0.94, band);
		if (UV2.x > 6.5) {
			// The exposed edge follows each long shell from the hinge to the tip.
			lip = max(lip, smoothstep(0.89, 1.0, abs(UV.y) + 0.064 * grit));
		}
		vec3 blue = mix(vec3(0.095,0.078,0.089), vec3(0.32,0.32,0.368), dune(pos * 38.0));
		if (UV2.x > 6.5) {
			blue += vec3(0.05,0.09,0.115);
			if (copper_crest) {
				blue = vec3(0.52,0.042,0.012) + blue * vec3(0.99,0.25,0.13);
			}
		}
		ALBEDO = mix(blue + ridge, vec3(0.69,0.51,0.33), lip) * light;
		METALLIC = 0.28;
		ROUGHNESS = 0.24 + 0.13 * grit;
	} else if (UV2.x < 2.5) {
		ALBEDO = vec3(0.082,0.043,0.024) * light;
		ROUGHNESS = 0.82;
	} else if (UV2.x < 3.5) {
		ALBEDO = vec3(0.73, 0.39, 0.02);
		EMISSION = vec3(1.0, 0.54, 0.025) * light * (0.75 + 1.25 * brace);
		ROUGHNESS = 0.28;
	} else if (UV2.x < 4.5) {
		// Three twisted strands with darker fibres at contact.
		float fibre = dune(pos * 154.0);
		ALBEDO = mix(vec3(0.27,0.137,0.05), vec3(0.94,0.7,0.36), fibre) * light * (1.0 - 0.32 * wet);
		ROUGHNESS = 0.89;
	} else if (UV2.x < 5.5) {
		float salt = smoothstep(0.38, 0.59, dune(pos * 19.0) + (grit - 0.5) * 0.22 * near);
		ALBEDO = mix(vec3(0.18,0.41,0.375), vec3(0.93,0.587,0.26), salt) * light;
		METALLIC = 0.52;
		ROUGHNESS = 0.41;
	} else {
		ALBEDO = mix(vec3(0.71,0.252,0.06), vec3(1.0,0.65,0.17), grit);
		EMISSION = vec3(0.5,0.126,0.01);
		ROUGHNESS = 0.85;
	}
}
