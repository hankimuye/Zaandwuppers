extends "res://campaign/zaandkieper.gd"
## A lob across the player's path. The last stretch of the arm points into the lead.
const Lane := preload("res://campaign/guard_lane.gd")
const KeeperView := preload("res://campaign/kiln_keeper_view.gd")
const DIRECT := 30
const FOLLOW_THROUGH := 0.4
const LEAD_FRACTION := [0.0, 0.80, 0.93]
const MAX_LEAD := [0.0, 5.0, 6.0]
# The small Kiln Yard timing trial keeps the original fixed firing position.
@export var sidestep := Vector2.ZERO
@onready var _lane := Lane.new(global_position - Vector3(sidestep.x, 0, sidestep.y), sidestep * 2)
var _mode := 1
var _last_seen := Vector3.ZERO


func _init() -> void:
	super(KeeperView.new(), Ball.new(DIRECT, 0.22))


func set_difficulty(mode: int) -> void:
	_mode = mode


func advance(delta: float, player: CharacterBody3D) -> void:
	if sleeping or sidestep.is_zero_approx():
		super(delta, player)
		return
	# Patrol slowly, then cross to a new throwing position after the swing.
	var movement := Vector3.ZERO
	if _time + delta < WIND_UP or _time >= RELEASE + FOLLOW_THROUGH:
		var near := global_position.distance_to(player.global_position) <= hunt.range_for(notice_range)
		var seen := near and _clear(global_position + Vector3.UP * 1.3, player.global_position + Vector3.UP * 1.55)
		if seen:
			hunt.spotted(player.global_position)
			movement = _lane.walk(self, delta * 1.48)
		else:
			movement = hunt.search_or_patrol(self, _lane, delta, 0.68)
	super(delta, player)
	(_model as KeeperView).combat_step(global_basis.inverse() * movement, delta)


func _aim(player: CharacterBody3D) -> Vector3:
	var eye := global_position + Vector3.UP * 1.3
	if _clear(eye, player.global_position + Vector3.UP * 1.55):
		var feet := super(player)
		var offset := (feet - global_position).slide(Vector3.UP)
		# Only lead the sideways component. A player can outrun the prediction
		# at range, brake, or reverse as the ball leaves the hand.
		var side := offset.normalized().cross(Vector3.UP)
		var across := side * player.velocity.dot(side)
		var seconds := Ball.flight_time(offset)
		var lead: Vector3 = across * seconds * LEAD_FRACTION[_mode]
		var weight := smoothstep(RELEASE - 0.55, RELEASE - 0.12, _time)
		_last_seen = feet + lead.limit_length(MAX_LEAD[_mode]) * weight
	var aim := _last_seen - global_position
	rotation.y = atan2(aim.x, aim.z)
	return _last_seen


func _attack(delta: float, player: CharacterBody3D, offset: Vector3) -> void:
	var released := _time >= RELEASE
	super(delta, player, offset)
	if released and _time >= RELEASE and _time < RELEASE + FOLLOW_THROUGH:
		# Finish the swing before facing a player who reversed direction.
		var aim := _last_seen - global_position
		var weight := smoothstep(RELEASE + 0.10, RELEASE + FOLLOW_THROUGH, _time)
		rotation.y = lerp_angle(atan2(aim.x, aim.z), rotation.y, weight)
