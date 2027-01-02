shader_type spatial;
render_mode specular_disabled;
// Narrow oak staves and herringbone runners. The cloth continues beneath
// each arch and changes colour at the ends of the upper crossing.
varying vec3 world;
uniform vec3 maple : source_color = vec3(0.76,0.51,0.36);
uniform vec3 flax : source_color = vec3(1.,0.82,0.51);
uniform vec3 ink : source_color = vec3(0.15,0.12,0.24);
uniform vec3 sun : source_color = vec3(0.83,0.19,0.26);
uniform vec3 moon : source_color = vec3(0.07,0.66,0.68);
uniform vec3 violet : source_color = vec3(0.48,0.23,0.62);

void vertex(){
	world = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz;
}

float stroke(float delta,float width,float aa){
	return 1.0-smoothstep(width-aa,width+aa,abs(delta));
}

vec3 oak(vec2 p,float aa){
	vec2 planks = vec2(p.x*0.185+floor(p.y)*0.46,p.y);
	vec2 seam = (0.5-abs(fract(planks)-0.5))*vec2(5.4,1.0);
	float grain = sin(p.y*44.+2.65*sin(4.2*p.y+p.x));
	float stain = 0.96 + 0.093*sin(dot(floor(planks),vec2(13.7,5.6)));
	float glow = 0.04*grain*(1.0-smoothstep(0.015,0.08,aa));
	return maple*(stain+glow)*(1.0-0.54*stroke(min(seam.x,seam.y),0.018,aa));
}

float strip(vec2 p,vec2 start,vec2 end){
	vec2 span = end-start;
	return length(p - start - span*clamp(dot(p-start,span)/dot(span,span),0.0,1.0));
}

void fragment(){
	vec2 p = world.xz;
	float aa = clamp(0.42*length(fwidth(p)),0.004,0.115);
	vec3 wood = oak(p,aa);
	vec2 v = vec2(abs(p.x),p.y);
	float d;
	vec3 dye;
	if(world.y < -2.0){
		d = min(abs(p.x-31.0),abs(p.x-42.0)) - 1.07;
		dye = violet;
	}else if(world.y<2.0){
		float front = min(strip(v,vec2(0,39),vec2(26.,39.)),strip(v,vec2(26,39),vec2(26,29)));
		float aisle = min(strip(v,vec2(0,46),vec2(0.,39.)),strip(v,vec2(0,-29),vec2(0,17)));
		aisle = min(aisle, min(abs(length(p-vec2(0,25))-8.),strip(v,vec2(0,33),vec2(0,39))));
		aisle = min(aisle,strip(p,vec2(-7,-23),vec2(7,-23)));
		d = min(aisle,front)-2.84;
		dye = mix(moon,sun,smoothstep(0.,10.,-p.x)*smoothstep(27.,35.,p.y));
	}else{
		float walk = strip(v,vec2(26,16),vec2(26,-39));
		float bridge = min(strip(v,vec2(0,1),vec2(26,1)),strip(v,vec2(19,-23),vec2(26,-23)));
		float exit_path = min(strip(v,vec2(0,-39),vec2(26,-39)),strip(p,vec2(0,-39),vec2(0,-55)));
		d = min(min(walk,bridge),exit_path)-2.84;
		dye = mix(moon,sun,smoothstep(-14.,14.,p.x));
		dye = mix(dye,violet,1.-smoothstep(-40.,-29.,p.y));
	}
	vec2 patch = vec2(p.x+p.y,p.x-p.y)/3.2;
	vec2 line = abs(fract(patch+0.5)-0.5);
	float score = min(line.x,line.y)*2.26;
	float loom = (1.-smoothstep(.01,.08,aa))*cos((p.y+abs(fract(p.x*1.3)-.5)*.8)*61.0);
	vec3 pile = mix(dye,ink,0.14+0.05*loom+0.20*stroke(score-0.16,0.053,aa));
	pile = mix(pile,flax,0.88*stroke(length(line)*2.26,0.117,aa));
	pile = mix(pile,ink,stroke(d+0.41,0.41,aa));
	pile = mix(pile,flax,stroke(abs(d+0.41)-0.26,0.058,aa));
	pile = mix(pile,dye,stroke(d+0.41,0.118,aa));
	ALBEDO = mix(pile,wood,smoothstep(-aa,aa,d));
	if(world.y>0.1 && world.y<5.96){ ALBEDO = wood*0.52; }
	ROUGHNESS = 0.9;
}
