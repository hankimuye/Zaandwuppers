extends Node3D
## Per-encounter coordination. The session supplies its fixed difficulty before the roster enters the tree.
signal noise(source: Vector3, radius: float)

const Guard := preload("res://campaign/sand_guard.gd")
const Crab := preload("res://campaign/drulepuul.gd")
const Sentry := preload("res://campaign/patrolling_korrel.gd")
enum Difficulty { EASY, MEDIUM, HARD }
const NEAR_MISS := 1.4
const LOCAL_RANGE := 10.0
const SIGHT_CALL := [7.0, LOCAL_RANGE, 13.0]
const HEIGHT_TOLERANCE := 1.25  # Allow a Korrel at the top of a jump.
const CALL_RANGE := 18.0
const SETTINGS := [
	{speed = 1.05, vision = 0.80, reach = 17.0, memory = 3.0, rest = 2.25},
	{speed = 1.40, vision = 1.00, reach = 19.0, memory = 5.0, rest = 1.58},
	{speed = 1.85, vision = 1.20, reach = 22.0, memory = 7.0, rest = 0.95},
]
@export_range(0.4, 1.0) var recovery_scale := 1.0
var difficulty := Difficulty.MEDIUM
var _roster: Array[Guard] = []
var _guards: Array[Sentry] = []
var _crabs: Array[Crab] = []


func _ready() -> void:
	# Mixed rosters can also contain charging guards with their own pairing.
	for child in get_children():
		if child is Guard:
			_roster.append(child)
			child.splashed.connect(_call.bind(child))
			child.hunt.sighted.connect(_report.bind(child))
		if child is Sentry:
			_guards.append(child)
		elif child is Crab:
			_crabs.append(child)
	var setting: Dictionary = SETTINGS[difficulty]
	var rest: float = setting.rest * (1.0 if difficulty == Difficulty.EASY else recovery_scale)
	for guard in _guards:
		guard.configure(setting.speed, setting.vision, setting.reach, setting.memory, rest)


# A sighting shares a position, not a live target. Only listeners in the same
# open pocket investigate. A wall, floor or closed door breaks the call.
func _report(feet: Vector3, caller: Guard) -> void:
	var here := caller.splash_center()
	var radius: float = SIGHT_CALL[difficulty]
	for guard in _roster:
		if guard == caller or guard.sleeping or not guard.splashable():
			continue
		if guard.global_position.distance_squared_to(caller.global_position) > radius * radius:
			continue
		if guard.hears(here):
			guard.hunt.heard(feet)


# The authored flanks and relief runs still respond to actual impacts.
# Use the caller's position at impact, even if the player has already taken cover.
func _call(at: Vector3, caller: Guard) -> void:
	for guard in _guards:
		if guard == caller or guard.sleeping or absf(guard.position.y - caller.position.y) > HEIGHT_TOLERANCE:
			continue
		var paired: bool = caller is Sentry and not guard.squad.is_empty() and caller.squad == guard.squad
		var reach := CALL_RANGE if paired else LOCAL_RANGE
		if guard.global_position.distance_to(caller.global_position) <= reach and guard.sees(at):
			guard.assist(at, caller if paired else null)
	# Crab pairs are already wired to one another in the authored scenes.
	if not caller is Crab:
		for crab in _crabs:
			if absf(crab.position.y - caller.position.y) <= HEIGHT_TOLERANCE:
				crab.alert_from_partner(at)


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
			if absf(other.position.y - guard.position.y) > HEIGHT_TOLERANCE:
				continue
			if other.global_position.distance_to(guard.global_position) <= CALL_RANGE \
					and other.sees(guard.global_position + Vector3.UP):
				other.alert(start)
