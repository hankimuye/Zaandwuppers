extends Node3D
## A pocket-sized translucent squirter. Local origin is the tip of the nozzle.
const PLASTIC := Color("166782aa")
const EDGE := Color("173b50")
const RIM := Color("b77b39")
const GLINT := Color("8ab7bc")
const TRIGGER := Color("dc5b29")
const LENGTH := 0.206
var _water: MeshInstance3D
var _paint := {}


func _ready() -> void:
	# Bright water and the thin feed pipe are visible inside the moulding.
	_water = _rod(Vector3(0, -0.004, 0.133), LENGTH, 0.020, Color("0b9ecd"))
	_rod(Vector3(0, 0.001, 0.124), 0.226, 0.006, Color("92d5da"))
	_rod(Vector3(0, 0.001, 0.009), 0.018, 0.014, EDGE)
	_rod(Vector3(0, 0.001, 0.012), 0.008, 0.016, RIM)
	# The flat top, rounded muzzle and little plug at the back give the toy its outline.
	_mould(Vector3(0, -0.006, 0.148), Vector3(0.058, 0.066, 0.271), PLASTIC)
	_mould(Vector3(0, -0.035, 0.192), Vector3(0.050, 0.030, 0.178), PLASTIC)
	_mould(Vector3(0, 0.002, 0.020), Vector3(0.059, 0.053, 0.007), EDGE)
	_mould(Vector3(0, 0.028, 0.147), Vector3(0.004, 0.003, 0.248), RIM)
	_mould(Vector3(0, 0.031, 0.040), Vector3(0.009, 0.010, 0.018), EDGE)
	_rod(Vector3(0, -0.007, 0.281), 0.021, 0.017, EDGE)
	_rod(Vector3(0, -0.007, 0.293), 0.011, 0.020, RIM)
	_rod(Vector3(0, -0.007, 0.299), 0.003, 0.011, EDGE)
	# Mould seams and pins on the two clear halves.
	for side in [-1, 1]:
		_mould(Vector3(side * 0.025, 0.022, 0.148), Vector3(0.003, 0.003, 0.24), GLINT)
		_mould(Vector3(side * 0.028, -0.024, 0.146), Vector3(0.004, 0.005, 0.24), EDGE)
		for z in [0.043, 0.194, 0.255]:
			var pin := _rod(Vector3(side * 0.029, 0, z), 0.003, 0.006, EDGE)
			pin.rotation = Vector3(0, 0, PI * 0.5)
			var boss := _rod(Vector3(side * 0.031, 0, z), 0.002, 0.004, RIM)
			boss.rotation = pin.rotation
	# Angled handle, open trigger guard and the orange finger lever.
	_mould(Vector3(0, -0.115, 0.244), Vector3(0.054, 0.160, 0.078), PLASTIC, -0.23)
	_mould(Vector3(0, -0.190, 0.262), Vector3(0.057, 0.014, 0.083), EDGE, -0.23)
	_mould(Vector3(0, -0.070, 0.109), Vector3(0.018, 0.057, 0.011), RIM, -0.35)
	_mould(Vector3(0, -0.095, 0.158), Vector3(0.018, 0.011, 0.088), RIM)
	_mould(Vector3(0, -0.062, 0.159), Vector3(0.020, 0.034, 0.028), TRIGGER)
	_mould(Vector3(0, -0.077, 0.163), Vector3(0.020, 0.014, 0.026), TRIGGER, -0.42)


func set_fill(fraction: float) -> void:
	_water.visible = fraction > 0.0
	_water.scale.y = maxf(fraction, 0.001)
	_water.position.z = 0.236 - LENGTH * fraction * 0.5


func _part(mesh: Mesh, at: Vector3, tint: Color) -> MeshInstance3D:
	if not _paint.has(tint):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = tint
		mat.roughness = 0.38
		mat.disable_receive_shadows = true
		mat.emission_enabled = true
		mat.emission = tint
		mat.emission_energy_multiplier = 0.055
		if tint.a < 1.0:
			mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_paint[tint] = mat
	var shape := MeshInstance3D.new()
	shape.mesh = mesh
	shape.material_override = _paint[tint]
	shape.position = at
	shape.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(shape)
	return shape


func _rod(at: Vector3, length: float, radius: float, tint: Color) -> MeshInstance3D:
	var tube := CylinderMesh.new()
	tube.top_radius = radius
	tube.bottom_radius = radius
	tube.height = length
	tube.radial_segments = 16
	tube.rings = 0
	var rod := _part(tube, at, tint)
	rod.rotation.x = PI * 0.5
	return rod


func _mould(at: Vector3, size: Vector3, tint: Color, tilt := 0.0) -> MeshInstance3D:
	# Round off the edges of the large plastic pieces with a single bevel.
	var box := BoxMesh.new()
	box.size = size
	var mesh: Mesh = box
	if size[size.min_axis_index()] > 0.012:
		box.subdivide_width = 2
		box.subdivide_height = 2
		box.subdivide_depth = 2
		var arrays := box.get_mesh_arrays()
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var radius := minf(size[size.min_axis_index()] * 0.24, 0.009)
		var inner := size * 0.5 - Vector3.ONE * radius
		for i in vertices.size():
			var point := vertices[i]
			for axis in 3:
				if absf(point[axis]) < size[axis] * 0.4:
					point[axis] = signf(point[axis]) * inner[axis]
			var base := point.clamp(-inner, inner)
			normals[i] = base.direction_to(point)
			vertices[i] = base + radius * normals[i]
		arrays[Mesh.ARRAY_VERTEX] = vertices
		arrays[Mesh.ARRAY_NORMAL] = normals
		mesh = ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var part := _part(mesh, at, tint)
	part.rotation.x = tilt
	return part
