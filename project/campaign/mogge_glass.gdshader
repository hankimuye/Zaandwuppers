shader_type spatial;
render_mode cull_disabled;
// The mirrored facets of both eyes and the two wing membranes share one
// warning pulse. Keeping the membrane opaque avoids sorting through the reeds.
uniform float warning = 0.0;
uniform float wet = 0.0;
varying vec3 pos;

void vertex() {
	pos = VERTEX;
}

vec3 amber(vec2 uv, float facing) {
	// Nearest point of two interleaved rows of lenses.
	vec2 repeat_size = vec2(1.0,1.73205);
	vec2 a = mod(uv, repeat_size) - 0.5*repeat_size;
	vec2 b = mod(uv + 0.5*repeat_size, repeat_size) - 0.5*repeat_size;
	vec2 lens = dot(a,a) < dot(b,b) ? a : b;
	float aa = length(fwidth(uv));
	float detail = 1.0-smoothstep(0.35,1.12,aa);
	float r = max(abs(lens.x),dot(abs(lens),vec2(0.5,0.866)));
	float facet = smoothstep(0.34,0.49,r);
	float glint = 1.0-smoothstep(0.04,0.23,length(lens - vec2(0.13,0.19)));
	vec3 glass = mix(vec3(0.34,0.041,0.005),vec3(1.0,0.42,0.018),facing);
	glass = mix(glass,vec3(1.0,0.77,0.17),warning*0.89);
	glass *= 1.0 - detail*facet*0.55;
	return glass + vec3(1.0,0.86,0.37)*detail*glint*0.57;
}

float rib(float d) {
	return 1.0-smoothstep(0.008,0.017 + min(fwidth(d),0.081),abs(d));
}

vec3 membrane(vec2 p, float facing) {
	float t = p.x;
	float v = p.y;
	float shift = 0.5+0.5*cos(6.7*facing + 3.4*t - 2.8*v);
	vec3 silk = mix(vec3(0.115,0.39,0.59),vec3(0.26,0.79,0.75),shift);
	silk += vec3(0.35,0.29,0.28)*pow(1.0-facing,2.0);
	silk *= 0.52 + 0.5*smoothstep(0.0,0.74,t);
	float grain = sin(148.0*v + 5.1*sin(17.0*t+v*5.0));
	silk += 0.076*grain*(1.0-smoothstep(0.012,0.05,fwidth(v)));
	silk += vec3(0.11,0.13,0.095)*cos(34.0*t-6.0*v+7.0*facing);
	float costa = v - 0.82 - 0.09*t;
	float radius = v - 0.64 - 0.12*sin(t*3.14159);
	float media = v - 0.46 + 0.18*t;
	float fork = v - 0.32 + 0.38*t;
	float cubitus = media + 0.8*max(0.0,t-0.61);
	float radial_fork = radius - 0.53*max(0.0,t-0.55);
	float vein = max(rib(costa), max(rib(radius), max(rib(media),rib(fork))));
	vein = max(vein,max(rib(radial_fork),rib(cubitus)));
	float crossrib = min(abs(t-0.25-0.18*v),abs(t-0.68+0.08*v));
	crossrib = min(crossrib,abs(t-0.82-0.06*v));
	vein = max(vein,rib(crossrib)*step(radius,0.0)*step(0.0,media));
	float edge = min(1.0-v,min(v,3.8*(1.0-t)));
	vein = max(vein,1.0-smoothstep(0.03,0.072,edge));
	silk = mix(silk,vec3(0.027,0.098,0.12),0.91*vein);
	vec3 lip = mix(vec3(0.76,0.42,0.17),vec3(1.0,0.84,0.42),t);
	return mix(silk,lip,1.0-smoothstep(0.012,0.04,edge));
}

void fragment() {
	float facing = clamp(abs(dot(NORMAL,VIEW)),0.0,1.0);
	if (UV2.x > 2.5) {
		vec3 eye = amber((pos.xy - vec2(sign(pos.x)*pos.z*0.41,0.0))*42.0,facing);
		ALBEDO = eye;
		EMISSION = eye*(0.62+1.54*warning)*UV2.y;
		ROUGHNESS = 0.21;
	} else {
		vec3 wing = membrane(UV,facing);
		ALBEDO = wing*(1.0-0.40*wet);
		EMISSION = wing*(0.23+0.23*warning);
		METALLIC = 0.24;
		ROUGHNESS = 0.32-0.17*wet;
	}
}
