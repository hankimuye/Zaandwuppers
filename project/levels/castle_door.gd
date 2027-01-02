extends "res://levels/exit_gate.gd"
## A use-operated double door with a clear passage behind it.
const Controls := preload("res://player/controls.gd")
var _moving := false


func _ready() -> void:
	var shape := BoxShape3D.new()
	shape.size = Vector3(5, 5, 0.28)
	var solid := CollisionShape3D.new()
	solid.shape = shape
	solid.position.y = 2.5
	_barrier.add_child(solid)
	add_child(_barrier)
	add_child(_lock)
	for side in [-1, 1]:
		var leaf := Node3D.new()
		add_child(leaf)
		_leaves.append(leaf)
		_box(leaf, Vector3(side * 1.25, 2.5, 0), Vector3(2.5, 5, 0.23), INK)
		for i in 6:
			var x: float = side * (i + 0.5) * 2.5 / 6.0
			_box(leaf, Vector3(x, 2.5, 0.12), Vector3(0.38, 5, 0.08),
					TEAL if i % 2 else Color("065567"))
		for y in [0.4, 3.6, 4.65]:
			_box(leaf, Vector3(side * 1.25, y, 0.2), Vector3(2.46, 0.21, 0.1), BRASS)
			for x in [0.28, 2.23]:
				_box(leaf, Vector3(side * x, y, 0.26), Vector3(0.12, 0.12, 0.04), INK)
		_box(leaf, Vector3(side * 0.075, 2.5, 0.19), Vector3(0.12, 5, 0.08), BRASS)
	_lock.position = Vector3(0, 1.73, 0.3)
	_box(_lock, Vector3.ZERO, Vector3(1.4, 1.4, 0.1), INK).rotation.z = PI/4
	_box(_lock, Vector3.BACK * 0.06, Vector3(1.23, 1.23, 0.1), BRASS).rotation.z = PI/4
	_box(_lock, Vector3.BACK * 0.12, Vector3(0.87, 0.89, 0.08), INK)
	_sign.position = Vector3.BACK * 0.17
	_sign.text = Controls.keycap(&"use")
	_sign.font_size = mini(110, floori(135.0 / _sign.text.length()))
	_sign.pixel_size = 0.007
	_lock.add_child(_sign)


func start() -> void:
	_moving = true


func advance(delta: float, in_reach: bool) -> void:
	if _moving:
		open_step(delta)
	elif not is_open():
		_sign.modulate = AQUA if in_reach else CREAM
		_lock.scale = Vector3.ONE * (1.12 if in_reach else 1.0)


func open_step(delta: float) -> void:
	_lock.hide()
	_slide = move_toward(_slide, 1.0, delta / SECONDS)
	for i in 2:
		_leaves[i].position.x = (i * 2 - 1) * smoothstep(0.0, 1.0, _slide) * 2.5
	if is_open():
		_moving = false
		_barrier.collision_layer = 0
