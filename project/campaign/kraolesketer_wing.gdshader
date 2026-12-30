shader_type spatial;
render_mode cull_disabled;
uniform float warning = 0.0;
uniform float wet = 0.0;

// UV follows the outline of each wing in metres, UV2 runs along its rays.
// The two sides share the same pigmentation through the thin membrane.
float lint(vec2 p) {
	vec3 v = fract(vec3(p.xyx) * vec3(0.1031, 0.11369, 0.13787));
	v += dot(v, v.yzx + 19.19);
	return fract((v.x + v.y) * v.z);
}

float line(float dist, float radius, float aa) {
	return 1.0 - smoothstep(radius - aa, radius + aa, abs(dist));
}

void fragment() {
	float hind = COLOR.r;
	vec2 p = UV;
	float r = UV2.x;
	float t = UV2.y;
	float aa = clamp(length(fwidth(p)), 0.001, 0.058);
	float scale = 1.0 - smoothstep(0.003, 0.026, aa);
	float dust = (lint(floor(p*187.0))-0.5) * scale;
	vec3 brass = mix(vec3(0.86,0.34,0.09), vec3(1.0,0.83,0.42), r);
	vec3 ink = vec3(0.025,0.031,0.086);
	float angle = atan(p.y, max(p.x, 0.001)) + 0.06*r*r;
	float stripes = sin(angle * 163.0 + dust * 2.3) * 0.048 * scale;
	float branches = t*14.0 + 0.16*sin(4.0*r + t*2.1);
	float vein = abs(fract(branches) - 0.5);
	float scallop = cos(branches*6.28318);
	vec3 silk = mix(vec3(0.03,0.06,0.16),vec3(0.065,0.58,0.58),smoothstep(0.10,0.79,r));
	silk = mix(silk,vec3(0.11,0.11,0.32),smoothstep(0.56,0.88,r + 0.055*scallop));
	silk *= 0.8 + 0.19*cos(15.0*r + 3.7*t) + stripes;
	silk = mix(silk,vec3(0.55,0.17,0.065),hind*(1.0-smoothstep(0.20,0.66,r)));
	float band = r - 0.792 + 0.023*scallop;
	silk = mix(silk,vec3(0.80,0.34,0.11),line(band,0.044,aa));
	silk = mix(silk,vec3(0.96,0.80,0.48),line(band + 0.055,0.008,aa));
	silk = mix(silk,ink,line(vein,0.053,aa*2.6));
	silk = mix(silk,brass*0.74,line(vein,0.014,aa*2.0));
	float spots = length(vec2(vein*0.15-0.075, r-0.91));
	silk = mix(silk,vec3(0.91,0.85,0.63),line(spots,0.025,aa));
	silk = mix(silk,brass,line(r-0.98,0.016,aa));

	// Crescent ocelli have an indigo centre with a cold sky-coloured glint.
	vec2 iris = mix(vec2(1.155,0.47),vec2(0.847,-0.49),hind);
	vec2 eye = p - iris;
	float size = mix(0.306,0.208,hind);
	float dist = length(eye);
	float crescent = line(dist-size*0.67,size*0.13,aa);
	crescent = max(crescent,line(length(eye+vec2(-0.065,0.029))-size*0.57,size*0.15,aa));
	crescent *= line(dist,size*0.81,aa);
	silk = mix(silk,ink,line(dist,size*1.17,aa));
	silk = mix(silk,brass,line(dist-size*1.06,0.013,aa));
	silk = mix(silk,vec3(0.86,0.26,0.04),line(dist-size*0.78,size*0.15,aa));
	silk = mix(silk,vec3(1.0,0.79,0.32),crescent);
	float glint = line(length(eye-size*vec2(0.09,0.23)),size*0.16,aa);
	silk = mix(silk,vec3(0.76,1.0,0.99),glint);
	float flare = max(crescent, line(dist,size*0.57,aa)*warning);
	ALBEDO = max(vec3(0.0),silk*(1.0 + dust*0.43)*(1.0 - wet*0.46));
	EMISSION = silk*0.22 + vec3(1.0,0.47,0.08)*flare*(0.23 + 1.4*warning);
	ROUGHNESS = 0.53 - wet*0.29;
	METALLIC = 0.19;
}
