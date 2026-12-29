extends "res://campaign/pickup_view.gd"
## Single-use pickup. Bob the art without changing the collection radius.
@export_enum("Double damage", "Turquoise shell", "Coral shell", "Gold shell") var tier := 0
var _time := 0.0
@onready var _anchor := position


func _ready() -> void:
	setup(tier)


func in_reach(delta: float, player: Vector3) -> bool:
	if not visible:
		return false
	_time += delta
	position.y = _anchor.y + sin(_time * 2.9) * 0.074
	var offset := player - get_parent_node_3d().to_global(_anchor)
	rotation.y = atan2(offset.x, offset.z) + 0.13 * sin(_time * 2.1)
	return (offset + Vector3.UP * 0.74).length_squared() <= 0.80 * 0.80
