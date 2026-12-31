@tool
extends Node3D
## Five shell-inlaid piers rise from north to south. Keep both banks
## closed until the last tread is flush, then expose one seamless floor.
const TEAL := Color("0d6169")
const MILK := Color("ffe6af")
const GILT := Color("f5a636")
const INK := Color("173947")
const ROSE := Color("de6242")
const LIFT := 1.05
const LAG := 0.32
const SECONDS := LIFT + 4 * LAG
var open_amount := 0.0
var _time := 0.0
var _stops := StaticBody3D.new()
var _deck := StaticBody3D.new()
var _piers: Array[Node3D] = []
var _bars: Array[Node3D] = []
var _tiles := []


func _solid(body: StaticBody3D, at: Vector3, size: Vector3) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	var solid := CollisionShape3D.new()
	solid.position = at
	solid.shape = shape
	body.add_child(solid)


func _tile(at: Vector3, size: Vector3, paint: Color, yaw := 0.0) -> void:
	_tiles.append([Transform3D(Basis(Vector3.UP, yaw).scaled_local(size), at), paint])


func _bake() -> MultiMesh:
	var boxes := BoxMesh.new()
	var paint := StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo = true
	boxes.material = paint
	var data := MultiMesh.new()
	data.mesh = boxes
	data.transform_format = MultiMesh.TRANSFORM_3D
	data.use_colors = true
	data.instance_count = _tiles.size()
	for i in _tiles.size():
		data.set_instance_transform(i, _tiles[i][0])
		data.set_instance_color(i, _tiles[i][1])
	_tiles.clear()
	return data


func _ready() -> void:
	var sides := StaticBody3D.new()
	for part in [_stops, _deck, sides]:
		part.collision_mask = 0
		add_child(part)
	_stops.collision_layer = 32
	_deck.collision_layer = 0
	sides.collision_layer = 32
	_solid(_deck, Vector3(0, -0.3, 0), Vector3(12, 0.6, 20))
	_tile(Vector3(0, -1.7, 0), Vector3(12, 3.34, 3.99), INK)
	for i in 12:
		var x := i - 5.5
		_tile(Vector3(x, -0.06, 0), Vector3(0.99, 0.12, 3.97), TEAL.lightened(0.025*(i%3)))
	for i in range(-7, 8):
		var a := i * 0.15
		var ray := Vector3(sin(a), 0, cos(a))
		var start := Vector3(0, 0, -1.63)
		_tile(start + ray*1.67, Vector3(0.14, 0.026, 2.45), GILT if i%2 else MILK, a)
		_tile(start + ray*2.96, Vector3(0.39, 0.029, 0.38), MILK, a)
	_tile(Vector3(0, 0, -1.21), Vector3(0.86, 0.035, 0.86), ROSE, PI/4)
	for s in [-1, 1]:
		_solid(sides, Vector3(s*6, 15, 0), Vector3(0.2, 34, 20))
		_solid(_deck, Vector3(s*6, 0.52, 0), Vector3(0.28, 1.04, 20))
		_solid(_stops, Vector3(0, 15, s*10), Vector3(12.2, 34, 0.24))
		_tile(Vector3(s*5, 0, 0), Vector3(0.46, 0.03, 4), MILK)
		_tile(Vector3(s*5.96, 0.5, 0), Vector3(0.27, 1.0, 4), INK)
		_tile(Vector3(s*5.96, 1.02, 0), Vector3(0.38, 0.12, 4), GILT)
		_tile(Vector3(s*5.96, 0.68, 0), Vector3(0.4, 1.36, 0.5), ROSE)
		_tile(Vector3(s*5.96, 1.38, 0), Vector3(0.46, 0.1, 0.56), MILK)
	var art := _bake()
	for i in 5:
		var pier := MultiMeshInstance3D.new()
		pier.multimesh = art
		pier.position.z = i * 4 - 8
		_piers.append(pier)
		add_child(pier)
	for y in [0.26, 0.94]:
		_tile(Vector3(0, y, 0), Vector3(12, 0.15, 0.18), GILT)
	for i in 15:
		_tile(Vector3((i-7)*0.82, 0.54, 0), Vector3(0.19, 1.08, 0.2), TEAL)
	var bar := _bake()
	for s in [-1, 1]:
		var rail := MultiMeshInstance3D.new()
		rail.multimesh = bar
		rail.position.z = s*10
		add_child(rail)
		_bars.append(rail)
	advance(0.0)


func advance(delta: float) -> void:
	if open_amount == 1.0:
		return
	_time = minf(SECONDS, _time + delta)
	open_amount = _time / SECONDS
	for i in 5:
		_piers[i].position.y = -3.2 * (1.0 - smoothstep(0.0, LIFT, _time - i*LAG))
	for bar in _bars:
		bar.position.y = -1.2 * smoothstep(SECONDS - 0.44, SECONDS, _time)
	if open_amount == 1.0:
		_deck.collision_layer = 1
		_stops.collision_layer = 0
