extends Node3D
## A single accepted shot. The session advances flight before enemy actions.
const Pistol := preload("res://player/water_pistol.gd")
const BombView := preload("res://player/bomb_view.gd")
const RocketView := preload("res://player/rocket_view.gd")
const BOMB_GRAVITY := Vector3.DOWN * 22.0
const BOMB_RADII := Vector3(1.15, 2.15, 2.8)
const ROCKET_RADII := Vector3(1.35, 2.70, 3.60)
var point: Vector3
var rocket := false
var _velocity: Vector3
var _gravity: Vector3
var _radii: Vector3
var _power: Vector3i
var _time := 0.0
var _burst := false
var _query := PhysicsRayQueryParameters3D.new()
var _view: BombView
var _contact: Dictionary


func launch(shot: Dictionary, multiplier: int, sender: RID, show_effects := true) -> void:
	rocket = shot.slot == Pistol.ROCKET
	if show_effects:
		_view = RocketView.new() if rocket else BombView.new()
		add_child(_view)
	_gravity = Vector3.ZERO if rocket else BOMB_GRAVITY
	_radii = ROCKET_RADII if rocket else BOMB_RADII
	_power = Vector3i(shot.strength, roundi(shot.strength * 0.5), 1) * multiplier
	point = shot.muzzle
	_velocity = shot.velocity
	_contact = shot.blocked
	_query.exclude = [sender]
	_query.collision_mask = Pistol.SOLIDS
	_query.collide_with_areas = true
	_query.hit_from_inside = true
	if _view and _contact.is_empty():
		_view.fly(point, _velocity)


## True only on the tick of the first contact, including a blocked nozzle.
func advance(delta: float) -> bool:
	if _burst:
		if not _view or _view.fade(delta):
			queue_free()
		return false
	if _contact.is_empty():
		_query.from = point
		_query.to = point + (_velocity + _gravity * delta * 0.5) * delta
		_contact = get_world_3d().direct_space_state.intersect_ray(_query)
	if not _contact.is_empty():
		_burst = true
		if _view:
			_view.burst(_contact.position, _contact.normal)
		# Start visibility rays just on the wet side of the struck surface.
		point = _contact.position + _contact.normal * 0.005
		return true
	_time += delta
	if _time >= Pistol.PROJECTILE_LIFE - 0.00001:
		queue_free()
		return false
	point = _query.to
	_velocity += _gravity * delta
	if _view:
		_view.fly(point, _velocity)
	return false


func can_lift(feet: Vector3) -> bool:
	if not _burst or _contact.normal.y < 0.7:
		return false
	if (_contact.collider.collision_layer & 1) == 0 or point.y > feet.y + 0.05:
		return false
	if point.distance_to(feet) > _radii.x:
		return false
	var path := PhysicsRayQueryParameters3D.create(point, feet + Vector3.UP * 0.30, 1)
	path.hit_from_inside = true
	return get_world_3d().direct_space_state.intersect_ray(path).is_empty()


## Preserve the exact water target on impact, even on a grazing hit.
func direct_shape(target: Node3D) -> int:
	var collider: Node = _contact.collider
	if collider is Area3D and collider.get_parent() == target:
		return _contact.shape
	return -1


## A direct contact replaces the radial hit. Scenery screens the splash first.
func power_at(target: Node3D, center: Vector3) -> int:
	var collider: Node = _contact.collider
	if collider == target or direct_shape(target) >= 0:
		return _power.x
	var distance := point.distance_to(center)
	if distance > _radii.z:
		return 0
	var cover := PhysicsRayQueryParameters3D.create(point, center, 1)
	cover.hit_from_inside = true
	var blocker := get_world_3d().direct_space_state.intersect_ray(cover)
	if not blocker.is_empty() and blocker.collider != target:
		return 0
	if distance <= _radii.x:
		return _power.x
	return _power.y if distance <= _radii.y else _power.z
