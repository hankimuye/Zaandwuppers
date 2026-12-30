@tool
extends "res://levels/courtyard.gd"
## A level test strip between two rows of toy stalls. All dimensions in metres.
const MILK := Color("fff4cf")
const TOMATO := Color("eb493b")
const LAGOON := Color("008ea7")
const LEMON := Color("ffcb29")
const SKY := Color("40cfdb")
const STRIPES := [TOMATO, LAGOON, Color("7b57b3"), Color("eb8025")]
var _trim := []
var _buckets := []
var _bands := []


func _ready() -> void:
	$ExitGate.position.z = 14
	# Cool paving separates the small golden creatures from the street.
	var street := _block(Vector3(0, -0.25, 0), Vector3(24, 0.5, 28), FLOOR, true)
	var paving := street.mesh.material as ShaderMaterial
	paving.set_shader_parameter("tint", Color("84b3b3"))
	_perimeter()
	for side in [-1, 1]:
		_counter(side)
		for row in 3:
			_stall(side, (row - 1) * 8, STRIPES[row + int(side > 0)])
		_pennants(Vector3(side * 12, 5.4, -1), Vector3(0, 5.35, -14))
		_pennants(Vector3(side * 12, 5.4, 7), Vector3(0, 5.35, 14))
	# Screen the west pearl. Slip around the crates or soak a way through.
	_crate(&"StockLeft", Vector3(-8.86, 0, -6.9), 1.56)
	_crate(&"StockRight", Vector3(-7.24, 0, -6.9), 1.56)
	_landmark()
	_batch(BoxMesh.new(), _trim)
	_batch(_drum(0.37), _buckets)
	_batch(_drum(0.5), _bands)


func _perimeter() -> void:
	_block(Vector3(0, 2.5, -14.4), Vector3(25.6, 5, 0.8), SAND, true)
	for side in [-1, 1]:
		_block(Vector3(side * 12.4, 2.5, 0), Vector3(0.8, 5, 28), SAND, true)
		_block(Vector3(side * 7.1, 2.5, 14.4), Vector3(11.4, 5, 0.8), SAND, true)
		_block(Vector3(side * 1.6, 1.5, 15), Vector3(0.4, 3, 1.2), SAND, true)
		_banner(Vector3(side * 4.1, 4.47, 13.95), 1.7, TEAL, -1)
		_banner(Vector3(side * 6.1, 4.47, -13.95), 1.7, TOMATO)
		_slat(Vector3(12.4 * side, 5, 0), Vector3(1.1, 0.3, 28), CREAM)
		_slat(Vector3(0, 5, 14.4 * side), Vector3(25.6, 0.3, 1.1), CREAM)
		_slat(Vector3(0, 4.61, 14.4 * side), Vector3(25.6, 0.34, 0.94), DEEP)
		_slat(Vector3(6.8 * side, 0.005, 0), Vector3(0.10, 0.01, 28), MILK)
		_slat(Vector3(7.05 * side, 0.005, 0), Vector3(0.28, 0.01, 28), TEAL)
		for i in range(-6, 7):
			_slat(Vector3(i * 2, 5.51, side * 14.4), Vector3(1.14, 0.76, 0.88), CREAM)
			_slat(Vector3(side * 12.4, 5.51, i * 2), Vector3(0.88, 0.76, 1.14), CREAM)
	_block(Vector3(0, 4, 14.4), Vector3(2.8, 2, 0.8), SAND, true)
	_block(Vector3(0, -0.25, 14.8), Vector3(3.6, 0.5, 1.6), FLOOR, true)
	_block(Vector3(0, 1.5, 15.6), Vector3(3.6, 3, 0.2), SAND, true)


func _counter(side: int) -> void:
	var x := 4.1 * side
	_block(Vector3(x, 0.65, 5), Vector3(2.5, 1.3, 1.6), DEEP, true)
	for s in [-1, 1]:
		var z: float = 5.0 + s * 0.81
		for i in range(-4, 5):
			_slat(Vector3(x + i * 0.27, 0.66, z), Vector3(0.25, 0.94, 0.03),
					TEAL if i % 2 else LAGOON)
		_slat(Vector3(x, 0.65, z + s * 0.03), Vector3(0.57, 0.57, 0.05), MILK, PI/4)
		_slat(Vector3(x, 0.65, z + s * 0.06), Vector3(0.37, 0.37, 0.06), TOMATO, PI/4)
	for y in [0.14, 1.12]:
		_slat(Vector3(x, y, 5), Vector3(2.55, 0.10, 1.68), LEMON)
	_slat(Vector3(x, 1.25, 5), Vector3(2.6, 0.11, 1.7), MILK)


func _stall(side: int, z: float, paint: Color) -> void:
	var x := side * 10.9
	_block(Vector3(x, 0.59, z), Vector3(2.2, 1.18, 6.4), TEAL, true)
	_slat(Vector3(x, 1.15, z), Vector3(2.34, 0.09, 6.52), MILK)
	_slat(Vector3(x, 0.57, z), Vector3(2.24, 0.31, 6.44), paint)
	for s in [-1, 1]:
		_block(Vector3(side * 9.91, 2.31, z + s * 3.04), Vector3(0.18, 2.26, 0.18), TIMBER, true)
	for i in range(-5, 6):
		var tint := paint if i % 2 == 0 else MILK
		var dz := z + 0.61 * i
		_slat(Vector3(side * 10.56, 3.65, dz), Vector3(3.14, 0.13, 0.61), tint, side * 0.28)
		_slat(Vector3(side * 9.09, 3.04, dz), Vector3(0.13, 0.42, 0.61), tint)
		_slat(Vector3(side * 9.09, 2.86, dz), Vector3(0.13, 0.43, 0.43), tint, 0, PI/4)
	for i in range(-2, 3):
		var dye: Color = [LEMON, TOMATO, SKY, LAGOON, LEMON][i + 2]
		var p := Vector3(10.45 * side, 1.2, z + i * 1.13)
		_pail(p, 0.83 if i % 2 else 0.68, dye, -side * PI/2)
		if i % 2 == 0:
			# A toy shovel sticking out of the bucket.
			var shaft := p + Vector3(0, 0.84, 0)
			_slat(shaft, Vector3(0.07, 1.06, 0.074), MILK, 0, 0.29)
			_slat(shaft + Vector3(0, 0.57, 0.17), Vector3(0.09, 0.31, 0.26), paint, 0, 0.29)


func _landmark() -> void:
	# Stacked sand pails beyond the wall frame the mosaic at the end of the lane.
	_block(Vector3(0, 2.7, -17), Vector3(5.6, 5.4, 5.6), SAND)
	_pail(Vector3(0, 5.4, -17), 5.0, TOMATO)
	_pail(Vector3(-0.4, 8.73, -17), 3.78, LAGOON)
	_pail(Vector3(0.07, 11.25, -17), 2.76, LEMON)
	_slat(Vector3(0.1, 13.9, -17), Vector3(0.1, 2.7, 0.1), TIMBER)
	_triangle(Vector3(0.1, 15.2, -17), Vector3(2.4, 14.65, -17), Vector3(0.1, 14.1, -17), TOMATO)
	var at := Vector3(0, 0, -10.4)
	for i in 3:
		var width := 3.82 - i * 0.22
		var tone: Color = [TEAL, MILK, DEEP][i]
		_bands.append([Transform3D(Basis.from_scale(Vector3(width, 0.012, width)),
				at + Vector3.UP * (0.002 + 0.003 * i)), tone])
	for i in 12:
		var angle := i * TAU / 12.0
		_slat(at + Vector3(sin(angle), 0.016, cos(angle)) * 1.32,
				Vector3(0.18, 0.01, 0.46 if i % 2 else 0.72), LEMON, 0, 0, angle)


# Pails on sale at the stalls share their shape and swinging bail with the landmark.
func _pail(at: Vector3, width: float, paint: Color, yaw := 0.0) -> void:
	var frame := Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * width), at)
	_buckets.append([frame.scaled_local(Vector3(1, 0.65, 1)).translated(Vector3.UP * width * 0.325), paint])
	for i in 3:
		var d: float = [1.03, 1.08, 0.94][i]
		var y: float = [0.57, 0.63, 0.66][i]
		var tone: Color = [MILK, paint, DEEP][i]
		_bands.append([frame.translated_local(Vector3.UP * y).scaled_local(Vector3(d, 0.055, d)), tone])
	# The handle bows forward to wrap around the tapered sides.
	var prev := Vector3(0.496, 0.52, 0)
	for i in range(1, 13):
		var a := PI * i / 12.0
		var p := Vector3(0.496 * cos(a), 0.52 - 0.32 * sin(a), 0.49 * sin(a))
		var basis := Basis.looking_at(p - prev, Vector3.UP)
		var size := Vector3(0.055, 0.055, prev.distance_to(p) + 0.008)
		_trim.append([frame * Transform3D(basis.scaled_local(size), (p + prev) / 2), MILK])
		prev = p


func _slat(at: Vector3, size: Vector3, paint: Color, roll := 0.0, pitch := 0.0, yaw := 0.0) -> void:
	var basis := Basis.from_euler(Vector3(pitch, yaw, roll))
	_trim.append([Transform3D(basis.scaled_local(size), at), paint])


func _drum(bottom: float) -> CylinderMesh:
	var mesh := CylinderMesh.new()
	mesh.bottom_radius = bottom
	mesh.top_radius = 0.5
	mesh.height = 1.0
	mesh.radial_segments = 20
	return mesh


# One draw per kind of static detail. Only walls, posts and counters need physics.
func _batch(mesh: PrimitiveMesh, items: Array) -> void:
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	mesh.material = material
	var data := MultiMesh.new()
	data.mesh = mesh
	data.transform_format = MultiMesh.TRANSFORM_3D
	data.use_colors = true
	data.instance_count = items.size()
	for i in items.size():
		data.set_instance_transform(i, items[i][0])
		data.set_instance_color(i, items[i][1])
	var node := MultiMeshInstance3D.new()
	node.multimesh = data
	add_child(node)
	items.clear()
