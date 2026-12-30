extends "res://campaign/korrel_zones.gd"
## The brow and torso follow the folding legs. The shell tips and scarf are decoration.
var _body: int


func _build() -> void:
	_body = _zone([Vector3(0.04, 0.41, 0.34), Vector3(0.78, 0.50, 0.40),
			Vector3(1.19, 0.59, 0.48), Vector3(1.55, 0.48, 0.42)])
	_weak = _zone([Vector3(-0.35, 0.48, 0.42), Vector3(0, 0.51, 0.46),
			Vector3(0.23, 0.44, 0.38), Vector3(0.35, 0.24, 0.24)])


func follow(head_y: float, clearance: float) -> void:
	var stretch := Basis.from_scale(Vector3(1, (head_y - 0.35 - clearance) / 1.55, 1))
	shape_owner_set_transform(_body, Transform3D(stretch, Vector3.UP * clearance))
	shape_owner_set_transform(_weak, Transform3D(Basis.IDENTITY, Vector3.UP * head_y))
