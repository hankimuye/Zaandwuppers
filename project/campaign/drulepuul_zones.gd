extends "res://campaign/korrel_zones.gd"
## The eyes and bucket form one head target. The handle and claws are decoration.


func _build() -> void:
	var eyes := Vector3(0.63, 0.48, 0.43)
	_zone([Vector3(0.09, 0.31, 0.29), Vector3(0.40, 0.51, 0.44), eyes])
	_weak = _zone([eyes, Vector3(0.78, 0.46, 0.42), Vector3(1.15, 0.32, 0.32)])
