extends "res://campaign/korrel.gd"
## A flat beat and a short response to nearby impacts. No pursuit across gaps or stairs.
const Lane := preload("res://campaign/guard_lane.gd")
const TAKEOFF := REST + WARNING
const FLICK_SPEED := 12.0
const FLICK_HIT := 12
const VETERAN_SOAK := [3, 5, 6]
const RUN_SPEED := 4.8
@export var veteran := false
@export var beat := Vector2.ZERO
@export var squad: StringName
@onready var _lane := Lane.new(global_position, beat)
@onready var _normal_range := notice_range

var alarm_left := 0.0
var _shot_origin := Vector3.ZERO
var _patrol_speed := 1.4
var _sight := 0.0
var _alarm_sight := 0.0
var _memory := 0.0
var _jump_velocity := Vector3.ZERO
var _stride := 0.0
var _turn_left := 0.0
var _answered := false


func _init() -> void:
	super(Sand.new(FLICK_SPEED, FLICK_HIT))


func set_difficulty(mode: int) -> void:
	_soak_required = VETERAN_SOAK[mode] if veteran else LIGHT_GUARD_SOAK[mode]
	_look.set_veteran(veteran)


func configure(speed: float, vision: float, reach: float, memory: float, rest: float) -> void:
	_patrol_speed = speed
	_sight = _normal_range * vision
	_alarm_sight = reach
	_memory = memory
	alarm_left = minf(alarm_left, _memory)
	recovery_seconds = rest


func sees(point: Vector3) -> bool:
	return _clear(global_position + Vector3.UP, point)


func alert(origin: Vector3) -> void:
	if not sleeping:
		_shot_origin = origin
		alarm_left = _memory


func assist(at: Vector3) -> void:
	if sleeping:
		return
	alert(at)
	# Repeated jets refresh awareness, never extend the run or redirect a leap.
	if not _answered and _time <= TAKEOFF:
		_lane.assist(global_position, at)
		_answered = true


func advance(delta: float, player: CharacterBody3D) -> void:
	if sleeping:
		super(delta, player)
		return
	alarm_left = maxf(0.0, alarm_left - delta)
	if alarm_left == 0.0:
		_answered = false
	notice_range = _alarm_sight if alarm_left > 0 else _sight
	var target := player.global_position
	# Finish an existing throw normally. Korrel checks cover again at release.
	if _time >= REST or (global_position.distance_to(target) <= notice_range
			and sees(target + Vector3.UP * 1.16)):
		var movement := _reposition(delta)
		super(delta, player)
		_look.combat_step(global_basis.inverse() * movement, delta)
		return
	_model.advance_hit(delta)
	# Keep the rest clock running, but don't start a warning while looking away.
	_time = minf(_time + delta, REST - 0.2)
	_zones.scale = Vector3.ONE
	# A distant partner still turns toward the shot. It cannot track through cover.
	if not _lane.assisting() and alarm_left > _memory - 0.85:
		var heading := _shot_origin - global_position
		rotation.y = rotate_toward(rotation.y, atan2(heading.x, heading.z), 6.5 * delta)
	elif _patrol(delta):
		_look.march(_stride)
		return
	_look.animate(_time, Vector3.ONE)


func _reposition(delta: float) -> Vector3:
	_turn_left = 0.0
	# Keep moving while gathering sand. Plant both feet for the deep crouch.
	if _time < REST + WARNING * 0.42:
		return _lane.walk(self, (RUN_SPEED if _lane.assisting() else _patrol_speed + 0.85) * delta)
	if _time + delta <= TAKEOFF:
		return Vector3.ZERO
	if _time <= TAKEOFF:
		_jump_velocity = _lane.launch(global_position, 2.3) / HOP
	var flying := minf(_time + delta, TAKEOFF + HOP) - maxf(_time, TAKEOFF)
	var requested := _jump_velocity * flying
	var movement := _lane.sweep(self, requested)
	if movement.dot(requested) < 0.95 * requested.length_squared():
		_jump_velocity = Vector3.ZERO
	return movement


func _patrol(delta: float) -> bool:
	var toward := _lane.toward(global_position)
	if toward.length() < 0.025:
		_lane.turn()
		_turn_left = 0.45
		return false
	var heading := atan2(toward.x, toward.z)
	rotation.y = rotate_toward(rotation.y, heading, 6.5 * delta)
	_turn_left = maxf(0.0, _turn_left - delta)
	if _turn_left > 0.0 or absf(angle_difference(rotation.y, heading)) > 0.15:
		return false
	var walked := _lane.walk(self, (RUN_SPEED if _lane.assisting() else _patrol_speed) * delta).length()
	if walked > 0.0001:
		_stride = fposmod(_stride + TAU * walked / Look.STRIDE, TAU)
		return true
	_turn_left = 0.45
	return false
