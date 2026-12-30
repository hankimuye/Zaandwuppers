@tool
extends StaticBody3D
## A solid lifting shutter. The leaf and its collision share a transform.
## The exit signal supplies only unpaused time after the key is taken.
const SECONDS := 1.8
const BRONZE := Color("bd7535")
const DEEP := Color("103343")
const GOLD := Color("ffbe43")
const MOSS := Color("15646c")
var open_amount := 0.0
var _parts := []


func _ready() -> void:
	var shape := BoxShape3D.new()
	shape.size = Vector3(9, 5, 0.56)
	var solid := CollisionShape3D.new()
	solid.position.y = 2.5
	solid.shape = shape
	add_child(solid)
	_box(Vector3(0, 2.5, 0), Vector3(9, 5, 0.42), DEEP)
	for i in range(-8, 9):
		_box(Vector3(i * 0.52, 2.5, 0), Vector3(0.47, 4.65, 0.48), MOSS)
	for y in [0.19, 0.61, 4.39, 4.81]:
		_box(Vector3(0, y, 0), Vector3(9, 0.2, 0.53), BRONZE)
		for i in range(-6, 7):
			_box(Vector3(i * 0.65, y, 0), Vector3(0.1, 0.1, 0.56), GOLD, PI/4)
	# Repeat the diamond keyhole from the home gate on both sides.
	for side in [-1, 1]:
		var face := Vector3(0, 2.5, side * 0.27)
		for i in 32:
			var a := TAU * i / 32
			var ray := Vector3(sin(a), cos(a), 0)
			_box(face + ray * 1.62, Vector3(0.32, 0.14, 0.09), GOLD, -a)
			if i % 2 == 0:
				_box(face + ray * 1.34, Vector3(0.12, 0.3, 0.09), BRONZE, -a)
		_box(face, Vector3(1.63, 1.63, 0.07), GOLD, PI/4)
		_box(face + Vector3.BACK * (side * 0.05), Vector3(1.38, 1.38, 0.06), DEEP, PI/4)
		_box(face + Vector3(0, 0.17, side * 0.1), Vector3(0.44, 0.44, 0.05), GOLD, PI/4)
		_box(face + Vector3(0, -0.23, side * 0.1), Vector3(0.19, 0.47, 0.05), GOLD)
	var mesh := BoxMesh.new()
	var paint := StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo = true
	mesh.material = paint
	var data := MultiMesh.new()
	data.transform_format = MultiMesh.TRANSFORM_3D
	data.use_colors = true
	data.mesh = mesh
	data.instance_count = _parts.size()
	for i in _parts.size():
		data.set_instance_transform(i, _parts[i][0])
		data.set_instance_color(i, _parts[i][1])
	_parts.clear()
	var leaf := MultiMeshInstance3D.new()
	leaf.multimesh = data
	add_child(leaf)


func _box(at: Vector3, size: Vector3, tint: Color, angle := 0.0) -> void:
	_parts.append([Transform3D(Basis(Vector3.BACK, angle).scaled_local(size), at), tint])


func advance(delta: float) -> void:
	if open_amount < 1:
		open_amount = move_toward(open_amount, 1.0, delta / SECONDS)
		position.y = 5.15 * smoothstep(0, 1, open_amount)
