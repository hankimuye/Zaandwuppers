shader_type spatial;
render_mode cull_disabled, unshaded, blend_mix, depth_draw_never;
varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = world.xz;
	float t = TIME*0.9;
	float a = sin(p.y*6.4 + sin(p.x*2.8 + t) + t*1.4);
	float b = sin(p.x*3.2 + p.y*3.8 - t*1.2 + 0.65*a);
	float c = sin(dot(p,vec2(-2.2,8.3)) + t + b*1.2);
	float waves = sin(p.x*0.43 + sin(p.y*0.74 - t*0.46) + 0.45*t) + 0.5*sin(p.y*1.43 + t*0.55);
	float distance_to_eye = length(CAMERA_POSITION_WORLD - world);
	float near = 1.0 - smoothstep(13.0,66.0,distance_to_eye);
	float crest = smoothstep(1.7,2.38,a + 0.68*b + 0.22*c);
	float grazing = pow(1.0 - abs(dot(VIEW, NORMAL)), 3.0);
	vec3 water = mix(vec3(0.008,0.22,0.34), vec3(0.026,0.49,0.52),0.50+0.12*waves+0.18*b*near);
	water = mix(water, vec3(0.36,0.70,0.96),grazing*0.80);
	water = mix(water, vec3(0.83,0.98,1.0),crest*(near*0.78+0.12));
	ALBEDO = mix(water,vec3(0.59,0.83,0.95),smoothstep(66.0,320.0,distance_to_eye));
	ALPHA = 1.0 - near*(0.47 - 0.24*grazing - 0.21*crest);
}
