extends "res://campaign/sand_guard.gd"
## Place the guard at the centre of a clear air pocket below a lantern.
## The initial transform fixes the patrol plane and the first sweep.
const Moth := preload("res://campaign/kraolesketer_view.gd")
const Swoop := preload("res://campaign/kraolesketer_dive.gd")
const Targets := preload("res://campaign/kraolesketer_zones.gd")
const REACH := 9.2
const LOW := 1.25
const LANDING := 0.33
const RADIUS := 2.95
const TURN := 1.37
enum Phase { CIRCLE, APPROACH, HOVER, DIVE, FLARE, CLIMB }
var phase := Phase.CIRCLE
var _look := Moth.new()
var _dive := Swoop.new()
var _targets := Targets.new()
var _age := 0.0
var _hold := 0.96
var _rest := 1.05
var _side := 1.0
var _patrol := 1.05
var _angle := -PI / 2
var _yaw := 0.0
var _bank := 0.0
var _pitch := 0.0
var _warn := 0.0
var _tuck := 0.0
var _tired := 0.0
@onready var _anchor := global_transform


func _init() -> void:
	super("Kraolesketer", _look, _dive, 8, _targets)
	notice_range = 16.0


func set_difficulty(mode: int) -> void:
	_soak_required = [6, 8, 10][mode]
	_hold = [1.20, 0.96, 0.72][mode]
	_dive.speed = [10.5, 14.0, 18.5][mode]
	_rest = [1.30, 1.05, 0.86][mode]


func _ready() -> void:
	super()
	_shape.radius = 0.57
	_shape.height = _shape.radius * 2.0
	_collider.position.y = 0
	_targets.fit(_look)
	global_position = _orbit()
	_yaw = rotation.y
	_pose()
	reset_physics_interpolation()


func head_center() -> Vector3:
	return to_global(_look.head_pose().origin)


func splash_center() -> Vector3:
	return to_global(_look.body_pose().origin)


func _orbit() -> Vector3:
	return _anchor * Vector3(RADIUS * sin(_angle), 0.36 * sin(2.0 * _angle), RADIUS * cos(_angle))


func _enter(next: Phase) -> void:
	_age = 0.0
	phase = next
	winding_up = phase == Phase.HOVER
	if next == Phase.CLIMB:
		# A full return already gave the player time to turn. Start the
		# next approach from the flank instead of orbiting back to centre.
		_patrol = 0.40
		_side = -_side
		_angle = -_side * PI / 2


func _face(line: Vector3, delta: float, rate: float) -> void:
	if line.x * line.x + line.z * line.z > 0.0001:
		_yaw = rotate_toward(_yaw, atan2(line.x, line.z), rate * delta)


func _pose() -> void:
	rotation.y = _yaw
	_look.animate(_time, _bank, _pitch, _warn, _tuck, _tired)
	_targets.follow(_look)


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
			_floor = position.y + floor_hit.position.y - global_position.y + LANDING
	return false


func advance(delta: float, player: CharacterBody3D) -> void:
	super(delta, player)
	if sleeping and is_equal_approx(position.y, _floor):
		_look.landed()


func _attack(delta: float, player: CharacterBody3D, offset: Vector3) -> void:
	_time += delta
	_age += delta
	var aim := offset + Vector3.UP * LOW
	var flat := aim.slide(Vector3.UP)
	var range_xz := flat.length()
	var bank := 0.0
	var pitch := 0.0
	match phase:
		Phase.CIRCLE:
			_angle += _side * TURN * delta
			var step := (_orbit() - global_position).limit_length(5.0 * delta)
			if move_and_collide(step):
				_side = -_side
			var seen := _visible_player(player)
			_face(aim if seen else step, delta, 4.5)
			bank = -0.30 * _side * cos(_angle)
			if seen and _age >= _patrol and range_xz >= 2.6:
				_enter(Phase.HOVER if range_xz <= REACH else Phase.APPROACH)
		Phase.APPROACH:
			_face(aim, delta, 5.0)
			pitch = 0.16
			if not _visible_player(player) or _age > 2.5:
				_enter(Phase.CLIMB)
			elif range_xz <= REACH:
				_enter(Phase.HOVER)
			elif move_and_collide(flat.normalized() * delta * 5.8):
				_enter(Phase.CLIMB)
		Phase.HOVER:
			_face(aim, delta, 8.0)
			pitch = atan2(-aim.y, range_xz)
			if range_xz < 1.3 or not _visible_player(player):
				_enter(Phase.CLIMB)
			elif _age >= _hold:
				_dive.launch(global_position, player.global_position + Vector3.UP * LOW, get_rid())
				_enter(Phase.DIVE)
		Phase.DIVE:
			_face(_dive.direction, delta, 16.0)
			pitch = _dive.pitch()
			if not _dive.visible:
				_enter(Phase.FLARE)
		Phase.FLARE:
			# Brake low on the far side of a miss, then face the player.
			_face(aim, delta, 9.4)
			var brake := 1.0 - smoothstep(0.0, 0.30, _age)
			pitch = -0.38 * brake
			bank = 0.36 * _side * brake
			move_and_collide((Vector3.UP * 1.52 - _dive.direction * (5.2 if _dive.struck else 0.6))
					* brake * delta)
			if _age >= _rest:
				_enter(Phase.CLIMB)
		Phase.CLIMB:
			var to := _orbit() - global_position
			var step := to.limit_length(10.5 * delta)
			# Gain height before crossing the player's path.
			if to.y > 0.4:
				step = Vector3.UP * minf(to.y, 7.4 * delta)
			_face(to, delta, 6.4)
			bank = _side * 0.38
			pitch = -0.32
			if to.length() < 0.09:
				_enter(Phase.CIRCLE)
			elif move_and_collide(step):
				# A dive under an overhang can leave no room to climb.
				# Fly out from under the lip before gaining height.
				var escape := to.slide(Vector3.UP).limit_length(6.0 * delta)
				if to.y <= 0.4 or escape.is_zero_approx() or move_and_collide(escape):
					_angle += _side * TURN * delta
	_bank = move_toward(_bank, bank, 3.2 * delta)
	_pitch = move_toward(_pitch, pitch, 4.6 * delta)
	_warn = move_toward(_warn, 1.0 if winding_up else 0.0, 8.0 * delta)
	_tuck = move_toward(_tuck, 1.0 if phase == Phase.DIVE else 0.0, 8.0 * delta)
	_tired = move_toward(_tired, 1.0 if phase == Phase.FLARE else 0.0, 7.0 * delta)
	_pose()


func _visible_player(player: CharacterBody3D) -> bool:
	var target := player.global_position + Vector3.UP * LOW
	return target.distance_to(global_position) <= notice_range and target.y < _anchor.origin.y + 1.0 \
			and _clear(global_position, target)
