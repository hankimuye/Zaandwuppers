@abstract
extends "res://campaign/sand_guard.gd"
## Low skimmers and high divers both fall onto the surface under the final hit.
var _clearance: float
var _grounded := false


func _flight_body(radius: float, clearance: float) -> void:
	_clearance = clearance
	_shape.radius = radius
	_shape.height = radius * 2.0
	_collider.position.y = 0


# The ordinary guard's home height is airborne here. Find the actual surface
# below the last hit, including raised decks, before handing off to sleep.
func soak(amount: int, base_hit := false) -> bool:
	if sleeping:
		return false
	super(amount, base_hit)
	if sleeping:
		var ray := PhysicsRayQueryParameters3D.create(global_position,
				global_position + Vector3.DOWN * 100.0, 1 | 2, [get_rid()])
		var floor_hit := get_world_3d().direct_space_state.intersect_ray(ray)
		if floor_hit.is_empty():
			_floor = position.y
		else:
			_floor = position.y + floor_hit.position.y - global_position.y + _clearance
	return false


func advance(delta: float, player: CharacterBody3D) -> void:
	super(delta, player)
	if sleeping and not _grounded and is_equal_approx(position.y, _floor):
		_grounded = true
		_landed()


@abstract func _landed() -> void
