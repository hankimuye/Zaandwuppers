extends "res://campaign/pickup_view.gd"
## Single-use pickup. Bob the art without changing the collection radius.
@export_enum("Double damage", "Turquoise shell", "Coral shell", "Gold shell",
		"Drink 20", "Drink 40", "Drink 60", "Waterpack") var tier := 0
@export var inside_crate: StringName
const Pistol := preload("res://player/water_pistol.gd")
const DRINKS := {4: 20, 5: 40, 6: 60}
var _time := 0.0
@onready var is_pack := tier == 7
@onready var relief: int = DRINKS.get(tier, 0)
@onready var _anchor := position


func _ready() -> void:
	if not inside_crate.is_empty():
		hide()
	if is_pack:
		_waterpack(self, Pistol.PACK_CAPACITY)
	else:
		setup(tier, relief)


func reveal(base: Vector3) -> void:
	global_position = base + Vector3.UP * 0.74
	_anchor = position
	show()


func in_reach(delta: float, player: Vector3) -> bool:
	if not visible:
		return false
	_time += delta
	position.y = _anchor.y + sin(_time * 2.9) * 0.074
	var offset := player - get_parent_node_3d().to_global(_anchor)
	rotation.y = atan2(offset.x, offset.z) + 0.13 * sin(_time * 2.1)
	return (offset + Vector3.UP * 0.74).length_squared() <= 0.80 * 0.80
