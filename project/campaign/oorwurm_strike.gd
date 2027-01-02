extends "res://campaign/sand_attack.gd"
## The furrow, mound and spray are harmless. Test one forward pincer sweep
## at the instant of closure, using the same heading as the original run.
const Furrow := preload("res://campaign/oorwurm_furrow.gd")
const HIT := 26
const REACH := 1.84
const WIDTH := 0.78
var direction := Vector3.ZERO
var _furrow := Furrow.new()
var _bite := false


func _ready() -> void:
	add_child(_furrow)
	hide()


func launch(origin: Vector3, target: Vector3, _sender: RID) -> void:
	direction = (target - origin).slide(Vector3.UP).normalized()
	global_position = origin
	_bite = false
	_furrow.reset(origin, direction)
	show()


func trail(delta: float, travel: float, tension: float, burst: float) -> void:
	_furrow.advance(delta, travel, tension, burst)


func snap(at: Vector3) -> void:
	global_position = at
	_bite = true
	cue.emit(&"attack")


func advance(_delta: float, player: CharacterBody3D) -> int:
	if not visible or not _bite:
		return 0
	_bite = false
	var offset := player.global_position - global_position
	var ahead := offset.dot(direction)
	if absf(offset.y) > 1.0 or ahead < 0.0:
		return 0
	var nearest := direction * minf(ahead, REACH)
	if (offset.slide(Vector3.UP) - nearest).length() > WIDTH:
		return 0
	var ray := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 0.67,
			player.global_position + Vector3.UP * 0.84, 1 | 2)
	ray.hit_from_inside = true
	return HIT if get_world_3d().direct_space_state.intersect_ray(ray).is_empty() else 0
