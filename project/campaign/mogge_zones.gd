extends "res://campaign/korrel_zones.gd"
## The eyes and mask are one weak target. Neither legs nor siphon soak up jets.
const Gnat := preload("res://campaign/mogge_view.gd")
var _trunk: int
var _tail: int
var _wings: Array[int] = []


func _build() -> void:
	_trunk = _zone([Vector3(-0.29, 0.09, 0.11), Vector3(-0.12, 0.30, 0.32),
			Vector3(0.05, 0.33, 0.35), Vector3(0.21, 0.24, 0.25), Vector3(0.29, 0.07, 0.07)])
	_tail = _zone([Vector3(-0.17, 0.05, 0.21), Vector3(0, 0.17, 0.39), Vector3(0.17, 0.06, 0.20)])
	_weak = _zone([Vector3(-0.29, 0.10, 0.09), Vector3(-0.12, 0.31, 0.26),
			Vector3(0.04, 0.36, 0.31), Vector3(0.20, 0.26, 0.21), Vector3(0.29, 0.09, 0.08)])


func fit(gnat: Gnat) -> void:
	for i in 2:
		var hull := ConvexPolygonShape3D.new()
		hull.points = gnat.wing_hull(i)
		var id := create_shape_owner(self)
		shape_owner_add_shape(id, hull)
		_wings.append(id)


func follow(gnat: Gnat) -> void:
	shape_owner_set_transform(_trunk, gnat.body_pose())
	shape_owner_set_transform(_tail, gnat.body_pose().translated_local(Vector3(0, 0, -0.55)))
	shape_owner_set_transform(_weak, gnat.head_pose())
	for i in _wings.size():
		shape_owner_set_transform(_wings[i], gnat.wing_pose(i))
