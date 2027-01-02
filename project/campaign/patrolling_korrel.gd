extends "res://campaign/korrel.gd"
## Hunt on the current floor unless the watch supplies traversable passages.
const Korrel := preload("res://campaign/korrel.gd")
const Lane := preload("res://campaign/guard_lane.gd")
const Pursuit := preload("res://campaign/korrel_pursuit.gd")
const TAKEOFF := REST + WARNING
const FLICK_SPEED := 12.0
const FLICK_HIT := 12
const VETERAN_SOAK := [3, 5, 6]
const RUN_SPEED := 4.8
const STAND_OFF := [6.4, 4.8, 3.6]
const LEAD := [0.0, 0.25, 0.91]
const MAX_WAIT := 1.25
const MAX_ALIGNMENT := cos(deg_to_rad(12.0))
## Optional sentries are filtered before the encounter enters the tree.
@export_enum("Easy", "Medium", "Hard") var minimum_difficulty := 0
@export var veteran := false
@export var beat := Vector2.ZERO
@export var squad: StringName
## Optional firing posts in roster-local XZ, used only when helping a squadmate.
@export var flank_posts: PackedVector2Array
@onready var _lane := Lane.new(global_position, beat)
@onready var _normal_range := notice_range

var pursuit: Pursuit
var alarm_left := 0.0
var _shot_origin := Vector3.ZERO
var _patrol_speed := 1.4
var _sight := 0.0
var _alarm_sight := 0.0
var _memory := 0.0
var _jump_velocity := Vector3.ZERO
var _stride := 0.0
var _turn_left := 0.0
var _answered := false
var _side := 1.0
var _leader: Korrel
var _wait_left := 0.0


func _pinch_attack() -> Sand:
	return Sand.new(FLICK_SPEED, FLICK_HIT)


func set_difficulty(mode: int) -> void:
	_soak_required = VETERAN_SOAK[mode] if veteran else LIGHT_GUARD_SOAK[mode]
	_look.set_veteran(veteran)


func configure(speed: float, vision: float, reach: float, memory: float, rest: float) -> void:
	_patrol_speed = speed
	_sight = _normal_range * vision
	_alarm_sight = reach
	_memory = memory
	alarm_left = minf(alarm_left, _memory)
	recovery_seconds = rest


func sees(point: Vector3) -> bool:
	return _clear(global_position + Vector3.UP * SIZE, point)


func alert(origin: Vector3) -> void:
	if not sleeping:
		_shot_origin = origin
		alarm_left = _memory


func can_cover(at: Vector3) -> bool:
	return _time < REST and not _lane.assisting() and _lane.can_reach(self, at, 16.0)


func assist(at: Vector3, partner: Korrel = null) -> void:
	if sleeping:
		return
	alert(at)
	# Repeated jets refresh awareness, never extend the run or redirect a leap.
	if not _answered and _time <= TAKEOFF:
		_answered = true
		if partner and not flank_posts.is_empty() and _time < REST and not _lane.assisting():
			_leader = partner
			_wait_left = 0.0
		else:
			_lane.assist(global_position, at)


# Prefer the largest angle between the two throws as seen by the player.
# Choose once from visible information, before starting the run.
func _flank(target: Vector3) -> bool:
	var from_player := (_leader.global_position - target).slide(Vector3.UP).normalized()
	var best := 1.0
	var chosen := Vector3.ZERO
	for point in flank_posts:
		var post := get_parent_node_3d().to_global(Vector3(point.x, _floor, point.y))
		var offset := (post - target).slide(Vector3.UP)
		var alignment := from_player.dot(offset.normalized())
		if alignment >= best or alignment > MAX_ALIGNMENT:
			continue
		if offset.length() < Lane.SEPARATION or offset.length() > notice_range:
			continue
		if post.distance_to(_leader.global_position) < Lane.SEPARATION:
			continue
		if _clear(post + Vector3.UP * SIZE, target + Vector3.UP * 1.16) and _lane.can_reach(self, post):
			best = alignment
			chosen = post
	if best == 1.0:
		return false
	_lane.take_post(global_position, chosen)
	return true


func _coordinate(delta: float, target: Vector3, seen: bool) -> void:
	if _wait_left == 0.0:
		if not seen or not _flank(target):
			_lane.assist(global_position, _shot_origin)
			_leader = null
			return
		_wait_left = MAX_WAIT + maxf(0.0, REST - _time)
	# Preserve normal recovery, then yield the opening throw for at most MAX_WAIT.
	_wait_left -= delta
	if not _lane.assisting() or _wait_left <= 0.0 or _leader.sleeping:
		_leader = null
		return
	# A post may briefly hide the player on the way. Keep the original route
	# and countdown, but do not aim until the player comes back into view.
	if not seen:
		return
	if not _leader.preparing_throw(target):
		_leader = null
		return
	_time = minf(_time, REST - delta * 2.0)


func advance(delta: float, player: CharacterBody3D) -> void:
	if sleeping:
		super(delta, player)
		return
	alarm_left = maxf(0.0, alarm_left - delta)
	if alarm_left == 0.0:
		_answered = false
	notice_range = maxf(hunt.range_for(_sight), _alarm_sight if alarm_left > 0 else 0.0)
	var target := player.global_position
	# Finish an existing throw normally. Korrel checks cover again at release.
	var near := global_position.distance_to(target) <= notice_range
	var seen := (near or _leader != null) and sees(target + Vector3.UP * 1.16)
	if near and seen:
		hunt.spotted(target)
	if pursuit and _time < REST and _travel(delta, near and seen, player):
		return
	if _leader:
		_coordinate(delta, target, seen)
	# Finish the approach to a flanking post. A committed guard then hunts
	# immediately instead of retracing the detour to its old patrol lane.
	if hunt.committed and not _leader and _lane.assisting():
		if not seen or _lane.returning() or _time >= TAKEOFF:
			_lane.release()
	if _time >= REST or (near and seen):
		var movement := _reposition(delta)
		var heading := rotation.y
		super(delta, player)
		if not seen:
			rotation.y = heading
		_look.combat_step(global_basis.inverse() * movement / SIZE, delta)
		return
	hunt.advance(delta)
	_model.advance_hit(delta)
	# Keep the rest clock running, but don't start a warning while looking away.
	_time = minf(_time + delta, REST - 0.2)
	_zones.scale = Vector3.ONE * SIZE
	if hunt.active() and not _lane.assisting():
		_scan(player)
		var step := hunt.approach(self, _lane, delta, hunt.PACE[hunt.mode])
		if not step.is_zero_approx():
			rotation.y = rotate_toward(rotation.y, atan2(step.x, step.z), 7.5 * delta)
		_look.animate(_time, Vector3.ONE)
		_look.combat_step(global_basis.inverse() * step / SIZE, delta)
		return
	# A distant partner still turns toward the shot. It cannot track through cover.
	if not _lane.assisting() and alarm_left > _memory - 0.85:
		var heading := _shot_origin - global_position
		rotation.y = rotate_toward(rotation.y, atan2(heading.x, heading.z), 6.5 * delta)
	elif _patrol(delta):
		_look.march(_stride)
		return
	_look.animate(_time, Vector3.ONE)


# While changing floors the feet follow the actual Jolt body. Resume the
# normal throwing cycle on the landing using that floor for later hops.
func _travel(delta: float, seen: bool, player: CharacterBody3D) -> bool:
	var start := global_position
	var motion := player.get_real_velocity() if seen else Vector3.ZERO
	if not pursuit.advance(self, _lane, hunt, seen, motion, delta):
		return false
	_leader = null
	_lane.release()
	_floor = position.y
	_lane.ground_y = global_position.y
	hunt.advance(delta)
	_model.advance_hit(delta)
	if not seen:
		_scan(player)
	_time = minf(_time + delta, REST - 0.2)
	var step := global_position - start
	if not step.is_zero_approx():
		rotation.y = rotate_toward(rotation.y, atan2(step.x, step.z), 7.5 * delta)
	_look.animate(_time, Vector3.ONE)
	_look.combat_step(global_basis.inverse() * step / SIZE, delta)
	return true


# Lead a predictable strafe on Hard. A change of direction after release
# still dodges the shot, and no jet of sand curves around a corner.
func _lead(hand: Vector3, aim: Vector3, player: CharacterBody3D) -> Vector3:
	var side := hand.direction_to(aim).cross(Vector3.UP).normalized()
	var transit := hand.distance_to(aim) / FLICK_SPEED
	var lead: Vector3 = side * player.velocity.dot(side) * transit * LEAD[hunt.mode]
	var predicted := aim + lead.limit_length(4.5)
	return predicted if _clear(hand, predicted) else aim


func _chase(delta: float) -> Vector3:
	var flat := (hunt.last_seen - global_position).slide(Vector3.UP)
	if flat.length() > STAND_OFF[hunt.mode] + 0.45:
		return hunt.approach(self, _lane, delta, hunt.PACE[hunt.mode])
	# Circle at throwing distance. Leave room to dodge even in a corner.
	var dir := flat.normalized()
	var drift := clampf(flat.length() - STAND_OFF[hunt.mode], -1.6, 0.0)
	var step := (dir.cross(Vector3.UP) * _side * (_patrol_speed + 0.85) + dir * drift) * delta
	var moved := _lane.sweep(self, step)
	if moved.dot(step) < step.length_squared() * 0.5:
		_side = -_side
	return moved


# A squad leader close to its mark holds the original line of fire while
# the partner flanks it. Chase when the player starts to pull away.
func _pursuing() -> bool:
	if _lane.assisting() or not hunt.active():
		return false
	var covering := not squad.is_empty() and not _answered and alarm_left > 0
	return not covering or global_position.distance_to(hunt.last_seen) > 6.5


func _reposition(delta: float) -> Vector3:
	_turn_left = 0.0
	# Keep moving while gathering sand. Plant both feet for the deep crouch.
	if _time < REST + WARNING * 0.42:
		if _pursuing():
			return _chase(delta)
		return _lane.walk(self, (RUN_SPEED if _lane.assisting() else _patrol_speed + 0.85) * delta)
	if _time + delta <= TAKEOFF:
		return Vector3.ZERO
	if _time <= TAKEOFF:
		if _pursuing():
			var flat := (hunt.last_seen - global_position).slide(Vector3.UP)
			var forward := flat.normalized()
			var close := clampf(flat.length() - STAND_OFF[hunt.mode], -0.75, 2.5)
			_jump_velocity = (forward * close + forward.cross(Vector3.UP) * _side * 1.65) / HOP
			_side = -_side
		else:
			_jump_velocity = _lane.launch(global_position, 2.3) / HOP
	var flying := minf(_time + delta, TAKEOFF + HOP) - maxf(_time, TAKEOFF)
	var requested := _jump_velocity * flying
	var movement := _lane.sweep(self, requested)
	if movement.dot(requested) < 0.95 * requested.length_squared():
		_jump_velocity = Vector3.ZERO
	return movement


func _patrol(delta: float) -> bool:
	var toward := _lane.toward(global_position)
	if toward.length() < 0.025:
		_lane.turn()
		_turn_left = 0.45
		return false
	var heading := atan2(toward.x, toward.z)
	rotation.y = rotate_toward(rotation.y, heading, 6.5 * delta)
	_turn_left = maxf(0.0, _turn_left - delta)
	if _turn_left > 0.0 or absf(angle_difference(rotation.y, heading)) > 0.15:
		return false
	var walked := _lane.walk(self, (RUN_SPEED if _lane.assisting() else _patrol_speed) * delta).length()
	if walked > 0.0001:
		_stride = fposmod(_stride + TAU * walked / (Look.STRIDE * SIZE), TAU)
		return true
	_turn_left = 0.45
	return false
