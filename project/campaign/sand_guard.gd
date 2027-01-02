@abstract
extends CharacterBody3D
## Shared water hit zones, soaking and sleep. Each guard owns its attack.
signal warning(message: String)
signal splashed(at: Vector3)
signal attack_cue(kind: StringName)
signal succumbed

const LIGHT_GUARD_SOAK := [2, 3, 4]  # Easy, Medium, Hard
const Model := preload("res://campaign/sand_guard_view.gd")
const Attack := preload("res://campaign/sand_attack.gd")
const Zones := preload("res://campaign/korrel_zones.gd")
const Sand := preload("res://campaign/sand.gd")
@export var notice_range := 0.0
var hunt := preload("res://campaign/guard_hunt.gd").new()
var species: String
var rest_adjustment := 0.0
var sand: Attack
var sleeping := false
var armoured := false
var winding_up := false
@onready var _floor := position.y
var _time := 0.0
var _soak := 0
var _model: Model
var _soak_required: int
var _zones: Zones
var _shape := CapsuleShape3D.new()
@onready var _collider := CollisionShape3D.new()


func _init(kind: String, model: Model, attack: Attack, points: int, zones: Zones = Zones.new()) -> void:
	species = kind
	_model = model
	sand = attack
	_soak_required = points
	_zones = zones


func _ready() -> void:
	sand.cue.connect(attack_cue.emit)
	add_child(sand)
	sand.top_level = true
	collision_layer = 8
	collision_mask = 1 | 2 | 4 | 8
	_shape.radius = 0.56
	_shape.height = 1.52
	_collider.shape = _shape
	_collider.position.y = 0.76
	add_child(_collider)
	add_child(_zones)
	add_child(_model)


# Applied once at encounter creation. Heavy guards keep their authored thresholds.
func set_difficulty(_mode: int) -> void:
	pass


func strength_remaining() -> float:
	return clampf(1.0 - float(_soak) / _soak_required, 0.0, 1.0)


func splash_center() -> Vector3:
	return _zones.to_global(Vector3.UP * 0.7)


# Jets already trace these zones. Splash damage must respect their absence too.
func splashable() -> bool:
	return _zones.collision_layer != 0


# A moving shield can block a particular impact without armouring the whole guard.
func blocks_splash(_origin: Vector3, _direct_shape: int) -> bool:
	return false


func deflect() -> void:
	splashed.emit(splash_center())
	_model.glance()


func can_dry() -> bool:
	return not sleeping and _soak > 0 and _soak < _soak_required


# Only an awake guard can lose soak. Drying is silent and leaves the guard's
# animation, collision and score alone.
func dry(amount: int) -> int:
	if not can_dry() or amount <= 0:
		return 0
	var removed := mini(_soak, amount)
	_soak -= removed
	_model.set_wetness(float(_soak) / _soak_required)
	return removed


## Returns true when a base hit interrupted a pending attack.
func soak(amount: int, base_hit := false) -> bool:
	if not splashable() or amount <= 0:
		return false
	# A hit can be heard even on armour or on the final point of soak.
	if armoured:
		deflect()
		return false
	splashed.emit(splash_center())
	_soak += amount
	if _soak < _soak_required:
		_model.dampen(float(_soak) / _soak_required, amount)
		if base_hit and winding_up:
			winding_up = false
			sand.hide()
			return true
		return false
	sleeping = true
	hunt.finish()
	sand.hide()
	winding_up = false
	_time = 0.0
	collision_layer = 0
	_zones.collision_layer = 0
	_model.doze()
	succumbed.emit()
	return false


func _clear(from: Vector3, to: Vector3) -> bool:
	var ray := PhysicsRayQueryParameters3D.create(from, to, 1 | 2, [get_rid()])
	ray.hit_from_inside = true
	return get_world_3d().direct_space_state.intersect_ray(ray).is_empty()


func hears(at: Vector3) -> bool:
	var point := splash_center()
	return absf(point.y - at.y) <= 3.0 and _clear(point, at)


# Keep tracking a retreat across open ground, even beyond throwing range.
# Use the actual guard's height. A buried or dormant guard cannot look out.
func _scan(player: CharacterBody3D) -> void:
	if hunt.scan_due() and splashable() and _clear(splash_center(), player.global_position + Vector3.UP * 0.9):
		hunt.spotted(player.global_position)


func advance(delta: float, player: CharacterBody3D) -> void:
	hunt.advance(delta)
	_model.advance_hit(delta)
	if sleeping:
		_time += delta
		position.y = move_toward(position.y, _floor, 4.5 * delta)
		_model.settle(_time)
		return

	_scan(player)
	var offset := player.global_position - global_position
	rotation.y = atan2(offset.x, offset.z)
	_attack(delta, player, offset)


@abstract func _attack(delta: float, player: CharacterBody3D, offset: Vector3) -> void
