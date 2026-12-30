extends "res://campaign/korrel_zones.gd"
## The bell-metal cuffs still stop jets when the tired guard bows.
const View := preload("res://campaign/logger_view.gd")
var _body: int
var _metal: Array[int] = []


func _build() -> void:
	_body = _zone([Vector3(-0.94, 0.52, 0.52), Vector3(-0.62, 0.83, 0.67),
			Vector3(0, 0.98, 0.75), Vector3(0.57, 0.96, 0.67), Vector3(0.93, 0.61, 0.45)])
	_weak = _zone([Vector3(-0.60, 0.32, 0.28), Vector3(-0.26, 0.56, 0.56),
			Vector3(0.06, 0.61, 0.61), Vector3(0.39, 0.54, 0.50), Vector3(0.62, 0.29, 0.26)])
	for i in 2:
		_metal.append(_zone([Vector3(-0.55, 0.41, 0.41), Vector3(-0.36, 0.57, 0.57),
				Vector3(0.29, 0.53, 0.53), Vector3(0.55, 0.4, 0.4)]))


func follow(view: View) -> void:
	shape_owner_set_transform(_body, view.body_pose())
	shape_owner_set_transform(_weak, view.head_pose())
	for i in 2:
		shape_owner_set_transform(_metal[i], view.fist_pose(i))


func zone(index: int) -> Zone:
	if shape_find_owner(index) in _metal:
		return Zone.SHELL
	return super(index)
