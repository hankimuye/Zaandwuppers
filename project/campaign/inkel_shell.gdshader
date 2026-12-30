shader_type spatial;
// Growth bands follow the scallop edge. The alert sweeps out from the hinge.
uniform float warning = 0.0;
uniform float splash = 0.0;

float band(float x, float center, float width, float feather) {
	return 1.0 - smoothstep(width, width + feather, abs(x-center));
}

void fragment() {
	float facing = clamp(dot(NORMAL,VIEW),0.0,1.0);
	float sheen = pow(1.0-facing,2.0);
	vec3 teal = vec3(0.018,0.42,0.358);
	vec3 copper = vec3(0.78,0.37,0.105);
	vec3 pearl = vec3(0.98,0.83,0.61);
	vec3 glow = vec3(1.0,0.35,0.009);
	if (UV2.x > 8.0) {
		float u = UV.x;
		float t = UV.y;
		float rib = 0.5 + 0.5*cos(u * UV2.x * 3.141593);
		float tide = t + 0.068*u*u + 0.009*sin(u*19.0);
		float ring = mix(tide,t,smoothstep(0.6,1.0,t));
		float marks = 0.5 + 0.5*cos(62.0*tide+sin(25.0*u));
		float lift = 0.5 + 0.5*cos(21.3*tide+7.0*facing+u);
		float soft = 0.5*fwidth(ring)+0.001;
		float grain = sin(301.0*ring + 1.24*sin(113.0*u));
		vec3 blue = vec3(0.012,0.031,0.117);
		vec3 color = mix(blue,teal,0.18 + 0.60*lift + 0.15*marks);
		color *= 0.55 + 0.82*pow(rib,0.72);
		color += vec3(0.12,0.10,0.29)*sheen;
		color = mix(color,pearl,0.83*smoothstep(0.62,0.96,t+0.134*rib));
		color = mix(color,blue,band(ring,0.841,0.047,soft));
		color = mix(color,copper,band(ring,0.788,0.008,soft)+band(ring,0.893,0.012,soft));
		color = mix(color,copper,band(ring,0.324,0.009,soft));
		color = mix(color,pearl,band(ring,0.844,0.017,soft)*smoothstep(0.77,0.97,rib));
		color = mix(color,blue,smoothstep(0.972,0.987,t));
		color = mix(color,mix(pearl,teal,0.42+0.28*lift),UV2.y*0.56);
		color *= 1.0+0.097*grain*(1.0-smoothstep(0.001,0.014,soft));
		float fire = warning*(0.78*pow(rib,3.0)+0.25*band(ring,0.84,0.086,soft));
		fire += 0.63*band(t,warning*1.6-0.18,0.035,0.082)*warning;
		float glint = splash * band(t,(1.0-splash)*0.84+0.24,0.038,0.09);
		EMISSION = glow*fire*1.85+vec3(0.21,0.87,1.0)*glint*2.7;
		ALBEDO = mix(color,glow,0.74*fire);
		METALLIC = 0.31;
		ROUGHNESS = 0.31 + 0.17*(1.0-rib);
	} else if (UV2.x < 2.0) {
		ALBEDO = mix(pearl,vec3(0.36,0.71,0.79),sheen);
		EMISSION = pearl*0.14 + glow*warning;
		ROUGHNESS = 0.16;
		METALLIC = 0.28;
	} else if (UV2.x < 4.0) {
		ALBEDO = teal;
		EMISSION = mix(teal,glow,warning)*(0.6+1.6*warning);
		ROUGHNESS = 0.23;
	} else {
		ALBEDO = copper*UV2.y;
		METALLIC = 0.64;
		ROUGHNESS = 0.33;
	}
}
