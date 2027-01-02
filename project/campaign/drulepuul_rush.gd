extends "res://campaign/sand_attack.gd"
## Wind-up locks the heading. Only a swept body collision can cause a hit.
const Lane := preload("res://campaign/guard_lane.gd")
const RADIUS := 0.45
const WARNING := 0.95
const SPEED := 8.5
const HIT := 15
const RUN_ON := 1.05
var lane: Lane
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
	var step := minf(SPEED * delta, _remaining)
	_remaining -= step
	# A dodge near a drop must leave the crab standing on its own floor.
	var motion := direction * step
	if not lane.supported(_actor, motion, RADIUS):
		rushing = false
		hide()
		return 0
	if not rushing:
		rushing = true
		cue.emit(&"attack")
	var collision := _actor.move_and_collide(motion)
	if collision or _remaining <= 0.0:
		rushing = false
		hide()
		if collision and collision.get_collider() == player:
			return HIT
	return 0
