extends "res://campaign/sand_guard.gd"
## Author on a level sorting floor. The rolling line is fixed at the first tuck.
const Lane := preload("res://campaign/guard_lane.gd")
const Louse := preload("res://campaign/beddezeiker_view.gd")
const Roll := preload("res://campaign/beddezeiker_roll.gd")
const Targets := preload("res://campaign/beddezeiker_zones.gd")
const APPROACH := 0.62
const REACH := 10.5
const WINDUP := 0.95
const TIP := 0.30
const RIGHT := 0.30
const UNFOLD := 0.30
enum Phase { PROWL, CURL, ROLL, TOPPLE, BELLY, RIGHTING, UNFOLDING }

@export var beat := Vector2(3.0, 0)
@onready var _lane := Lane.new(global_position, beat)
@onready var _heading := global_basis.z
var phase := Phase.PROWL
var _look := Louse.new()
var _roll := Roll.new()
var _targets := Targets.new()
var _age := 0.0
var _exposure := 1.05
var _stride := 0.0
var _side := 1.0
var _mark := Vector3.ZERO
var _spin := 0.0
var _curl := 0.0
var _opening := 0.0


func _init() -> void:
	super("Beddezeiker", _look, _roll, 8, _targets)
	notice_range = 13.0


func set_difficulty(mode: int) -> void:
	_soak_required = [6, 8, 10][mode]
	_exposure = [1.40, 1.05, 0.80][mode]


func _ready() -> void:
	super()
	# Reserve the rolling footprint even while walking. Curling cannot push the player.
	_shape.height = 2.0 * Roll.RADIUS
	_shape.radius = Roll.RADIUS
	_collider.position.y = Roll.RADIUS
	_roll.lane = _lane
	_pose()


func head_center() -> Vector3:
	return to_global(_look.head_pose().origin)


func belly_center() -> Vector3:
	return to_global(_look.belly_pose().origin)


func splash_center() -> Vector3:
	return global_position + Vector3.UP * lerpf(0.73, Roll.RADIUS, _curl)


func _pose() -> void:
	rotation.y = atan2(_heading.x, _heading.z)
	_look.animate(_time, _stride, _curl, _spin, _opening)
	# Impacts never pierce a rolling shell, regardless of animation pose.
	var exposed := phase == Phase.BELLY
	armoured = phase == Phase.ROLL or (_curl >= 0.52 and not exposed)
	_targets.follow(_look.head_pose(), _look.belly_pose(), armoured, exposed)


func _enter(next: Phase) -> void:
	_age = 0.0
	phase = next
	winding_up = phase == Phase.CURL


func _attack(delta: float, player: CharacterBody3D, offset: Vector3) -> void:
	_time += delta
	_age += delta
	match phase:
		Phase.PROWL:
			_prowl(delta, player, offset)
		Phase.CURL:
			_curl = smoothstep(0.0, WINDUP * 0.85, _age)
			if _age >= WINDUP:
				_roll.launch(global_position, _mark, get_rid())
				_enter(Phase.ROLL)
		Phase.ROLL:
			_spin = _roll.travel / Roll.RADIUS
			if not _roll.visible:
				_enter(Phase.RIGHTING if _roll.struck else Phase.TOPPLE)
		Phase.TOPPLE:
			_opening = smoothstep(0.0, TIP, _age)
			if _age >= TIP:
				_enter(Phase.BELLY)
		Phase.BELLY:
			if _age >= _exposure:
				_enter(Phase.RIGHTING)
		Phase.RIGHTING:
			var rise := smoothstep(0.0, RIGHT, _age)
			_opening = 0.0 if _roll.struck else 1.0 - rise
			# Take the shortest way around to put the feet underneath again.
			_spin = lerp_angle(_roll.travel / Roll.RADIUS, 0.0, rise)
			if _age >= RIGHT:
				_spin = 0.0
				_enter(Phase.UNFOLDING)
		Phase.UNFOLDING:
			_curl = 1.0 - smoothstep(0.0, UNFOLD, _age)
			if _age >= UNFOLD:
				_side = -_side
				_enter(Phase.PROWL)
	_pose()


func _prowl(delta: float, player: CharacterBody3D, offset: Vector3) -> void:
	var flat := offset.slide(Vector3.UP)
	var seen := absf(offset.y) <= 1.2 and flat.length() <= hunt.range_for(notice_range) \
			and _clear(splash_center(), player.global_position + Vector3.UP * 0.9)
	if not seen or flat.is_zero_approx():
		_age = 0.0
		var walked := hunt.search_or_patrol(self, _lane, delta, 1.5)
		if not walked.is_zero_approx():
			_heading = walked.normalized()
			_stride += walked.length()
		return
	hunt.spotted(player.global_position)
	var forward := flat.normalized()
	# Circle out of point-blank range after a hit. Turn visibly after an overshoot.
	var yaw := atan2(_heading.x, _heading.z)
	yaw = rotate_toward(yaw, atan2(forward.x, forward.z), delta * 5.2)
	_heading = Vector3(sin(yaw), 0, cos(yaw))
	if _age >= APPROACH and flat.length() <= REACH and _heading.dot(forward) >= 0.995:
		_mark = player.global_position
		_heading = forward
		_enter(Phase.CURL)
		return
	var closing := clampf((flat.length() - 6.5) * 0.5, -1.65, 1.6)
	var tangent := Vector3(forward.z, 0, -forward.x) * _side
	var step := (forward * closing + tangent).normalized() * 2.4 * delta
	var motion := _lane.sweep(self, step)
	_stride += motion.length()
	if motion.length() < step.length() * 0.9:
		_side = -_side
