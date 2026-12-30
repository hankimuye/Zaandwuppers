extends "res://campaign/sand_attack.gd"
## Wind-up locks the heading. Only a swept body collision can cause a hit.
const WARNING := 0.95
const SPEED := 8.5
const HIT := 15
const RUN_ON := 1.05
var direction := Vector3.ZERO
var wind := 0.0
var rushing := false
var _remaining := 0.0
@onready var _actor := get_parent() as CharacterBody3D


func _ready() -> void:
	hide()


func launch(origin: Vector3, target: Vector3, _sender: RID) -> void:
	var offset := target - origin
	offset.y = 0
	if offset.is_zero_approx():
		return
	direction = offset.normalized()
	_remaining = offset.length() + RUN_ON
	wind = 0.0
	rushing = false
	show()


func advance(delta: float, player: CharacterBody3D) -> int:
	if not visible:
		return 0
	if wind < 1.0:
		wind = move_toward(wind, 1.0, delta / WARNING)
		return 0
	rushing = true
	var step := minf(SPEED * delta, _remaining)
	_remaining -= step
	var collision := _actor.move_and_collide(direction * step)
	if collision or _remaining <= 0.0:
		rushing = false
		hide()
		if collision and collision.get_collider() == player:
			return HIT
	return 0
