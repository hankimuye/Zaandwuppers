shader_type spatial;
varying vec3 local;
void vertex() {
	local = VERTEX;
}

float fleck(vec2 p) {
	vec3 v = fract(vec3(p.xyx)*vec3(0.1031,0.103,0.0973));
	v += dot(v,v.yzx + 33.33);
	return fract((v.x+v.y)*v.z);
}

// Enamel laid into the two gold plates of the sunfish.
vec3 inlay(vec2 p, vec3 base) {
	float arch = p.x - 0.26*p.y*p.y;
	float border = smoothstep(0.06,0.25,abs(arch-0.8));
	vec3 dark = vec3(0.054,0.22,0.23);
	vec3 gold = vec3(0.94,0.58,0.17);
	if (arch < 0.79) {
		vec2 q = vec2(arch*2.7,p.y*2.4);
		q.y += 0.5*mod(floor(q.x),2.0);
		vec2 cell = fract(q)-0.5;
		float scallop = length(vec2(cell.x*0.87-0.25,cell.y));
		vec3 jade = mix(dark,vec3(0.19,0.68,0.61),0.4+0.4*p.y);
		float detail = 1.0-smoothstep(0.08,0.40,length(fwidth(q)));
		float band = 1.0-smoothstep(0.04,0.115,abs(scallop-0.5));
		base = mix(base,mix(jade,gold,0.24+detail*(band-0.24)),border);
	}
	float gill = 1.0 - smoothstep(0.025,0.055,abs(arch-0.91));
	return mix(base,dark,gill);
}

void fragment() {
	vec3 paint = COLOR.rgb;
	vec2 p = local.xy + 0.1*local.z;
	float grain = fleck(floor(p*32.0))-0.5;
	float weather = fleck(floor(p*vec2(12.,3.)))-0.5;
	float fine = 1.0-smoothstep(0.021,0.12,length(fwidth(p)));
	float ripple = sin(13.*p.x+sin(2.4*p.y))+0.2*sin(4.5*p.y);
	float line = sin(71.0*p.x+ripple*4.0);
	bool wood = abs(local.z)>0.341 && abs(local.z)<0.37;
	float shade = 0.96 + weather*0.10 + grain*0.24*fine;
	if (wood) {
		shade += fine*0.071*line + 0.043*ripple;
		shade *= 0.64+0.36*smoothstep(0.25,2.2,local.y);
	}
	if (abs(abs(local.z)-0.855) < 0.001 && length(local.xy-vec2(0.,5.18)) < 2.45) {
		paint = inlay(local.xy-vec2(0.,5.18),paint);
	}
	ALBEDO = OUTPUT_IS_SRGB ? paint*shade : pow(max(paint*shade,vec3(0.0)),vec3(2.2));
	ROUGHNESS = paint.r>0.70 && paint.b<0.37 ? 0.46 : 0.89;
}
