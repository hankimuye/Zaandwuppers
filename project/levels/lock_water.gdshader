shader_type spatial;
render_mode unshaded;
// The decorative sea must not slice through a playable body of water.
uniform vec4 passage_cut = vec4(0.0);
uniform vec4 sea_cut = vec4(0.0);
varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = world.xz;
	if (p.x > passage_cut.x && p.y > passage_cut.y && p.x < passage_cut.z && p.y < passage_cut.w) {
		discard;
	}
	if (p.x > sea_cut.x && p.y > sea_cut.y && p.x < sea_cut.z && p.y < sea_cut.w) {
		discard;
	}
	float time = TIME * 0.92;
	float swell = sin(2.6 * p.y + sin(p.x + time) - time);
	float ripple = sin(5.5 * p.y + 1.7 * swell + 0.86 * sin(p.x * 2.8 + time) + time);
	float chop = sin(3.1 * p.x + 7.2 * p.y - time) + sin(3.5 * p.x - p.y * 4.7 + time);
	float shoal = smoothstep(7.4, 17.0, abs(p.x) + 0.52 * swell + 0.25 * ripple);
	vec3 water = mix(vec3(0.028, 0.63, 0.54), vec3(0.018, 0.37, 0.45), shoal);
	water += vec3(0.009, 0.033, 0.04) * (ripple + swell);
	float distance_to_eye = length(world - CAMERA_POSITION_WORLD);
	float fleck = smoothstep(0.9, 0.98, ripple) * smoothstep(0.87, 1.7, chop);
	water = mix(water, vec3(0.79, 0.99, 0.91), fleck * (1.0 - smoothstep(8.0, 38.0, distance_to_eye)));
	ALBEDO = mix(water, vec3(0.65, 0.86, 0.93), smoothstep(19.0, 177.0, distance_to_eye));
}
