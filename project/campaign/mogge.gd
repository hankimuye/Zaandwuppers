extends "res://campaign/flying_guard.gd"
## A short lateral run at chest height, then a stop that gives away the line.
## Place its patrol across a clear flat strip, local X along the beat.
const Gnat := preload("res://campaign/mogge_view.gd")
const Nip := preload("res://campaign/mogge_nip.gd")
const Targets := preload("res://campaign/mogge_zones.gd")
const Watch := preload("res://campaign/korrel_watch.gd")
const BRAKE_RANGE := 4.1
const LANDING := 0.25
const EYE_LINE := 1.14
# Limit the whole approach, including any extra sweep during the Korrel's windup.
const FLANK_SECONDS := 0.82
enum Phase { PATROL, SKIM, BRAKE, NIP, RECOVER }
@export var partner: Watch.Sentry
@onready var _anchor := global_transform
var phase := Phase.PATROL
var alarm_left := 0.0
var _look := Gnat.new()
var _nip := Nip.new()
var _targets := Targets.new()
var _age := 0.0
var _hold := 0.54
var _rest := 0.80
var _alert_range := 19.0
var _memory := 5.0
var _side := 1.0
var _mark := Vector3.ZERO
var _bank := 0.0
var _warn := 0.0
var _tired := 0.0
var _thrust := 0.0


func _init() -> void:
	super("Mogge", _look, _nip, 7, _targets)
	notice_range = 13.0


func set_difficulty(mode: int) -> void:
	_soak_required = [5, 7, 9][mode]
	_hold = [0.72, 0.54, 0.40][mode]
	_nip.speed = [11.0, 14.0, 17.0][mode]
	_rest = [1.05, 0.80, 0.60][mode]
	_alert_range = Watch.SETTINGS[mode].reach
	_memory = Watch.SETTINGS[mode].memory


func _ready() -> void:
	super()
	_flight_body(0.37, LANDING)
	collision_mask |= 32  # Keep the low skimmer inside the quay railings.
	_targets.fit(_look)
	_targets.follow(_look)
	splashed.connect(_alert)
	if partner:
		partner.splashed.connect(_alert)


func head_center() -> Vector3:
	return to_global(_look.head_pose().origin)


func splash_center() -> Vector3:
	return to_global(_look.body_pose().origin)


func _landed() -> void:
	_look.landed()


func _alert(at: Vector3) -> void:
	if not sleeping and absf(global_position.y - at.y) <= Watch.HEIGHT_TOLERANCE \
			and global_position.distance_to(at) <= Watch.LOCAL_RANGE and _clear(global_position, at):
		alarm_left = _memory


func _enter(next: Phase) -> void:
	_age = 0.0
	phase = next
	winding_up = phase == Phase.BRAKE


func _shift(motion: Vector3) -> void:
	var hit := move_and_collide(motion)
	if hit:
		move_and_collide(hit.get_remainder().slide(hit.get_normal()))


func _patrol(delta: float) -> float:
	if phase != Phase.PATROL:
		_enter(Phase.PATROL)
	var point := _anchor * Vector3(1.05 * sin(_time * 2.4), 0.07 * sin(_time * 5.2), 0)
	var step := (point - global_position).limit_length(delta * 5.6)
	if not step.is_zero_approx():
		rotation.y = atan2(step.x, step.z)
	_shift(step)
	return 0.24 * cos(_time * 2.4)


func _approach(delta: float, player: CharacterBody3D, offset: Vector3) -> float:
	var flat := offset.slide(Vector3.UP)
	var distance := flat.length()
	var reach := maxf(hunt.range_for(notice_range), _alert_range) if alarm_left > 0 else hunt.range_for(notice_range)
	if distance > reach or absf(offset.y + EYE_LINE) >= 1.5 \
			or not _clear(global_position, player.global_position + Vector3.UP * EYE_LINE):
		if hunt.active():
			_age = 0.0
			var to := (hunt.search_point(self, delta) - global_position).slide(Vector3.UP)
			if not to.is_zero_approx():
				rotation.y = atan2(to.x, to.z)
				_shift(to.limit_length(hunt.PACE[hunt.mode] * delta))
			return 0.0
		return _patrol(delta)
	hunt.spotted(player.global_position)
	var forward := flat.normalized()
	var across := forward.cross(Vector3.UP)
	if phase == Phase.PATROL:
		_enter(Phase.SKIM)
		# Pick a side once. A partner can move or fall asleep during this pass.
		if partner and not partner.sleeping and partner.sees(global_position):
			_side = -1.0 if across.dot(partner.global_position - global_position) > 0 else 1.0
		return 0.0
	# Keep crossing while the Korrel winds up, but commit early enough that
	# the later sand throw can catch someone who stops after a short dodge.
	var flank := _age < FLANK_SECONDS and partner and not partner.sleeping \
			and partner.winding_up and partner.sees(global_position)
	if distance <= BRAKE_RANGE and not flank:
		_mark = global_position + flat
		_enter(Phase.BRAKE)
		return 0.0
	var inward := 0.0 if distance <= BRAKE_RANGE else 7.6
	var strafe := _side * (4.4 if _age < 0.42 else 2.7)
	_shift((forward * inward + across * strafe) * delta)
	return 0.10 * strafe


func _attack(delta: float, player: CharacterBody3D, offset: Vector3) -> void:
	_time += delta
	_age += delta
	alarm_left = maxf(0.0, alarm_left - delta)
	var bank := 0.0
	if phase == Phase.PATROL or phase == Phase.SKIM:
		bank = _approach(delta, player, offset)
	elif phase == Phase.BRAKE:
		# No aim correction once the wings lift, even if the player changes sides.
		var line := _mark - global_position
		rotation.y = atan2(line.x, line.z)
		if _age >= _hold:
			_nip.launch(global_position, _mark, get_rid())
			_enter(Phase.NIP)
	elif phase == Phase.NIP:
		rotation.y = atan2(_nip.direction.x, _nip.direction.z)
		if not _nip.visible:
			_side = -_side
			_enter(Phase.RECOVER)
	else:
		var kick := 1.0 - smoothstep(0.12, 0.48, _age)
		var back := -_nip.direction * 9.0 + _nip.direction.cross(Vector3.UP) * _side * 5.4
		_shift(back * kick * delta)
		bank = _side * 0.42 * kick
		if _age >= _rest:
			_enter(Phase.PATROL)
	_bank = move_toward(_bank, bank, 4.8 * delta)
	_warn = move_toward(_warn, 1.0 if winding_up else 0.0, 7.5 * delta)
	_thrust = move_toward(_thrust, 1.0 if phase == Phase.NIP else 0.0, 14.0 * delta)
	_tired = move_toward(_tired, 1.0 if phase == Phase.RECOVER else 0.0, 6.5 * delta)
	_look.animate(_time, _bank, -0.22 * _tired, _warn, _thrust, _tired)
	_targets.follow(_look)
