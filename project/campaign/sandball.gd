extends "res://campaign/sand.gd"
## Aim once. Only the first contact can cost a pearl or cause drowsiness.
const NEAR := 0.85
const OUTER := 1.8
const FULL_HIT := 25
const EDGE_HIT := 10
var _view := preload("res://campaign/sandball_view.gd").new()
var _burst := false


func _ready() -> void:
	hide()
	add_child(_view)


func launch(origin: Vector3, target: Vector3, sender: RID) -> void:
	var offset := target - origin
	var transit := clampf(Vector2(offset.x, offset.z).length() / 6.25, 0.82, 1.52)
	_start(origin, target, sender, transit, Vector3.DOWN * 14.0)
	_burst = false
	_view.fly(0.0)


func advance(delta: float, player: CharacterBody3D) -> int:
	if not visible:
		return 0
	if _burst:
		if _view.fade(delta):
			hide()
		return 0
	var hit := _travel(delta)
	if hit.is_empty():
		global_basis = Basis(Quaternion(Vector3.FORWARD, _velocity.normalized()))
		_view.fly(delta)
		return 0

	_burst = true
	var normal: Vector3 = hit.normal
	if normal.is_zero_approx():
		normal = -_velocity.normalized()
	global_position += normal * 0.006
	global_basis = Basis(Quaternion(Vector3.UP, normal))
	reset_physics_interpolation()
	_view.burst(OUTER)
	return FULL_HIT if hit.collider == player else _splash(player)


func _splash(player: CharacterBody3D) -> int:
	# Measure to the player's vertical axis. A wall shields its far side.
	var feet := player.global_position
	var nearest := feet
	nearest.y = clampf(global_position.y, feet.y, feet.y + 1.6)
	var distance := global_position.distance_to(nearest)
	if distance > OUTER:
		return 0
	var ray := PhysicsRayQueryParameters3D.create(global_position, feet + Vector3.UP * 0.9, 1 | 2)
	ray.hit_from_inside = true
	if not get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
		return 0
	return FULL_HIT if distance <= NEAR else EDGE_HIT
