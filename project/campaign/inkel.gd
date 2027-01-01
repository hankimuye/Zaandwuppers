extends "res://campaign/sand_guard.gd"
## Walk sideways behind the scallop. Commit the line at the flash and
## lower the shell only on a miss. The actual shell hull decides what gets wet.
const Lane := preload("res://campaign/guard_lane.gd")
const View := preload("res://campaign/inkel_view.gd")
const Shove := preload("res://campaign/inkel_shove.gd")
const Targets := preload("res://campaign/inkel_zones.gd")
const Watch := preload("res://campaign/korrel_watch.gd")
const REACH := 5.8
const LOWER := 0.21
const RAISE := 0.30
enum Phase { PATROL, PRESS, BRACE, BASH, REST }

@export var beat := Vector2(2.4, 0)
@export var partner: Watch.Sentry
@onready var _lane := Lane.new(global_position, beat)
@onready var _heading := global_basis.z
@onready var _home := global_basis.z
var phase := Phase.PATROL
var alarm_left := 0.0
var _look := View.new()
var _targets := Targets.new()
var _shove := Shove.new()
var _age := 0.0
var _hold := 0.65
var _exposure := 1.08
var _turn_speed := 2.45
var _alert_range := 19.0
var _memory := 5.0
var _side := 1.0
var _travel := 0.0
var _mark := Vector3.ZERO
var _last := Vector3.ZERO
var _opening := 0.0
var _drive := 0.0
var _warn := 0.0


func _init() -> void:
	super("Inkeldekinkeldekoria", _look, _shove, 12, _targets)
	notice_range = 12.0


func set_difficulty(mode: int) -> void:
	_soak_required = [9, 12, 15][mode]
	_hold = [0.85, 0.65, 0.48][mode]
	_shove.speed = [8.0, 10.0, 12.5][mode]
	_exposure = [1.32, 1.08, 0.72][mode]
	_turn_speed = [1.95, 2.45, 3.35][mode]
	_alert_range = Watch.SETTINGS[mode].reach
	_memory = Watch.SETTINGS[mode].memory


func _ready() -> void:
	super()
	_shape.height = 1.76
	_shape.radius = Shove.RADIUS
	_collider.position.y = 0.88
	_shove.lane = _lane
	_targets.fit(_look)
	_last = global_position
	_pose(0.0)
	splashed.connect(_alert)
	if partner:
		partner.splashed.connect(_alert)


func head_center() -> Vector3:
	return to_global(_look.head_pose().origin)


func shell_center() -> Vector3:
	return to_global(_look.shield_pose().origin)


func splash_center() -> Vector3:
	return to_global(_look.body_pose().origin)


func blocks_splash(origin: Vector3, direct_shape: int) -> bool:
	if direct_shape >= 0:
		return _targets.zone(direct_shape) == Zones.Zone.SHELL
	return _targets.screened(origin, splash_center())


func _alert(at: Vector3) -> void:
	var center := splash_center()
	if not sleeping and absf(center.y - at.y) <= Watch.HEIGHT_TOLERANCE \
			and center.distance_to(at) <= Watch.LOCAL_RANGE and _clear(center, at):
		alarm_left = _memory


func _enter(next: Phase) -> void:
	_age = 0.0
	phase = next
	winding_up = phase == Phase.BRACE


func _face(direction: Vector3, delta: float) -> void:
	var yaw := rotate_toward(atan2(_heading.x, _heading.z),
			atan2(direction.x, direction.z), delta * _turn_speed)
	_heading = Vector3(sin(yaw), 0, cos(yaw))


func _approach(delta: float, player: CharacterBody3D, offset: Vector3) -> void:
	var flat := offset.slide(Vector3.UP)
	var distance := flat.length()
	var reach := maxf(hunt.range_for(notice_range), _alert_range) if alarm_left > 0 else hunt.range_for(notice_range)
	if distance > reach or distance < 0.01 or absf(offset.y) > 1.15 \
			or not _clear(head_center(), player.global_position + Vector3.UP * 1.12):
		if phase != Phase.PATROL:
			_enter(Phase.PATROL)
		var step := hunt.search_or_patrol(self, _lane, delta, 1.35)
		_face(step if hunt.remaining > 0 and not step.is_zero_approx() else _home, delta)
		return

	hunt.spotted(player.global_position)
	var forward := flat / distance
	var across := Vector3(forward.z, 0, -forward.x)
	if phase == Phase.PATROL:
		_enter(Phase.PRESS)
		# Approach on the unguarded side. Never change a committed bash to
		# follow a partner that moves or falls asleep during the attack.
		if partner and not partner.sleeping and partner.sees(splash_center()):
			_side = -1.0 if across.dot(partner.global_position - global_position) > 0 else 1.0
	_face(forward, delta)
	if _age >= 0.48 and distance <= REACH and _heading.dot(forward) >= 0.998:
		_heading = forward
		_mark = global_position + flat
		_enter(Phase.BRACE)
		return
	var closing := clampf((distance - 3.5) * 1.6, -2.5, 3.4)
	var step := (forward * closing + across * _side * 1.95) * delta
	var moved := _lane.sweep(self, step)
	if moved.dot(step) < 0.8 * step.length_squared():
		_side = -_side


func _pose(delta: float) -> void:
	rotation.y = atan2(_heading.x, _heading.z)
	var motion := global_position - _last
	_last = global_position
	_travel += motion.length()
	var local := global_basis.inverse() * motion / delta if delta > 0.0 else Vector3.ZERO
	_drive = move_toward(_drive, 1.0 if phase == Phase.BASH else 0.0, 10.0 * delta)
	_warn = smoothstep(0.0, _hold * 0.60, _age) if winding_up else 0.0
	_look.animate(_time, _travel, local, _warn, _drive, _opening)
	_targets.follow(_look)


func _attack(delta: float, player: CharacterBody3D, offset: Vector3) -> void:
	_time += delta
	_age += delta
	alarm_left = maxf(0.0, alarm_left - delta)
	match phase:
		Phase.PATROL, Phase.PRESS:
			_approach(delta, player, offset)
		Phase.BRACE:
			if _age >= _hold:
				_shove.launch(global_position, _mark, get_rid())
				_enter(Phase.BASH)
		Phase.BASH:
			if not _shove.visible:
				_enter(Phase.REST)
		Phase.REST:
			var rise := LOWER + _exposure
			if not _shove.struck:
				_opening = smoothstep(0.0, LOWER, _age) - smoothstep(rise, rise + RAISE, _age)
				# Turn while lifting the shield. The player can keep circling to
				# stay on the soft side, or bait another bash from cover.
				if _age >= rise and absf(offset.y) <= 1.15 and _clear(head_center(),
						player.global_position + Vector3.UP * 1.12):
					_face(offset.slide(Vector3.UP), delta)
			if _age >= (0.50 if _shove.struck else rise + RAISE):
				_side = -_side
				_enter(Phase.PATROL)
	_pose(delta)
