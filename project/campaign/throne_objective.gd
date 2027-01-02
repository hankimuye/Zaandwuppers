extends "res://campaign/courtyard_objective.gd"
## Only landing on the opposite court after taking the hand wakes the king.
const Hand := preload("res://levels/clock_hand.gd")
const King := preload("res://campaign/klaas_vaak.gd")
@onready var _boss: King = $"../Guards/KlaasVaak"
@onready var _hand: Hand = $"../../Courtyard/Hand"
@onready var _player: CharacterBody3D = $"../../Player"


func _ready() -> void:
	exit_guard = _boss


func _keys(_delta: float, feet: Vector3, _center: Vector3) -> String:
	if not has_key and _hand.boarded and feet.z < -Hand.REACH - 0.25 and _player.is_on_floor():
		has_key = true
		_boss.awaken()
		return _boss.species
	return ""
