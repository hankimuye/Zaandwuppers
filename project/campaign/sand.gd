extends "res://campaign/sand_attack.gd"
## One pinch in flight. After release it follows a ballistic arc and cannot home.
const SPEED := 6.0
const GRAVITY := Vector3.DOWN * 2.4
var _speed: float
var _hit: int
var _gravity: Vector3
var _velocity: Vector3
var _remaining: float
var _query := PhysicsRayQueryParameters3D.new()


func _init(speed := SPEED, damage := 20) -> void:
	_speed = speed
	_hit = damage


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
	var transit := maxf(0.1, origin.distance_to(target) / _speed)
	_start(origin, target, sender, transit, GRAVITY)


func _start(origin: Vector3, target: Vector3, sender: RID, transit: float, gravity: Vector3) -> void:
	global_position = origin
	_gravity = gravity
	_velocity = (target - origin) / transit - 0.5 * gravity * transit
	_remaining = transit + 0.9
	_query.exclude = [sender]
	_query.collision_mask = 1 | 2 | 4 | 8
	_query.hit_from_inside = true
	global_basis = Basis(Quaternion(Vector3.FORWARD, _velocity.normalized()))
	reset_physics_interpolation()
	_release()


func _travel(delta: float) -> Dictionary:
	_remaining -= delta
	_query.from = global_position
	_query.to = global_position + (_velocity + 0.5 * _gravity * delta) * delta
	_velocity += _gravity * delta
	var hit := _first_contact()
	global_position = hit.get("position", _query.to)
	if hit.is_empty() and _remaining <= 0.0:
		hide()
	return hit


func _first_contact() -> Dictionary:
	return get_world_3d().direct_space_state.intersect_ray(_query)


func advance(delta: float, player: CharacterBody3D) -> int:
	if not visible:
		return 0
	var hit := _travel(delta)
	if not hit.is_empty():
		hide()
		return _hit if hit.collider == player else 0
	rotate_object_local(Vector3.BACK, delta * 10.0)
	return 0
