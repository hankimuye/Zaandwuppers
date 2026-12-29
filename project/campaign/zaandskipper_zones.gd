extends "res://campaign/korrel_zones.gd"
## The narrowing funnel below the torso is the only weak spot.
func _build() -> void:
	_kind = Zone.BASE
	var join := Vector3(1.0, 0.58, 0.50)
	_weak = _zone([Vector3(0.025, 0.29, 0.27), Vector3(0.46, 0.40, 0.39), join])
	_zone([join, Vector3(1.48, 0.80, 0.66), Vector3(1.85, 0.73, 0.61),
			Vector3(2.16, 0.5, 0.44), Vector3(2.30, 0.15, 0.14)])
