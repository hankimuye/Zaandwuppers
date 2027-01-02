extends "res://campaign/sand_attack.gd"
## Mark once, check exposure once. A player can safely return after the eruption.
const WARNING := 1.8
const FADE := 1.2
const RADIUS := 2.25
const HIT := 35
var _view := preload("res://campaign/sandstorm_view.gd").new()
var _elapsed := 0.0
var _erupted := false


func _ready() -> void:
	hide()
	add_child(_view)


func launch(_origin: Vector3, target: Vector3, _sender: RID) -> void:
	# A jump at the moment of targeting should still leave the ring on the floor.
	var ray := PhysicsRayQueryParameters3D.create(target + Vector3.UP * 0.1, target + Vector3.DOWN * 2.0, 1)
	var floor_hit := get_world_3d().direct_space_state.intersect_ray(ray)
	if floor_hit.is_empty():
		return
	global_position = floor_hit.position
	_elapsed = 0.0
	_erupted = false
	reset_physics_interpolation()
	show()


func advance(delta: float, player: CharacterBody3D) -> int:
	if not visible:
		return 0
	var age := _elapsed
	_elapsed += delta
	if age + 0.00001 < WARNING:
		_view.warn(age / WARNING, RADIUS)
		return 0
	if age + 0.00001 >= WARNING + FADE:
		hide()
		return 0
	_view.erupt(maxf(0.0, age - WARNING) / FADE, RADIUS)
	if _erupted:
		return 0
	_erupted = true
	cue.emit(&"attack")
	var offset := player.global_position - global_position
	if absf(offset.y) > 1.25 or Vector2(offset.x, offset.z).length() > RADIUS:
		return 0
	var ray := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 0.25,
			player.global_position + Vector3.UP * 0.9, 1 | 2)
	ray.hit_from_inside = true
	return HIT if get_world_3d().direct_space_state.intersect_ray(ray).is_empty() else 0
