extends Node3D
## Two hinged halves span the gap between the upper mattresses.
## Occupants of the middle walk can always pass under the mechanism.
signal lowered

const PERIOD := 1.15
const WOOD := Color("754139")
const GILT := Color("ffbe58")
const TEAL := Color("0d777e")
var travel := 0.0
var _hinges: Array[Node3D] = []
var _upright := StaticBody3D.new()
var _floor := StaticBody3D.new()


func _ready() -> void:
	add_child(_floor)
	add_child(_upright)
	_floor.collision_layer = 0
	_solid(_floor, Vector3(0, -0.22, 0), Vector3(16, 0.44, 6))
	var leaf := _leaf()
	for s in [-1, 1]:
		var hinge := Node3D.new()
		hinge.position.x = s * 8
		hinge.rotation.y = PI if s > 0 else 0.0
		add_child(hinge)
		var arm := MultiMeshInstance3D.new()
		arm.multimesh = leaf
		arm.rotation.z = PI / 2
		hinge.add_child(arm)
		_hinges.append(arm)
		_solid(_upright, Vector3(s * 7.78, 4, 0), Vector3(0.44, 8, 6))
		_solid(_floor, Vector3(0, 0.49, 2.92*s), Vector3(16, 0.98, 0.17))


func _solid(host: StaticBody3D, at: Vector3, size: Vector3) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	var node := CollisionShape3D.new()
	node.shape = shape
	node.position = at
	host.add_child(node)


func _leaf() -> MultiMesh:
	var boards := []
	for i in 16:
		var x := 0.25 + 0.5*i
		boards.append([Vector3(x, -0.16, 0), Vector3(0.49, 0.32, 6), WOOD if i%2 else WOOD.lightened(0.08)])
		for s in [-1, 1]:
			boards.append([Vector3(x, 0, 2.46*s), Vector3(0.47, 0.032, 0.24), GILT])
			boards.append([Vector3(x, -0.32, 2.5*s), Vector3(0.08, 0.05, 0.13), GILT])
	for s in [-1, 1]:
		for z in [2.91, 1.38]:
			boards.append([Vector3(4, -0.36, s*z), Vector3(8, 0.17, 0.17), TEAL])
		boards.append([Vector3(4, 0.92, s*2.91), Vector3(8, 0.16, 0.16), GILT])
		for i in 8:
			boards.append([Vector3(i+0.5, 0.44, s*2.91), Vector3(0.12, 0.96, 0.12), TEAL])
	var data := MultiMesh.new()
	var box := BoxMesh.new()
	var paint := StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo = true
	box.material = paint
	data.mesh = box
	data.transform_format = MultiMesh.TRANSFORM_3D
	data.use_colors = true
	data.instance_count = boards.size()
	for i in boards.size():
		var plank: Array = boards[i]
		data.set_instance_transform(i, Transform3D(Basis.from_scale(plank[1]), plank[0]))
		data.set_instance_color(i, plank[2])
	return data


func lower(delta: float) -> void:
	if travel == 1.0:
		return
	travel = move_toward(travel, 1.0, delta / PERIOD)
	for arm in _hinges:
		arm.rotation.z = PI / 2 * (1.0 - smoothstep(0.0, 1.0, travel))
	# Keep both approaches closed until the planks meet, including during pause.
	if travel == 1.0:
		_floor.collision_layer = 1
		_upright.collision_layer = 0
		lowered.emit()
