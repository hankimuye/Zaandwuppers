shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled;

// The crescent is a unit disk with a second, offset disk cut out of it.
uniform float offset;
varying vec2 p;

void vertex() {
	p = VERTEX.xy;
}

void fragment() {
	float d = max(length(p) - 1.0, 1.0 - length(p - vec2(offset, 0.0)));
	float air = max(d, 0.0);
	float rim = exp(-24.0 * abs(d));
	float haze = exp(-6.0 * air) * (1.0 - smoothstep(0.32, 0.59, air));
	ALBEDO = vec3(1.0, 0.70, 0.28) * (0.32 * rim)
			+ vec3(1.0, 0.42, 0.13) * (0.30 * haze * smoothstep(-0.15, 0.0, d));
	ALPHA = 1.0;
}
