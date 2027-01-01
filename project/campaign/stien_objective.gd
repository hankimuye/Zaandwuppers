extends "res://campaign/courtyard_objective.gd"
## The key summons the guardian on the overlook. The tide waits for its defeat.
const Boss := preload("res://campaign/skallebieter.gd")
@onready var _boss: Boss = $"../Guards/Skallebieter"


func _ready() -> void:
	exit_guard = _boss


func _keys(delta: float, feet: Vector3, center: Vector3) -> String:
	if has_key:
		return ""
	var message := super(delta, feet, center)
	if has_key:
		_boss.awaken()
		return _boss.species
	return message
