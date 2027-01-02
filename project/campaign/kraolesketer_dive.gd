extends "res://campaign/sand_attack.gd"
## A single swept body along a fixed line. The last part of the arc levels
## out at chest height, so a miss carries the moth past the player.
const HIT := 28
const PASS := 1.35
const MIN_SECONDS := 0.44
@onready var _moth := get_parent() as CharacterBody3D
var speed := 14.0
var direction := Vector3.ZERO
var struck := false
var _start := Vector3.ZERO
var _length := 0.0
var _drop := 0.0
var _progress := 0.0


func _ready() -> void:
	hide()


func launch(origin: Vector3, target: Vector3, _sender: RID) -> void:
	_start = origin
	var line := (target - origin).slide(Vector3.UP)
	direction = line.normalized()
	_length = line.length()
	_drop = origin.y - target.y
	_progress = 0.0
	struck = false
	_release()


func pitch() -> float:
	var slope := 2.0 * _drop / _length
	return atan(slope * (1.0 - minf(_distance() / _length, 1.0)))


func _distance() -> float:
	return minf(_length + PASS, _length * _progress * (0.58 + 0.42 * _progress))


func advance(delta: float, player: CharacterBody3D) -> int:
	if not visible:
		return 0
	_progress += delta / maxf(MIN_SECONDS, _length / speed)
	var travel := _distance()
	var t := minf(1.0, travel / _length)
	var point := _start + direction * travel + Vector3.DOWN * _drop * t * (2.0 - t)
	var contact := _moth.move_and_collide(point - _moth.global_position)
	if contact or travel >= _length + PASS:
		struck = contact != null and contact.get_collider() == player
		hide()
		return HIT if struck else 0
	return 0
