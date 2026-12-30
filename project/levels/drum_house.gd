@tool
extends "res://levels/shaft_timbers.gd"
## Sunken sorting floor. Both drums are overhead, leaving a broad lane for the first roll.
const SCREEN := """
shader_type spatial;
render_mode cull_disabled;
void fragment() {
	vec2 holes = UV * vec2(48.0, 18.0);
	holes.x += 0.5 * mod(floor(holes.y), 2.0);
	vec2 local = fract(holes) - 0.5;
	float radius = length(local);
	if (radius < 0.31) {
		discard;
	}
	float bevel = 1.0 - smoothstep(0.31, 0.39, radius);
	vec3 brass = mix(vec3(0.65, 0.31, 0.09), vec3(0.96, 0.65, 0.25), 0.52 + bevel * local.y);
	ALBEDO = OUTPUT_IS_SRGB ? brass : pow(brass, vec3(2.2));
	ROUGHNESS = 0.67;
}
"""


func _ready() -> void:
	_stonework()
	_materials[FLOOR].set_shader_parameter("tint", Color("c29f78"))
	_materials[FLOOR].set_shader_parameter("court_half_extent", Vector2(10, 12))
	_quarry()
	_loft()
	_machinery()
	_ore(6.8, 0, 0, PATINA)
	_crate(&"Ore", Vector3(-6.8, 0, 0), 1.65)
	_batch(BoxMesh.new(), _trim)
	_batch(_drum(0.5), _bands)


func _quarry() -> void:
	$ExitGate.position = Vector3(0, 0, 12)
	_block(Vector3(0, -0.25, 0), Vector3(20, 0.5, 24), FLOOR, true)
	_block(Vector3(0, 7, -12.5), Vector3(20, 14, 1), CHALK, true)
	_block(Vector3(0, 8.5, 12.5), Vector3(20, 11, 1), SHALE, true)
	_block(Vector3(0, -0.25, 12.8), Vector3(3.6, 0.5, 1.6), FLOOR, true)
	_block(Vector3(0, 1.5, 13.7), Vector3(3.6, 3, 0.2), SHALE, true)
	for side in [-1, 1]:
		_block(Vector3(side * 10.5, 7, 0), Vector3(1, 14, 26), CHALK, true)
		_block(Vector3(side * 5.7, 1.5, 12.5), Vector3(8.6, 3, 1), SHALE, true)
		_block(Vector3(side * 1.6, 1.5, 13.3), Vector3(0.4, 3, 0.6), SHALE, true)
		# Two ore tracks frame the clear floor. Only the hopper and loose crate block a roll.
		_rails(Vector3(side * 6.8, 0, -11.7), Vector3(side * 6.8, 0, 11.6))
		for z in [-11.55, -4.43, 4.92, 11.54]:
			var foot := Vector3(9.58 * side, 0, z)
			_prop(foot, 11.9)
			_slat(foot + Vector3(-0.88 * side, 10.34, 0), Vector3(0.37, 3.14, 0.36), OAK, side * 0.66)
		for y in [0.27, 1.05, 2.75]:
			_slat(Vector3(side * 9.91, y, 0), Vector3(0.19, 0.21, 24), OIL)
		_slat(Vector3(side * 2.38, 3.39, 11.69), Vector3(0.15, 0.24, 0.83), RUST)
		_lantern(Vector3(side * 2.38, 2.83, 11.46))
		_lantern(Vector3(side * 8.87, 2.91, 4.93))
		_slat(Vector3(side * 9.17, 3.49, 4.93), Vector3(1.0, 0.17, 0.19), OIL)
	_slat(Vector3(0, 4.12, 11.84), Vector3(20, 0.51, 0.45), OIL)
	_slat(Vector3(0, 4.39, 11.77), Vector3(20, 0.12, 0.59), GILT)


func _loft() -> void:
	# Leave the skylight between the trusses open above the rolling lane.
	for z in [-11.55, -4.43, 4.92, 11.54]:
		_slat(Vector3(0, 11.94, z), Vector3(20, 0.56, 0.57), OAK)
		for x in [-7.3, -6.68, 6.68, 7.3]:
			_slat(Vector3(x, 11.94, z), Vector3(0.22, 0.68, 0.72), PATINA)
			_slat(Vector3(x, 11.94, z), Vector3(0.11, 0.16, 0.82), BRASS)
	for side in [-1, 1]:
		# High discharge chutes flank the gate. Keep the lintel clear of its sign.
		var bin := Vector3(side * 5.42, 6.42, 11.81)
		_slat(bin, Vector3(3.43, 4.0, 0.39), INK)
		for j in 9:
			_slat(bin + Vector3(0, 0.44 * (j - 4), -0.25), Vector3(3.33, 0.27, 0.31), GREEN, 0, 0.48)
		for end in [-1, 1]:
			var edge: Vector3 = bin + EAST * (1.76 * end)
			_slat(edge, Vector3(0.37, 4.2, 0.91), OAK)
			for y in [-1.77, 1.77]:
				_slat(edge + Vector3.UP * y, Vector3(0.48, 0.23, 1.0), BRASS)
		_slat(bin + Vector3(0, -1.99, -0.6), Vector3(3.71, 0.15, 1.6), COPPER, 0, -0.36)
		_slat(Vector3(side * 8.96, 8.98, 0), Vector3(2.1, 0.42, 24), OIL)
		for i in 12:
			var base := Vector3(side * 8.01, 9.1, -11.5 + 2.05 * i)
			_slat(base + Vector3.UP * 0.59, Vector3(0.15, 1.22, 0.15), PATINA)
			_slat(base + Vector3(0.97 * side, -0.92, 0), Vector3(0.21, 2.34, 0.17), OAK, side * 0.7)
		for y in [9.18, 9.77, 10.32]:
			_slat(Vector3(side * 8.02, y, 0), Vector3(0.17, 0.12, 24), BRASS)
	# Behind the key, a deep green recess below the bearing platform.
	_block(Vector3(0, 2.23, -11.83), Vector3(5.3, 4.46, 0.42), INK, true)
	for side in [-1, 1]:
		_prop(Vector3(side * 2.82, 0, -11.49), 9.08)
		_lantern(Vector3(side * 1.86, 2.25, -11.3))
		_slat(Vector3(side * 1.86, 2.89, -11.44), Vector3(0.16, 0.19, 0.7), COPPER)
		_slat(Vector3(side * 1.27, 1.73, -11.58), Vector3(0.14, 3.46, 0.17), BRASS)
	for i in 8:
		_slat(Vector3(0, 0.53 + 0.35 * i, -11.56), Vector3(2.4, 0.25, 0.15), PATINA, 0, -0.48)
	_slat(Vector3(0, 3.54, -11.49), Vector3(6, 0.23, 0.57), GILT)
	_slat(Vector3(0, 9.21, -11.37), Vector3(20, 0.53, 1.36), GREEN)


func _machinery() -> void:
	var sieve := CylinderMesh.new()
	sieve.height = 5.9
	sieve.top_radius = 2.38
	sieve.bottom_radius = 2.38
	sieve.radial_segments = 48
	sieve.cap_bottom = false
	sieve.cap_top = false
	var plate := ShaderMaterial.new()
	plate.shader = Shader.new()
	plate.shader.code = SCREEN
	sieve.material = plate
	for side in [-1, 1]:
		var bearing := Vector3(side * 5.7, 5.86, -5.58)
		var frame := Transform3D(Basis(Vector3.UP, side * 0.3), bearing)
		var shell := MeshInstance3D.new()
		shell.mesh = sieve
		shell.transform = frame * Transform3D(Basis(EAST, PI / 2), NORTH * 2.95)
		add_child(shell)
		_rims(frame)
		# Front bearings hang from the bridge. Ore cars pass under the grates.
		_prop(Vector3(side * 6.8, 0, -5.63), 3.08)
		_prop(Vector3(side * 6.8, 0, -10.88), 3.08)
		_block(Vector3(side * 5.08, 3.06, -8.17), Vector3(6.3, 0.34, 6.2), OIL, true)
		for i in range(-2, 3):
			_slat(Vector3(side * 5.08 + i * 1.25, 3.04, -8.17), Vector3(0.15, 0.48, 6.38), PATINA)
		for x in [-0.46, 0.46]:
			_slat(frame * Vector3(x, 3.11, 1.1), Vector3(0.27, 6.04, 0.33), IRON, 0, 0, side * 0.3)
		_lantern(Vector3(side * 6.82, 2.21, -5.02))
		_slat(Vector3(side * 6.82, 2.82, -5.1), Vector3(0.19, 0.18, 1.01), BRASS)


func _fitting(frame: Transform3D, y: float, z: float, size: Vector3, paint: Color) -> void:
	var part := frame.translated_local(Vector3(0, y, z))
	_trim.append([part.scaled_local(size), paint])


func _rims(frame: Transform3D) -> void:
	# The trommel axis is local Z. Stagger the bolt heads between the spokes.
	for i in 36:
		var radial := frame.rotated_local(Vector3.BACK, i * TAU / 36)
		for z in [0, -2.96, -5.9]:
			_fitting(radial, 2.32, z, Vector3(0.43, 0.41, 0.32), COPPER)
			_fitting(radial, 2.53, z, Vector3(0.45, 0.08, 0.17), BRASS)
		_fitting(radial, 2.14, 0.14, Vector3(0.39, 0.16, 0.19), GILT)
		_fitting(radial, 2.34, 0.17, Vector3(0.1, 0.1, 0.1), SALT)
		if i % 6 == 0:
			_fitting(radial, 1.2, -0.08, Vector3(0.29, 2.19, 0.35), PATINA)
			_fitting(radial, 1.2, 0.1, Vector3(0.12, 2.16, 0.08), BRASS)
			_fitting(radial, 2.39, -2.95, Vector3(0.21, 0.13, 5.9), IRON)
	for part in [[-2.95, 0.68, 7.4, IRON], [-5.98, 4.61, 0.22, INK], [0.0, 1.5, 0.33, BRASS],
			[0.29, 1.24, 0.35, GREEN], [0.63, 0.86, 0.48, COPPER], [1.08, 1.52, 0.43, IRON],
			[1.34, 1.2, 0.09, GILT], [1.44, 0.72, 0.17, LAPIS]]:
		var hub := frame.translated_local(Vector3.BACK * part[0]).rotated_local(EAST, PI / 2)
		_bands.append([hub.scaled_local(Vector3(part[1], part[2], part[1])), part[3]])
