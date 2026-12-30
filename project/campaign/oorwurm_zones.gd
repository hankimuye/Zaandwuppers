extends "res://campaign/korrel_zones.gd"
## The head is exposed in front of the armoured wing cases. Water passes
## through the feelers and the arc of the pincers.
var _thorax: int


func _build() -> void:
	_thorax = _zone([Vector3(-0.38, 0.28, 0.53), Vector3(-0.16, 0.52, 0.80),
			Vector3(0.14, 0.55, 0.82), Vector3(0.38, 0.31, 0.46)])
	_weak = _zone([Vector3(-0.31, 0.18, 0.14), Vector3(-0.12, 0.41, 0.32),
			Vector3(0.10, 0.43, 0.34), Vector3(0.31, 0.23, 0.19)])


func follow(body: Transform3D, head: Transform3D) -> void:
	shape_owner_set_transform(_thorax, body)
	shape_owner_set_transform(_weak, head)
