extends "res://campaign/sand_guard.gd"
## Author at the foot of a flat face, 0.70 m out, local +Z into the room.
## All marks are relative to that placement. No path or player coordinates belong here.
const Climber := preload("res://campaign/apien_view.gd")
const Pair := preload("res://campaign/apien_pair.gd")
const Targets := preload("res://campaign/apien_zones.gd")
const WINDUP := 0.90
const GAP := 0.82
const RECOVERY := 1.25
const MARKS := [Vector3(2.4, 5.2, 0), Vector3(-2.6, 3.5, 0),
		Vector3(1.7, 4.2, 0), Vector3(-1.6, 5.35, 0)]

enum Phase { CLIMB, DRAW, SECOND, DROP, RECOVER }
var phase := Phase.CLIMB
var _look := Climber.new()
var _targets := Targets.new()
var _mark := 0
var _age := 0.0
var _fall_speed := 0.0
var _rest := 0.0
@onready var _anchor := global_transform


func _init() -> void:
	super("Druul apien", _look, Pair.new(), 5, _targets)
	notice_range = 14.0


func set_difficulty(mode: int) -> void:
	_soak_required = [4, 5, 6][mode]


func _ready() -> void:
	super()
	_targets.follow(_look.chest_pose(), _look.head_pose())


func head_center() -> Vector3:
	return to_global(_look.head_pose().origin)


func splash_center() -> Vector3:
	return to_global(_look.chest_pose().origin)


func _enter(next: Phase) -> void:
	if next == Phase.DROP or next == Phase.RECOVER:
		_look.remember_pose()
	phase = next
	_age = 0.0
	winding_up = phase == Phase.DRAW or phase == Phase.SECOND


func soak(amount: int, base_hit := false) -> bool:
	if sleeping:
		return false
	var loose := winding_up and amount >= 2
	super(amount, base_hit)
	if sleeping or loose:
		_enter(Phase.DROP)
	# The inherited return value is reserved for stopping a sandstorm.
	return false


# The wall supplies the heading, even when the player is behind the guard.
func advance(delta: float, player: CharacterBody3D) -> void:
	hunt.advance(delta)
	_look.advance_hit(delta)
	_time += delta
	_age += delta
	if phase == Phase.DROP:
		_fall_speed += 19.0 * delta
		var distance := global_position.y - _anchor.origin.y
		var descent := minf(_fall_speed * delta, distance)
		# Players can run under the perch. A falling guard must not balance on one.
		var mask := collision_mask
		collision_mask = 1 | 2
		var landed := move_and_collide(Vector3.DOWN * descent) != null or descent >= distance
		collision_mask = mask
		if landed:
			_fall_speed = 0.0
			_enter(Phase.RECOVER)
		else:
			_look.tumble(_age)
	elif phase == Phase.RECOVER and not sleeping and _age >= RECOVERY:
		_enter(Phase.CLIMB)
	if phase == Phase.RECOVER:
		_look.land(_age, sleeping)
	elif phase != Phase.DROP:
		_attack(delta, player, player.global_position - global_position)
	if not sleeping:
		_targets.follow(_look.chest_pose(), _look.head_pose())
	_look.shadow(global_position.y - _anchor.origin.y)


func _attack(delta: float, player: CharacterBody3D, offset: Vector3) -> void:
	var aim := player.global_position + Vector3.UP * 1.05
	var seen := offset.length() <= hunt.range_for(notice_range) and offset.dot(global_basis.z) > -0.5 \
			and _clear(head_center(), aim)
	if seen:
		hunt.spotted(player.global_position)
	var motion := Vector3.ZERO
	_rest -= delta
	if winding_up and not seen:
		_enter(Phase.CLIMB)
	if phase == Phase.CLIMB:
		var goal: Vector3 = _anchor * MARKS[_mark]
		var step := global_position.move_toward(goal, (4.25 if hunt.active() else 2.45) * delta) - global_position
		if _supported(global_position + step) and not test_move(global_transform, step):
			global_position += step
			motion = global_basis.inverse() * step
			if global_position.is_equal_approx(goal):
				_mark = (_mark + 1) % MARKS.size()
				if seen and _rest <= 0.0:
					_enter(Phase.DRAW)
		else:
			_mark = (_mark + 1) % MARKS.size()
	var period := GAP if phase == Phase.SECOND else WINDUP
	var progress := minf(_age / period, 1.0) if winding_up else 0.0
	_look.cling(_time, to_local(aim) if seen else Vector3.BACK, motion, progress)
	if progress < 1.0:
		return
	var palm := _look.release_point()
	if _clear(splash_center(), palm) and _clear(palm, aim):
		sand.launch(palm, aim, get_rid())
		if phase == Phase.DRAW:
			_enter(Phase.SECOND)
			return
	_rest = 1.05 + rest_adjustment
	_enter(Phase.CLIMB)


func _supported(at: Vector3) -> bool:
	var start := at + Vector3.UP * 0.8
	var ray := PhysicsRayQueryParameters3D.create(start, start - global_basis.z * 0.78, 1)
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	return not hit.is_empty() and hit.normal.dot(global_basis.z) > 0.99 \
			and absf(start.distance_to(hit.position) - 0.70) < 0.07
