shader_type spatial;
render_mode unshaded;

// The far hearths, short falls and pools share one decorative material.
varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = vec2(world.x * 2.9 + world.z * 3.4, world.y * 6.0 + world.z * 2.3);
	float fold = sin(p.x + sin(p.y + TIME * 1.1) - TIME * 0.79);
	float eddy = sin(1.7 * p.y + fold * 2.2 + TIME * 3.5);
	float skin = sin(p.y * 4.8 + 1.5 * eddy + p.x + TIME * 4.9);
	float heat = 0.5 + 0.27 * fold + 0.17 * eddy + 0.09 * skin;
	vec3 red = mix(vec3(0.87, 0.09, 0.004), vec3(1.0, 0.44, 0.015), smoothstep(0.13, 0.67, heat));
	ALBEDO = mix(red, vec3(1.0, 0.91, 0.31), smoothstep(0.54, 0.93, heat));
}
