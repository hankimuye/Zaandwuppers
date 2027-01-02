shader_type spatial;
render_mode specular_disabled;
// Smooth stone, midnight inlay, silk and double gilt borders. The three
// landings keep the colours of the two stair rails until the bell.
varying vec3 world;
uniform vec3 travertine : source_color = vec3(0.82,0.70,0.54);
uniform vec3 sapphire : source_color = vec3(0.10,0.16,0.31);
uniform vec3 ruby : source_color = vec3(0.69,0.15,0.24);
uniform vec3 mint : source_color = vec3(0.035,0.53,0.54);
uniform vec3 azure : source_color = vec3(0.08,0.64,0.94);
uniform vec3 gilt : source_color = vec3(1.0,0.78,0.38);

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
}

float line(float d, float w, float aa) {
	return 1.0-smoothstep(w-aa,w+aa,abs(d));
}

float path(vec2 p, vec2 a, vec2 b) {
	vec2 v = b-a;
	return length(p-a-v*clamp(dot(p-a,v)/dot(v,v),0.,1.));
}

void fragment() {
	vec2 p = world.xz;
	float aa = clamp(0.42*length(fwidth(p)),0.004,0.18);
	// Rotated tile joints with small cut-corner diamonds.
	vec2 tile = vec2(p.x-p.y,p.x+p.y)*0.25;
	vec2 edge = abs(fract(tile+0.5)-0.5);
	float stain = 0.97+0.09*cos(dot(floor(tile),vec2(4.64,2.1)));
	vec3 stone = travertine*stain;
	stone *= 1.-0.45*line(min(edge.x,edge.y)*2.82,0.024,aa);
	stone = mix(stone,sapphire,line((edge.x+edge.y)*2.,0.24,aa));
	stone = mix(stone,gilt,line((edge.x+edge.y)*2.,0.10,aa));
	vec3 dye = ruby;
	float width = 2.45;
	float d;
	if (world.y < 2.) {
		// Sweep around the sundial on the plaza, then choose a stair.
		float r = length(p-vec2(0.,25.));
		d = min(abs(r-9.0),path(p,vec2(0,49),vec2(0,34)));
		d = min(d,path(p,vec2(-9,25),vec2(-10,10)));
		d = min(d,path(p,vec2(8,33),vec2(31,33)));
		d = min(d,path(p,vec2(31,33),vec2(31,24)));
		// The gold runner bends west around the plinth by the cellar.
		float key = min(path(p,vec2(-32,39),vec2(0,39)),path(p,vec2(-32,39),vec2(-36,1)));
		key = min(key,path(p,vec2(-36,1),vec2(-36,-12)));
		key = min(key,path(p,vec2(-36,-12),vec2(-32,-28)));
		dye = mix(ruby,mint,smoothstep(4.,14.,p.x));
		dye = mix(dye,gilt,smoothstep(-1.,1.,d-key));
		d = min(d,key);
	} else if (world.y < 8.) {
		d = min(path(p,vec2(-10,-5), vec2(8,-6)),path(p,vec2(-10,-6),vec2(-17,-14)));
		d = min(d,path(p,vec2(31,10),vec2(31,-3)));
		d = min(d,path(p,vec2(31,2),vec2(37,2)));
		dye = mix(ruby,mint,smoothstep(11.,17.,p.x));
	} else if (world.y < 14.) {
		d = min(path(p,vec2(8,-26),vec2(-17,-26)),path(p,vec2(-17,-26),vec2(-17,8)));
		d = min(d,path(p,vec2(-17,8),vec2(-10,8)));
		d = min(d,path(p,vec2(8,-22),vec2(8,-26)));
		d = min(d,path(p,vec2(31,-16),vec2(31,-22)));
		dye = mix(ruby,mint,smoothstep(10.,19.,p.x));
	} else {
		// A single blue runner now links the pressure plate and the door.
		d = min(path(p,vec2(-10,-10),vec2(-10,-15)),path(p,vec2(-10,-15),vec2(0,-15)));
		d = min(d,path(p,vec2(0,-15),vec2(0,-44)));
		d = min(d,path(p,vec2(0,-39),vec2(31,-39)));
		dye = azure;
		width = 2.76;
	}
	// Eight-point stars set in a silk field.
	vec2 q = abs(fract(p*0.50+0.5)-0.5)*2.;
	float star = min(max(q.x,q.y),(q.x+q.y)*0.707);
	vec3 cloth = mix(dye,sapphire,0.10+0.18*line(star-0.42,0.05,aa));
	cloth = mix(cloth,gilt,line(star,0.12,aa));
	d -= width;
	cloth = mix(cloth,sapphire,line(d+0.32,0.32,aa));
	cloth = mix(cloth,gilt,line(abs(d+0.32)-0.17,0.053,aa));
	ALBEDO = mix(cloth,stone,smoothstep(-aa,aa,d));
	if (abs(world.y-round(world.y/6.)*6.) > 0.01) {
		ALBEDO = mix(stone,sapphire,0.87);
	} else if (abs(p.x)<21. && world.y<14.) {
		// Light falling from each pair of pendants inside the clock tower.
		vec2 a = vec2(-10,-11), b = vec2(10,-11);
		if (world.y>8.) {
			a = vec2(-10,-17);
			b = vec2(8,-24);
		} else if (world.y>2.) {
			a = vec2(-10,0);
			b = vec2(-17,-14);
		}
		float light = min(dot(p-a,p-a),dot(p-b,p-b));
		EMISSION = ALBEDO*vec3(0.35,0.24,0.13)*(1.-smoothstep(0.,60.,light));
	}
}
