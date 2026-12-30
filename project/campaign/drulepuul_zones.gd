extends "res://campaign/korrel_zones.gd"
## The eyes and bucket form one head target. The claws are decoration.


func _build() -> void:
	var eyes := Vector3(0.565, 0.51, 0.515)
	_zone([Vector3(0.258, 0.235, 0.248), Vector3(0.416, 0.49, 0.506), eyes])
	_weak = _zone([eyes, Vector3(0.65, 0.574, 0.526), Vector3(1.11, 0.405, 0.377)])
