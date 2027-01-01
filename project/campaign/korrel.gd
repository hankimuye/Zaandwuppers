extends "res://campaign/sand_guard.gd"
const Look := preload("res://campaign/korrel_view.gd")
const SIZE := 0.80
const WARNING := 0.94
const HOP := 0.84
const RELEASE := 0.34
const REST := 1.58
const SOAK_REQUIRED := 2
var _look: Look
var recovery_seconds := REST


func _init() -> void:
	# A difficulty reserve can be removed before entering the scene.
	# Wait to allocate child nodes until the session has selected the roster.
	super("Korrel", null, null, SOAK_REQUIRED, null)


func _pinch_attack() -> Sand:
	return Sand.new()


func _ready() -> void:
	_look = Look.new()
	_model = _look
	_zones = Zones.new()
	sand = _pinch_attack()
	super()
	# Keep the physics body at unit scale. Only the model and its matching
	# jet hulls inherit the size change, never the sand in flight or the beat.
	_shape.radius *= SIZE
	_shape.height = 1.52 * SIZE
	_collider.position.y = _shape.height * 0.5
	_look.scale = Vector3.ONE * SIZE
	_zones.scale = Vector3.ONE * SIZE


# A supporting guard can start its own warning once this one leaps or loses its shot.
func preparing_throw(target: Vector3) -> bool:
	return _time < REST + WARNING and not sand.visible \
			and (_time >= REST or notice_range <= 0.0 or global_position.distance_to(target) <= notice_range) \
			and _clear(global_position + Vector3.UP * SIZE, target + Vector3.UP * 1.16)


func _attack(delta: float, player: CharacterBody3D, offset: Vector3) -> void:
	var aim := player.global_position + Vector3.UP * 1.16
	var before := _time
	_time += delta
	if before < REST and _time >= REST:
		var distant := notice_range > 0.0 and offset.length() > notice_range
		if distant or sand.visible or not _clear(global_position + Vector3.UP * SIZE, aim):
			_time = REST - 0.2
	winding_up = _time >= REST and _time < REST + WARNING
	var wind := clampf((_time - REST) / WARNING, 0.0, 1.0)
	var flight := clampf((_time - REST - WARNING) / HOP, 0.0, 1.0)
	var crouch := smoothstep(0.0, 0.65, wind) * (1.0 - smoothstep(0.86, 1.0, wind))
	var leap := 4.0 * flight * (1.0 - flight)
	_shape.height = (1.52 - 0.40 * crouch) * SIZE
	_collider.position.y = _shape.height * 0.5
	position.y = _floor + leap * 0.91
	var release_time := REST + WARNING + RELEASE
	var pose_scale := Vector3(1.0 + crouch * 0.16, 1.0 - crouch * 0.33 + sin(_time * 5.5) * 0.023, 1.0)
	_zones.scale = pose_scale * SIZE
	_look.animate(_time, pose_scale, crouch, wind, flight, RELEASE / HOP)
	if before < release_time and _time >= release_time:
		var hand := _model.release_point()
		if _clear(global_position + Vector3.UP * SIZE, hand) and _clear(hand, aim):
			sand.launch(hand, _lead(hand, aim, player), get_rid())
	if flight >= 1.0:
		_time = REST - recovery_seconds - rest_adjustment


func _lead(_hand: Vector3, aim: Vector3, _player: CharacterBody3D) -> Vector3:
	return aim
