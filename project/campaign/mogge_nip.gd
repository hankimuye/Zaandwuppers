extends "res://campaign/sand_attack.gd"
## Sweep the body and check the extended siphon. One contact ends the pass.
const HIT := 16
const REACH := 1.10
@onready var _actor := get_parent() as CharacterBody3D
var direction := Vector3.ZERO
var speed := 14.0
var struck := false
var _remaining := 0.0
var _probe := PhysicsRayQueryParameters3D.new()


func _ready() -> void:
	hide()


func launch(origin: Vector3, target: Vector3, sender: RID) -> void:
	var line := (target - origin).slide(Vector3.UP)
	direction = line.normalized()
	_remaining = line.length() + 0.42
	struck = false
	_probe.collision_mask = _actor.collision_mask
	_probe.exclude = [sender]
	_probe.hit_from_inside = true
	_release()


func advance(delta: float, player: CharacterBody3D) -> int:
	if not visible:
		return 0
	var step := minf(_remaining, speed * delta)
	_probe.from = _actor.global_position + Vector3.DOWN * 0.08
	_probe.to = _probe.from + direction * (step + REACH)
	var tip := _actor.get_world_3d().direct_space_state.intersect_ray(_probe)
	if not tip.is_empty():
		step = clampf(_probe.from.distance_to(tip.position) - REACH, 0.0, step)
	var bump := _actor.move_and_collide(direction * step)
	_remaining -= step
	if bump or not tip.is_empty() or _remaining <= 0.0:
		struck = (bump.get_collider() if bump else tip.get("collider")) == player
		hide()
		return HIT if struck else 0
	return 0
