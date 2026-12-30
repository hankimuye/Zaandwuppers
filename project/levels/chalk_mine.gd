@tool
extends "res://levels/kiln_masonry.gd"
## Quarry stone, timber supports and lamps shared by both underground scenes.
const CHALK := Color("ccbda5")
const SHALE := Color("517b7c")
const PATINA := Color("2c716e")
const LAMP := Color("fff1a7")

# Bedding and fractures follow the quarry faces. The central climb stays a
# single flat collision surface all the way up, even at the darker seams.
const STRATA := """
shader_type spatial;
render_mode specular_disabled;
uniform vec3 tint : source_color;
varying vec3 pos;
varying vec3 axis;
void vertex() {
	pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	axis = abs(MODEL_NORMAL_MATRIX * NORMAL);
}
float hash(vec2 p) {
	vec3 v = fract(p.xyx * vec3(0.1031, 0.1030, 0.0973));
	v += dot(v, v.yzx + 33.33);
	return fract((v.x + v.y) * v.z);
}
float noise_at(vec2 p) {
	vec2 b = floor(p);
	vec2 a = smoothstep(0.0, 1.0, fract(p));
	return mix(mix(hash(b), hash(b + vec2(1.0, 0.0)), a.x),
			mix(hash(b + vec2(0.0, 1.0)), hash(b + 1.0), a.x), a.y);
}
void fragment() {
	vec2 p = axis.x > 0.5 ? pos.zy : pos.xy;
	float grain = noise_at(p * 23.0);
	float stain = noise_at(p * vec2(1.7, 0.58));
	float bed = p.y * 1.12 + p.x * 0.083 + 0.38 * noise_at(p * 0.52)
			+ 0.067 * noise_at(p * 3.0) + 0.024 * grain;
	float row = floor(bed);
	float seam = smoothstep(0.0, 0.035, fract(bed));
	float vein = smoothstep(0.85, 0.96, fract(bed));
	float split = fract((p.x + 0.39 * bed + 0.17 * stain) * 0.34 + hash(vec2(row)));
	float crack = 1.0 - smoothstep(0.0, 0.013, split);
	float rock = 0.85 + 0.12 * hash(vec2(row)) + 0.09 * noise_at(vec2(p.x, bed * 19.0))
			+ 0.068 * grain + 0.17 * (stain - 0.5) + 0.085 * vein
			- 0.29 * (1.0 - seam) - 0.2 * crack * (0.25 + vein);
	float damp = smoothstep(0.0, 2.4, pos.y + 0.52 * stain);
	float rim = smoothstep(3.7, 7.4, abs(pos.x));
	ALBEDO = tint * rock * mix(vec3(0.53, 0.67, 0.72), vec3(1.0), damp)
			* mix(vec3(1.0), vec3(0.48, 0.66, 0.71), rim);
}
"""


func _stonework() -> void:
	_paving()
	_materials[FLOOR].set_shader_parameter("tint", Color("948978"))
	var stone := Shader.new()
	stone.code = STRATA
	for tint in [CHALK, SHALE]:
		var rock := ShaderMaterial.new()
		rock.shader = stone
		rock.set_shader_parameter("tint", tint)
		_materials[tint] = rock
	var wick := StandardMaterial3D.new()
	wick.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	wick.albedo_color = LAMP
	_materials[LAMP] = wick


func _prop(at: Vector3, height: float) -> void:
	_block(at + Vector3.UP * height/2, Vector3(0.7, height, 0.7), OAK, true)
	for y in [0.28, height - 0.35]:
		var foot: Vector3 = at + Vector3.UP * y
		_slat(foot, Vector3(0.78, 0.57, 0.78), PATINA)
		for edge in [-1, 1]:
			_slat(foot + Vector3.UP * edge * 0.23, Vector3(0.8, 0.07, 0.8), BRASS)
			_slat(foot + EAST * edge * 0.21, Vector3(0.08, 0.08, 0.825), BRASS, PI/4)
			_slat(foot + NORTH * edge * 0.21, Vector3(0.825, 0.08, 0.08), BRASS, 0, PI/4)


func _lantern(at: Vector3) -> void:
	_block(at, Vector3(0.34, 0.52, 0.34), LAMP)
	for x in [-0.19, 0.19]:
		for z in [-0.19, 0.19]:
			_slat(at + Vector3(x, 0, z), Vector3(0.052, 0.55, 0.052), IRON)
	for y in [-0.3, 0.3]:
		_ring(at + Vector3.UP * y, 0.61, 0.11, BRASS)
	_ring(at + Vector3.UP * 0.41, 0.39, 0.14, PATINA)
	_ring(at + Vector3.UP * 0.53, 0.11, 0.13, OIL)
	var light := OmniLight3D.new()
	light.position = at
	light.light_color = Color("ffac51")
	light.light_energy = 3.7
	light.omni_range = 5.2
	add_child(light)
