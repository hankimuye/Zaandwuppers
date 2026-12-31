shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled;

// All glass and blossom halos use the same batch. The instance supplies
// the colour and strength, and its axes set the spread along the surface.
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r2 = dot(p, p);
	float edge = max(0.0, 1.0 - r2);
	ALBEDO = COLOR.rgb;
	ALPHA = COLOR.a * edge * edge / (1.0 + 5.0 * r2);
}
