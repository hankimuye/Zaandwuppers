@tool
extends RefCounted
## Tile stock below, two rows of glazed ware above. Reuse one rack builder per yard.
const LAPIS := Color("254b77")
const OCHRE := Color("d7993e")
const IVORY := Color("ffe3af")
const CLAY := Color("ac4e2f")
const SIZE := Vector3(5, 2.3, 1.6)
var _ware := {}


func build(yard: Node3D, foot: Vector3, yaw: float, blue: bool) -> void:
	var frame := Transform3D(Basis(Vector3.UP, yaw), foot)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = SIZE
	shape.shape = box
	shape.transform = frame.translated_local(Vector3.UP * SIZE.y/2)
	yard.add_child(shape)
	for side in [-1, 1]:
		for end in [-1, 1]:
			var leg := Vector3(2.37 * end, 0, 0.67 * side)
			yard._slat(frame * (leg + Vector3.UP * 1.15), Vector3(0.19, 2.3, 0.19), yard.OIL, 0, 0, yaw)
			for y in [0.14, 0.95, 2.18]:
				yard._slat(frame * (leg + Vector3.UP * y), Vector3(0.24, 0.17, 0.24), yard.IRON, 0, 0, yaw)
				yard._slat(frame * (leg + Vector3.UP * y), Vector3(0.065, 0.065, 0.26), yard.BRASS, PI/4, 0, yaw)
		for column in 7:
			var count := 5 + posmod(2 * column + side + int(blue), 3)
			for i in count:
				var offset := 0.016 * sin(column * 13 + side * 7 + i * 5)
				var tile := Vector3((column - 3) * 0.64 + offset, 0.247 + i * 0.093, side * 0.38)
				var colour := CLAY.lightened(0.055 * posmod(column + i * 2, 4))
				if i == count - 1 and (column + side) % 3 == 0:
					colour = LAPIS if blue else OCHRE
				yard._slat(frame * tile, Vector3(0.59, 0.087, 0.72), colour, 0, 0, yaw + offset * 2.0)
	for y in [0.14, 0.95, 2.24]:
		yard._slat(frame * (Vector3.UP * y), Vector3(5, 0.12, 1.6), yard.OAK, 0, 0, yaw)
		yard._slat(frame * (Vector3.UP * (y + 0.033)), Vector3(5, 0.036, 1.605), yard.SALT, 0, 0, yaw)
	# Narrow wooden divider through the middle makes the rack solid cover from either side.
	yard._slat(frame * Vector3(0, 1.13, 0), Vector3(4.83, 2.08, 0.055), yard.OIL, 0, 0, yaw)
	if not _ware.has(blue):
		_ware[blue] = _glaze(blue)
	var pots := MeshInstance3D.new()
	pots.mesh = _ware[blue]
	pots.transform = frame
	yard.add_child(pots)


func _glaze(blue: bool) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_smooth_group(-1)
	var glaze := StandardMaterial3D.new()
	glaze.roughness = 0.29
	glaze.vertex_color_use_as_albedo = true
	tool.set_material(glaze)
	var colours := [LAPIS, IVORY, LAPIS, OCHRE, IVORY, LAPIS] if blue else [CLAY, OCHRE, IVORY, CLAY, LAPIS, OCHRE]
	for side in [-1, 1]:
		for i in 6:
			var k := posmod(i + 2 * side, 6)
			var tint: Color = colours[k]
			var trim := LAPIS if tint == IVORY else IVORY
			var height := 1.12 if k % 2 else 0.76 + k * 0.044
			var at := Vector3((i - 2.5) * 0.745, 1.01, 0.404 * side)
			var pose := Basis(Vector3.UP, sin(i * 3.4 + side) * 0.42).scaled(Vector3(1, height, 1))
			_jar(tool, Transform3D(pose, at), tint, trim, k % 2 == 1)
	tool.generate_normals()
	tool.index()
	return tool.commit()


func _jar(tool: SurfaceTool, frame: Transform3D, tint: Color, trim: Color, handles: bool) -> void:
	var neck := 0.116 if handles else 0.209
	var belly := 0.298 if handles else 0.34
	var foot := CLAY.darkened(0.24)
	var last := PackedVector3Array()
	# Each row gives the height, radius, enamel below it and offset on alternate spokes.
	for row in [
		[0, 0.15, foot, 0], [0.056, 0.17, foot, 0], [0.08, 0.146, OCHRE, 0],
		[0.31, belly * 0.89, tint, 0], [0.37, belly * 0.94, trim, 0],
		[0.48, belly, tint, 0.094], [0.54, belly, trim, 0.094],
		[0.69, belly * 0.93, tint, 0], [0.72, belly * 0.89, OCHRE, 0],
		[0.82, neck, tint, 0], [0.924, neck, trim, 0], [0.95, neck + 0.042, tint, 0],
		[1, neck + 0.042, tint, 0], [1, neck - 0.012, OCHRE, 0],
		[0.87, neck - 0.014, foot, 0], [0.87, 0.0, Color("331d1a"), 0],
	]:
		var ring := PackedVector3Array()
		for j in 16:
			var a := j * TAU/16
			ring.append(frame * Vector3(row[1] * sin(a), row[0] + row[3] * (j % 2), row[1] * cos(a)))
		_strip(tool, last, ring, row[2])
		last = ring
	if handles:
		for side in [-1, 1]:
			_handle(tool, frame, side, tint)


func _handle(tool: SurfaceTool, frame: Transform3D, side: int, tint: Color) -> void:
	var last := PackedVector3Array()
	# The narrow loop joins the shoulder to the lip.
	for i in 8:
		var a := i * PI/7
		var center := Vector3(side * (0.254 - 0.134 * i/7 + 0.14 * sin(a)), 0.695 + 0.22 * i/7, 0)
		var normal := Vector3(0.22, side * (0.134 - 0.14 * PI * cos(a)), 0).normalized()
		var ring := PackedVector3Array()
		for j in 5:
			var b := j * TAU/5
			ring.append(frame * (center + 0.034 * (Vector3.BACK * cos(b) + normal * sin(b))))
		_strip(tool, last, ring, tint)
		last = ring


func _strip(tool: SurfaceTool, low: PackedVector3Array, high: PackedVector3Array, paint: Color) -> void:
	tool.set_color(paint)
	for i in low.size():
		var j := (i + 1) % low.size()
		if high[i] != high[j]:
			tool.add_vertex(low[i])
			tool.add_vertex(high[i])
			tool.add_vertex(high[j])
		tool.add_vertex(low[i])
		tool.add_vertex(high[j])
		tool.add_vertex(low[j])
