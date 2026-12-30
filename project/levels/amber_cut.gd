@tool
extends "res://levels/shaft_timbers.gd"
## The amber cut has one uninterrupted sand bed. All metalwork is kept off
## the floor so the player can see a furrow approaching from either end.
const SAND_BED := """
shader_type spatial;
render_mode specular_disabled;
varying vec2 bed;

void vertex() {
	bed = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

float fleck(vec2 p) {
	vec3 v = fract(p.xyx * vec3(0.1031, 0.1030, 0.0973));
	v += dot(v, v.yzx + 33.33);
	return fract((v.x + v.y) * v.z);
}

void fragment() {
	float wash = sin(1.8 * bed.y + 0.8 * sin(2.4 * bed.x)) + 0.5 * sin(4.7 * bed.x + bed.y);
	float ripple = sin(19.0 * bed.y + 4.6 * bed.x + 1.5 * wash);
	float grains = fleck(floor(bed * 97.0)) - 0.5;
	grains *= 1.0 - smoothstep(0.005, 0.035, length(fwidth(bed)));
	float edge = smoothstep(3.6, 5.7, abs(bed.x) + 0.12 * wash);
	vec3 sand = mix(vec3(0.78, 0.62, 0.395), vec3(0.62, 0.41, 0.28), edge);
	sand *= 0.98 + 0.034 * wash + 0.024 * ripple + 0.18 * grains;
	ALBEDO = OUTPUT_IS_SRGB ? sand : pow(sand, vec3(2.2));
}
"""


func _ready() -> void:
	_stonework()
	var bed := ShaderMaterial.new()
	bed.shader = Shader.new()
	bed.shader.code = SAND_BED
	_materials[FLOOR] = bed
	_passage()
	_recess(-1, -5)
	_recess(1, 0)
	_roof()
	_ammonite()
	_batch(BoxMesh.new(), _trim)
	_batch(_drum(0.5), _bands)


func _passage() -> void:
	$ExitGate.position = Vector3(0, 0, 13)
	_block(Vector3(0, -0.25, 0), Vector3(17, 0.5, 26), FLOOR, true)
	_block(Vector3(0, 4.5, -13.5), Vector3(11, 9, 1), CHALK, true)
	_block(Vector3(0, 6, 13.5), Vector3(11, 6, 1), SHALE, true)
	_block(Vector3(0, -0.25, 13.8), Vector3(3.6, 0.5, 1.6), FLOOR, true)
	_block(Vector3(0, 1.5, 14.7), Vector3(3.6, 3, 0.2), SHALE, true)
	for side in [-1, 1]:
		_block(Vector3(side * 3.45, 1.5, 13.5), Vector3(4.1, 3, 1), SHALE, true)
		_block(Vector3(side * 1.6, 1.5, 14.3), Vector3(0.4, 3, 0.6), SHALE, true)
		for end in [-1, 1]:
			var post := Vector3(side * 2.88, 0, 12.73 * end)
			_slat(post + Vector3.UP * 4.02, Vector3(0.41, 3.42, 0.48), OAK)
			for h in [3.2, 5.6]:
				_slat(post + Vector3.UP * h, Vector3(0.52, 0.29, 0.58), GREEN)
				_slat(post + Vector3.UP * h, Vector3(0.15, 0.15, 0.62), GILT, PI/4)
			_lantern(Vector3(side * 2.89, 2.63, 12.09 * end))
			_slat(Vector3(side * 2.89, 3.22, 12.45 * end), Vector3(0.19, 0.15, 1.0), GILT)
	_slat(Vector3(0, 4.14, 12.72), Vector3(7.1, 0.52, 0.54), OIL)
	_slat(Vector3(0, 4.36, 12.68), Vector3(7.3, 0.10, 0.68), GREEN)


func _recess(side: int, z: float) -> void:
	# Each pocket sits between two ribs. The near cheek of the east cut
	# screens the pearl when approaching from the gate.
	var x := side * 6.0
	for end in [-1, 1]:
		var edge: float = z + end * 2.15
		var length := absf(end * 13 - edge)
		var mid: float = edge + end * length * 0.5
		_block(Vector3(x, 4.5, mid), Vector3(1, 9, length), SHALE, true)
		_block(Vector3(side * 7.5, 1.8, edge + end * 0.35), Vector3(2, 3.6, 0.7), CHALK, true)
		for h in [0.23, 0.84]:
			_slat(Vector3(side * 5.45, h, mid), Vector3(0.16, 0.15, length), OIL)
	_block(Vector3(x, 6.3, z), Vector3(1, 5.4, 4.3), SHALE, true)
	_block(Vector3(side * 9, 1.8, z), Vector3(1, 3.6, 4.3), CHALK, true)
	_block(Vector3(side * 7.5, 3.9, z), Vector3(2, 0.6, 5.7), OIL, true)
	_slat(Vector3(side * 5.11, 3.47, z), Vector3(0.77, 0.38, 5), PINE)
	_slat(Vector3(side * 5.11, 3.31, z), Vector3(0.79, 0.065, 5), BRASS)
	for i in 7:
		_slat(Vector3(side * 7.4, 3.49, z + (i - 3) * 0.64), Vector3(2.26, 0.22, 0.2), PINE)
	_lantern(Vector3(side * 7.79, 2.69, z))
	_slat(Vector3(side * 7.79, 3.24, z), Vector3(0.16, 0.52, 0.16), IRON)


# Curved ribs like a ship's hull, with daylight above the sand.
func _vault(angle: float, z: float) -> Vector3:
	return Vector3(5.08 * cos(angle), 3.7 + 3.74 * sin(angle), z)


func _roof() -> void:
	for i in 6:
		var z := -12.5 + 5.0 * i
		for side in [-1, 1]:
			_prop(Vector3(side * 5.08, 0, z), 3.7)
			for end in [-1, 1]:
				var brace := Vector3(side * 5.13, 3.04, z + end * 0.75)
				_slat(brace, Vector3(0.25, 2.06, 0.26), PINE, 0, end * 0.85)
				_slat(brace, Vector3(0.32, 0.21, 0.34), BRASS, 0, end * 0.85)
			if i == 1 or i == 4:
				_slat(Vector3(side * 4.75, 3.24, z), Vector3(1.39, 0.16, 0.2), OIL)
				_lantern(Vector3(side * 4.21, 2.65, z))
		for j in 16:
			var a := _vault(j * PI / 16, z)
			var b := _vault((j + 1) * PI / 16, z)
			var stave := b - a
			var angle := atan2(stave.y, stave.x)
			var joint := (a + b) * 0.5
			var normal := Vector3(-sin(angle), cos(angle), 0)
			_slat(joint, Vector3(stave.length() + 0.087, 0.54, 0.52), OAK, angle)
			_slat(joint + normal * 0.26, Vector3(stave.length() - 0.02, 0.10, 0.57), GREEN, angle)
			if j % 3 == 0:
				_slat(joint, Vector3(0.16, 0.65, 0.6), BRASS, angle)
				_slat(joint, Vector3(0.12, 0.12, 0.67), GILT, angle + PI/4)
	for side in [-1, 1]:
		_slat(Vector3(side * 5.11, 3.74, 0), Vector3(0.59, 0.27, 26), OIL)
		_slat(Vector3(side * 5.11, 3.90, 0), Vector3(0.62, 0.08, 26), GILT)
		for i in 5:
			var mid := (i + 0.5) * PI / 16
			var a := _vault(mid, 0)
			a.x *= side
			var pitch: float = side * atan2(-3.74 * cos(mid), 5.08 * sin(mid))
			var along := Vector3(cos(pitch), sin(pitch), 0)
			var outside := Vector3(-sin(pitch), cos(pitch), 0)
			for seam in [-1, 1]:
				var plank: Vector3 = a + outside * 0.36 + along * (0.23 * seam)
				_slat(plank, Vector3(0.52, 0.19, 26), INK if i % 2 else DEEP, pitch)
			_slat(a + outside * 0.17, Vector3(0.12, 0.24, 26), PATINA, pitch)
		_slat(Vector3(side * 2.8, 7.1, 0), Vector3(0.51, 0.42, 26), OIL)
		_slat(Vector3(side * 2.8, 6.92, 0), Vector3(0.57, 0.08, 26), BRASS)
	for z in [-9.72, -5.34, -0.21, 5.14, 9.74]:
		_slat(Vector3(0, 7.83, z), Vector3(6.48, 0.22, 0.29), OAK)
	for z in [-12.2, -2.7, 7.55, 12.2]:
		_slat(Vector3(0, 7.88, z), Vector3(6.5, 0.38, 3.75), SHALE)


# A deeply ribbed logarithmic spiral on a large bronze-backed plate.
func _ammonite() -> void:
	var center := Vector3(0, 4.30, -12.9)
	for part in [[4.79, 0.08, OIL], [4.62, 0.15, BRASS], [4.49, 0.23, INK]]:
		var frame := Transform3D(Basis(EAST, PI/2), center)
		_bands.append([frame.scaled_local(Vector3(part[0], part[1], part[0])), part[2]])
	for i in 32:
		var angle := i * TAU / 32.0
		var radial := Vector3(cos(angle), sin(angle), 0)
		var stud := center + radial * 2.16 + Vector3.BACK * 0.13
		var size := 0.145 if i % 4 == 0 else 0.066
		_slat(stud, Vector3(size, size, 0.09), GILT, PI/4 + angle)
	var shell := SurfaceTool.new()
	shell.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 321:
		var t := float(i) / 320.0
		var angle := (t - 1) * TAU * 2.45 - 0.26
		var radial := Vector3(cos(angle), sin(angle), 0)
		var radius := 1.54 * exp((t - 1) * 2.15)
		for j in 11:
			var bend := PI - j * PI / 10.0
			var groove := 0.5 + 0.5 * cos(TAU * (i / 5.0 + 0.19 * sin(bend)))
			var tube := radius * (0.423 + 0.047 * groove)
			var p := radial * (radius + tube * cos(bend))
			p.z = 0.14 + 0.79 * tube * sin(bend)
			var band := COPPER.lerp(GLAZE, 0.36 + 0.62 * groove)
			shell.set_color(INK.lerp(band, minf(1.0, sin(bend) * 1.95)))
			shell.add_vertex(p)
			if i < 320 and j < 10:
				var k := i * 11 + j
				for idx in [k, k+11, k+1, k+1, k+11, k+12]:
					shell.add_index(idx)
	# End the outer whorl in a recessed, dark shell mouth.
	var throat := 321 * 11
	shell.set_color(INK)
	shell.add_vertex(Vector3(1.54 * cos(-0.26), 1.54 * sin(-0.26), 0.14))
	for j in 10:
		var tip := 320 * 11 + j
		for idx in [throat, tip + 1, tip]:
			shell.add_index(idx)
	shell.generate_normals()
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.roughness = 0.71
	shell.set_material(material)
	var carving := MeshInstance3D.new()
	carving.mesh = shell.commit()
	carving.position = center + Vector3(-0.27, 0.21, 0)
	add_child(carving)
