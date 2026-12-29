extends CharacterBody3D
## Each guard owns one pinch in flight. The session advances the whole fight.
const Model := preload("res://campaign/korrel_view.gd")
const Zones := preload("res://campaign/korrel_zones.gd")
const Sand := preload("res://campaign/sand.gd")
const WARNING := 0.94
const HOP := 0.84
const RELEASE := 0.34
const REST := 1.58
const SOAK_REQUIRED := 2

@export var notice_range := 0.0
var sand := Sand.new()
var sleeping := false
var winding_up := false
@onready var _floor := position.y
var _time := 0.0
var _soak := 0
var _model := Model.new()
var _zones := Zones.new()
var _shape := CapsuleShape3D.new()
var _collider := CollisionShape3D.new()


func _ready() -> void:
	add_child(sand)
	sand.top_level = true
	collision_layer = 8
	collision_mask = 1 | 2 | 4 | 8
	_shape.radius = 0.56
	_shape.height = 1.52
	_collider.shape = _shape
	_collider.position.y = 0.76
	add_child(_collider)
	add_child(_zones)
	add_child(_model)


func splash_center() -> Vector3:
	return _zones.to_global(Vector3.UP * 0.7)


func soak(amount: int) -> void:
	if sleeping or amount <= 0:
		return
	_soak += amount
	if _soak < SOAK_REQUIRED:
		_model.dampen(float(_soak) / SOAK_REQUIRED)
		return
	sleeping = true
	sand.hide()
	winding_up = false
	_time = 0.0
	collision_layer = 0
	_zones.collision_layer = 0
	_model.doze()


func _clear(from: Vector3, to: Vector3) -> bool:
	var ray := PhysicsRayQueryParameters3D.create(from, to, 1 | 2, [get_rid()])
	ray.hit_from_inside = true
	return get_world_3d().direct_space_state.intersect_ray(ray).is_empty()


func advance(delta: float, player: CharacterBody3D) -> void:
	if sleeping:
		_time += delta
		position.y = move_toward(position.y, _floor, 4.5 * delta)
		_model.settle(_time)
		return

	var offset := player.global_position - global_position
	rotation.y = atan2(offset.x, offset.z)
	var aim := player.global_position + Vector3.UP * 1.16
	var before := _time
	_time += delta
	if before < REST and _time >= REST:
		var distant := notice_range > 0.0 and offset.length() > notice_range
		if distant or sand.visible or not _clear(global_position + Vector3.UP, aim):
			_time = REST - 0.2
	winding_up = _time >= REST and _time < REST + WARNING
	var wind := clampf((_time - REST) / WARNING, 0.0, 1.0)
	var flight := clampf((_time - REST - WARNING) / HOP, 0.0, 1.0)
	var crouch := smoothstep(0.0, 0.65, wind) * (1.0 - smoothstep(0.86, 1.0, wind))
	var leap := 4.0 * flight * (1.0 - flight)
	_shape.height = 1.52 - 0.40 * crouch
	_collider.position.y = _shape.height * 0.5
	position.y = _floor + leap * 0.91
	var release_time := REST + WARNING + RELEASE
	var pose_scale := Vector3(1.0 + crouch * 0.16, 1.0 - crouch * 0.33 + sin(_time * 5.5) * 0.023, 1.0)
	_zones.scale = pose_scale
	_model.pose(_time, pose_scale, crouch, leap, winding_up, _time >= REST and _time < release_time)
	if before < release_time and _time >= release_time:
		var hand := _model.hand.global_position
		if _clear(global_position + Vector3.UP, hand) and _clear(hand, aim):
			sand.launch(hand, aim, get_rid())
	if flight >= 1.0:
		_time = 0.0
