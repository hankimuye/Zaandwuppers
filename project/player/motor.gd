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
	else:
		velocity.y -= GRAVITY * delta
	move_and_slide()
