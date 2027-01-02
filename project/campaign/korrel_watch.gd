extends Node3D
## Per-encounter coordination. The session supplies its fixed difficulty before the roster enters the tree.
signal noise(source: Vector3, radius: float)

const Court := preload("res://levels/courtyard.gd")
const Routes := preload("res://campaign/guard_passages.gd")
const Pursuit := preload("res://campaign/korrel_pursuit.gd")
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
## Pairs of local points for additional sighted crossings on level ground.
@export var crossings: PackedVector3Array
@export_range(0.4, 1.0) var recovery_scale := 1.0
var routes: Routes
var _posts := {}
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


# Only the campaign session installs routes. Never share assignments across
# attempts, even if the same geometry or roster is reused.
func guide(court: Court) -> void:
	routes = Routes.new()
	_passages(court)
	if court.lower_route:
		_lower_links(court)
	noise.connect(_noise)
	for guard in _guards:
		route_guard(guard)


# Give the guards the same bends as the player. Add intermediate anchors
# on long stretches so they can pick up the trail halfway down a corridor.
func _lower_links(court: Court) -> void:
	var path := court.lower_route.path
	var lane: Array[Vector3] = []
	for i in range(1, path.size()-1):
		var p := path[i]
		if i == 1 or i == path.size()-2:
			p += path[0 if i == 1 else -1].direction_to(p)
		var point := court.to_global(Vector3(p.x, -court.lower_route.DEPTH, p.y))
		if not lane.is_empty():
			var last := lane.back() as Vector3
			var count := ceili(last.distance_to(point) / 12.0)
			for j in range(1,count):
				lane.append(last.lerp(point,float(j)/count))
		lane.append(point)
	routes.connect_walk(lane)


func _passages(court: Court) -> void:
	var vats := get_node("../Vats").get_children()
	for i in range(0, court.stairs.size(), 2):
		var a := court.to_global(court.stairs[i])
		var b := court.to_global(court.stairs[i + 1])
		# Begin and end on flat ground, clear of the capsule's radius.
		var step := (b - a).slide(Vector3.UP).normalized()
		var entry := a - step
		# Pick a line past refill barrels beside the bottom tread.
		for vat: Node3D in vats:
			if vat.global_position.distance_squared_to(entry) < 1.25 * 1.25:
				var side := step.cross(Vector3.UP)
				entry += side * (1.25 if side.dot(entry - vat.global_position) >= 0 else -1.25)
				break
		routes.stairs(entry, b + step)
	for i in range(1, crossings.size(), 2):
		routes.crossing(to_global(crossings[i - 1]), to_global(crossings[i]))
	routes.link_landings = true


func route_guard(guard: Sentry) -> void:
	guard.pursuit = Pursuit.new(routes)
	guard.pursuit.crossing.connect(_cover.bind(guard))
	guard.floor_snap_length = 0.2
	guard.floor_constant_speed = true


# Ask one guard already on the destination floor to cover a shoulder of
# the landing. The call travels up the stairs and stops at closed geometry.
func _cover(entry: Vector3, exit: Vector3, sighting: Vector3, caller: Sentry) -> void:
	if difficulty == Difficulty.EASY:
		return
	var current: Sentry = _posts.get(exit)
	if current and not current.sleeping and current.pursuit.task == Pursuit.Task.COVER:
		return
	var here := caller.global_position
	if not routes.clear(caller, here, entry) or not routes.clear(caller, entry, exit):
		return
	var best: Sentry
	var post := Vector3.ZERO
	var budget := (34.0 if difficulty == Difficulty.MEDIUM else 39.0) - here.distance_to(entry) - entry.distance_to(exit)
	for other in _guards:
		if other == caller or other.sleeping or other.pursuit.task != Pursuit.Task.LOCAL:
			continue
		var at := other.global_position
		var gap := at.distance_to(exit)
		if absf(at.y - exit.y) > 0.1 or gap >= budget or not routes.clear(other, at, exit):
			continue
		var side := (exit - entry).cross(Vector3.UP).normalized()
		if side.dot(at - exit) < 0:
			side = -side
		var shoulder := exit + side * 2.45
		if other.can_cover(shoulder):
			post = shoulder
			budget = gap
			best = other
	if best:
		best.hunt.heard(sighting)
		best.pursuit.cover(post, 3.0 if difficulty == Difficulty.MEDIUM else 4.0)
		_posts[exit] = best


# Reports of a loud discharge or impact do not identify a moving player.
# Route one free sentry around a corner. Never relay an investigation.
func _noise(source: Vector3, radius: float) -> void:
	var listener: Sentry
	var route := PackedVector3Array()
	var budget: float = radius * [0.65, 1.0, 1.25][difficulty]
	for guard in _guards:
		if guard.sleeping or guard.hunt.active() or guard.pursuit.task != Pursuit.Task.LOCAL:
			continue
		var at := guard.global_position
		if absf(at.y - source.y) > 1.75:
			continue
		var point := Vector3(source.x, at.y, source.z)
		var steps := routes.audible(guard, at, point, budget)
		if steps.is_empty():
			continue
		var distance := 0.0
		for p in steps:
			distance += p.distance_to(at)
			at = p
		listener = guard
		route = steps
		budget = distance
	if listener:
		listener.hunt.heard(route[-1])
		listener.pursuit.listen(route)
