shader_type spatial;
render_mode specular_disabled;
// Narrow silk ribbons split at the throne. Two arcs reunite at the hidden door.
varying vec3 world;
uniform vec3 porcelain : source_color = vec3(0.82,0.73,0.70);
uniform vec3 iris : source_color = vec3(0.27,0.22,0.47);
uniform vec3 violet : source_color = vec3(0.40,0.16,0.48);
uniform vec3 wine : source_color = vec3(0.64,0.10,0.29);
uniform vec3 brass : source_color = vec3(1.0,0.75,0.35);
uniform vec3 light : source_color = vec3(0.66,1.0,0.95);

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
}

float stroke(float d, float half_width, float aa) {
	return 1.0-smoothstep(half_width-aa,half_width+aa,abs(d));
}

void fragment() {
	vec2 p = world.xz;
	float aa = clamp(0.45*length(fwidth(p)),0.004,0.15);
	vec2 grid = vec2(p.x-p.y,p.x+p.y)*0.20;
	vec2 seam = abs(fract(grid)-0.5);
	float variation = cos(dot(floor(grid),vec2(4.12,2.1)));
	vec3 stone = porcelain*(0.95+0.07*variation);
	float d = min(seam.x,seam.y)*3.54;
	stone *= 1.-0.50*stroke(d,0.028,aa);
	float lozenge = (seam.x + seam.y)*2.5;
	stone = mix(stone,iris,stroke(lozenge,0.33,aa));
	stone = mix(stone,brass,stroke(lozenge,0.15,aa));

	float from_lip = abs(p.y)-28.;
	float from_wall = min(48.-abs(p.x),80.-abs(p.y));
	float hem = min(from_wall,from_lip);
	stone = mix(stone,iris,1.-smoothstep(1.55,1.65,hem));
	stone = mix(stone,brass,stroke(hem-1.42,0.07,aa));
	stone = mix(stone,brass,stroke(hem-0.42,0.14,aa));
	vec3 silk = p.y < 0. ? wine : violet;
	float runner = abs(p.x);
	if (world.y>4.) {
		runner = min(abs(p.y-44.),length(vec2(abs(p.x)-32.,max(0.,44.-p.y))));
		silk = p.x<0. ? wine : iris;
	} else if (p.y > 0.) {
		runner = min(runner,abs(p.y-44.)+max(0.,abs(p.x)-10.));
	} else {
		float loop = abs(length(p-vec2(0.,-66.))-8.);
		runner = min(loop,length(vec2(p.x,max(0.,8.-abs(p.y+66.)))));
	}

	// Woven stars and a double border in the pile.
	vec2 cell = abs(fract(p*0.5)-0.5)*2.;
	float star = min(max(cell.x,cell.y),0.7071*(cell.x+cell.y));
	silk *= 0.89+0.13*stroke(star-0.60,0.06,aa);
	silk = mix(silk,brass,stroke(star,0.12,aa));
	silk = mix(silk,brass,stroke(runner-2.28,0.07,aa));
	silk = mix(silk,brass,stroke(runner-1.98,0.034,aa));
	silk = mix(silk,iris,stroke(runner-2.55,0.11,aa));
	vec3 floor_tile = mix(silk,stone,smoothstep(2.64-aa,2.64+aa,runner));
	float dock = stroke(from_lip-0.20,0.13,aa) * stroke(p.x,2.58,aa);
	ALBEDO = mix(floor_tile, light, dock);
	EMISSION = light*dock*0.64;
}
