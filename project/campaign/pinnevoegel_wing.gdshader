shader_type spatial;
render_mode cull_disabled;
uniform float fan = 0.0;
uniform float aim = 0.0;
uniform float wet = 0.0;

// UV is in metres from the hinge. UV2 goes edge to edge, then root to tip.
float ink(float d, float width, float aa) {
	return 1.0 - smoothstep(width-aa, width+aa, abs(d));
}

float grain(vec2 tile) {
	vec3 d = fract(tile.xyx*vec3(0.1031,0.1137,0.1169));
	d += dot(d,d.yzx+16.7);
	return fract((d.x+d.y)*d.z)-0.5;
}

void fragment() {
	vec2 p = UV;
	float hind = COLOR.r;
	float aa = clamp(length(fwidth(p))*0.72,0.001,0.059);
	float edge = min(1.0-UV2.x, UV2.x);
	float rim = min(edge,2.4*min(UV2.y,1.0-UV2.y));
	float angle = atan(p.y,max(0.001,p.x));
	float span = length(p);
	float shadow = 1.0-smoothstep(0.18,0.67,span);
	float frequency = angle*5.4-0.44*sin(span*3.1)+0.4*hind;
	float vein = abs(fract(frequency)-0.5)*span;
	float fleck = grain(floor(p*215.0))*(1.0-smoothstep(0.002,0.025,aa));
	float crest = 0.027*cos(6.283185*frequency);
	vec3 gold = mix(vec3(0.69,0.24,0.025),vec3(1,0.82,0.33),UV2.y);
	vec3 dark = vec3(0.024,0.018,0.085);
	vec3 opal = mix(vec3(0.036,0.44,0.81),vec3(0.08,0.98,0.72),UV2.y);
	vec3 mantle = mix(vec3(0.06,0.03,0.21),vec3(0.026,0.36,0.48),UV2.x);
	float band = edge+crest-0.233;
	float glass = ink(band,0.086,aa);
	vec3 silk = mix(mantle,opal,glass);
	silk = mix(silk,vec3(0.52,0.92,0.96),ink(band-0.086,0.014,aa));
	silk = mix(silk,dark,ink(vein,0.013,aa));
	silk = mix(silk,dark,ink(edge,0.133,aa));
	float row = length(vec2((fract(UV2.y*11.0)-0.5)*0.111,edge-0.080));
	silk = mix(silk,gold,ink(row,0.027,aa));
	silk = mix(silk,dark,ink(rim,0.049,aa));
	silk = mix(silk,gold,ink(rim-0.025,0.009,aa));
	silk *= 1.0-shadow*0.69;

	// Amber eclipse with a pale four-point star in its shadow.
	vec2 centred = p-mix(vec2(0.88,0.635),vec2(0.642,-0.36),hind);
	float radius = mix(0.31,0.235,hind);
	float d = length(centred);
	float circle = ink(d,radius,aa);
	float ring = ink(d-radius*0.94,0.011,aa);
	float moon = ink(d,radius*0.78,aa)*(1.0-ink(length(centred-vec2(0.21,0.20)*radius),radius*0.68,aa));
	vec2 ray = abs(centred/radius-vec2(0.13,0.15));
	float star = ink(sqrt(ray.x*1.25)+sqrt(ray.y),0.66,aa*4.0);
	vec3 ember = vec3(1,0.26,0.014);
	vec3 breeze = vec3(0.14,1.0,0.75);
	vec3 signal_colour = mix(mix(gold,breeze,fan),ember,aim);
	silk = mix(silk,dark,circle);
	silk = mix(silk,signal_colour,max(ring,moon));
	silk = mix(silk,vec3(1,0.92,0.76),star);
	float pulse = max(fan,aim);
	float light = (ring+moon+star)*0.58+circle*0.39+glass*0.49;
	ALBEDO = silk*(1.0+fleck*0.41)*(1.0-wet*0.60);
	EMISSION = silk*0.18 + signal_colour*light*pulse + vec3(0.33,0.21,0.061)*(moon+star);
	ROUGHNESS = 0.52-wet*0.24;
	METALLIC = 0.22;
}
