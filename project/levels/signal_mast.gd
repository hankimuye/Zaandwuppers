@tool
extends RefCounted
## The mast carries a split sun flag above an open lantern. Only the stone drum
## needs collision on the court. The lookout and halyards are out of reach.
const SILK := preload("res://levels/pennant_silk.gdshader")
const ROYAL := Color("183e80")
const BLUE := Color("2866a4")
const RED := Color("ba4122")
const HONEY := Color("ef9e26")
const GILT := Color("ffd56d")
const IVORY := Color("ffdfaa")
const EBONY := Color("381f26")
var _fabric := ShaderMaterial.new()
var _vertices := 0


func _init() -> void:
	_fabric.shader = SILK


func build(host: Node3D, base: Vector3) -> void:
	var wall := CylinderMesh.new()
	wall.height = 11.0
	wall.top_radius = 3.05
	wall.bottom_radius = 3.18
	wall.radial_segments = 32
	wall.material = host._material(host.SAND)
	var drum := MeshInstance3D.new()
	drum.mesh = wall
	drum.position = base + Vector3.UP * 5.5
	host.add_child(drum)
	var shell := CylinderShape3D.new()
	shell.height = 11.5
	shell.radius = 3.43
	host._collision(base + Vector3.UP * 5.75, shell)
	for ring in [[0.21, 6.92, 0.42, IVORY], [0.56, 6.76, 0.28, ROYAL],
			[0.81, 6.65, 0.21, HONEY], [1.08, 6.44, 0.34, EBONY],
			[1.31, 6.54, 0.12, IVORY], [9.66, 6.34, 0.34, EBONY],
			[10.12, 6.68, 0.59, BLUE], [10.51, 7.03, 0.19, GILT],
			[10.83, 7.33, 0.45, IVORY], [11.12, 7.08, 0.14, EBONY]]:
		host._ring(base + Vector3.UP * ring[0], ring[1], ring[2], ring[3])
	var cloth := SurfaceTool.new()
	cloth.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 8:
		var yaw := TAU * i / 8.0
		var out := Vector3.BACK.rotated(Vector3.UP, yaw)
		var across := Vector3.RIGHT.rotated(Vector3.UP, yaw)
		if i % 2:
			var slot := base + out * 3.10 + Vector3.UP * 6
			host._slat(slot, Vector3(0.43, 3.36, 0.13), EBONY, 0, 0, yaw)
			for side in [-1, 1]:
				host._slat(slot + Vector3.UP * side * 1.70, Vector3(0.96, 0.24, 0.32), IVORY, 0, 0, yaw)
		else:
			var top := base + out * 3.24 + Vector3.UP * 9.36
			host._slat(top, Vector3(3.27, 0.14, 0.15), HONEY, 0, 0, yaw)
			_panel(cloth, top, Vector3.DOWN * 7.68, across * 2.97, RED if i % 4 else ROYAL, 1)
			_sun(host, top + Vector3.DOWN * 2.95 + out * 0.09, out, across, yaw)
	_lantern(host, base)
	var pole := base + Vector3.UP * 23.27
	var fly := Vector3(0.68, 0, 0.73).normalized()
	_panel(cloth, pole + Vector3.DOWN * 2.26, fly * 11.48, Vector3.DOWN * 4.52, ROYAL, 2)
	_panel(cloth, pole + Vector3.DOWN * 5.33, fly * 8.36, Vector3.DOWN * 0.89, RED, 0)
	_finish(host, cloth)


func _sun(host: Node3D, center: Vector3, out: Vector3, across: Vector3, yaw: float) -> void:
	for rim in [[2.34, 0.0, EBONY], [2.24, 0.04, GILT], [2.09, 0.08, ROYAL],
			[1.08, 0.12, HONEY], [0.86, 0.16, GILT]]:
		var frame := Basis(Quaternion(Vector3.UP, out)).scaled_local(Vector3(rim[0], 0.07, rim[0]))
		host._bands.append([Transform3D(frame, center + out * rim[1]), rim[2]])
	for i in 12:
		var a := TAU * i / 12.0
		var point := center + (across * sin(a) + Vector3.UP * cos(a)) * 0.79 + out * 0.14
		host._slat(point, Vector3(0.136, 0.39, 0.076), GILT, -a, 0, yaw)


func _lantern(host: Node3D, base: Vector3) -> void:
	for rim in [[11.36, 6.9, 0.36, ROYAL], [11.61, 6.94, 0.16, HONEY],
			[13.38, 2.46, 3.54, EBONY], [13.42, 2.55, 2.56, HONEY],
			[14.61, 6.0, 0.33, RED], [14.88, 6.61, 0.23, EBONY],
			[15.11, 6.49, 0.22, GILT], [16.82, 2.05, 0.58, HONEY],
			[17.23, 1.81, 0.32, GILT], [20.52, 0.32, 6.54, EBONY],
			[23.51, 0.57, 0.68, HONEY], [23.88, 0.74, 0.26, GILT]]:
		host._ring(base + Vector3.UP * rim[0], rim[1], rim[2], rim[3])
	for i in 8:
		var yaw := TAU * i / 8.0
		var out := Vector3.BACK.rotated(Vector3.UP, yaw)
		var foot := base + Vector3.UP * 11.68 + out * 2.53
		host._slat(foot + Vector3.UP * 1.44, Vector3(0.44, 2.98, 0.44), IVORY, 0, 0, yaw)
		for h in [0.18, 2.66]:
			host._slat(foot + Vector3.UP * h, Vector3(0.72, 0.42, 0.72), RED, 0, 0, yaw)
		host._slat(foot + Vector3.UP * 1.4 - out * 1.25, Vector3(0.19, 2.75, 0.18), EBONY, 0, 0, yaw)
		host._slat(foot + Vector3.UP * 4.41 - out * 0.51, Vector3(0.15, 3.07, 0.14), GILT, 0, -0.966, yaw)
	var cap := CylinderMesh.new()
	cap.radial_segments = 16
	cap.top_radius = 0.82
	cap.bottom_radius = 3.2
	cap.height = 1.67
	cap.material = host._material(ROYAL)
	var roof := MeshInstance3D.new()
	roof.position = base + Vector3.UP * 16.04
	roof.mesh = cap
	host.add_child(roof)


func line(host: Node3D, a: Vector3, b: Vector3, count: int, length: float, tint: Color) -> void:
	var cloth := SurfaceTool.new()
	cloth.begin(Mesh.PRIMITIVE_TRIANGLES)
	var last := a
	for i in count:
		var t := float(i + 1) / count
		var end := a.lerp(b, t) + Vector3.DOWN * 2.6 * t * (1.0 - t)
		var frame := Basis.looking_at(end - last).scaled_local(Vector3(0.046, 0.046, end.distance_to(last)))
		var center := (last + end) * 0.5
		host._trim.append([Transform3D(frame, center), EBONY])
		var drop := length * (0.78 if i % 2 else 1.0)
		_panel(cloth, center, Vector3.DOWN * drop, (end - last) * 0.65, tint if i % 3 != 1 else IVORY, 0)
		last = end
	_finish(host, cloth)


func _panel(cloth: SurfaceTool, top: Vector3, drop: Vector3, span: Vector3, tint: Color, kind: int) -> void:
	var rows := 20 if kind == 2 else 8
	var cols := 12 if kind == 2 else 6
	var normal := drop.cross(span).normalized()
	var swell := 0.91 if kind == 2 else (0.08 if kind == 1 else 0.18)
	# A regular indexed grid keeps the free edges smooth even on long cables.
	var start := _vertices
	for i in rows + 1:
		var u := float(i) / rows
		for j in cols + 1:
			var v := float(j) / cols
			var notch := 1.0 - 0.29 * (1.0 - absf(2.0*v - 1.0))
			var reach := u - maxf(0.0, (u - 0.5) * 2.0) * (1.0 - notch)
			var point := top + drop * reach + span * (v - 0.5)
			if kind == 2:
				point.y -= 0.42 * u
			cloth.set_color(tint)
			cloth.set_normal(normal)
			cloth.set_uv(Vector2(u, v))
			cloth.set_uv2(Vector2(kind, swell))
			cloth.add_vertex(point)
			_vertices += 1
			if j > 0 and i > 0:
				var a := start + (i-1) * (cols+1) + j - 1
				var b := a + cols + 1
				for index in [a, a+1, b, b, a+1, b+1]:
					cloth.add_index(index)


func _finish(host: Node3D, cloth: SurfaceTool) -> void:
	var visual := MeshInstance3D.new()
	cloth.set_material(_fabric)
	visual.mesh = cloth.commit()
	visual.extra_cull_margin = 1.5
	host.add_child(visual)
	_vertices = 0
