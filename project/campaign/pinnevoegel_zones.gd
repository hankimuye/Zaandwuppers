extends "res://campaign/korrel_zones.gd"
## Narrow swallowtails get separate hulls so their cut-outs stay open.
const Butterfly := preload("res://campaign/pinnevoegel_view.gd")
var _trunk: int
var _abdomen: int
var _wings: Array[int] = []


func _build() -> void:
	_trunk = _zone([Vector3(-0.31, 0.25, 0.24), Vector3(-0.10, 0.34, 0.38),
			Vector3(0.13, 0.33, 0.32), Vector3(0.30, 0.17, 0.18)])
	_abdomen = _zone([Vector3(-0.37, 0.069, 0.081), Vector3(0.26, 0.19, 0.17)])
	_weak = _zone([Vector3(-0.24, 0.18, 0.19), Vector3(-0.09, 0.34, 0.32),
			Vector3(0.09, 0.35, 0.29), Vector3(0.26, 0.24, 0.23), Vector3(0.31, 0.13, 0.12)])


func fit(_view: Butterfly) -> void:
	for points in Butterfly.Sculpt.hulls + Butterfly.Sculpt.tails:
		var shape := ConvexPolygonShape3D.new()
		shape.points = points
		var id := create_shape_owner(self)
		shape_owner_add_shape(id, shape)
		_wings.append(id)


func follow(view: Butterfly) -> void:
	shape_owner_set_transform(_trunk, view.body_pose())
	var tail := Transform3D(Basis(Vector3.RIGHT, 0.69), Vector3(0, -0.49, -0.50))
	shape_owner_set_transform(_abdomen, view.body_pose() * tail)
	shape_owner_set_transform(_weak, view.head_pose())
	for i in _wings.size():
		shape_owner_set_transform(_wings[i], view.wing_pose(i if i < 4 else i - 2))
