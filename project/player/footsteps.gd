extends RefCounted
## Measure horizontal travel after collision, never intended movement.
const WALK_STEP := 1.35
const RUN_STEP := 1.7
const CRAWL_STEP := 1.2
const RUN_THRESHOLD := 5.2
const LAND_TIME := 0.16

var _travel := 0.0
var _elapsed := 0.0
var _airborne := 0.0
var _had_floor := false


func advance(distance: float, grounded: bool, swimming: bool, crawling: bool,
		delta: float) -> StringName:
	if delta <= 0.0:
		return &""
	# Ignore warps and long frame gaps. Allow for interpolated match snapshots.
	if swimming or delta > 0.25 or distance > maxf(0.65, 16.0 * delta):
		_had_floor = false
		_airborne = 0.0
		_clear_stride()
		return &""
	if not grounded:
		_airborne += delta
		return &""
	var landed := _had_floor and _airborne >= LAND_TIME
	_had_floor = true
	_airborne = 0.0
	if landed or distance < 0.08 * delta:
		_clear_stride()
		return &"land" if landed else &""

	# Average over a step so a burst of network updates cannot turn a walk
	# into a run. Keep the fractional remainder across frames.
	_travel += distance
	_elapsed += delta
	var running := _travel / _elapsed >= RUN_THRESHOLD
	var stride := CRAWL_STEP if crawling else (RUN_STEP if running else WALK_STEP)
	if _travel < stride:
		return &""
	_elapsed *= 1.0 - stride / _travel
	_travel -= stride
	return &"crawl" if crawling else (&"run" if running else &"walk")


func _clear_stride() -> void:
	_travel = 0.0
	_elapsed = 0.0
