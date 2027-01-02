extends "res://campaign/korrel_zones.gd"
## Robe and shoulders take ordinary hits. The face moves with the throwing pose.
const View := preload("res://campaign/vaak_view.gd")
var _torso: int


func _build() -> void:
	_torso = _zone([Vector3(-3.04, 1.76, 1.46), Vector3(-1.3, 1.57, 1.33),
			Vector3(0.1, 1.58, 1.38), Vector3(1.0, 1.7, 1.13), Vector3(1.59, 0.93, 0.9)])
	_weak = _zone([Vector3(-0.88, 0.63, 0.75), Vector3(-0.33, 1.0, 1.0),
			Vector3(0.35, 1.0, 1.02), Vector3(0.94, 0.72, 0.7)])


func follow(view: View) -> void:
	shape_owner_set_transform(_torso, Transform3D(Basis.IDENTITY, view.splash_center()))
	shape_owner_set_transform(_weak, Transform3D(Basis.IDENTITY, view.head_center()))
