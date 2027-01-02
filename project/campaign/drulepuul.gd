extends "res://campaign/sand_guard.gd"
## Place on an enclosed, flat lane. Mirror the flank and stagger the pair's first rush.

const Lane := preload("res://campaign/guard_lane.gd")
const Rush := preload("res://campaign/drulepuul_rush.gd")
const Imp := preload("res://campaign/drulepuul_view.gd")
const Shell := preload("res://campaign/drulepuul_zones.gd")
const CHARGE_RANGE := 5.65
const RECOVERY := 1.60
const SCUTTLE := 2.4
const ALERT_SECONDS := 4.0
const ALERT_RANGE := 10.5
const PARTNER_RANGE := 6.0

@export var bucket := Color("39857a")
@export var flank_left := false
@export_range(0.0, 2.5) var approach_seconds := 0.60
@export_range(0.0, 2.0) var patrol_width := 0.5
@onready var _home := position
@onready var _lane := Lane.new(global_position, Vector2.ZERO)
@onready var _side := -1.0 if flank_left else 1.0
@onready var _pace := _side
var _imp := Imp.new()
var _rush := Rush.new()
var _engaged := 0.0
var _alert_left := 0.0
var _recover := 0.0
var _charging := false
var _stride := 0.0
var _last := Vector3.ZERO
var _heading := 0.0


func _init() -> void:
	super("Drulepuul", _imp, _rush, LIGHT_GUARD_SOAK[1], Shell.new())
	notice_range = 6.8


func set_difficulty(mode: int) -> void:
	_soak_required = LIGHT_GUARD_SOAK[mode]


func _ready() -> void:
	super()
	_shape.radius = Rush.RADIUS
	_rush.lane = _lane
	_shape.height = 1.12
	_collider.position.y = 0.56
	_last = position
	_imp.animate(0.0, 0.0, Vector3.ZERO, 0.0, false, 0.0, bucket)


func splash_center() -> Vector3:
	return global_position + Vector3.UP * 0.42


func soak(amount: int, base_hit := false) -> bool:
	if not sleeping and amount > 0:
		_alert_left = ALERT_SECONDS
	return super(amount, base_hit)


func alert_from_partner(at: Vector3) -> void:
	if sleeping or splash_center().distance_to(at) > PARTNER_RANGE:
		return
	if _clear(splash_center(), at):
		_alert_left = ALERT_SECONDS


func _attack(delta: float, player: CharacterBody3D, offset: Vector3) -> void:
	_time += delta
	_alert_left = maxf(0.0, _alert_left - delta)
	if _charging and not _rush.visible:
		_charging = false
		_recover = RECOVERY + rest_adjustment
		_side = -_side
		_engaged = 0.0
	var dazed := _recover / (RECOVERY + rest_adjustment)
	if _charging or _recover > 0.0:
		# Never turn to follow a sidestepping player during the committed rush.
		rotation.y = atan2(_rush.direction.x, _rush.direction.z)
		_recover = maxf(0.0, _recover - delta)
	else:
		_track(delta, player, offset)
	_heading = rotation.y
	winding_up = _charging and not _rush.rushing
	var travel := basis.inverse() * (position - _last)
	_stride = fposmod(_stride + TAU * travel.length() / 0.71, TAU)
	_last = position
	_imp.animate(_time, _stride, travel, _rush.wind if winding_up else 0.0,
			_charging and _rush.rushing, dazed, bucket)


func _track(delta: float, player: CharacterBody3D, offset: Vector3) -> void:
	var reach := maxf(hunt.range_for(notice_range), ALERT_RANGE if _alert_left > 0 else 0.0)
	var seen := absf(offset.y) < 1.25 and offset.length() <= reach \
			and _clear(global_position + Vector3.UP * 0.58, player.global_position + Vector3.UP * 0.9)
	if not seen:
		_engaged = 0.0
		if hunt.active():
			hunt.approach(self, _lane, delta, hunt.PACE[hunt.mode])
			# A crab scuttles sideways. Keep watching the last known target,
			# even while rounding a corner or waiting for the lane to clear.
			var focus := (hunt.last_seen - global_position).slide(Vector3.UP)
			rotation.y = _heading
			if focus.length_squared() > 0.25:
				rotation.y = rotate_toward(_heading, atan2(focus.x, focus.z), 7.5 * delta)
			return
		rotation.y = 0.0
		var post := _home + Vector3.RIGHT * patrol_width * _pace
		if position.distance_to(post) < 0.025 or _lane.sweep(self,
				(post - position).limit_length(delta * 0.9)).is_zero_approx():
			_pace = -_pace
		return
	hunt.spotted(player.global_position)
	offset.y = 0.0
	_engaged += delta
	if offset.length() <= CHARGE_RANGE and _engaged >= approach_seconds:
		_rush.launch(global_position, player.global_position, get_rid())
		_charging = _rush.visible
		return
	# Swing around opposite shoulders instead of running straight down the sightline.
	var forward := offset.normalized()
	var tangent := Vector3(forward.z, 0, -forward.x) * _side
	var closing := clampf((offset.length() - 3.8) * 0.55, -0.8, 1.0)
	var pace := maxf(SCUTTLE, hunt.PACE[hunt.mode]) if offset.length() > CHARGE_RANGE else SCUTTLE
	var motion := (tangent + forward * closing).normalized() * pace * delta
	if _lane.sweep(self, motion).length() < motion.length() * 0.9:
		_side = -_side
