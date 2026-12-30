@tool
extends RefCounted
## Two pieces of hard cover. All stone dressings and ironwork join the yard batches.
const BRICK := Color("ac5336")
const SOOT := Color("302423")
const STONE := Color("c98d56")
const IRON := Color("343437")


func build(yard: Node3D, center: Vector3) -> void:
	var brick := ShaderMaterial.new()
	brick.shader = yard.MASONRY
	brick.set_shader_parameter("tint", BRICK)
	yard._block(center + Vector3.UP * 2.2, Vector3.ONE * 4.4, BRICK, true).material_override = brick
	yard._block(center + Vector3.UP * 5.96, Vector3(2.2, 3.12, 2.2), BRICK, true).material_override = brick
	# Stepped plinth, corbelled shoulder and a soot-blackened chimney rim.
	for row in [
		[0.15, 4.64, 0.30, STONE], [0.36, 4.55, 0.13, SOOT],
		[3.80, 4.53, 0.16, IRON], [4.07, 4.74, 0.25, STONE], [4.30, 4.49, 0.22, yard.SALT],
		[4.55, 2.68, 0.30, STONE], [4.80, 2.45, 0.22, BRICK],
		[5.01, 2.33, 0.18, IRON], [6.79, 2.33, 0.18, IRON],
		[6.95, 2.42, 0.14, STONE], [7.21, 2.51, 0.38, SOOT],
		[7.46, 2.62, 0.17, STONE], [7.55, 1.93, 0.03, SOOT],
	]:
		yard._slat(center + Vector3.UP * row[0], Vector3(row[1], row[2], row[1]), row[3])
	for i in 4:
		var angle := i * PI / 2
		var out := Vector3.BACK.rotated(Vector3.UP, angle)
		var along := Vector3.RIGHT.rotated(Vector3.UP, angle)
		for side in [-1, 1]:
			var foot: Vector3 = center + out * 2.23 + along * side * 1.99
			yard._slat(foot + Vector3.UP * 2.10, Vector3(0.22, 3.39, 0.08), IRON, 0, 0, angle)
			for y in [0.59, 2.10, 3.64]:
				yard._slat(foot + Vector3.UP * y + out * 0.04, Vector3.ONE * 0.094, yard.BRASS, PI/4, 0, angle)
		for j in range(-2, 3):
			yard._slat(center + out * 1.25 + along * j * 0.51 + Vector3.UP * 7.2,
					Vector3(0.23, 0.37, 0.10), BRICK, 0, 0, angle)
	_mouth(yard, center + Vector3(0, 1.8, 2.21))


func _mouth(yard: Node3D, at: Vector3) -> void:
	for side in [-1, 1]:
		for i in 3:
			yard._slat(at + Vector3(1.49*side, -0.21-i*0.43, 0.09), Vector3(0.41, 0.416, 0.19),
					yard.SALT if i % 2 else STONE)
	for i in range(-8, 9):
		var a := i * PI / 17
		yard._slat(at + Vector3(1.49*sin(a), 1.49*cos(a), 0.09),
				Vector3(0.278, 0.63 if i == 0 else 0.42, 0.20), yard.SALT if i % 2 == 0 else STONE, -a)
	yard._slat(at + Vector3(0, -1.29, 0.11), Vector3(3.6, 0.21, 0.23), STONE)
	for i in range(-5, 6):
		var x := 0.24 * i
		var h := 1.24 + sqrt(1.31*1.31 - x*x)
		yard._slat(at + Vector3(x, h/2 - 1.24, 0.10), Vector3(0.059, h, 0.08), SOOT)
	for y in [-0.83, 0.0]:
		yard._slat(at + Vector3(0, y, 0.16), Vector3(2.62, 0.092, 0.085), IRON)
	# A single opaque card lights the firebox without particles or a dynamic light.
	var fire := MeshInstance3D.new()
	var face := QuadMesh.new()
	face.size = Vector2.ONE * 2.64
	var paint := ShaderMaterial.new()
	paint.shader = Shader.new()
	paint.shader.code = """
shader_type spatial;
render_mode unshaded;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	if (length(vec2(p.x, min(p.y, 0.0))) > 1.0) discard;
	vec2 q = p * vec2(3.6, 8.0);
	q.x += 0.5 * floor(q.y);
	vec2 cell = floor(q);
	float ash = fract(sin(dot(cell, vec2(17.7, 5.3))) * 1073.1);
	vec2 edge = abs(fract(q) - 0.5);
	float joint = smoothstep(0.39, 0.49, max(edge.x, edge.y));
	float glow = max(0.0, 1.0 - 0.76 * length((p - vec2(0.0, 0.61)) * vec2(1.0, 0.87)));
	float heat = pow(glow, 1.6) * (0.70 + ash * 0.48 + joint * 0.22);
	// The hot seams of broken coals catch the light at the foot of the grate.
	vec2 coals = p * vec2(6.0, 11.0) + 0.26 * sin(p.yx * vec2(29.0, 16.0));
	float seam = smoothstep(0.24, 0.50, length(fract(coals) - 0.5));
	heat += (seam - 0.29) * glow * smoothstep(0.46, 0.72, p.y + 0.08 * sin(p.x * 18.0));
	ALBEDO = vec3(0.022, 0.009, 0.005) + vec3(2.0*heat, 0.8*heat*heat, 0.12*heat*heat*heat);
}
"""
	face.material = paint
	fire.mesh = face
	fire.position = at
	yard.add_child(fire)
