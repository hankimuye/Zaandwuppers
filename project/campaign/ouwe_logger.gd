extends "res://campaign/sand_guard.gd"
## A foundry guard commits his footing before raising both forepaws.
## The player can lure him away from the narrow arch or jump the slam.
const Lane := preload("res://campaign/guard_lane.gd")
const View := preload("res://campaign/logger_view.gd")
const Wave := preload("res://campaign/logger_wave.gd")
const Targets := preload("res://campaign/logger_zones.gd")
const Watch := preload("res://campaign/korrel_watch.gd")
const REACH := 4.75
const PLANT := 1.65
const DROP := 0.21
const RISE := 0.56
const RESET := 0.6
enum Phase { PATROL, PRESS, LIFT, STRIKE, IMPACT, REST, RISE }

@export var beat := Vector2(2.4, 0)
@export var partner: Watch.Sentry
@onready var _lane := Lane.new(global_position, beat)
@onready var _heading := global_basis.z
var phase := Phase.PATROL
var alarm_left := 0.0
var _look := View.new()
var _targets := Targets.new()
var _wave := Wave.new()
var _time_in_phase := 0.0
var _hold := 0.8
var _exposure := 1.1
var _pace := 2.45
var _memory := 5.0
var _alert_range := 19.0
var _travel := 0.0
var _last := Vector3.ZERO
var _side := 1.0


func _init() -> void:
	super("Ouwe logger", _look, _wave, 18, _targets)
	armoured = true
	notice_range = 13.0


func set_difficulty(mode: int) -> void:
	_soak_required = [14, 18, 22][mode]
	_hold = [1.04, 0.80, 0.58][mode]
	_exposure = [1.42, 1.10, 0.86][mode]
	_pace = [2.05, 2.45, 2.85][mode]
	_memory = Watch.SETTINGS[mode].memory
	_alert_range = Watch.SETTINGS[mode].reach


func _ready() -> void:
	super()
	_shape.height = 3.18
	_shape.radius = 1.06
	_collider.position.y = 1.59
	splashed.connect(_alert)
	if partner:
		partner.splashed.connect(_alert)
	_last = global_position
	_pose(0.0)


func head_center() -> Vector3:
	return to_global(_look.head_pose().origin)


func splash_center() -> Vector3:
	return to_global(_look.body_pose().origin)


func blocks_splash(_origin: Vector3, direct_shape: int) -> bool:
	return direct_shape >= 0 and _targets.zone(direct_shape) == Zones.Zone.SHELL


func _alert(at: Vector3) -> void:
	var center := splash_center()
	if not sleeping and absf(at.y - center.y) <= Watch.HEIGHT_TOLERANCE \
			and center.distance_to(at) <= Watch.LOCAL_RANGE and _clear(center, at):
		alarm_left = _memory


func _enter(next: Phase) -> void:
	_time_in_phase = 0.0
	phase = next
	armoured = phase != Phase.REST
	winding_up = phase == Phase.LIFT or phase == Phase.STRIKE


func _approach(delta: float, player: CharacterBody3D, offset: Vector3) -> void:
	var flat := offset.slide(Vector3.UP)
	var distance := flat.length()
	var sight := maxf(hunt.range_for(notice_range), _alert_range) if alarm_left > 0 else hunt.range_for(notice_range)
	if distance > sight or absf(offset.y) > 1.15 or distance < 0.01 \
			or not _clear(splash_center(), player.global_position + Vector3.UP * 1.16):
		if phase != Phase.PATROL:
			_enter(Phase.PATROL)
		var walk := hunt.search_or_patrol(self, _lane, delta, 0.88)
		if not walk.is_zero_approx():
			_turn(walk, delta)
		return

	hunt.spotted(player.global_position)
	var forward := flat / distance
	var right := Vector3(forward.z, 0, -forward.x)
	if phase == Phase.PATROL:
		_enter(Phase.PRESS)
		# Leave the Korrel's throwing lane clear until committing the strike.
		if partner and not partner.sleeping and partner.sees(splash_center()):
			_side = -1.0 if right.dot(partner.global_position - global_position) > 0 else 1.0
	_turn(forward, delta)
	if _time_in_phase >= RESET and distance <= REACH and _heading.dot(forward) >= 0.998:
		var blow := forward * PLANT
		var floor_point := global_position + blow
		if _lane.supported(self, blow, 0.0) and _clear(global_position + Vector3.UP * 0.3,
				floor_point + Vector3.UP * 0.3):
			_heading = forward
			_enter(Phase.LIFT)
			_wave.launch(global_position, floor_point, get_rid())
			return
	var close := clampf(distance - 3.65, -1.1, _pace)
	var stride := (forward * close + right * _side * 0.84).limit_length(_pace) * delta
	var moved := _lane.sweep(self, stride)
	if moved.dot(stride) < 0.65 * stride.length_squared():
		_side = -_side


func _turn(toward: Vector3, delta: float) -> void:
	var yaw := rotate_toward(atan2(_heading.x, _heading.z), atan2(toward.x, toward.z), 2.45 * delta)
	_heading = Vector3(sin(yaw), 0, cos(yaw))


func _attack(delta: float, player: CharacterBody3D, offset: Vector3) -> void:
	_time += delta
	_time_in_phase += delta
	alarm_left = maxf(0, alarm_left - delta)
	match phase:
		Phase.PATROL, Phase.PRESS:
			_approach(delta, player, offset)
		Phase.LIFT:
			_wave.warn(_time_in_phase / (_hold + DROP))
			if _time_in_phase >= _hold:
				_enter(Phase.STRIKE)
		Phase.STRIKE:
			_wave.warn(minf(1.0, (_hold + _time_in_phase) / (_hold + DROP)))
			if _time_in_phase >= DROP:
				_wave.touchdown()
				_enter(Phase.IMPACT)
		Phase.IMPACT:
			if _time_in_phase >= Wave.SPREAD:
				_enter(Phase.REST)
		Phase.REST:
			if _time_in_phase >= _exposure:
				_enter(Phase.RISE)
		Phase.RISE:
			if _time_in_phase >= RISE:
				_side = -_side
				_enter(Phase.PATROL)
	_pose(delta)


func _pose(delta: float) -> void:
	rotation.y = atan2(_heading.x, _heading.z)
	var step := global_position - _last
	_last = global_position
	_travel += step.length()
	var velocity_local := global_basis.inverse() * step / delta if delta > 0.0 else Vector3.ZERO
	var lift := 0.0
	var slam := 0.0
	var opening := 0.0
	match phase:
		Phase.LIFT:
			lift = smoothstep(0.0, _hold * 0.82, _time_in_phase)
		Phase.STRIKE:
			lift = 1.0
			slam = pow(minf(_time_in_phase / DROP, 1.0), 2.0)
		Phase.IMPACT, Phase.REST, Phase.RISE:
			lift = 1.0
			slam = 1.0
			if phase == Phase.REST:
				opening = smoothstep(0.0, 0.085, _time_in_phase) \
						* smoothstep(0.0, 0.12, _exposure - _time_in_phase)
			elif phase == Phase.RISE:
				lift -= smoothstep(0.0, RISE, _time_in_phase)
	_look.animate(_time, _travel, velocity_local, lift, slam, opening)
	_targets.follow(_look)
