shader_type spatial;
render_mode unshaded;
uniform float waterline;
uniform float seabed;
varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = world.xz;
	float distance_to_eye = length(CAMERA_POSITION_WORLD.xz - p);
	float swell = sin(p.y*0.83 + 0.6*sin(p.x*1.7)) + sin(p.x*0.44 - p.y*1.57);
	float ripple = sin(p.y*7.7 + p.x*1.1 + 1.8*swell);
	float wash = sin(p.y*3.1 + swell + TIME*0.43) + sin(p.x*2.7 + p.y - TIME*0.37);
	vec3 bed = vec3(0.23,0.51,0.49) * (1.0 + 0.042*swell + 0.043*ripple + 0.08*smoothstep(1.3,1.9,wash));
	// Match the far bed to the submerged backdrop before the camera's far clip.
	float height = smoothstep(seabed, waterline, world.y);
	vec3 deep = mix(vec3(0.06,0.30,0.39),vec3(0.18,0.55,0.66),height);
	ALBEDO = mix(bed, deep, smoothstep(5.0,18.0,distance_to_eye));
}
