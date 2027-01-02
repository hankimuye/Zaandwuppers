extends "res://campaign/sand_attack.gd"
## A short, straight shield bash. A miss leaves the guard leaning on the shell.
const Lane := preload("res://campaign/guard_lane.gd")
const HIT := 26
const RADIUS := 0.85
var lane: Lane
var speed := 10.0
var struck := false
var direction := Vector3.ZERO
var _remaining := 0.0
@onready var _actor := get_parent() as CharacterBody3D


func _ready() -> void:
	hide()


func launch(origin: Vector3, target: Vector3, _sender: RID) -> void:
	var line := (target - origin).slide(Vector3.UP)
	direction = line.normalized()
	_remaining = line.length() + 0.65
	struck = false
	_release()


func advance(delta: float, player: CharacterBody3D) -> int:
	if not visible:
		return 0
	var step := minf(speed * delta, _remaining)
	var motion := direction * step
	if not lane.supported(_actor, motion, RADIUS):
		hide()
		return 0
	var collision := _actor.move_and_collide(motion)
	_remaining -= step
	if collision or _remaining <= 0.0:
		hide()
		struck = collision != null and collision.get_collider() == player
		return HIT if struck else 0
	return 0
