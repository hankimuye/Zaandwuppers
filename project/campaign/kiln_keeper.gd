extends "res://campaign/zaandkieper.gd"
## A lob across the player's path. The last stretch of the arm points into the lead.
const DIRECT := 30
const LEAD_FRACTION := [0.0, 0.80, 0.93]
const MAX_LEAD := [0.0, 5.0, 6.0]
var _mode := 1
var _last_seen := Vector3.ZERO


func _init() -> void:
	super(preload("res://campaign/kiln_keeper_view.gd").new(), Ball.new(DIRECT, 0.22))


func set_difficulty(mode: int) -> void:
	_mode = mode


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
	if released and _time >= RELEASE and _time < RELEASE + 0.40:
		# Finish the swing before facing a player who reversed direction.
		var aim := _last_seen - global_position
		var weight := smoothstep(RELEASE + 0.10, RELEASE + 0.40, _time)
		rotation.y = lerp_angle(atan2(aim.x, aim.z), rotation.y, weight)
