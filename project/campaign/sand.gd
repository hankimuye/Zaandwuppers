extends Node3D
## One pinch in flight. After release it follows a ballistic arc and cannot home.
const SPEED := 6.0
const GRAVITY := Vector3.DOWN * 2.4
var _velocity: Vector3
var _remaining: float
var _query := PhysicsRayQueryParameters3D.new()


func _ready() -> void:
	hide()
	var grain := SphereMesh.new()
	grain.radius = 0.145
	grain.height = 0.29
	grain.radial_segments = 9
	grain.rings = 5
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color("ed8220")
	paint.roughness = 1.0
	grain.material = paint
	for i in 14:
		var speck := MeshInstance3D.new()
		speck.mesh = grain
		if i > 0:
			var angle := i * 2.4
			speck.position = Vector3(cos(angle) * 0.16, sin(angle) * 0.16, 0.054 * i)
			speck.scale *= 0.42 - 0.022 * i
		add_child(speck)


func launch(origin: Vector3, target: Vector3, sender: RID) -> void:
	global_position = origin
	var transit := maxf(0.1, origin.distance_to(target) / SPEED)
	_velocity = (target - origin) / transit - 0.5 * GRAVITY * transit
	_remaining = transit + 0.9
	_query.exclude = [sender]
	_query.collision_mask = 1 | 2 | 4 | 8
	_query.hit_from_inside = true
	look_at(origin + _velocity, Vector3.UP)
	reset_physics_interpolation()
	show()


func advance(delta: float) -> Object:
	if not visible:
		return null
	_remaining -= delta
	_query.from = global_position
	_query.to = global_position + (_velocity + 0.5 * GRAVITY * delta) * delta
	_velocity += GRAVITY * delta
	var hit := get_world_3d().direct_space_state.intersect_ray(_query)
	if not hit.is_empty() or _remaining <= 0:
		hide()
		return hit.get("collider")
	global_position = _query.to
	rotate_object_local(Vector3.BACK, delta * 10.0)
	return null
