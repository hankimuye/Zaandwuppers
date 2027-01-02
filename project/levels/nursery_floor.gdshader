shader_type spatial;
render_mode specular_disabled;
// Parquet and a bound runner below. Diamond stitching on the two bunk covers.
varying vec3 world;
uniform vec3 pine : source_color = vec3(0.71,0.42,0.26);
uniform vec3 trim : source_color = vec3(0.99,0.81,0.47);
uniform vec3 ink : source_color = vec3(0.12,0.14,0.29);
uniform vec3 wine : source_color = vec3(0.68,0.21,0.37);
uniform vec3 sea : source_color = vec3(0.09,0.54,0.6);

void vertex(){
	world = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz;
}

float stroke(float d,float half_w,float aa){
	return 1.0 - smoothstep(half_w-aa,half_w+aa,abs(d));
}

float star(vec2 p,float r,float aa){
	vec2 q = abs(p);
	float d = max(q.x+2.6*q.y,q.y+2.6*q.x);
	float m = min(d, max(q.x,q.y)+2.4*abs(q.x-q.y));
	return 1.0 - smoothstep(r-aa,r+aa,m);
}

vec3 oak(vec2 p,float aa){
	vec2 cell = vec2(p.x*0.17+floor(p.y)*0.46,p.y);
	vec2 d = (0.5-abs(fract(cell)-0.5))*vec2(5.88,1.0);
	float grain = sin(p.y*40.0+sin(2.4*p.y+p.x)*1.8);
	float value = 0.94 + 0.095*sin(dot(floor(cell),vec2(27.5,73.2))) + 0.028*grain*(1.0-smoothstep(0.02,0.09,aa));
	return pine*value*(1.0-0.58*stroke(min(d.x,d.y),0.015,aa));
}

vec3 carpet(vec2 p,float edge,float aa){
	vec3 dye = mix(wine,sea,smoothstep(-7.0,7.0,p.x));
	vec3 base = mix(ink,dye,0.27);
	vec2 q = abs(mod(p+1.6,3.2)-1.6);
	float diamond = q.x+q.y;
	base = mix(base,dye,0.46*stroke(diamond-1.6,0.105,aa));
	base = mix(base,trim,0.9*star(q,0.46,aa*2.0));
	base = mix(base,ink,stroke(edge+0.38,0.38,aa));
	base = mix(base,trim,stroke(abs(edge+0.4)-0.23,0.045,aa));
	return base;
}

void fragment(){
	vec2 p = world.xz;
	float aa = clamp(0.43*length(fwidth(p)),0.004,0.115);
	vec3 cloth = p.x < 0.0 ? wine : sea;
	if(world.y > 2.0 && abs(mod(world.y+0.01,6.0)-0.01)>0.05){
		ALBEDO = oak(p.yx,aa)*0.43;
	}else if(world.y < 2.0){
		// The bifurcation rounds the horse and ends at each boarding stair.
		float approach = max(abs(p.x)-3.5,38.0-p.y);
		float fork = max(abs(p.y-38.0)-3.55,abs(p.x)-26.4);
		float rear = max(abs(p.y+35.0)-2.4,abs(p.x+5.0)-39.4);
		float dock = max(abs(p.x+42.0)-2.4,p.y+35.0);
		float edge = min(min(approach,fork),min(rear,dock));
		ALBEDO = mix(carpet(p,edge,aa),oak(p,aa),smoothstep(-aa,aa,edge));
	}else{
		vec2 q = vec2(abs(p.x)-23.0,p.y);
		float edge = min(15.0-abs(q.x),min(q.y+20.0,(world.y>9.0 ? 4.0 : 20.0)-q.y));
		vec2 patch = vec2(q.x+q.y,q.y-q.x)/4.0;
		vec2 off = (0.5-abs(fract(patch)-0.5))*2.83;
		float seam = min(off.x,off.y);
		float shade = 0.75 + 0.25*mod(dot(floor(patch),vec2(1.0)),2.0);
		vec3 cover = cloth*shade*(0.78+0.22*smoothstep(0.0,0.22,seam));
		float sew = smoothstep(-0.2,0.2,sin(95.0*abs(off.x-off.y)));
		cover = mix(cover,trim,0.6*sew*stroke(seam-0.075,0.012,aa));
		cover = mix(cover,trim,star(abs(mod(q+2.0,4.0)-2.0),0.38,aa));
		cover = mix(cover,ink,stroke(edge-0.58,0.44,aa));
		cover = mix(cover,trim,stroke(abs(edge-0.58)-0.29,0.052,aa));
		ALBEDO = cover;
	}
	ROUGHNESS = 0.88;
}
