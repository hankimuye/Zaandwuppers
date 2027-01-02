extends "res://campaign/sand_attack.gd"
## The jumper owns the arc. Only its actual touchdown can spend a shield or add drowsiness.
const Dust := preload("res://campaign/landing_sand.gd")
const HIT := 28
const FADE := 0.50
var _dust := Dust.new()
var _landed := false
var _age := 0.0


func _ready() -> void:
	hide()
	add_child(_dust)


func launch(_origin: Vector3, target: Vector3, _sender: RID) -> void:
	global_position = target
	_landed = false
	_age = 0.0
	_dust.gather(0.0)
	reset_physics_interpolation()
	_release()


func gather(progress: float) -> void:
	_dust.gather(progress)


func touchdown(at: Vector3) -> void:
	global_position = at
	_landed = true
	cue.emit(&"slam")


func advance(delta: float, player: CharacterBody3D) -> int:
	if not visible or not _landed:
		return 0
	var first := _age == 0.0
	_age += delta
	if _age >= FADE:
		hide()
		return 0
	_dust.burst(_age / FADE)
	if not first:
		return 0
	var offset := player.global_position - global_position
	if absf(offset.y) > 0.65 or offset.slide(Vector3.UP).length() > Dust.RADIUS:
		return 0
	var ray := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 0.18,
			player.global_position + Vector3.UP * 0.90, 1 | 2)
	ray.hit_from_inside = true
	return HIT if get_world_3d().direct_space_state.intersect_ray(ray).is_empty() else 0
