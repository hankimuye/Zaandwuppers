shader_type canvas_item;
render_mode unshaded;

// Light the face of the headline in glyph space, independent of resolution.
varying float height;
void vertex() {
	height = clamp(-VERTEX.y / 88.0, 0.0, 1.0);
}

void fragment() {
	vec4 ink = COLOR;
	if (ink.r > 0.98 && ink.g > 0.75 && ink.b < 0.22) {
		ink.rgb = mix(vec3(1.0, 0.29, 0.035), vec3(1.0, 0.84, 0.11), smoothstep(0.0, 0.57, height));
		ink.rgb = mix(ink.rgb, vec3(1.0, 0.98, 0.66), smoothstep(0.72, 1.0, height));
	}
	COLOR = ink;
}
