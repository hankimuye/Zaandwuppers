extends StaticBody3D
## A freestanding reservoir. The session checks reach and supplies the water.
const INK := Color("12364b")
const TEAL := Color("087782")
const GOLD := Color("ffb42c")
const WATER := Color("24cfe3")
const FOAM := Color("fff7dd")


func _ready() -> void:
	collision_layer = 1
	var shape := CylinderShape3D.new()
	shape.radius = 0.49
	shape.height = 2.10
	var collider := CollisionShape3D.new()
	collider.position.y = shape.height / 2
	collider.shape = shape
	add_child(collider)

	# Foot, housing, water column and cap.
	_part(0.10, 0.51, 0.20, INK)
	_part(0.21, 0.49, 0.06, GOLD)
	_part(0.49, 0.41, 0.50, TEAL)
	_part(0.76, 0.49, 0.14, INK)
	_part(1.26, 0.43, 0.88, WATER)
	_part(1.64, 0.432, 0.055, Color("98eeed"))
	_part(1.76, 0.48, 0.14, TEAL)
	_part(1.87, 0.48, 0.08, GOLD)
	_part(1.95, 0.42, 0.08, INK)
	_part(2.04, 0.24, 0.12, GOLD)

	# Spout and enamel badge on the +Z side.
	_part(0.54, 0.085, 0.19, GOLD, 0.465, true)
	_part(0.46, 0.066, 0.13, GOLD, 0.526)
	_part(0.39, 0.067, 0.03, INK, 0.526)
	_part(1.25, 0.36, 0.07, FOAM, 0.43, true)
	_part(1.25, 0.32, 0.08, INK, 0.435, true)
	var drop := ImmediateMesh.new()
	drop.surface_begin(Mesh.PRIMITIVE_TRIANGLES, _paint(FOAM))
	drop.surface_set_normal(Vector3.BACK)
	for degrees in range(30, -210, -10):
		drop.surface_add_vertex(Vector3(0, 0.26, 0))
		for angle in [deg_to_rad(degrees), deg_to_rad(degrees - 10)]:
			drop.surface_add_vertex(Vector3(cos(angle), sin(angle), 0) * 0.167 + Vector3.DOWN * 0.055)
	drop.surface_end()
	var icon := MeshInstance3D.new()
	icon.mesh = drop
	icon.position = Vector3(0, 1.25, 0.484)
	add_child(icon)


func _paint(color: Color) -> StandardMaterial3D:
	var paint := StandardMaterial3D.new()
	paint.albedo_color = color
	return paint


func _part(y: float, radius: float, height: float, tint: Color, z := 0.0, forward := false) -> void:
	var mesh := CylinderMesh.new()
	mesh.radial_segments = 32
	mesh.bottom_radius = radius
	mesh.top_radius = radius
	mesh.height = height
	mesh.material = _paint(tint)
	var visual := MeshInstance3D.new()
	visual.mesh = mesh
	visual.position = Vector3(0, y, z)
	if forward:
		visual.rotation.x = PI / 2
	add_child(visual)
