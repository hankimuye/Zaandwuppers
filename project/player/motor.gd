extends CharacterBody3D
## One actor's movement. The session supplies local axes and a jump edge per tick.
## Ground acceleration and slope handling adapted from Urk 1832, dbeff4b,
## project/framework/player/player_provider.gd.

const WALK_SPEED := 4.0
const RUN_SPEED := 7.0
const ACCELERATION := 40.0
const BRAKING := 55.0
const AIR_CONTROL := 16.0
const GRAVITY := 19.0
const JUMP_SPEED := 5.8
var _takeoff_y := 0.0
var _can_boost := false


func _ready() -> void:
	floor_max_angle = deg_to_rad(42.0)
	floor_constant_speed = true
	floor_stop_on_slope = true
	floor_snap_length = 0.2


func simulate(move_axis: Vector2, running: bool, jump_pressed: bool, delta: float,
		response := 1.0) -> void:
	var grounded := is_on_floor()
	var direction := global_basis * Vector3(move_axis.x, 0.0, move_axis.y).limit_length()
	var speed := RUN_SPEED if running else WALK_SPEED
	var target := Vector2(direction.x, direction.z) * speed
	var horizontal := Vector2(velocity.x, velocity.z)
	var rate := AIR_CONTROL
	if grounded:
		rate = BRAKING if target.length_squared() < horizontal.length_squared() else ACCELERATION
	if not move_axis.is_zero_approx():
		rate *= response
	horizontal = horizontal.move_toward(target, rate * delta)
	velocity.x = horizontal.x
	velocity.z = horizontal.y
	if grounded:
		velocity.y = JUMP_SPEED if jump_pressed else 0.0
		_can_boost = jump_pressed
		if jump_pressed:
			_takeoff_y = global_position.y
	else:
		velocity.y -= GRAVITY * delta
	move_and_slide()
	if is_on_floor() or is_on_ceiling() or velocity.y <= 0.0:
		_can_boost = false


## Trade some lift for lateral push when the splash is off centre.
func boost_jump(impact: Vector3, rocket: bool) -> bool:
	if not _can_boost:
		return false
	_can_boost = false
	var away := global_position - impact
	away.y = 0
	var side := smoothstep(0.20, 1.15, away.length())
	var height := lerpf(3.98, 3.16, side) if rocket else lerpf(2.4, 1.85, side)
	var remaining := maxf(0.0, _takeoff_y + height - global_position.y)
	velocity.y = sqrt(2.0 * GRAVITY * remaining)
	var push := 8.0 if rocket else 5.0
	velocity += away.normalized() * (push * side)
	return true
