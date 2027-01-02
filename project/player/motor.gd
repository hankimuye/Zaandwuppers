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
const Volume := preload("res://levels/swim_volume.gd")
const CRAWL_SPEED := 2.1
const LOW_HEIGHT := 0.88
const SWIM_SPEED := 4.8
const SWIM_DEPTH := 0.97
const FLOAT_DEPTH := 1.36
const AIR_SECONDS := 12.0
const STANDING_EYE := 1.61
var ground_pace := 1.0
var ground_agility := 1.0
var crawling := false
var swimming := false
var underwater := false
var air := AIR_SECONDS
var _takeoff_y := NAN
var _can_boost := false
var _pools: Array[Volume] = []
@onready var _capsule: CollisionShape3D = $Capsule
@onready var _eyes: Camera3D = $Eyes
@onready var _standing: CapsuleShape3D = _capsule.shape
@onready var _low := _standing.duplicate() as CapsuleShape3D


func bind_water(level: Node) -> void:
	_pools.clear()
	for pool in get_tree().get_nodes_in_group(&"swimmable"):
		if pool is Volume and level.is_ancestor_of(pool):
			_pools.append(pool)


func water_at(point: Vector3) -> Volume:
	for pool in _pools:
		if pool.contains(point):
			return pool
	return null


func half_height() -> float:
	return _capsule.position.y


func _posture(low: bool, delta: float) -> void:
	if low and not crawling:
		_capsule.shape = _low
		_capsule.position.y = LOW_HEIGHT * 0.5
		crawling = true
	elif not low and crawling:
		# Check the entire space above the low capsule, including the player's
		# outer radius. A central upward ray would miss the edge of a lintel.
		var lift := Vector3.UP * (_standing.height - LOW_HEIGHT)
		if not test_move(global_transform, lift):
			_capsule.shape = _standing
			_capsule.position.y = _standing.height * 0.5
			crawling = false
	_eyes.position.y = 0.67 if crawling else move_toward(_eyes.position.y, STANDING_EYE, 6.8 * delta)


func _swim(pool: Volume, axis: Vector2, fast: bool, down: bool, up: bool,
		delta: float, response: float) -> void:
	_can_boost = false
	var direction := _eyes.global_basis * Vector3(axis.x, 0, axis.y)
	if down or up:
		direction.y = float(int(up) - int(down))
	var target := direction.limit_length() * (5.8 if fast else SWIM_SPEED)
	var to_surface := pool.waterline() - FLOAT_DEPTH - global_position.y
	# Float with the head clear. Below the surface, releasing the keys holds depth.
	if to_surface < 0.35 and not down and target.y > -0.7:
		target.y = clampf(to_surface * 7.0, -3.0, 3.0)
	velocity = velocity.move_toward(target, 26.0 * response * delta)
	velocity.y = clampf(velocity.y, -5.8, 5.8)
	move_and_slide()


func _ready() -> void:
	_low.height = LOW_HEIGHT
	floor_max_angle = deg_to_rad(42.0)
	floor_constant_speed = true
	floor_stop_on_slope = true
	floor_snap_length = 0.2


## Return the drop in metres once, on dry touchdown. Measure between supporting
## surfaces so a jump (including a water boost) never adds its own lift.
func simulate(move_axis: Vector2, running: bool, jump_pressed: bool, delta: float,
		response := 1.0, low := false, rise := false) -> float:
	var pool := water_at(global_position + Vector3.UP * SWIM_DEPTH)
	var grounded := is_on_floor()
	if grounded or is_nan(_takeoff_y):
		_takeoff_y = global_position.y
	_posture(low and pool == null, delta)
	if pool and not crawling:
		_swim(pool, move_axis, running, low, rise, delta, response)
	else:
		_walk(move_axis, running, jump_pressed and not crawling, delta, response)
	swimming = water_at(global_position + Vector3.UP * SWIM_DEPTH) != null
	# Absorb the drop at a bank. Without drag a walking entry can carry
	# the player past the buoyant band and strand them below the surface.
	if swimming and not pool:
		velocity.y = maxf(velocity.y, -2.0)
		_can_boost = false
	underwater = water_at(_eyes.global_position) != null
	air = move_toward(air, 0.0 if underwater else AIR_SECONDS, delta if underwater else 4.0 * delta)
	if swimming or pool:
		_takeoff_y = NAN
	elif not grounded and is_on_floor():
		return maxf(0.0, _takeoff_y - global_position.y)
	return 0.0


func _walk(move_axis: Vector2, running: bool, jump_pressed: bool, delta: float,
		response: float) -> void:
	var grounded := is_on_floor()
	var direction := global_basis * Vector3(move_axis.x, 0.0, move_axis.y).limit_length()
	var speed := CRAWL_SPEED if crawling else (RUN_SPEED if running else WALK_SPEED)
	if grounded and not crawling:
		speed *= ground_pace
	var target := Vector2(direction.x, direction.z) * speed
	var horizontal := Vector2(velocity.x, velocity.z)
	var rate := AIR_CONTROL
	if grounded:
		rate = BRAKING if target.length_squared() < horizontal.length_squared() else ACCELERATION
		if not crawling:
			rate *= ground_agility
	if not move_axis.is_zero_approx():
		rate *= response
	horizontal = horizontal.move_toward(target, rate * delta)
	velocity.x = horizontal.x
	velocity.z = horizontal.y
	if grounded:
		velocity.y = JUMP_SPEED if jump_pressed else 0.0
		_can_boost = jump_pressed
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
