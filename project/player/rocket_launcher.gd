extends "res://player/barrel_model.gd"
## A toy rocket tube with three swept fins and a two-shot water sleeve.
const INK := Color("103554")
const CORAL := Color("ff4046")
const RED := Color("c91942")
const ORANGE := Color("ff751b")
const GOLD := Color("ffd42b")
const CREAM := Color("fff3d4")
const WATER := Color("18dbea")
const START := 0.136
const END := 0.282


func _ready() -> void:
	# A recessed water port opens in the rounded nose.
	var body := _shell([
		[0.045, 0.001, INK], [0.045, 0.027, WATER], [0.042, 0.036, INK],
		[0.006, 0.041, INK], [0.000, 0.047, GOLD], [0.000, 0.055, ORANGE],
		[0.006, 0.061, GOLD], [0.020, 0.064, ORANGE], [0.025, 0.067, INK],
		[0.037, 0.076, CREAM], [0.060, 0.087, CORAL], [0.084, 0.092, CORAL],
		[0.108, 0.092, CORAL], [0.119, 0.092, CREAM], [0.126, 0.088, INK],
		[0.131, 0.081, RED], [START, 0.069, INK],
		# The middle rib covers the waterline when one rocket remains.
		[0.202, 0.069, INK], [0.204, 0.080, INK], [0.207, 0.081, CREAM],
		[0.211, 0.081, CREAM], [0.214, 0.080, CREAM], [0.216, 0.069, INK],
		[END, 0.069, INK], [0.288, 0.089, INK], [0.300, 0.089, CREAM],
		# The cap flares out around a recessed, concentric pressure valve.
		[0.307, 0.093, CORAL], [0.334, 0.093, CORAL], [0.340, 0.088, RED],
		[0.344, 0.081, INK], [0.349, 0.081, INK], [0.363, 0.091, CORAL],
		[0.373, 0.091, CORAL], [0.380, 0.084, RED], [0.380, 0.066, CREAM],
		[0.369, 0.059, INK], [0.369, 0.039, INK], [0.384, 0.035, ORANGE],
		[0.388, 0.030, GOLD], [0.388, 0.001, CORAL]
	])
	_part(body, Vector3.ZERO)
	_tank(START, END, 0.075, WATER, [Vector3.ZERO])
	var saddle := _shell([
		[0.119, 0.001, INK], [0.141, 0.037, INK], [0.163, 0.037, CORAL],
		[0.285, 0.037, INK], [0.308, 0.044, RED], [0.351, 0.044, CORAL],
		[0.368, 0.032, RED], [0.368, 0.001, INK]
	])
	_part(saddle, Vector3.DOWN * 0.064)
	var fin := _fin()
	for angle: float in [-PI * 0.53, 0.0, PI * 0.53]:
		_part(fin, Vector3.ZERO).rotation.z = angle


func _fin() -> ArrayMesh:
	# One bevelled fin mesh serves the top and both sides of the nose.
	var outline := PackedVector3Array([
		Vector3(0, 0.063, 0.035), Vector3(0, 0.103, 0.063),
		Vector3(0, 0.138, 0.111), Vector3(0, 0.142, 0.129),
		Vector3(0, 0.136, 0.138), Vector3(0, 0.063, 0.118)
	])
	var centre := Vector3(0, 0.103, 0.101)
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var paint := StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo = true
	paint.vertex_color_is_srgb = true
	paint.disable_receive_shadows = true
	paint.roughness = 0.28
	surface.set_material(paint)
	for side: int in [-1, 1]:
		var offset := Vector3.RIGHT * 0.011 * side
		for i in outline.size():
			var a := outline[i]
			var b := outline[(i + 1) % outline.size()]
			if side > 0:
				var swap := a
				a = b
				b = swap
			var c := b.lerp(centre, 0.20) + offset
			var d := a.lerp(centre, 0.20) + offset
			surface.set_color(CREAM if i < 2 else ORANGE)
			for vertex in [a, b, c, a, c, d]:
				surface.add_vertex(vertex)
			surface.set_color(GOLD)
			for vertex in [d, c, centre + offset]:
				surface.add_vertex(vertex)
	surface.generate_normals()
	return surface.commit()
