extends "res://campaign/sand_guard_view.gd"
## Walk on diagonal pairs. Transfer the load to the hind feet before both
## forepaws strike. Water targets read the same poses as the visible parts.
const Sculpt := preload("res://campaign/logger_sculpt.gd")
const PAW_HEIGHT := 0.38
const HIND_HEIGHT := 0.26
const STRIDE := 1.95
const STANCE := 0.625
var _paws: Array[Node3D] = []
var _legs: Array[Node3D] = []
var _kick := 0.0
var _flash := 0.0
var _touchdown := -1.0
var _last_time := 0.0
var _direction := Vector3.ZERO
var _pace := 0.0


func _ready() -> void:
	_assemble(Sculpt.new().meshes())
	_sand.shader = preload("res://campaign/logger_sand.gdshader")
	_piece(_body, &"mantle")
	_piece(_head, &"face")
	_head.add_child(hand)
	_piece(_closed, &"closed")
	for i in 2:
		_paws.append(_piece(self, &"paw"))
		_feet.append(_piece(self, &"hind"))
		for id in [&"upper", &"shin"]:
			_arms.append(_piece(self, id))
			_legs.append(_piece(self, id))
	_blob(_pool, Vector3(0, 0.018, 0), Vector3(3.21, 0.03, 3.64), Color("458991"))
	animate(0.0, 0.0, Vector3.ZERO, 0.0, 0.0, 0.0)


func body_pose() -> Transform3D:
	return _body.transform.orthonormalized()


func head_pose() -> Transform3D:
	return (_body.transform * _head.transform).orthonormalized()


func paw_pose(i: int) -> Transform3D:
	return _paws[i].transform


func glance() -> void:
	_flash = 1.0


func advance_hit(delta: float) -> void:
	_hit_phase = minf(1.0, _hit_phase + delta / HIT_SECONDS)
	_kick = _hit_weight * sin(_hit_phase * TAU) * (1.0 - _hit_phase)
	_flash = maxf(0.0, _flash - 5.8 * delta)
	_sand.set_shader_parameter("flash", _flash * _flash)


# Aim local -Y down the limb. Keep the outside ridges aligned as the
# foreleg rises through the horizontal and folds back down.
func _link(part: Node3D, a: Vector3, b: Vector3, width: float) -> void:
	var y := (a - b).normalized()
	var z := Vector3.RIGHT.cross(y).normalized()
	var basis := Basis(y.cross(z), y, z)
	part.transform = Transform3D(basis.scaled_local(Vector3(width, a.distance_to(b), width)), a)


func _front(i: int, step: Vector3, lift: float, slam: float, sleep := 0.0) -> void:
	var s := i * 2 - 1
	var shoulder := _body.transform * Vector3(s * 0.90, 0.19, 0.35)
	var paw := _paws[i]
	var walk := Vector3(s * 1.18, PAW_HEIGHT, 1.22) + step
	var raised := Vector3(s * 1.37, 3.87, 0.87)
	var strike := Vector3(s * 0.93, PAW_HEIGHT, 1.65)
	var reach := raised.lerp(strike, slam)
	reach.z += sin(slam * PI) * 0.94
	paw.position = walk.lerp(reach, lift)
	paw.position.z += sin(lift * PI) * 1.03 * (1.0 - slam)
	paw.position.x += s * sin(lift * PI) * 0.30 * (1.0 - slam)
	paw.position = paw.position.lerp(Vector3(1.09 * s, PAW_HEIGHT, 1.03), sleep)
	paw.rotation = Vector3(0.48 * step.y * (1.0 - lift) - 1.29 * lift * (1.0 - slam), s * 0.17, 0)
	var wrist := paw.transform * Vector3(0, 0.24, -0.16)
	var axis := shoulder.direction_to(wrist)
	var pole := Vector3(s * 0.68, -0.32, -0.92).slide(axis).normalized()
	var bend := sqrt(maxf(0.0, 0.85 * 0.85 - 0.25 * shoulder.distance_squared_to(wrist)))
	var elbow := shoulder.lerp(wrist, 0.5) + pole * bend
	_link(_arms[i*2], shoulder, elbow, 1.0)
	_link(_arms[i*2+1], elbow, wrist, 1.0)


func _hind(i: int, step: Vector3, brace: float) -> void:
	var s := i * 2 - 1
	var foot := _feet[i]
	foot.position = Vector3(s * 0.89, HIND_HEIGHT, -1.49) + step
	foot.rotation = Vector3(0.67 * step.y, s * 0.34, 0)
	var hip := _body.transform * Vector3(s * 0.69, -0.16, -0.91)
	var ankle := foot.position + Vector3(0, 0.15, -0.08)
	var hock := hip.lerp(ankle, 0.54) + Vector3(s * 0.09, 0.09, -0.25 + 0.14 * brace)
	_link(_legs[2*i], hip, hock, 0.92)
	_link(_legs[2*i+1], hock, ankle, 0.68)


# Front and opposite hind legs follow one another. Each paw spends most
# of the stride on the floor, moving backwards at the speed of the root.
func _stride(cycle: float, height: float) -> Vector3:
	var phase := fposmod(cycle, 1.0)
	var swing := maxf(0.0, (phase - STANCE) / (1.0 - STANCE))
	var reach := STANCE * 0.5 - phase + smoothstep(0.0, 1.0, swing)
	var arc := 4.0 * swing * (1.0 - swing)
	return _direction * (reach * STRIDE) + Vector3.UP * height * arc * arc


# The paws stop at the wave centre. Let the chest continue down, take
# the load on the elbows and settle before the vulnerable window opens.
func _compression(time: float, lift: float, slam: float) -> float:
	if lift < 1.0 or slam < 1.0:
		_touchdown = -1.0
		return -0.22 * slam if lift == 1.0 else 0.0
	if _touchdown < 0.0 or time < _touchdown:
		_touchdown = time
	var t := time - _touchdown
	return -0.22 + 0.41 * smoothstep(0.0, 0.085, t) - 0.244 * smoothstep(0.085, 0.21, t) \
			+ 0.054 * smoothstep(0.21, 0.35, t)


func animate(time: float, travel: float, motion: Vector3, lift: float, slam: float, exposed: float) -> void:
	var rise := lift * (1.0 - slam)
	var low := lift * slam
	# Keep the last footprint when braking into a lift. An abrupt change
	# of heading should not swap two paw positions in a single frame.
	var dt := maxf(0.0, time - _last_time)
	_last_time = time
	var flat := motion.slide(Vector3.UP)
	var moving := flat.length_squared() > 0.0001
	if moving:
		var axis := flat.normalized()
		_direction = axis if time == 0.0 else _direction.move_toward(axis, 9.0 * dt)
	_pace = move_toward(_pace, minf(1.0, flat.length() * 0.78), 8.0 * dt)
	var pace := _pace * (1.0 - lift)
	var cycle := travel / STRIDE
	var phase := cycle * TAU
	var breathe := sin(3.4 * time) * 0.027
	# Roll the shoulders towards the supporting forepaw, with a shorter
	# downward stroke as the load transfers. The head counters the roll.
	var sway := -sin(phase - 0.25) * pace
	var turn := cos(phase + 0.16) * pace
	var dip := (0.5 - cos(2 * phase - 1.1) * 0.5) * pace
	var load_up := smoothstep(0.0, 0.09, lift) * (1.0 - smoothstep(0.09, 0.54, lift)) * (1.0 - slam)
	var press := _compression(time, lift, slam)
	var hit := _kick + _flash * 0.18
	_body.rotation = Vector3(0.12 * low - 0.82 * rise - 0.09 * hit + 0.43 * press + 0.12 * load_up,
			0.127 * turn, -0.10 * sway + 0.063 * _hit_side * hit)
	_body.position = Vector3(0.118 * sway, 1.32 + breathe + 0.132 * dip - 0.074 * pace
			+ 0.79 * rise - 0.12 * low - 0.225 * load_up - press,
			-0.39 * rise + 0.11 * low - 0.054 * hit - 0.18 * load_up + 0.31 * press)
	_head.position = Vector3(0, -0.06 + 0.13 * low - 0.16 * rise - 0.052 * dip, 1.23 - 0.092 * hit)
	_head.rotation = Vector3(1.04 * rise - 0.17 * low - 0.16 * hit - 0.19 * press,
			-0.123 * turn + 0.045 * sin(2.42 * time), _hit_side * 0.14 * hit + 0.075 * sway)
	for i in 2:
		var step := _stride(cycle + 0.5 * i, 0.257 * pace)
		var reach := lift
		if slam == 1.0:
			# Recover one paw at a time instead of sliding both along the ground.
			reach = smoothstep(0.34 * i, 0.66 + 0.34 * i, lift)
			step.y = 0.66 * reach
		elif slam == 0.0:
			reach = smoothstep(0.10, 1.0, lift)
		_front(i, step, reach, slam)
		_hind(i, _stride(cycle + 0.5 * (1-i) - 0.12, 0.173 * pace if moving else 0.0), rise)
	_sand.set_shader_parameter("charge", rise)
	_sand.set_shader_parameter("exposed", exposed)


func doze() -> void:
	_open.hide()
	_closed.show()
	_sand.set_shader_parameter("charge", 0.0)
	_sand.set_shader_parameter("exposed", 0.0)
	for part in [_body, _head] + _paws + _arms + _legs + _feet:
		_last_pose[part] = part.transform


func settle(time: float) -> void:
	var rest := smoothstep(0.0, 0.72, time)
	_sand.set_shader_parameter("wet", lerpf(_wet, 1.0, rest))
	_body.position = Vector3(0, 0.67 + 0.016 * sin(time * 3.1), -0.08)
	_body.scale = Vector3(1.0, 0.66, 1.0)
	_body.rotation = Vector3.ZERO
	_head.position = Vector3(0, 0.07, 1.30)
	_head.rotation = Vector3(0.15, 0.13, -0.16)
	_head.scale.y = 1.38
	for i in 2:
		_hind(i, Vector3.ZERO, 0.0)
		_front(i, Vector3.ZERO, 0, 0, 1.0)
	_pool.visible = time >= 0.25
	_fold_from_pose(rest)
