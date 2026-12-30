@tool
extends RefCounted
## Twin perforated screens, with stationary bearings outside each rotating end plate.
const AXIS := Vector3.BACK
const RADIUS := 5.35
const NAVY := Color("11334b")
const OXIDE := Color("943f29")
const BRASS := Color("e99732")
const RIM := Color("ffcf79")
const BLUE := Color("0d7684")
const PATINA := Color("30ada0")
const IRON := Color("293747")
const SCREEN := """
shader_type spatial;
void fragment() {
	// Staggered punch marks with a turned lip. Average at distance to avoid shimmer.
	vec2 grid = UV * vec2(60.0, 44.0);
	float fw = max(fwidth(grid.x), fwidth(grid.y));
	grid.x += 0.5 * mod(floor(grid.y), 2.0);
	vec2 p = fract(grid) - 0.5;
	float r = length(p);
	float aa = clamp(fw * 0.50, 0.015, 0.20);
	float wall = smoothstep(0.27-aa, 0.27+aa, r);
	float lip = 1.0 - smoothstep(0.27, 0.39+aa, r);
	float bands = sin(6.283185 * UV.y * 4.0);
	vec3 bronze = vec3(0.84, 0.44, 0.16) * (1.0 + 0.12 * bands);
	vec3 metal = mix(vec3(0.07, 0.13, 0.17), bronze + lip * p.y * 0.96, wall);
	metal = mix(metal, bronze * 0.8, smoothstep(0.38, 0.86, fw));
	ALBEDO = OUTPUT_IS_SRGB ? metal : pow(max(metal, vec3(0.0)), vec3(2.2));
	ROUGHNESS = 0.58;
}
"""


# The gate clock stops on pause and at the scorecard. No independent animation timer.
class Drive extends Node3D:
	var rotors: Array[Node3D] = []
	var time := 0.0

	func advance(delta: float) -> void:
		time += delta
		# Ease into counter-rotation at six revolutions per minute.
		var angle := TAU * 0.1 * (time - 0.5 * (1.0 - exp(-2.0 * time)))
		rotors[0].rotation.z = angle
		rotors[1].rotation.z = -angle


func build(host: Node3D) -> void:
	var drive := Drive.new()
	drive.name = &"Trommels"
	host.add_child(drive)
	# Both sides share three draws' worth of geometry and the same cylindrical hull.
	var screen := CylinderMesh.new()
	screen.height = 23.6
	screen.top_radius = 5.0
	screen.bottom_radius = 5.0
	screen.radial_segments = 60
	screen.cap_top = false
	screen.cap_bottom = false
	var brass := ShaderMaterial.new()
	brass.shader = Shader.new()
	brass.shader.code = SCREEN
	screen.material = brass
	var hoops := _rings()
	var spokes := _spokes()
	var drum := CylinderShape3D.new()
	drum.radius = RADIUS
	drum.height = 24.0
	for side in [-1, 1]:
		var ax := Vector3(10 * side, 13, 0)
		var rotor := Node3D.new()
		rotor.position = ax
		drive.add_child(rotor)
		drive.rotors.append(rotor)
		var barrel := MeshInstance3D.new()
		barrel.mesh = screen
		barrel.rotation.x = PI / 2
		rotor.add_child(barrel)
		var rims := MeshInstance3D.new()
		rims.mesh = hoops
		rotor.add_child(rims)
		var fittings := MultiMeshInstance3D.new()
		fittings.multimesh = spokes
		rotor.add_child(fittings)
		var hull := CollisionShape3D.new()
		hull.shape = drum
		hull.position = ax
		hull.rotation.x = PI / 2
		host.add_child(hull)
		_trestle(host, side)
	host.get_node("ExitGate").unlocked_tick.connect(drive.advance)


# Revolve a stepped profile around Z. Each entry gives radius, depth and the
# finish of the facet connecting it to the next station.
func _turn(tool: SurfaceTool, profile: Array, offset: float, face: int) -> void:
	for i in 60:
		var a := Basis(AXIS, face * TAU * i / 60)
		var b := Basis(AXIS, face * TAU * (i + 1) / 60)
		for j in profile.size() - 1:
			var p := Vector3(profile[j][0], 0, offset + face * profile[j][1])
			var q := Vector3(profile[j+1][0], 0, offset + face * profile[j+1][1])
			tool.set_color(profile[j][2])
			for vertex in [a*p, a*q, b*q, a*p, b*q, b*p]:
				tool.add_vertex(vertex)


func _rings() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_smooth_group(-1)
	for z in [-5.9, 0.0, 5.9]:
		_turn(tool, [[4.98, -0.36, OXIDE], [5.17, -0.36, NAVY], [5.17, -0.25, RIM],
				[5.17, -0.17, BLUE], [5.17, 0.17, RIM], [5.17, 0.25, NAVY],
				[5.17, 0.36, OXIDE], [4.98, 0.36, NAVY]], z, 1)
	for face in [-1, 1]:
		_turn(tool, [[4.98, -0.92, OXIDE], [5.30, -0.92, BRASS], [5.30, -0.72, OXIDE],
				[5.30, -0.23, RIM], [5.35, -0.18, BRASS], [5.35, 0.0, RIM],
				[5.18, 0.0, BRASS], [5.10, -0.08, BLUE], [4.53, -0.08, PATINA],
				[4.45, 0.0, BRASS], [4.26, 0.0, OXIDE], [4.26, -0.52, NAVY],
				[0.02, -0.52, NAVY]], face * 12.0, face)
		_turn(tool, [[1.37, -0.51, OXIDE], [1.47, -0.24, BRASS], [1.47, 0.02, RIM],
				[1.28, 0.02, BLUE], [1.28, 0.10, PATINA], [0.64, 0.10, IRON]], face * 12.0, face)
	tool.generate_normals()
	tool.index()
	var enamel := StandardMaterial3D.new()
	enamel.vertex_color_use_as_albedo = true
	enamel.vertex_color_is_srgb = true
	enamel.roughness = 0.51
	tool.set_material(enamel)
	return tool.commit()


func _stamp(parts: Array, frame: Transform3D, point: Vector3, size: Vector3,
		colour: Color, roll := 0.0) -> void:
	var piece := frame.translated_local(point).rotated_local(AXIS, roll)
	parts.append([piece.scaled_local(size), colour])


func _spokes() -> MultiMesh:
	var parts := []
	for i in 60:
		var spoke := Transform3D(Basis(AXIS, i * TAU / 60), Vector3.ZERO)
		if i % 5 == 0:
			_stamp(parts, spoke, Vector3(0, 5.04, 0), Vector3(0.15, 0.16, 22.4), OXIDE)
		for face in [-1, 1]:
			var plate := spoke.translated_local(AXIS * (12.0 * face))
			_stamp(parts, plate, Vector3(0, 4.82, 0), Vector3(0.16, 0.16, 0.19), RIM, PI / 4)
			if i % 6 != 0:
				continue
			# Ten forked vanes. The enamel stripe and bosses turn with the plates.
			_stamp(parts, plate, Vector3(0, 2.86, -0.31 * face), Vector3(0.51, 3.1, 0.52), BLUE)
			_stamp(parts, plate, Vector3(0, 2.86, -0.05 * face), Vector3(0.15, 3.01, 0.11), BRASS)
			for fork in [-1, 1]:
				_stamp(parts, plate, Vector3(0.36 * fork, 3.83, -0.27 * face),
						Vector3(0.22, 1.43, 0.33), PATINA, -fork * 0.61)
			_stamp(parts, plate, Vector3(0, 3.15, 0.04 * face), Vector3(0.46, 0.46, 0.14), BRASS, PI/4)
			_stamp(parts, plate, Vector3(0, 3.15, 0.13 * face), Vector3(0.22, 0.22, 0.07), RIM, PI/4)
			_stamp(parts, plate, Vector3(0, 1.10, 0.13 * face), Vector3(0.16, 0.16, 0.09), RIM)
	var data := MultiMesh.new()
	var paint := StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo = true
	paint.roughness = 0.55
	data.mesh = BoxMesh.new()
	data.mesh.material = paint
	data.transform_format = MultiMesh.TRANSFORM_3D
	data.use_colors = true
	data.instance_count = parts.size()
	for i in parts.size():
		data.set_instance_transform(i, parts[i][0])
		data.set_instance_color(i, parts[i][1])
	return data


func _brace(host: Node3D, base: Vector3, end: Vector3, width: float, finish: Color) -> void:
	var delta := end - base
	var pitch := atan2(-delta.x, delta.y)
	var size := Vector3(width, delta.length(), 0.78)
	var timber := BoxShape3D.new()
	timber.size = size
	var hull := CollisionShape3D.new()
	hull.shape = timber
	hull.position = base + delta * 0.5
	hull.rotation.z = pitch
	host.add_child(hull)
	host._slat(hull.position, size, host.OAK, pitch)
	for at in [0.16, 0.74]:
		var band: Vector3 = base + delta * at
		host._slat(band, Vector3(width + 0.12, 0.52, 0.87), finish, pitch)
		host._slat(band, Vector3(width + 0.16, 0.12, 0.96), RIM, pitch)


func _trestle(host: Node3D, side: int) -> void:
	var finish: Color = host.GREEN if side < 0 else host.RUST
	var x := 14.0 * side
	for face in [-1, 1]:
		var foot := Vector3(x, 0, 11.0 * face)
		var post := BoxShape3D.new()
		post.size = Vector3(2.4, 6.8, 2.4)
		host._collision(foot + Vector3.UP * 3.4, post)
		host._slat(foot + Vector3.UP * 3.4, Vector3(2.24, 6.8, 2.24), host.OIL)
		for s in [-1, 1]:
			for t in [-1, 1]:
				host._slat(foot + Vector3(s * 0.91, 3.4, t * 0.91), Vector3(0.51, 6.8, 0.51), host.OAK)
		for y in [0.57, 5.91]:
			host._slat(foot + Vector3.UP * y, Vector3(2.4, 1.1, 2.4), finish)
			for h in [-0.42, 0.42]:
				host._slat(foot + Vector3.UP * (y + h), Vector3(2.43, 0.11, 2.43), BRASS)
			host._slat(foot + Vector3.UP * y, Vector3(0.43, 0.43, 2.44), RIM, PI / 4)
			host._slat(foot + Vector3.UP * y, Vector3(2.44, 0.43, 0.43), RIM, 0, PI / 4)
		var top := Vector3(x, 6.85, 11.93 * face)
		host._block(top, Vector3(3.2, 0.8, 5.2), host.OIL, true)
		host._slat(top, Vector3(3.23, 0.21, 5.24), finish)
		# Cantilever each pillow block past the mouth, clear of the spinning rim.
		var z: float = 13.46 * face
		var axle := Vector3(10 * side, 13, z)
		_brace(host, Vector3(x, 7, z), axle, 0.90, finish)
		_brace(host, Vector3(x - 1.19 * side, 7, z), Vector3(8.33 * side, 11.94, z), 0.62, finish)
		host._block(Vector3(10.0 * side, 11.94, z), Vector3(4.08, 0.51, 1.20), IRON, true)
		host._slat(Vector3(10.0 * side, 12.19, z), Vector3(3.84, 0.14, 1.27), BRASS)
		for ring in [[-0.80, 1.33, 2.3, IRON], [0.0, 2.18, 1.17, finish], [0.58, 1.86, 0.23, RIM],
				[0.73, 1.49, 0.19, OXIDE], [0.86, 1.16, 0.22, BRASS], [1.02, 0.68, 0.17, NAVY]]:
			var at: Vector3 = axle + AXIS * (face * ring[0])
			var frame := Transform3D(Basis(Vector3.RIGHT, PI / 2), at)
			host._bands.append([frame.scaled_local(Vector3(ring[1], ring[2], ring[1])), ring[3]])
		var bearing := CylinderShape3D.new()
		bearing.radius = 1.01
		bearing.height = 2.4
		var hull := CollisionShape3D.new()
		hull.position = axle - AXIS * (0.21 * face)
		hull.rotation.x = PI / 2
		hull.shape = bearing
		host.add_child(hull)
