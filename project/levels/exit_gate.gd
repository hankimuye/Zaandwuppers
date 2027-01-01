@tool
extends Node3D
## Local +Z faces into the yard. The controlling session decides when to open.
signal unlocked_tick(delta: float)

const TEAL := Color("087889")
const INK := Color("10374b")
const AQUA := Color("39e5cc")
const CLAY := Color("bc5533")
const BRASS := Color("ffb027")
const CREAM := Color("ffdb9e")
const BLUE := Color("329dff")
const WIDTH := 2.8
const SECONDS := 0.85
@export var interior := false
@export var open_label := "E X I T"
var _badge: MeshInstance3D
var _slide := 0.0
var _leaves: Array[Node3D] = []
@onready var _barrier := StaticBody3D.new()
var _paints := {}
@onready var _lock := Node3D.new()
@onready var _sign := Label3D.new()


func _ready() -> void:
	var shape := BoxShape3D.new()
	shape.size = Vector3(WIDTH, 3.0, 0.14)
	var solid := CollisionShape3D.new()
	solid.shape = shape
	_barrier.position.z = -0.09
	_barrier.add_child(solid)
	add_child(_barrier)
	for side in [-1, 1]:
		var leaf := Node3D.new()
		add_child(leaf)
		_leaves.append(leaf)
		_box(leaf, Vector3(side * 0.70, 1.5, -0.18), Vector3(1.4, 3, 0.08), INK)
		for i in 5:
			_box(leaf, Vector3(side * (i + 0.5) * 0.28, 1.5, -0.09),
					Vector3(0.26, 3, 0.1), TEAL if i % 2 else Color("06596b"))
		for y in [0.36, 2.16]:
			_box(leaf, Vector3(side * 0.7, y, -0.035), Vector3(1.4, 0.14, 0.06), BRASS)
		_box(self, Vector3(side * 1.52, 1.05, 0.03), Vector3(0.30, 2.10, 0.38), CLAY)
		for y in [0.18, 1.97]:
			_box(self, Vector3(side * 1.52, y, 0.06), Vector3(0.45, 0.27, 0.48), CREAM)
	for i in range(-6, 7):
		var angle := i * 0.153
		var at := Vector3(sin(angle) * 1.87, 0.98 + cos(angle) * 1.87, 0.06)
		_box(self, at, Vector3(0.306, 0.39, 0.40), CREAM if i % 2 == 0 else CLAY).rotation.z = -angle

	add_child(_lock)
	_lock.position = Vector3(0, 1.24, 0.03)
	if interior:
		# A round gold plate matches the bow of key A.
		for i in 2:
			var disc := CylinderMesh.new()
			disc.top_radius = 0.53 - 0.085 * i
			disc.bottom_radius = disc.top_radius
			disc.height = 0.065
			var plate := MeshInstance3D.new()
			plate.mesh = disc
			plate.position = Vector3.BACK * 0.05 * i
			plate.material_override = _paint(BRASS if i else INK)
			plate.rotation.x = PI/2
			_lock.add_child(plate)
	else:
		_box(_lock, Vector3.ZERO, Vector3(0.83, 0.83, 0.09), INK).rotation.z = PI/4
		_badge = _box(_lock, Vector3.BACK * 0.05, Vector3(0.69, 0.69, 0.08), BRASS)
		_badge.rotation.z = PI/4
	_box(_lock, Vector3(0, 0.06, 0.10), Vector3(0.19, 0.19, 0.04), INK).rotation.z = PI/4
	_box(_lock, Vector3(0, -0.10, 0.10), Vector3(0.11, 0.22, 0.04), INK)
	_box(self, Vector3(0, 3.29, 0.10), Vector3(2.36, 0.64, 0.17), BRASS)
	_box(self, Vector3(0, 3.29, 0.20), Vector3(2.26, 0.54, 0.08), INK)
	_sign.position = Vector3(0, 3.30, 0.249)
	_sign.modulate = CREAM
	_sign.font_size = 96
	_sign.pixel_size = 0.0048
	_sign.outline_size = 0
	_sign.text = "DOOR A" if interior else "LOCKED"
	add_child(_sign)
	if not interior:
		_passage()


# Only scored exits get these marks. Hub gates keep their realm labels.
func mark_exit(blue: bool) -> void:
	if blue:
		open_label = "EXIT B"
		_sign.modulate = BLUE
		_badge.material_override = _paint(BLUE)
		for side in [-1, 1]:
			_box(self, Vector3(side * 1.52, 1.14, 0.24), Vector3(0.20, 1.36, 0.08), BLUE)
	_sign.text = open_label


func mark_switches() -> void:
	_lock.hide()
	_sign.text = open_label


# A low inlay at the starting line stays behind when the player moves.
func mark_start(host: Node3D, spawn: Transform3D, blue: bool) -> void:
	var line := Node3D.new()
	line.name = "StartLine"
	host.add_child(line)
	line.global_transform = spawn.translated_local(Vector3(0, 0.025, -5.8))
	_box(line, Vector3.ZERO, Vector3(3.35, 0.028, 1.32), INK)
	for side in [-1, 1]:
		_box(line, Vector3(0, 0.015, side * 0.63), Vector3(3.35, 0.012, 0.06), BRASS)
		var pin := _box(line, Vector3(side * 1.31, 0.02, 0), Vector3(0.36, 0.012, 0.36),
				BLUE if blue else AQUA)
		pin.rotation.y = PI / 4
	var label := Label3D.new()
	label.position.y = 0.022
	label.rotation.x = -PI/2
	label.modulate = CREAM
	label.font_size = 100
	label.pixel_size = 0.0058
	label.outline_size = 0
	label.text = "START"
	label.scale.y = 2.2
	line.add_child(label)


func _passage() -> void:
	# Nested light strips give the passage depth from across the gallery.
	_box(self, Vector3(0, 3.02, -1.36), Vector3(2.80, 0.08, 1.2), TEAL)
	var daylight := _box(self, Vector3(0, 1.5, -1.79), Vector3(2.80, 3.0, 0.06), Color("b6ffef"))
	daylight.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for z in [-0.32, -1.03, -1.64]:
		for side in [-1, 1]:
			_box(self, Vector3(side * 1.34, 1.5, z), Vector3(0.10, 3.0, 0.10), AQUA)
		_box(self, Vector3(0, 2.94, z), Vector3(2.72, 0.10, 0.10), AQUA)


func _paint(tint: Color) -> StandardMaterial3D:
	if not _paints.has(tint):
		var paint := StandardMaterial3D.new()
		paint.albedo_color = tint
		if tint == AQUA or tint == BLUE:
			paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_paints[tint] = paint
	return _paints[tint]


func _box(parent: Node3D, at: Vector3, size: Vector3, tint: Color) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	part.mesh = mesh
	part.material_override = _paint(tint)
	part.position = at
	parent.add_child(part)
	return part


func open_step(delta: float) -> void:
	unlocked_tick.emit(delta)
	if _slide >= 1.0:
		return
	if _slide == 0.0:
		_lock.hide()
		_sign.text = open_label
		_sign.modulate = AQUA
	_slide = move_toward(_slide, 1.0, delta / SECONDS)
	for i in 2:
		_leaves[i].position.x = (i * 2 - 1) * smoothstep(0.0, 1.0, _slide) * WIDTH * 0.5
	if _slide >= 1.0:
		_barrier.collision_layer = 0


func is_open() -> bool:
	return _slide >= 1.0


func crossed(previous: Vector3, current: Vector3) -> bool:
	var point := to_local(current)
	return is_open() and to_local(previous).z > -0.35 and point.z <= -0.35 \
			and absf(point.x) < WIDTH * 0.5 and point.y > -0.1 and point.y < 1.3
