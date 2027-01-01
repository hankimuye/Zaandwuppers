shader_type canvas_item;
render_mode unshaded;

// A transparent veil keeps the sights clear without a screen copy.
void fragment() {
	vec2 p = UV - 0.5;
	float x = UV.x * 17.0 + UV.y * 4.0;
	float beams = sin(x + sin(x * 1.7 + TIME * 0.64)) * 0.5 + 0.5;
	float shaft = pow(beams, 4.0) * (1.0 - UV.y);
	float edge = smoothstep(0.06, 0.54, dot(p, p));
	vec3 tint = mix(vec3(0.013, 0.18, 0.34), vec3(0.0, 0.66, 0.75), 1.0 - UV.y);
	COLOR = vec4(tint + vec3(0.42, 0.48, 0.44) * shaft, 0.18 + edge * 0.31 + shaft * 0.12);
}
