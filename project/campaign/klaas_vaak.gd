extends "res://campaign/sand_guard.gd"
## The king waits in plain sight. Only the far landing wakes him.
const Look := preload("res://campaign/vaak_view.gd")
const Targets := preload("res://campaign/vaak_zones.gd")
const Bomb := preload("res://campaign/vaak_bomb.gd")
const WIND := [1.50, 1.30, 1.10]
const REST := [1.35, 0.86, 0.58]
const LEAD := [0.18, 0.54, 0.90]
const FOLLOW := 0.45
var awake := false
var _look := Look.new()
var _targets := Targets.new()
var _bomb := Bomb.new()
var _held := Bomb.Ball.new()
var _mode := 1
var _side := 1.0
var _wind := 0.0
var _rest := 0.0
var _release := 0.0


func _init() -> void:
	super("Klaas Vaak", _look, _bomb, 56, _targets)


func set_difficulty(mode: int) -> void:
	_mode = mode
	_soak_required = [44, 56, 72][mode]
	_bomb.set_power([32, 40, 48][mode])


func _ready() -> void:
	super()
	_shape.radius = 1.50
	_shape.height = 6.4
	_collider.position.y = _shape.height / 2.0
	_targets.collision_layer = 0
	add_child(_held)
	_held.hide()
	_look.command(0, 0, 0, _side)


func awaken() -> void:
	if awake:
		return
	awake = true
	_targets.follow(_look)
	_targets.collision_layer = 4


func head_center() -> Vector3:
	return to_global(_look.head_center())


func splash_center() -> Vector3:
	return to_global(_look.splash_center())


func advance(delta: float, player: CharacterBody3D) -> void:
	if sleeping:
		_held.hide()
		super(delta, player)
		return
	_time += delta
	if not awake:
		_look.command(_time, 0, 0, _side)
		return
	hunt.advance(delta)
	_look.advance_hit(delta)
	_attack(delta, player, player.global_position - global_position)
	_targets.follow(_look)


func _attack(delta: float, player: CharacterBody3D, offset: Vector3) -> void:
	_rest = maxf(0, _rest - delta)
	if _release > 0:
		_release = maxf(0, _release - delta)
		_look.command(_time, 0, 1.0 - _release / FOLLOW, _side)
		if _release == 0:
			_side = -_side
		return

	var seen := _clear(head_center(), player.global_position + Vector3.UP * 0.9)
	if seen:
		hunt.spotted(player.global_position)
		rotation.y = atan2(offset.x, offset.z)
	winding_up = seen and _rest <= 0
	var tempo := 1.25 if strength_remaining() <= 0.5 else 1.0
	_wind = minf(1, _wind + delta * tempo / WIND[_mode]) if winding_up else 0.0
	_look.command(_time, _wind, 0, _side)
	_held.visible = winding_up
	if not winding_up:
		return
	_held.position = _look.hand_center(_side)
	_held.scale = Vector3.ONE * Bomb.SIZE * minf(1.0, _wind * 1.6)
	_held.fly(0.0)
	if _wind < 1.0 or _bomb.visible:
		return

	# Alternate between the current line and a lead. Commit at release.
	var lead: float = LEAD[_mode] if _side < 0 else 0.0
	var drift := player.velocity.slide(Vector3.UP) * lead * Bomb.duration(offset)
	var target := player.global_position + drift.limit_length(9.0)
	target.y = global_position.y
	_bomb.launch(_held.global_position, target, get_rid())
	_held.hide()
	_wind = 0.0
	winding_up = false
	_release = FOLLOW
	_rest = REST[_mode] / tempo
