extends "res://campaign/sand_guard.gd"
## A dormant sentinel. The level objective decides when to wake it.
const Look := preload("res://campaign/skallebieter_view.gd")
const Targets := preload("res://campaign/skallebieter_zones.gd")
const Volley := preload("res://campaign/skallebieter_volley.gd")
const Bomb := preload("res://campaign/skallebieter_bomb.gd")
const WIND := [1.1, 0.95, 0.85]
const GAP := [0.64, 0.53, 0.46]
const REST := [2.4, 1.85, 1.50]
const LEAD := [0.58, 0.84, 0.98]
const FOLLOW := 0.17
const RISE := 1.15
var awake := false
var _look := Look.new()
var _targets := Targets.new()
var _volley := Volley.new()
var _mode := 1
var _rise := 0.0
var _round := 0
var _wind := 0.0
var _rest := 0.0
var _release := 0.0


func _init() -> void:
	super("Skallebieter", _look, _volley, 60, _targets)
	notice_range = 20.0


func set_difficulty(mode: int) -> void:
	_mode = mode
	_soak_required = [40, 60, 80][mode]
	_volley.damage = [25, 30, 35][mode]


func _ready() -> void:
	super()
	_shape.radius = 1.65
	_shape.height = 5.65
	_collider.position.y = _shape.height / 2.0
	collision_layer = 0
	_targets.collision_layer = 0
	hide()


func awaken() -> void:
	if awake:
		return
	awake = true
	_look.rise(0.0)
	_targets.follow(_look)
	collision_layer = 8
	show()


func head_center() -> Vector3:
	return to_global(_look.head_pose().origin)


func splash_center() -> Vector3:
	return to_global(_look.ring_pose(4).origin)


func advance(delta: float, player: CharacterBody3D) -> void:
	if not awake:
		return
	if _rise < RISE:
		# Rear from a coil on this floor. Keep the water targets in the pose
		# but inert until the whole sentinel has emerged.
		_rise = minf(_rise + delta, RISE)
		_look.rise(_rise / RISE)
		_targets.follow(_look)
		if _rise >= RISE:
			_targets.collision_layer = 4
		return
	if sleeping:
		super(delta, player)
		return
	hunt.advance(delta)
	_look.advance_hit(delta)
	_time += delta
	_attack(delta, player, player.global_position - global_position)
	_targets.follow(_look)


# Lead a straight retreat. Every other bomb also cuts across a strafe.
# Estimate flight time again after predicting the landing point, then commit.
func _aim(player: CharacterBody3D, wind: float) -> Vector3:
	var at := player.global_position + Vector3.UP * 0.08
	var line := (at - global_position).slide(Vector3.UP).normalized()
	if line.is_zero_approx():
		return at
	var retreat := line * maxf(0.0, player.velocity.dot(line))
	var drift := retreat * 0.96
	if _round % 2 == 1:
		drift += player.velocity.slide(Vector3.UP).slide(line) * LEAD[_mode]
	var offset := at - _look.release_point()
	var flight := Bomb.flight_time(offset + drift * Bomb.flight_time(offset))
	return at + (drift * flight).limit_length(10.6) * smoothstep(0.0, 0.85, wind)


func _attack(delta: float, player: CharacterBody3D, offset: Vector3) -> void:
	_rest = maxf(0.0, _rest - delta)
	_release = maxf(0.0, _release - delta)
	var chest := player.global_position + Vector3.UP * 1.05
	var seen := offset.length() <= hunt.range_for(notice_range) and _clear(head_center(), chest)
	if seen:
		hunt.spotted(player.global_position)
	winding_up = seen and _rest <= 0.0 and _release <= 0.0
	var duration: float = WIND[_mode] if _round == 0 else GAP[_mode] - FOLLOW
	_wind = minf(1.0, _wind + delta / duration) if winding_up else 0.0
	var target := _aim(player, _wind) if seen else hunt.last_seen
	if seen and _release <= 0.0:
		var forward := target - global_position
		rotation.y = atan2(forward.x, forward.z)
	if _wind >= 1.0:
		var mouth := _look.release_point()
		if _clear(head_center(), mouth) and _clear(mouth, chest):
			_volley.launch(mouth, target, get_rid())
			_round += 1
			_release = FOLLOW
			if _round >= 3 + _mode:
				# Shorten recovery once half the sand armour has washed away.
				_rest = REST[_mode] * (0.6 if strength_remaining() <= 0.5 else 1.0)
				_round = 0
		_wind = 0.0
		winding_up = false
	var recoil := maxf(0.001, 1.0 - _release / FOLLOW) if _release > 0 else 0.0
	_look.animate(_time, _wind, recoil)
