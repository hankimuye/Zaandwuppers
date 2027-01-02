extends "res://campaign/sand_attack.gd"
## A committed run down one floor. No damage from the wake or the stopping point.
const Lane := preload("res://campaign/guard_lane.gd")
const RADIUS := 0.84
const HIT := 32
const RUN_ON := 2.45
const START_SPEED := 5.0
const ACCELERATION := 25.0
const TOP_SPEED := 15.0
const GRAINS := 42
var lane: Lane
var direction := Vector3.ZERO
var travel := 0.0
var struck := false
var _remaining := 0.0
var _speed := 0.0
var _grit := MultiMesh.new()
@onready var _actor := get_parent() as CharacterBody3D


func _ready() -> void:
	hide()
	var chips := MultiMeshInstance3D.new()
	chips.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	chips.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var chalk := StandardMaterial3D.new()
	chalk.albedo_color = Color("ffe4a3")
	var grain := BoxMesh.new()
	grain.material = chalk
	_grit.transform_format = MultiMesh.TRANSFORM_3D
	_grit.mesh = grain
	_grit.instance_count = GRAINS
	chips.multimesh = _grit
	add_child(chips)


func launch(origin: Vector3, target: Vector3, _sender: RID) -> void:
	var line := (target - origin).slide(Vector3.UP)
	direction = line.normalized()
	_remaining = line.length() + RUN_ON
	travel = 0.0
	struck = false
	_speed = START_SPEED
	global_position = origin
	look_at(origin + direction, Vector3.UP, true)
	_trail()
	_release()


func advance(delta: float, player: CharacterBody3D) -> int:
	if not visible:
		return 0
	var speed := minf(_speed + ACCELERATION * delta, TOP_SPEED)
	var step := minf((_speed + speed) * 0.5 * delta, _remaining)
	_speed = speed
	var motion := direction * step
	if not lane.supported(_actor, motion, RADIUS):
		hide()
		return 0
	var start := _actor.global_position
	var collision := _actor.move_and_collide(motion)
	global_position = _actor.global_position
	travel += start.distance_to(global_position)
	_remaining -= step
	if collision or _remaining <= 0.0:
		struck = collision != null and collision.get_collider() == player
		hide()
		return HIT if struck else 0
	_trail()
	return 0


# Two short sprays of grit behind the contact patch. Travel drives the cycle.
func _trail() -> void:
	for i in GRAINS:
		var t := fposmod(travel * 0.39 + 0.618 * i, 1.0)
		var side := -1.0 if i % 2 else 1.0
		var point := Vector3(side * (0.18 + t * (0.68 + 0.28 * sin(i))),
				0.035 + t * (1.0 - t) * (1.55 + 0.65 * cos(i)), -2.35 * t)
		var size := (1.0 - t) * (0.07 + 0.02 * sin(1.7 * i)) * smoothstep(0.0, 0.3, travel)
		var pose := Basis(Vector3.RIGHT, i + 4.0 * t).scaled(Vector3.ONE * maxf(0.001, size))
		_grit.set_instance_transform(i, Transform3D(pose, point))
