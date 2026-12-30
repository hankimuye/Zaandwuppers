@tool
extends RefCounted
## A common brass and enamel cage. The cold lamp retains its glass and fittings.
const BRONZE := Color("9d5226")
const GILDING := Color("f5b44c")
const ENAMEL := Color("185366")
const GLASS := """
shader_type spatial;
render_mode unshaded;
void fragment(){
	float edge = abs(dot(NORMAL, VIEW));
	float height = smoothstep(0.0, 0.28, UV.y) * smoothstep(0.0, 0.28, 1.0 - UV.y);
	float wick = 1.0 - abs(UV.y - 0.5) * 2.0;
	vec3 honey = mix(vec3(1.0, 0.39, 0.075), vec3(1.0, 0.83, 0.24), height * edge);
	vec3 color = mix(honey, vec3(1.0, 0.99, 0.78), smoothstep(0.06, 0.71, wick * edge));
	ALBEDO = OUTPUT_IS_SRGB ? color : pow(color, vec3(2.2));
}
"""
const HALO := """
shader_type spatial;
render_mode blend_add, unshaded, shadows_disabled, depth_draw_never;
void vertex() {
	float size = length(MODEL_MATRIX[0].xyz);
	MODELVIEW_MATRIX = mat4(vec4(size,0.,0.,0.),vec4(0.,size,0.,0.),
		vec4(0.,0.,size,0.),MODELVIEW_MATRIX[3]);
}
void fragment(){
	float glow = max(0.0, 1.0 - 2.0 * length(UV - vec2(0.5)));
	ALBEDO = vec3(1.0, 0.48, 0.08);
	ALPHA = 0.55 * glow * glow * glow;
}
"""
var _glass := CylinderMesh.new()
var _halo := QuadMesh.new()


func _paint(code: String) -> ShaderMaterial:
	var paint := ShaderMaterial.new()
	paint.shader = Shader.new()
	paint.shader.code = code
	return paint


func _init() -> void:
	_glass.radial_segments = 12
	_glass.height = 1.15
	_glass.top_radius = 0.75
	_glass.bottom_radius = 0.70
	_glass.material = _paint(GLASS)
	_halo.size = Vector2(5.4, 5.4)
	_halo.material = _paint(HALO)


func _piece(host: Node3D, mesh: Mesh, at: Vector3, size: float) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.position = at
	part.scale *= size
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	host.add_child(part)
	return part


func hang(host, at: Vector3, size: float, ceiling: float, lit := true) -> void:
	var stem := ceiling - at.y
	host._ring(at + Vector3.UP * stem/2, 0.087 * size, stem, BRONZE)
	for section in [[-0.68, 1.25, 0.12, ENAMEL], [-0.58, 1.67, 0.12, GILDING],
			[-0.49, 1.59, 0.09, BRONZE], [0.52, 1.65, 0.12, BRONZE],
			[0.61, 1.88, 0.10, GILDING], [0.75, 1.67, 0.21, ENAMEL],
			[0.85, 1.56, 0.09, GILDING], [0.97, 0.88, 0.16, BRONZE],
			[1.10, 0.43, 0.18, GILDING], [1.32, 0.17, 0.28, ENAMEL]]:
		host._ring(at + Vector3.UP * section[0] * size, section[1] * size, section[2] * size, section[3])
	for i in 12:
		var yaw := TAU * i/12
		var out := Vector3.BACK.rotated(Vector3.UP, yaw)
		var rib := at + out * 0.756 * size
		host._slat(rib, Vector3(0.076, 1.1, 0.079) * size, BRONZE, 0, 0, yaw)
		host._slat(rib + out * 0.036 * size, Vector3(0.034, 1.09, 0.028) * size, GILDING, 0, 0, yaw)
		host._slat(rib + Vector3.UP * 0.75 * size, Vector3(0.13, 0.13, 0.32) * size, GILDING, PI/4, 0, yaw)
		host._slat(rib + out * 0.05 * size, Vector3(0.19, 0.19, 0.05) * size, ENAMEL, PI/4, 0, yaw)
		host._slat(at + (out * 0.44 + Vector3.UP * 0.96) * size,
				Vector3(0.08, 0.078, 0.68) * size, GILDING, 0, 0.4, yaw)
	var shade := _piece(host, _glass, at, size)
	if not lit:
		shade.material_override = host._material(Color("243540"))
		return
	# The lower aperture also lights the cage seen from directly below.
	var lens := _piece(host, _glass, at - Vector3.UP * 0.72 * size, 0.58 * size)
	lens.scale.y = size * 0.039
	_piece(host, _halo, at, size)
	var light := OmniLight3D.new()
	light.position = at
	light.light_color = Color("ffac4c")
	light.light_energy = 4.2
	light.omni_range = 4.1 + size * 4.6
	host.add_child(light)
