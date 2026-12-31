shader_type spatial;
// Paint alpha separates the shell insets, water glass and metal in one batch.
uniform float tide = 0.0;
varying vec3 local;

void vertex() {
	local = VERTEX;
}

void fragment() {
	vec3 base = COLOR.rgb;
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float edge = pow(1.0 - facing, 2.0);
	if (COLOR.a < 0.2) {
		// Iridescent shell with a warm reflected crescent and cool sea light.
		float light = max(dot(NORMAL, normalize(vec3(-0.46,0.62,0.74))), 0.0);
		vec3 gem = mix(vec3(0.17,0.39,0.62), vec3(1.0,0.95,0.81), smoothstep(0.0,0.86,light));
		gem += 0.071 * cos(vec3(1.1,3.5,5.6) + 15.0 * facing + NORMAL.y * 1.4);
		gem += vec3(0.46,0.19,0.04) * smoothstep(0.32,0.92,-NORMAL.y);
		gem = mix(gem,vec3(0.63,1.0,0.96),smoothstep(0.22,0.76,edge));
		ALBEDO = gem * 0.24;
		EMISSION = gem * (0.77 + 0.14 * tide) + vec3(0.78 * smoothstep(0.951,0.965,light));
		ROUGHNESS = 0.24;
	} else {
		float gold = step(0.74, base.r) * step(0.47, base.g);
		float blue = 1.0 - step(0.86, COLOR.a);
		float ripple = sin(6.3*local.x + sin(3.1*local.y - local.z)) * cos(4.6*local.y + sin(local.x+local.z));
		float wash = 1.0 - smoothstep(0.0,3.0,abs(54.0*tide-7.0-local.y));
		ALBEDO = base * (0.94 + 0.048*ripple + 0.38*edge);
		EMISSION = base * (0.08 + 0.14*gold + 0.57*wash + (0.1 + 1.0*tide)*blue);
		METALLIC = 0.16 + 0.3*gold;
		ROUGHNESS = 0.54 - 0.22*gold;
	}
}
