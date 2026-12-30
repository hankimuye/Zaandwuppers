shader_type spatial;
render_mode unshaded, cull_front;
varying float rise;

// Span the gap from the distant water to eye level, even on the upper wall.
void vertex() {
	rise = step(0.0, VERTEX.y);
	VERTEX.xz += CAMERA_POSITION_WORLD.xz;
	VERTEX.y = mix(-1.7, CAMERA_POSITION_WORLD.y, rise);
}

void fragment() {
	ALBEDO = mix(vec3(0.65, 0.86, 0.93), vec3(0.79, 0.92, 0.96), smoothstep(0.0, 1.0, rise));
}
