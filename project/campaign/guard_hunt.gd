extends RefCounted
## Confirmed contact lasts for the attempt. A guard acting on a report
## searches for a limited time unless it sees the player or takes a hit.
signal sighted(feet: Vector3)

const Lane := preload("res://campaign/guard_lane.gd")
const MEMORY := [1.4, 4.0, 8.0]
const EXTRA_REACH := [2.0, 6.0, 12.0]
const PACE := [2.05, 3.75, 5.75]
const RADIUS := [2.8, 4.2, 6.0]
const SECTORS := [Vector3.FORWARD, Vector3.RIGHT, Vector3.BACK, Vector3.LEFT]
var mode := 1
var committed := false
var remaining := 0.0
var last_seen := Vector3.ZERO
var _call_left := 0.0
var _scan_left := 0.0
var _offset := Vector3.ZERO
var _sector := 0
var _stalled := 0.0
var _nearest := INF
var _sidestep := Vector3.ZERO
var _sidestep_left := 0.0


func finish() -> void:
	committed = false
	remaining = 0.0


func advance(delta: float) -> void:
	_sidestep_left = maxf(0.0, _sidestep_left - delta)
	remaining = maxf(0.0, remaining - delta)
	_call_left = maxf(0.0, _call_left - delta)
	_scan_left = maxf(0.0, _scan_left - delta)


func active() -> bool:
	return committed or remaining > 0.0


func range_for(sight: float) -> float:
	return sight + EXTRA_REACH[mode] if active() else sight


func _mark(point: Vector3) -> void:
	if last_seen.distance_squared_to(point) > 2.25:
		_sidestep_left = 0.0
	remaining = MEMORY[mode]
	last_seen = point
	_offset = Vector3.ZERO
	_sector = 0
	_stalled = 0.0
	_nearest = INF


# Jets identify the firing point. Explosions identify only the blast.
func attacked(origin: Vector3) -> void:
	if not committed or remaining == 0.0:
		_mark(origin)
	committed = true


func heard(point: Vector3) -> void:
	# Do not replace a more recent personal sighting with a teammate's report.
	if not committed or remaining < MEMORY[mode] - 0.25:
		_mark(point)


func spotted(feet: Vector3) -> void:
	committed = true
	_mark(feet)
	_scan_left = 0.25
	# No forwarding an ally's report. Only actual contact can call again.
	if _call_left <= 0.0:
		_call_left = 2.5
		sighted.emit(feet)


# Outside attack range a fleeing player can still be seen across open ground.
# Check four times per second while searching. Walls freeze the last report.
func scan_due() -> bool:
	if not committed or _scan_left > 0.0:
		return false
	_scan_left = 0.25
	return true


# Search around the last sighting, then revisit the centre. Different
# neighbours fan out. Change sectors on stalled approaches, e.g. a ledge.
func search_point(actor: CharacterBody3D, delta: float) -> Vector3:
	var distance := (last_seen + _offset - actor.global_position).slide(Vector3.UP).length()
	if distance < _nearest - 0.1:
		_nearest = distance
		_stalled = 0.0
	else:
		_stalled += delta
	if distance < 0.30 or _stalled >= 1.15:
		_offset = Vector3.ZERO if _sector == SECTORS.size() else \
				SECTORS[(_sector + actor.get_index()) % SECTORS.size()] * RADIUS[mode]
		_sector = (_sector + 1) % (SECTORS.size() + 1)
		_stalled = 0.0
		_nearest = INF
	return last_seen + _offset


# Close on the remembered point, trying the shoulder of an obstruction.
# Each attempted step still goes through the lane's floor and body checks.
func approach(actor: CharacterBody3D, lane: Lane, delta: float, pace: float) -> Vector3:
	var line := (search_point(actor, delta) - actor.global_position).slide(Vector3.UP)
	# Keep one short sidestep even across repeated sightings. Probing both
	# shoulders every tick can swap sides 60 times a second at a stair lip.
	var stride := pace * delta
	if _sidestep_left > 0.0:
		return lane.sweep(actor, _sidestep * stride)
	var step := line.limit_length(stride)
	var moved := lane.sweep(actor, step)
	if step.is_zero_approx() or moved.length_squared() > step.length_squared() * 0.05:
		return moved
	_sidestep_left = 0.32
	_sidestep = Vector3.ZERO
	var side := step.cross(Vector3.UP).normalized()
	for direction: Vector3 in [side, -side, -step.normalized()]:
		if not lane.supported(actor, direction * pace * _sidestep_left, 0.28):
			continue
		var detour := lane.sweep(actor, direction * (stride - moved.length()))
		if not detour.is_zero_approx():
			_sidestep = direction
			return moved + detour
	return moved


func search_or_patrol(actor: CharacterBody3D, lane: Lane, delta: float, pace: float) -> Vector3:
	if not active():
		return lane.walk(actor, delta * pace)
	return approach(actor, lane, delta, minf(PACE[mode], pace * 2.4))
