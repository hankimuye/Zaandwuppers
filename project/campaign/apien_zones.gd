extends "res://campaign/korrel_zones.gd"
## Follow the exposed face and torso. The long tail and reaching hands are scenery.
var _chest: int


func _build() -> void:
	_chest = _zone([Vector3(-0.49, 0.21, 0.18), Vector3(-0.2, 0.37, 0.29),
			Vector3(0.16, 0.4, 0.29), Vector3(0.36, 0.26, 0.22)])
	_weak = _zone([Vector3(-0.38, 0.21, 0.22), Vector3(-0.16, 0.42, 0.44),
			Vector3(0.16, 0.44, 0.39), Vector3(0.4, 0.24, 0.24)])


func follow(chest: Transform3D, head: Transform3D) -> void:
	shape_owner_set_transform(_chest, chest)
	shape_owner_set_transform(_weak, head)
