shader_type spatial;
// Hammered bell metal. The bright channels link the eyes, fists and body
// through the same simulation driven wind-up, discharge and cooling cycle.
uniform float heat = 0.0;
uniform float cooling = 0.0;
uniform float flash = 0.0;
uniform float wet = 0.0;
uniform float asleep = 0.0;
varying vec3 local;

void vertex() {
	local = VERTEX;
}

float noise_at(vec3 p) {
	p = fract(p * vec3(0.103, 0.131, 0.148));
	p += dot(p, p.zxy + 11.74);
	return fract((p.y + p.x) * p.z);
}

// Vary the oxide across a whole casting before adding small pits.
float oxide(vec3 p) {
	vec3 b = floor(p);
	vec3 t = smoothstep(0.0, 1.0, fract(p));
	vec3 u = vec3(1,0,0), v = vec3(0,1,0), w = vec3(0,0,1);
	float lo = mix(mix(noise_at(b),noise_at(b+u),t.x),
			mix(noise_at(b+v),noise_at(b+u+v),t.x),t.y);
	float hi = mix(mix(noise_at(b+w),noise_at(b+w+u),t.x),
			mix(noise_at(b+w+v),noise_at(b+w+u+v),t.x),t.y);
	return mix(lo,hi,t.z);
}

void fragment() {
	float detail = 1.0 - smoothstep(0.004, 0.021, length(fwidth(local)));
	float grit = mix(0.5, noise_at(floor(local * 198.0)), detail);
	float patina = smoothstep(0.26, 0.75, 0.65*oxide(local*13.0) + 0.35*grit);
	float id = UV2.x;
	float shade = UV2.y;
	vec3 bronze = mix(vec3(0.128,0.054,0.023),vec3(0.59,0.265,0.093),patina);
	vec3 gold = mix(vec3(0.59,0.253,0.055), vec3(1.0,0.752,0.32),patina);
	vec3 verdigris = mix(vec3(0.009,0.135,0.15),vec3(0.037,0.413,0.373),patina);
	vec3 paint = id > 5.5 ? gold : (id > 4.5 ? bronze : verdigris);
	vec3 glow = mix(vec3(1.0,0.38,0.012), vec3(1.0,0.125,0.014),heat);
	glow = mix(glow, vec3(0.055,0.955,1.0),cooling);
	if (id < 2.5) {
		paint = vec3(0.044,0.04,0.045);
	} else if (id < 3.5) {
		paint = mix(glow,bronze*0.52,asleep);
		EMISSION = glow * shade * (0.63 + 1.56*heat + 1.33*cooling) * (1.0-asleep);
	} else {
		EMISSION = 0.13*heat*vec3(1.0,0.171,0.005);
	}
	ALBEDO = paint * shade * (0.88 + 0.24*grit) * (1.0-0.18*wet);
	EMISSION += vec3(0.165,0.642,0.947) * flash;
	METALLIC = id < 3.5 ? 0.03 : 0.49;
	ROUGHNESS = 0.49 + 0.12*grit - wet*0.18;
}
