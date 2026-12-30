extends "res://campaign/korrel_zones.gd"
## The soft wings take normal hits, including the outer tips during a hover.
## Build their convex outlines once, then follow each animated wing root.
const Moth := preload("res://campaign/kraolesketer_view.gd")
var _trunk: int
var _tail: int
var _wings: Array[int] = []


func _build() -> void:
	_trunk = _zone([Vector3(-0.40, 0.16, 0.30), Vector3(-0.22, 0.40, 0.58),
			Vector3(0.04, 0.46, 0.65), Vector3(0.29, 0.32, 0.46), Vector3(0.42, 0.11, 0.20)])
	_tail = _zone([Vector3(-0.21, 0.12, 0.31), Vector3(-0.04, 0.22, 0.46),
			Vector3(0.14, 0.18, 0.37), Vector3(0.21, 0.08, 0.20)])
	_weak = _zone([Vector3(-0.30, 0.12, 0.12), Vector3(-0.13, 0.35, 0.31),
			Vector3(0.05, 0.38, 0.33), Vector3(0.22, 0.29, 0.23), Vector3(0.31, 0.10, 0.08)])


func fit(moth: Moth) -> void:
	for i in 4:
		var hull := ConvexPolygonShape3D.new()
		hull.points = moth.wing_hull(i)
		var id := create_shape_owner(self)
		shape_owner_add_shape(id, hull)
		_wings.append(id)


func follow(moth: Moth) -> void:
	shape_owner_set_transform(_trunk, moth.body_pose())
	shape_owner_set_transform(_tail, moth.body_pose().translated_local(Vector3(0, -0.08, -0.79)))
	shape_owner_set_transform(_weak, moth.head_pose())
	for i in _wings.size():
		shape_owner_set_transform(_wings[i], moth.wing_pose(i))
