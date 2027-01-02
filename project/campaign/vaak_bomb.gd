extends "res://campaign/sandball.gd"
## Aim for the ground at release. The warning circle marks the intended landing.
## A pillar can stop the sphere sooner and shield whoever is on the other side.
const Sound := preload("res://player/sound_settings.gd")
const RADIUS := 0.90
const BLAST := 5.5
const CORE := 1.0
const SIZE := RADIUS / 0.2225
const Dust := preload("res://campaign/sandstorm_view.gd")
const Ball := preload("res://campaign/sandball_view.gd")
var _mark := Dust.new()
var _flight := 0.0
var _age := 0.0
var shots := 0


func _init() -> void:
	super(40, RADIUS)


func _ready() -> void:
	super()
	_target.scale = Vector3.ONE * (RADIUS / 0.25)
	add_child(_mark)
	_mark.top_level = true
	_mark.global_basis = Basis.IDENTITY


func set_power(power: int) -> void:
	_direct = power


static func duration(offset: Vector3) -> float:
	return clampf(offset.slide(Vector3.UP).length() / 18.0, 1.24, 2.05)


func launch(origin: Vector3, target: Vector3, sender: RID) -> void:
	# Aim the sphere's underside at the floor so the mark stays accurate.
	shots += 1
	_age = 0.0
	_flight = duration(target - origin)
	_burst = false
	_start(origin, target + Vector3.UP * RADIUS, sender, _flight, Vector3.DOWN * 22)
	_sweep.collision_mask = _query.collision_mask
	_sweep.clear_exceptions()
	_sweep.add_exception_rid(sender)
	_sync_target()
	_view.scale = Vector3.ONE * SIZE
	_view.fly(0.0)
	_mark.global_position = target
	_mark.reset_physics_interpolation()
	_mark.show()
	_mark.warn(0.0, BLAST)


func intercept(shooter: Vector3) -> bool:
	if not super(shooter):
		return false
	_mark.hide()
	return true


func advance(delta: float, player: CharacterBody3D) -> int:
	if not visible:
		return 0
	var flying := not _burst
	var result := super(delta, player)
	if flying and _burst:
		Sound.impact(self)
		_mark.hide()
		# Scale the shared puff and expanding dust front to the actual blast.
		var scale_factor := BLAST / OUTER
		_view.scale = Vector3.ONE * scale_factor
	elif flying:
		_age += delta
		_mark.warn(minf(1, _age / _flight), BLAST)
	return result


func _splash(player: CharacterBody3D) -> int:
	var feet := player.global_position
	var half: float = player.half_height() if player is Motor else 0.9
	var closest := feet
	closest.y = clampf(global_position.y, feet.y, feet.y + 2.0 * half - 0.2)
	var distance := global_position.distance_to(closest)
	if distance >= BLAST:
		return 0
	var ray := PhysicsRayQueryParameters3D.create(global_position, feet + Vector3.UP * half, 1 | 2)
	ray.hit_from_inside = true
	if not get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
		return 0
	return maxi(1, roundi(_direct * (1.0 - smoothstep(CORE, BLAST, distance))))
