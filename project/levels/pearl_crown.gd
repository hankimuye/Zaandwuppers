@tool
extends RefCounted
## Two fluted valves and a suspended pearl. Everything rides the exit clock.
const FLUTES := 13
const STATIONS := 10 * FLUTES
const RINGS := 24
const HINGE := Vector3(0, 3.34, -2.65)

const SHELL := """
shader_type spatial;
void fragment() {
	// The same radial coordinates run from the coral lining over the
	// folded gilt edge and back along the outside of the valve.
	float r = 1.0 - abs(UV.y - 1.0);
	float crest = 0.5 - 0.5 * cos(6.283185 * 13.0 * UV.x);
	float glaze = smoothstep(0.10, 0.86, crest);
	float line = sin(r * 197.0 + 1.2 * crest);
	vec3 cream = vec3(1.0, 0.91, 0.72);
	vec3 coral = vec3(0.76, 0.18, 0.13);
	vec3 inner = mix(coral, cream, 0.25 * r + 0.72 * glaze);
	vec3 outer = mix(vec3(0.023, 0.11, 0.21), vec3(0.05, 0.65, 0.62), glaze);
	vec3 pigment = UV.y < 1.0 ? inner : outer;
	float thread = smoothstep(0.983, 0.996, crest) * smoothstep(0.08, 0.4, r);
	float gold = max(smoothstep(0.945, 0.967, r), thread);
	gold = max(gold, 1.0 - smoothstep(0.008, 0.016, abs(r - 0.833)));
	float edge = smoothstep(0.96, 0.998, r);
	vec3 leaf = mix(vec3(0.88, 0.41, 0.07), vec3(1.0, 0.88, 0.49), max(edge, glaze));
	vec3 shell = mix(pigment * (1.0 + 0.034 * line), leaf, gold);
	ALBEDO = OUTPUT_IS_SRGB ? shell : pow(shell, vec3(2.2));
	EMISSION = ALBEDO * (0.14 + 0.18 * gold);
	ROUGHNESS = mix(0.54, 0.28, gold);
}
"""
const NACRE := """
shader_type spatial;
render_mode unshaded;
void fragment() {
	// A satin blue shadow, warm reflected light below, and concentric
	// bands of interference at grazing angles. No reflection texture.
	vec3 n = normalize(NORMAL);
	float edge = 1.0 - clamp(dot(n, VIEW), 0.0, 1.0);
	vec3 key = normalize(vec3(-0.42, 0.6, 0.74));
	float k = max(dot(n, key), 0.0);
	vec3 pearl = mix(vec3(0.21, 0.42, 0.65), vec3(1.0, 0.95, 0.86), smoothstep(0.0, 0.96, k));
	pearl += 0.072 * cos(vec3(0.5, 2.5, 4.5) + 18.0 * edge + n.x * 2.0);
	pearl += vec3(0.36, 0.11, 0.03) * smoothstep(0.3, 0.91, -n.y);
	pearl = mix(pearl, vec3(0.9, 1.0, 1.0), 0.83 * smoothstep(0.36, 0.96, edge));
	pearl += vec3(0.63) * smoothstep(0.976, 0.983, k);
	pearl += vec3(0.65) * smoothstep(0.996, 0.999, dot(n, normalize(vec3(-0.095, 0.61, 0.78))));
	ALBEDO = OUTPUT_IS_SRGB ? pearl : pow(pearl, vec3(2.2));
}
"""


class Crown extends Node3D:
	var time := 0.0
	var open_amount := 0.0
	var upper := MeshInstance3D.new()
	var pearl := MeshInstance3D.new()
	var glints := MultiMeshInstance3D.new()

	func advance(delta: float) -> void:
		time += delta
		# Present the pearl to the returning player on the high bridge.
		rotation.y = PI * smoothstep(0.0, 2.6, time)
		open_amount = smoothstep(0.0, 1.65, time)
		upper.rotation.x = lerpf(0.78, 0.025, open_amount)
		var lift := smoothstep(0.30, 1.95, time)
		pearl.position = Vector3(0, 4.61 + lift * (2.46 + 0.18 * sin(2.4 * time)), 2.55)
		glints.position = pearl.position
		glints.visible = lift > 0.01
		for i in glints.multimesh.instance_count:
			var phase := fposmod(time * 0.54 + i * 0.618, 1.0)
			var yaw := i * 2.4 + time * 0.6
			var size := maxf(0.001, lift * pow(sin(phase * PI), 4) * 0.41)
			var at := Vector3(sin(yaw) * 2.66, 4.5 * phase - 1.5, cos(yaw) * 2.52)
			var twinkle := Basis(Vector3.UP, yaw).scaled(Vector3(0.54, 1.0, 0.54) * size)
			glints.multimesh.set_instance_transform(i, Transform3D(twinkle, at))


func build(host: Node3D, at: Vector3) -> void:
	var crown := Crown.new()
	crown.name = &"PearlCrown"
	crown.position = at
	host.add_child(crown)
	_brass(crown, HINGE, 0.63, 0.63, 3.1).rotation.z = PI / 2
	for side in [-1, 1]:
		var rim := _brass(crown, HINGE + Vector3(side * 1.25, 0, 0), 0.75, 0.75, 0.23)
		rim.rotation.z = PI / 2
		rim.mesh.material.albedo_color = Color("964629")
	_brass(crown, Vector3(0, 0.36, 0.64), 1.14, 1.46, 0.72)
	var material := _finish(SHELL)
	var lower := MeshInstance3D.new()
	lower.mesh = _valve(false, material)
	lower.position = HINGE
	lower.rotation.x = 1.74
	crown.add_child(lower)
	crown.upper.mesh = _valve(true, material)
	crown.upper.position = HINGE
	crown.add_child(crown.upper)
	var orb := SphereMesh.new()
	orb.radius = 2.36
	orb.height = 4.72
	orb.material = _finish(NACRE)
	crown.pearl.mesh = orb
	crown.add_child(crown.pearl)
	var stars := MultiMesh.new()
	stars.transform_format = MultiMesh.TRANSFORM_3D
	stars.mesh = _glint()
	stars.instance_count = 9
	crown.glints.multimesh = stars
	crown.glints.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	crown.add_child(crown.glints)
	crown.advance(0.0)
	host.get_node("ExitGate").unlocked_tick.connect(crown.advance)


func _brass(parent: Node3D, at: Vector3, top: float, foot: float, height: float) -> MeshInstance3D:
	var drum := CylinderMesh.new()
	drum.top_radius = top
	drum.bottom_radius = foot
	drum.height = height
	drum.material = StandardMaterial3D.new()
	drum.material.albedo_color = Color("ec9f38")
	drum.material.roughness = 0.36
	var fitting := MeshInstance3D.new()
	fitting.mesh = drum
	fitting.position = at
	parent.add_child(fitting)
	return fitting


func _glint() -> ArrayMesh:
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color("fff0ab")
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var star := SurfaceTool.new()
	star.begin(Mesh.PRIMITIVE_TRIANGLES)
	star.set_material(paint)
	for i in 8:
		var a := Vector3.UP.rotated(Vector3.BACK, i * PI / 4) * (1.0 if i % 2 == 0 else 0.31)
		var b := Vector3.UP.rotated(Vector3.BACK, (i + 1) * PI / 4) * (0.31 if i % 2 == 0 else 1.0)
		for v in [b, a, Vector3.BACK * 0.33, a, b, Vector3.FORWARD * 0.33]:
			star.add_vertex(v)
	return star.commit()


func _finish(code: String) -> ShaderMaterial:
	var paint := ShaderMaterial.new()
	paint.shader = Shader.new()
	paint.shader.code = code
	return paint


func _valve(upper: bool, paint: ShaderMaterial) -> ArrayMesh:
	var sheet := SurfaceTool.new()
	sheet.begin(Mesh.PRIMITIVE_TRIANGLES)
	sheet.set_material(paint)
	var stride := 2 * (RINGS + 1)
	var sign_z := 1.0 if upper else -1.0
	for i in STATIONS + 1:
		var u := float(i) / STATIONS
		var angle := (u - 0.5) * 3.61
		var crest := 0.5 - 0.5 * cos(TAU * FLUTES * u)
		var rim := 0.923 + 0.077 * sqrt(crest)
		var span := 8.02 * sin(angle)
		var reach := (4.74 + 5.59 * cos(angle)) * (1.0 if upper else 0.739)
		for j in stride:
			var inside := j <= RINGS
			var r := float(j if inside else stride - 1 - j) / RINGS
			var t := lerpf(0.03, rim, r)
			var groove := (0.38 - crest) * 0.49 * r
			# Pinch the outer skin into the lining along both sides.
			var wall := 0.0 if inside or i == 0 or i == STATIONS else 0.39
			var cup := 1.88 * sin(PI * r) + groove + wall
			sheet.set_uv(Vector2(u, r if inside else 2.0 - r))
			sheet.add_vertex(Vector3(t * span, t * reach, -sign_z * cup))
			if i == 0 or j == 0:
				continue
			var k := i * stride + j
			var a := k - stride - 1
			var b := k - stride if upper else k - 1
			var c := k - 1 if upper else k - stride
			for ix in [a, b, k, a, k, c]:
				sheet.add_index(ix)
	sheet.generate_normals()
	return sheet.commit()
