extends "res://campaign/kraolesketer.gd"
## These moths can anticipate the sweep of the clock. Commit to one dive
## line at launch. A sidestep or a change of radius can still dodge it.
const Hand := preload("res://levels/clock_hand.gd")
@onready var _hand: Hand = $"../../../Courtyard/Hand"


func _visible_player(player: CharacterBody3D) -> bool:
	return _hand.boarded and not _hand.docked and super(player)


func _dive_target(player: CharacterBody3D) -> Vector3:
	var mark := super(player)
	var aim := mark
	for i in 3:
		var gap := (global_position - aim).slide(Vector3.UP).length()
		aim = _hand.predict(mark, maxf(Swoop.MIN_SECONDS, gap / _dive.speed))
	if (aim - global_position).slide(Vector3.UP).length() < 1:
		return mark
	return aim


func soak(amount: int, base_hit := false) -> bool:
	var hit := super(amount, base_hit)
	if sleeping and absf(global_position.z) < Hand.REACH:
		_floor = -5.0
	return hit
