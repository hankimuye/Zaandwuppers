shader_type spatial;
render_mode unshaded, cull_back;

// Single front surface. Silhouette tint and glints move with the eye.
void fragment() {
	float facing = max(dot(NORMAL, VIEW), 0.0);
	float rim = pow(1.0 - facing, 2.0);
	vec3 ray = mat3(INV_VIEW_MATRIX) * reflect(-VIEW, NORMAL);
	float tall = abs(dot(ray.xz, vec2(0.72, 0.694)));
	float window = smoothstep(0.920, 0.970, tall) * smoothstep(-0.3, 0.09, ray.y);
	float sun = smoothstep(0.943, 0.995, dot(ray, vec3(-0.63, 0.62, 0.467)));
	float gleam = clamp(window * 0.7 + sun + smoothstep(0.72, 0.96, rim), 0.0, 1.0);
	ALBEDO = mix(vec3(0.025, 0.64, 0.81), vec3(0.91, 1.0, 1.0), gleam);
	ALPHA = clamp(0.16 + 0.92 * rim + 0.77 * gleam, 0.0, 1.0);
}
