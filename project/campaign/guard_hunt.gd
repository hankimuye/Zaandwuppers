extends RefCounted
## Only a confirmed sighting can extend the chase. Losing sight freezes
## the destination, never the player's current transform.
const Lane := preload("res://campaign/guard_lane.gd")
const MEMORY := [1.4, 4.0, 8.0]
const EXTRA_REACH := [2.0, 6.0, 12.0]
const PACE := [2.05, 3.75, 5.75]
var mode := 1
var remaining := 0.0
var last_seen := Vector3.ZERO


func advance(delta: float) -> void:
	remaining = maxf(0.0, remaining - delta)


func range_for(sight: float) -> float:
	return sight + EXTRA_REACH[mode] if remaining > 0 else sight


func spotted(feet: Vector3) -> void:
	remaining = MEMORY[mode]
	last_seen = feet


# Close on the remembered point, trying the shoulder of an obstruction.
# Each attempted step still goes through the lane's floor and body checks.
func approach(actor: CharacterBody3D, lane: Lane, delta: float, pace: float) -> Vector3:
	var line := (last_seen - actor.global_position).slide(Vector3.UP)
	if line.length() < 0.30:
		return Vector3.ZERO
	var step := line.limit_length(pace * delta)
	var moved: Vector3 = lane.sweep(actor, step)
	if moved.length_squared() > step.length_squared() * 0.05:
		return moved
	var side := step.cross(Vector3.UP)
	var detour: Vector3 = lane.sweep(actor, side)
	if detour.is_zero_approx():
		detour = lane.sweep(actor, -side)
	return moved + detour


func search_or_patrol(actor: CharacterBody3D, lane: Lane, delta: float, pace: float) -> Vector3:
	if remaining <= 0.0:
		return lane.walk(actor, delta * pace)
	return approach(actor, lane, delta, minf(PACE[mode], pace * 2.4))
