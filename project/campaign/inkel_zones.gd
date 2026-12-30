extends "res://campaign/korrel_zones.gd"
## The shield is a third moving water target. Its edge can be beaten by an oblique shot.
const View := preload("res://campaign/inkel_view.gd")
var _body: int
var _shield: int


func _build() -> void:
	_body = _zone([Vector3(-0.43, 0.19, 0.23), Vector3(-0.20, 0.57, 0.50),
			Vector3(0.06, 0.65, 0.57), Vector3(0.31, 0.51, 0.43), Vector3(0.43, 0.23, 0.22)])
	_weak = _zone([Vector3(-0.26, 0.24, 0.24), Vector3(-0.06, 0.38, 0.38),
			Vector3(0.15, 0.35, 0.31), Vector3(0.34, 0.13, 0.14)])


func fit(view: View) -> void:
	var hull := ConvexPolygonShape3D.new()
	hull.points = view.shield_hull()
	_shield = create_shape_owner(self)
	shape_owner_add_shape(_shield, hull)


func follow(view: View) -> void:
	shape_owner_set_transform(_body, view.body_pose())
	shape_owner_set_transform(_weak, view.head_pose())
	shape_owner_set_transform(_shield, view.shield_pose())


func zone(index: int) -> Zone:
	if shape_find_owner(index) == _shield:
		return Zone.SHELL
	return super(index)


# Only the bearer gets protection from the shell. A floor burst on the far
# side can reach under or behind it, regardless of where the player stands.
func screened(origin: Vector3, center: Vector3) -> bool:
	var ray := PhysicsRayQueryParameters3D.create(origin, center, collision_layer)
	ray.collide_with_bodies = false
	ray.collide_with_areas = true
	ray.hit_from_inside = true
	# A burst may start on a different guard. Look past other water targets
	# until this guard's shield or soft body is the first surface.
	var others: Array[RID] = []
	var space := get_world_3d().direct_space_state
	var hit := space.intersect_ray(ray)
	while not hit.is_empty() and hit.collider != self:
		others.append(hit.rid)
		ray.exclude = others
		hit = space.intersect_ray(ray)
	return not hit.is_empty() and zone(hit.shape) == Zone.SHELL
