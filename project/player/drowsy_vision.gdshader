shader_type canvas_item;
render_mode unshaded, blend_disabled;

uniform sampler2D view_texture : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform float severity : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	// Keep the aiming area more legible and let the eyelids darken first.
	vec2 offset = 2.0 * SCREEN_UV - 1.0;
	float edge = smoothstep(0.04, 1.4, dot(offset, offset));
	float lids = smoothstep(0.24, 1.0, abs(offset.y));
	float radius = severity * mix(3.2, 9.0, edge) / (720.0 * SCREEN_PIXEL_SIZE.y);
	vec3 scene = textureLod(view_texture, SCREEN_UV, log2(1.0 + radius)).rgb;
	float shade = severity * (0.20 * edge + 0.36 * lids);
	COLOR = vec4(mix(scene, vec3(0.10, 0.07, 0.22), shade), 1.0);
}
