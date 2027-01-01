extends "res://campaign/sand_guard.gd"
## Ambush on a single flat bed. The target is fixed at the dive. Moving
## across the furrow is safe, even before the Oorwurm breaks the surface.
const Lane := preload("res://campaign/guard_lane.gd")
const Earwig := preload("res://campaign/oorwurm_view.gd")
const Strike := preload("res://campaign/oorwurm_strike.gd")
const Targets := preload("res://campaign/oorwurm_zones.gd")
const STALK := 0.65
const DIG := 0.40
const RISE := 0.30
const LASH := RISE + 0.18
const CLOSE := LASH + 0.12
const RELEASE := CLOSE + 0.30
const STAND_OFF := 1.65
const TRAVEL_LIMIT := 13.0
const CLEARANCE := 0.58
enum Phase { PROWL, DIVE, TUNNEL, HEAVE, STRIKE, RECOVER }

@export var beat := Vector2(2.5, 0)
@onready var _lane := Lane.new(global_position, beat)
@onready var _heading := global_basis.z
var phase := Phase.PROWL
var _look := Earwig.new()
var _strike := Strike.new()
var _targets := Targets.new()
var _speed := 10.0
var _heave := 0.32
var _age := 0.0
var _travel := 0.0
var _distance := 0.0
var _stride := 0.0
var _side := 1.0


func _init() -> void:
	super("Oorwurm", _look, _strike, 8, _targets)
	notice_range = 14.0


func set_difficulty(mode: int) -> void:
	_soak_required = [6, 8, 10][mode]
	_speed = [7.5, 10.0, 12.5][mode]
	_heave = [0.48, 0.32, 0.20][mode]


func _ready() -> void:
	super()
	_shape.radius = CLEARANCE
	_shape.height = 1.20
	_collider.position.y = _shape.height / 2
	_pose(0.0, 0.0, 0.0)


func head_center() -> Vector3:
	return to_global(_look.head_pose().origin)


func splash_center() -> Vector3:
	return to_global(_look.body_pose().origin)


func _pose(dive: float, lash: float, snap: float) -> void:
	rotation.y = atan2(_heading.x, _heading.z)
	_look.animate(_time, _stride, dive, lash, snap)
	# Remove the water target as the head goes under. Continue sweeping
	# against the architecture and other guards, but pass under the player.
	var exposed := dive < 0.23
	if exposed != splashable():
		_targets.collision_layer = 4 if exposed else 0
		collision_layer = 8 if exposed else 0
		set_collision_mask_value(3, exposed)
	if exposed:
		_targets.follow(_look.body_pose(), _look.head_pose())


func _enter(next: Phase) -> void:
	phase = next
	_age = 0.0


func _attack(delta: float, player: CharacterBody3D, offset: Vector3) -> void:
	_time += delta
	_age += delta
	var dive := 0.0
	var lash := 0.0
	var snap := 0.0
	match phase:
		Phase.PROWL:
			_stalk(delta, player, offset)
		Phase.DIVE:
			dive = smoothstep(0.0, DIG, _age)
			if _age >= DIG:
				_enter(Phase.TUNNEL)
		Phase.TUNNEL:
			dive = 1.0
			_dig(delta)
			_strike.trail(delta, _travel, 0.0, -1.0)
		Phase.HEAVE:
			dive = 1.0
			_strike.trail(delta, _travel, smoothstep(0.0, _heave, _age), -1.0)
			if _age >= _heave:
				_enter(Phase.STRIKE)
		Phase.STRIKE:
			dive = 1.0 - smoothstep(0.0, RISE, _age)
			var release := 1.0 - smoothstep(CLOSE, RELEASE, _age)
			lash = smoothstep(RISE, LASH, _age) * release
			snap = smoothstep(LASH, CLOSE, _age) * release
			_strike.trail(delta, _travel, 1.0, _age / 0.65)
			if winding_up and _age >= CLOSE:
				_strike.snap(global_position)
				winding_up = false
			if _age >= RELEASE:
				_strike.hide()
				_side = -_side
				_enter(Phase.RECOVER)
		Phase.RECOVER:
			# Scuttle out of the last bite, then acquire a fresh line.
			var tangent := Vector3(_heading.z, 0, -_heading.x) * _side
			var motion := (tangent * 0.7 - _heading) * 2.6 * delta
			_stride += _lane.sweep(self, motion).length()
			if _age >= 0.56 + rest_adjustment * 0.33:
				_enter(Phase.PROWL)
	_pose(dive, lash, snap)


func _stalk(delta: float, player: CharacterBody3D, offset: Vector3) -> void:
	var flat := offset.slide(Vector3.UP)
	if absf(offset.y) > 1.1 or flat.length() > hunt.range_for(notice_range) or flat.is_zero_approx() \
			or not _clear(splash_center(), player.global_position + Vector3.UP * 0.84):
		_age = 0.0
		var walked := hunt.search_or_patrol(self, _lane, delta, 1.8)
		if not walked.is_zero_approx():
			_heading = walked.normalized()
			_stride += walked.length()
		return
	hunt.spotted(player.global_position)
	var forward := flat.normalized()
	var yaw := rotate_toward(atan2(_heading.x, _heading.z), atan2(flat.x, flat.z), 6.0 * delta)
	_heading = Vector3(sin(yaw), 0, cos(yaw))
	if _age >= STALK and flat.length() <= TRAVEL_LIMIT + STAND_OFF and _heading.dot(forward) > 0.995:
		_strike.launch(global_position, player.global_position, get_rid())
		_heading = _strike.direction
		_distance = clampf(flat.length() - STAND_OFF, 0.0, TRAVEL_LIMIT)
		_travel = 0.0
		winding_up = true
		_enter(Phase.DIVE)
		return
	var tangent := Vector3(forward.z, 0, -forward.x) * _side
	var closing := clampf((flat.length() - 5.0) * 0.55, -1.4, 1.3)
	var step := (forward * closing + tangent).normalized() * 3.1 * delta
	var moved := _lane.sweep(self, step)
	_stride += moved.length()
	if moved.length() < step.length() * 0.9:
		_side = -_side


func _dig(delta: float) -> void:
	var motion := _heading * minf(_speed * delta, _distance - _travel)
	if motion.is_zero_approx() or not _lane.supported(self, motion, CLEARANCE):
		_enter(Phase.HEAVE)
		return
	var from := global_position
	var blocked := move_and_collide(motion)
	_travel += global_position.distance_to(from)
	if blocked or _travel >= _distance - 0.0001:
		_enter(Phase.HEAVE)
