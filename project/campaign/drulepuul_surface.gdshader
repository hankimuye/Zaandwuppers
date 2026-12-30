shader_type spatial;
// UV2 carries finish and exposure on each piece. Local detail moves with the joint.
uniform float wet : hint_range(0.0, 1.0) = 0.0;
uniform float brace : hint_range(0.0, 1.0) = 0.0;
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
		vec3 sand = mix(vec3(0.49,0.285,0.125), vec3(1.0,0.797,0.45), smoothstep(0.23,0.82,tone));
		float pits = smoothstep(0.61, 0.74, 0.68*crust + 0.32*mix(0.5, grit, near));
		sand *= 1.0 - 0.24*pits + (grit - 0.5) * 0.32 * near;
		sand += vec3(0.38,0.35,0.31) * smoothstep(0.927,1.0,flecks);
		ALBEDO = sand * light * mix(1.0, 0.50, wet);
		ROUGHNESS = mix(0.93, 0.39, wet);
		NORMAL = normalize(NORMAL + near * 0.21 * vec3(grit-0.5, flecks-0.5, crust-0.5));
	} else if (UV2.x < 1.5) {
		float band = UV.x + 0.09 * UV.y * UV.y;
		float ridge = sin(band * 64.0 + 3.0 * grit * near) * 0.032;
		float lip = smoothstep(0.78, 0.94, band);
		vec3 blue = mix(vec3(0.095,0.078,0.089), vec3(0.32,0.32,0.368), dune(pos * 38.0));
		ALBEDO = mix(blue + ridge, vec3(0.69,0.51,0.33), lip) * light;
		METALLIC = 0.28;
		ROUGHNESS = 0.24 + 0.13 * grit;
	} else if (UV2.x < 2.5) {
		ALBEDO = vec3(0.082,0.043,0.024) * light;
		ROUGHNESS = 0.82;
	} else {
		ALBEDO = vec3(0.73, 0.39, 0.02);
		EMISSION = vec3(1.0, 0.54, 0.025) * light * (0.75 + 1.25 * brace);
		ROUGHNESS = 0.28;
	}
}
