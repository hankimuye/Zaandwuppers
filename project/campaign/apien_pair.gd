extends "res://campaign/sand_attack.gd"
## The first pinch may still be in the air when the second leaves the hand.
const Sand := preload("res://campaign/sand.gd")
var _pinches := [Sand.new(12.0, 12), Sand.new(12.0, 12)]


func _ready() -> void:
	hide()
	for pinch in _pinches:
		add_child(pinch)


func launch(origin: Vector3, target: Vector3, sender: RID) -> void:
	for pinch in _pinches:
		if not pinch.visible:
			pinch.launch(origin, target, sender)
			_release()
			return


func advance(delta: float, player: CharacterBody3D) -> int:
	if not visible:
		return 0
	var damage := 0
	var flying := false
	for pinch in _pinches:
		damage += pinch.advance(delta, player)
		flying = flying or pinch.visible
	visible = flying
	return damage
