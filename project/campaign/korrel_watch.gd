extends Node3D
## Per-encounter coordination. Only the player's trial preference survives retry.
const Sentry := preload("res://campaign/patrolling_korrel.gd")
enum Difficulty { EASY, MEDIUM, HARD }
const NEAR_MISS := 1.4
const CALL_RANGE := 18.0
const SETTINGS := [
	{speed = 1.05, vision = 0.80, reach = 17.0, memory = 3.0, rest = 2.25},
	{speed = 1.40, vision = 1.00, reach = 19.0, memory = 5.0, rest = 1.58},
	{speed = 1.85, vision = 1.20, reach = 22.0, memory = 7.0, rest = 0.95},
]
static var preferred := Difficulty.MEDIUM
var difficulty := preferred
var _guards: Array[Sentry] = []


func _ready() -> void:
	_guards.assign(get_children())
	select(difficulty)


func select(level: Difficulty) -> void:
	preferred = level
	difficulty = level
	var setting: Dictionary = SETTINGS[level]
	for guard in _guards:
		guard.configure(setting.speed, setting.vision, setting.reach, setting.memory, setting.rest)


# Use only paid, resolved jet paths. The first solid ends the trace.
# Notify before applying soak so that even a one-shot hit can alert a partner.
func jet(start: Vector3, end: Vector3) -> void:
	for guard in _guards:
		if guard.sleeping:
			continue
		var center := guard.splash_center()
		var point := Geometry3D.get_closest_point_to_segment(center, start, end)
		if center.distance_to(point) > NEAR_MISS or not guard.sees(point):
			continue
		guard.alert(start)
		if guard.squad.is_empty():
			continue
		for other in _guards:
			if other == guard or other.sleeping or other.squad != guard.squad:
				continue
			if other.global_position.distance_to(guard.global_position) <= CALL_RANGE \
					and other.sees(guard.global_position + Vector3.UP):
				other.alert(start)
