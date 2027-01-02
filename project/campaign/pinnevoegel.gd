extends "res://campaign/flying_guard.gd"
## A butterfly protects one assigned ground patrol. Both the fan and the shot
## commit before release. A soaked partner is permanently out of the fight.
signal dried
signal interrupted

const Look := preload("res://campaign/pinnevoegel_view.gd")
const Targets := preload("res://campaign/pinnevoegel_zones.gd")
const Gust := preload("res://campaign/pinnevoegel_gust.gd")
const Watch := preload("res://campaign/korrel_watch.gd")
const FAN_RANGE := 8.5
const FAN_REST := 4.5
const STAGGER_SECONDS := 1.05
const EYE := Vector3.UP * 1.14
enum Phase { PATROL, TRACK, FAN, CAST, RECOVER, STAGGER }
@export var partner: Watch.Sentry
@onready var _anchor := global_transform
var phase := Phase.PATROL
var alarm_left := 0.0
var _look := Look.new()
var _targets := Targets.new()
var _gust := Gust.new()
var _age := 0.0
var _fan_left := 0.0
var _fan_time := 1.18
var _power := 3
var _cast_time := 0.68
var _rest := 0.95
var _memory := 5.0
var _reach := 19.0
var _bank := 0.0
var _side := 1.0
var _mark := Vector3.ZERO


func _init() -> void:
	super("Pinnevoegel", _look, Sand.new(15.0, 16), 10, _targets)
	notice_range = 11.0


func set_difficulty(mode: int) -> void:
	_soak_required = [8, 10, 12][mode]
	_fan_time = [1.50, 1.18, 0.90][mode]
	_power = [2, 3, 3][mode]
	_cast_time = [0.86, 0.68, 0.52][mode]
	_rest = [1.22, 0.95, 0.68][mode]
	_memory = Watch.SETTINGS[mode].memory
	_reach = Watch.SETTINGS[mode].reach


func _ready() -> void:
	super()
	_flight_body(0.44, Look.LANDING)
	_targets.fit(_look)
	_targets.follow(_look)
	add_child(_gust)
	splashed.connect(_alert)
	if partner:
		partner.splashed.connect(_alert)
		splashed.connect(_call_partner)


func head_center() -> Vector3:
	return to_global(_look.head_pose().origin)


func splash_center() -> Vector3:
	return to_global(_look.body_pose().origin)


func _landed() -> void:
	_look.landed()


func _alert(at: Vector3) -> void:
	if not sleeping and global_position.distance_to(at) <= Watch.LOCAL_RANGE and _clear(global_position, at):
		alarm_left = _memory


# This airborne pairing crosses the ground watch's usual height limit.
func _call_partner(at: Vector3) -> void:
	if partner.sleeping or absf(partner.position.y - position.y) <= Watch.HEIGHT_TOLERANCE:
		return  # The watch already handles impacts close to the ground.
	if partner.global_position.distance_to(at) <= Watch.LOCAL_RANGE and partner.sees(at):
		partner.assist(at)


func _can_fan() -> bool:
	if not partner or not partner.can_dry():
		return false
	var point := partner.splash_center()
	return global_position.distance_to(point) <= FAN_RANGE and _clear(global_position, point)


func _enter(next: Phase) -> void:
	if phase == Phase.FAN:
		_gust.hide()
		_fan_left = FAN_REST
	_age = 0.0
	phase = next
	winding_up = phase == Phase.FAN or phase == Phase.CAST
	if phase == Phase.RECOVER or phase == Phase.STAGGER:
		_side = -_side


func soak(amount: int, base_hit := false) -> bool:
	if sleeping or amount <= 0 or not splashable():
		return false
	super(amount, base_hit)
	if sleeping:
		_gust.hide()
	if phase == Phase.FAN:
		_enter(Phase.STAGGER)
		interrupted.emit()
	elif sleeping:
		_enter(Phase.RECOVER)
	# The shared return flag is reserved for a storm interrupted at its base.
	return false


func _fly(to: Vector3, speed: float, delta: float) -> void:
	var motion := (to - global_position).limit_length(speed * delta)
	var hit := move_and_collide(motion)
	if hit:
		move_and_collide(hit.get_remainder().slide(hit.get_normal()))
	var lean := -global_basis.x.dot(motion) / maxf(delta, 0.001)
	_bank = move_toward(_bank, clampf(lean * 0.08, -0.36, 0.36), delta * 2.8)


func _fan(delta: float, eye: Vector3, seen: bool) -> void:
	if not _can_fan():
		_enter(Phase.RECOVER)
		return
	var end := partner.splash_center()
	var across := (global_position - end).slide(Vector3.UP)
	var toward := atan2(-across.x, -across.z)
	rotation.y = lerp_angle(rotation.y, toward, 0.30) if seen else toward
	# Glide in towards the wet guard, keeping the open wings above the crest.
	var perch := end + across.normalized() * 2.2
	perch.y = _anchor.origin.y + 0.28 + 0.13 * sin(13.0 * _age)
	_fly(perch, 3.9, delta)
	if not _can_fan():
		_enter(Phase.RECOVER)
	elif _age >= _fan_time:
		_enter(Phase.RECOVER)
		if partner.dry(_power) > 0:
			_gust.release(end)
			attack_cue.emit(&"fan")
			dried.emit()
			# Completing the rescue earns a countershot with the full amber warning.
			if seen and not sand.visible and _clear(global_position, eye):
				_mark = eye
				_enter(Phase.CAST)
	else:
		_gust.stream(global_position, end, _age, _age / _fan_time)


# Follow the guard after it leaves its beat. When flying alone, retreat
# only a short distance from the fight instead of crossing the whole map.
func _defence() -> Vector3:
	var post := _anchor.origin
	if partner and not partner.sleeping:
		post = partner.global_position.move_toward(post, 3.0)
	elif hunt.committed:
		post = global_position.move_toward(post, 3.0)
	post.y = _anchor.origin.y
	return post


func _attack(delta: float, player: CharacterBody3D, offset: Vector3) -> void:
	_gust.advance(delta)
	_time += delta
	_age += delta
	_fan_left = maxf(0.0, _fan_left - delta)
	alarm_left = maxf(0.0, alarm_left - delta)
	var eye := player.global_position + EYE
	var reach := maxf(hunt.range_for(notice_range), _reach) if alarm_left > 0.0 else hunt.range_for(notice_range)
	var seen := (offset + EYE).length() <= reach and _clear(global_position, eye)
	if seen:
		hunt.spotted(player.global_position)
	# A fresh splash can divert a shot still being prepared, never one in flight.
	if phase != Phase.FAN and phase != Phase.STAGGER and _fan_left == 0.0 and _can_fan():
		_enter(Phase.FAN)
	if phase == Phase.FAN:
		_fan(delta, eye, seen)
	elif phase == Phase.CAST:
		var line := _mark - global_position
		rotation.y = atan2(line.x, line.z)
		_bank = move_toward(_bank, 0.0, delta * 2.4)
		if _age >= _cast_time:
			var start := _look.release_point()
			if _clear(global_position, start) and _clear(start, _mark):
				sand.launch(start, _mark, get_rid())
			_enter(Phase.RECOVER)
	elif phase == Phase.STAGGER:
		_bank = move_toward(_bank, 0.0, delta * 2.4)
		if _age >= STAGGER_SECONDS:
			_enter(Phase.TRACK)
	elif phase == Phase.RECOVER and _age < _rest:
		var escape := _defence() + _anchor.basis.x * _side * 1.8
		_fly(escape, 4.2, delta)
	elif not seen and hunt.active():
		# Follow the moving patrol within rescue range. A lone butterfly
		# can search farther afield, but keeps its original flying height.
		if phase != Phase.TRACK:
			_enter(Phase.TRACK)
		var search := hunt.search_point(self, delta)
		if partner and not partner.sleeping:
			search = partner.global_position.move_toward(search, 5.5)
		search.y = _anchor.origin.y
		var line := search - global_position
		if not line.is_zero_approx():
			rotation.y = atan2(line.x, line.z)
		_fly(search, hunt.PACE[hunt.mode], delta)
		_age = 0.0
	elif not seen:
		if phase != Phase.PATROL:
			_enter(Phase.PATROL)
		var drift := Vector3(1.45 * sin(_time * 1.6), 0.29 * sin(_time * 3.2), 0.7 * sin(_time * 0.8))
		rotation.y = _anchor.basis.get_euler().y + cos(_time * 1.6) * 0.56
		_fly(_anchor * drift, 3.5, delta)
	else:
		if phase != Phase.TRACK:
			_enter(Phase.TRACK)
		var approach := offset.slide(Vector3.UP).normalized()
		var flank := approach.cross(Vector3.UP) * _side
		var goal := player.global_position - approach * 5.4 + flank * 2.25
		goal.y = _anchor.origin.y + 0.38 * sin(_time * 3.2)
		var post := _defence()
		_fly(post + (goal - post).limit_length(4.0), 4.4, delta)
		if _age >= 0.88 and not sand.visible and _clear(global_position, eye):
			_mark = eye
			_enter(Phase.CAST)
	var fan := smoothstep(0.0, 0.18, _age) if phase == Phase.FAN else 0.0
	var aim := smoothstep(0.0, _cast_time, _age) if phase == Phase.CAST else 0.0
	var tired := 1.0 - smoothstep(0.56, STAGGER_SECONDS, _age) if phase == Phase.STAGGER else 0.0
	_look.animate(_time, _bank, fan, aim, tired)
	_targets.follow(_look)
