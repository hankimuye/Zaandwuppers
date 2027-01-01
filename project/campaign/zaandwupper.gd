extends "res://campaign/sand_guard.gd"
## One-storey battlements only. Follow a visible target until takeoff, never in flight.
const Lane := preload("res://campaign/guard_lane.gd")
const Jumper := preload("res://campaign/zaandwupper_view.gd")
const HitZones := preload("res://campaign/zaandwupper_zones.gd")
const Impact := preload("res://campaign/landing_impact.gd")
const SOAK_REQUIRED := 6
const APPROACH := 0.55
const FOLD := 0.85
const RECOVERY := 1.50
const REACH := 9.5
const LEAP_SPEED := 9.5
const STAND_OFF := 1.08
const GRAVITY := 19.0

enum Phase { TRACK, FOLDING, AIR, LAND }
@export var beat := Vector2(3.6, 0)
@onready var _lane := Lane.new(global_position, beat)
var phase := Phase.TRACK
var _look := Jumper.new()
var _impact := Impact.new()
var _target := HitZones.new()
var _side := 1.0
var _age := 0.0
var _heading := Vector3.BACK
var _travel := Vector3.ZERO
var _duration := 0.0
var _stopped := false


func _init() -> void:
	super("Zaandwupper", _look, _impact, SOAK_REQUIRED, _target)
	notice_range = 10.5


func _ready() -> void:
	super()
	_pose(Vector3.ZERO)


func splash_center() -> Vector3:
	return global_position + Vector3.UP * _look.body_height()


func _pose(motion: Vector3) -> void:
	var bend := smoothstep(0.0, FOLD * 0.84, _age) if winding_up else 0.0
	var flight := _age / _duration if phase == Phase.AIR else -1.0
	var landing := _age / (RECOVERY + rest_adjustment) if phase == Phase.LAND else -1.0
	_look.animate(_time, motion, bend, flight, landing)
	_target.follow(_look.head_height(), _look.foot_clearance())
	# The jump is too low to walk under. Keep the footprint reserved so a
	# player cannot step inside the landing capsule during the descent.
	var lift := position.y - _floor
	_shape.height = _look.head_height() + 0.32 + lift
	_collider.position.y = _shape.height * 0.5 - lift


func _attack(delta: float, player: CharacterBody3D, offset: Vector3) -> void:
	_time += delta
	_age += delta
	var motion := Vector3.ZERO
	match phase:
		Phase.TRACK, Phase.FOLDING:
			motion = _track(delta, player, offset)
		Phase.AIR:
			_fly()
		Phase.LAND:
			if _age >= RECOVERY + rest_adjustment:
				phase = Phase.TRACK
				_age = 0.0
				_side = -_side
	rotation.y = atan2(_heading.x, _heading.z)
	winding_up = phase == Phase.FOLDING
	_pose(global_basis.inverse() * motion)


func _track(delta: float, player: CharacterBody3D, offset: Vector3) -> Vector3:
	var flat := offset.slide(Vector3.UP)
	var seen := absf(offset.y) <= 1.2 and flat.length() <= hunt.range_for(notice_range) \
			and _clear(global_position + Vector3.UP * _look.head_height(),
					player.global_position + Vector3.UP * 1.1)
	if not seen:
		phase = Phase.TRACK
		_age = 0.0
		var walked := hunt.search_or_patrol(self, _lane, delta, 1.55)
		if not walked.is_zero_approx():
			_heading = walked.normalized()
		return walked / delta
	hunt.spotted(player.global_position)
	_heading = flat.normalized()
	if phase == Phase.FOLDING:
		if _age >= FOLD:
			_takeoff(flat)
		return Vector3.ZERO
	if _age >= APPROACH and flat.length() <= REACH + STAND_OFF:
		phase = Phase.FOLDING
		_age = 0.0
		return Vector3.ZERO
	# Push away after a close landing. Leave room for the next bound.
	var side := Vector3(_heading.z, 0, -_heading.x) * _side
	var closing := clampf((flat.length() - 6.0) * 0.55, -1.55, 1.0)
	var step := (side + _heading * closing).normalized() * 3.65 * delta
	var moved := _lane.sweep(self, step)
	if moved.length() < 0.9 * step.length():
		_side = -_side
	return moved / delta


func _takeoff(flat: Vector3) -> void:
	_travel = _heading * clampf(flat.length() - STAND_OFF, 0.0, REACH)
	_duration = clampf(_travel.length() / LEAP_SPEED, 0.64, 0.86)
	_age = 0.0
	if not _clear_path():
		# The target may be visible across a gap or over a low piece of cover.
		phase = Phase.TRACK
		_side = -_side
		return
	phase = Phase.AIR
	_stopped = false
	_impact.launch(global_position, global_position + _travel, get_rid())


func _clear_path() -> bool:
	# Check both the footprint and overhead clearance before committing.
	# Sweep overlapping copies of the folded capsule up to the extended apex.
	var overhead := GRAVITY * _duration * _duration / 8.0 + 0.65
	if test_move(global_transform, Vector3.UP * overhead):
		return false
	for fraction: float in [0.0, 0.5, 1.0]:
		var start := global_transform
		start.origin.y += fraction * overhead
		if test_move(start, _travel):
			return false
	var support := PhysicsRayQueryParameters3D.new()
	support.collision_mask = 1
	var steps := maxi(1, ceili(_travel.length() / 0.35))
	for i in range(1, steps + 1):
		var at := global_position + _travel * (float(i) / steps)
		support.from = at + Vector3.UP * 0.06
		support.to = at - Vector3.UP * 0.06
		var hit := get_world_3d().direct_space_state.intersect_ray(support)
		if hit.is_empty() or hit.normal.y < 0.99:
			return false
	return true


func _fly() -> void:
	var t := minf(1.0, _age / _duration)
	if not _stopped:
		var to_mark := (_impact.global_position - global_position).slide(Vector3.UP)
		var step := to_mark - _travel * (1.0 - t)
		if move_and_collide(step):
			# A body can enter the lane after takeoff. Stop the horizontal motion here.
			_stopped = true
			_impact.global_position = global_position - Vector3.UP * (position.y - _floor)
	position.y = _floor + 0.5 * GRAVITY * _duration * _duration * t * (1.0 - t)
	_impact.gather(t)
	if t >= 1.0:
		phase = Phase.LAND
		_age = 0.0
		_impact.touchdown(global_position)
