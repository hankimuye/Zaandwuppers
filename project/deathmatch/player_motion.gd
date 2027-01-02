extends Node3D
## Presentation only, in the model's +Z forward space. All pivots are in
## metres above the feet. Neither collision nor shot origins depend on them.
const WAIST := Vector3(0, 0.642, 0)
const NECK := Vector3(0, 1.13, 0)
const SHOULDER := Vector3(-0.321, 0.954, 0.002)
const HIP := 0.467
const KNEE := 0.238
var torso := Node3D.new()
var neck := Node3D.new()
var free_arm := Node3D.new()
var seat := Node3D.new()
var legs: Array[Node3D] = []
var shins: Array[Node3D] = []
var _clock := 0.0
var _phase := 0.0
var _stroke := 0.0
var _travel := Vector3.ZERO
var _swim := 0.0
var _air := 0.0
var _land := 0.0
var _was_airborne := false
var _apron := false


func rig(apron: bool, oilskin: bool) -> void:
	_apron = apron
	add_child(torso)
	torso.position = WAIST
	torso.add_child(neck)
	neck.position = NECK - WAIST
	torso.add_child(free_arm)
	free_arm.position = SHOULDER * Vector3(-1, 1, 1) - WAIST
	add_child(seat)
	seat.position = WAIST
	for side in [-1, 1]:
		var thigh := Node3D.new()
		thigh.position = Vector3((0.16 if oilskin else 0.15) * side, HIP, 0)
		add_child(thigh)
		legs.append(thigh)
		var shin := Node3D.new()
		shin.position.y = KNEE - HIP
		thigh.add_child(shin)
		shins.append(shin)


func reset() -> void:
	_travel = Vector3.ZERO
	_phase = 0.0
	_air = 0.0
	_land = 0.0
	_swim = 0.0
	_was_airborne = false


## A little breathing and weight transfer in the dressing room as well.
func idle(delta: float) -> void:
	_clock += delta
	torso.position.y = WAIST.y + 0.009 * sin(2.6 * _clock)
	neck.rotation.y = 0.065 * sin(1.37 * _clock)
	free_arm.rotation.x = 0.055 * sin(2.6 * _clock + 0.45)


func advance(delta: float, velocity: Vector3, grounded: bool, swimming: bool,
		low: float, pitch: float, kick: float, hit: float) -> void:
	_clock += delta
	# Filter the small differences between 20 Hz snapshots and render frames.
	var airborne := not grounded and not swimming
	if grounded and _was_airborne:
		_land = 1.0
	_was_airborne = airborne
	_land = move_toward(_land, 0.0, 5.2 * delta)
	_swim = move_toward(_swim, float(swimming), 5.0 * delta)
	_air = move_toward(_air, float(airborne), 8.0 * delta)
	_travel = _travel.lerp(velocity.limit_length(12), 1.0 - exp(-10.0 * delta))
	var motion := Vector2(_travel.x, _travel.z)
	var speed := motion.length()
	var direction := motion.normalized()
	var stride := smoothstep(0.06, 3.8, speed) * (1.0 - _air) * (1.0 - _swim)
	var run := smoothstep(3.9, 7.0, speed)
	_phase = fmod(_phase + TAU * delta * minf(speed, 7.0) / lerpf(2.05, 2.64, run), TAU)
	_stroke = fmod(_stroke + delta * (4.0 + minf(speed, 6.0)), TAU)
	var swing := sin(_phase) * stride
	var rise := 0.011 * sin(2.6 * _clock)
	var dip := 0.062 * _land + 0.095 * low
	var paddle := sin(_stroke) * _swim
	var glide := smoothstep(0.0, 4.0, speed) * _swim
	position.y = 0.024 * stride * cos(_phase * 2.0) - dip + 0.04 * paddle + 0.11 * _swim + 0.075 * glide
	# Lean into the stride. The head follows aim independently of the chest.
	torso.position.y = WAIST.y + rise
	torso.rotation = Vector3(0.12 * stride * direction.y + 0.34 * low + 0.43 * _swim + 0.36 * glide
			- kick * 0.11 - hit * 0.21 + 0.14 * _land, 0.105 * swing - 0.17 * paddle,
			-0.09 * stride * direction.x + 0.042 * swing + 0.12 * hit)
	neck.rotation = Vector3(-torso.rotation.x * 0.75 - pitch * 0.42, -torso.rotation.y * 0.76,
			-torso.rotation.z * 0.8)
	seat.rotation = Vector3(0.30 * _swim + 0.31 * glide, -0.10 * swing, 0.06 * swing)
	free_arm.rotation = Vector3(0.86 * swing * direction.y - _air * 0.92 - low * 1.04
			- 1.20 * _swim + paddle * 1.07 + rise * 3, 0.0,
			0.27 * absf(swing) + 0.52 * _air + 0.56 * _swim + hit * 0.38)
	for i in 2:
		var side := 2.0 * i - 1.0
		var lift := maxf(0.0, cos(_phase) * side) * stride
		var bend := 0.52 * lift + 0.4 * _air + 0.74 * low + 0.29 * _land
		var reach := swing * side * (0.53 + 0.17 * run) * (0.72 if _apron else 1.0)
		# Open the leading leg on a sidestep without crossing the ankles.
		var outward := clampf(reach * direction.x * side * 0.77, -0.07, 0.54)
		legs[i].rotation = Vector3(-reach * direction.y - bend * 0.61 + side * _air * 0.48
				+ _swim * 0.59 + glide * 0.39 + side * 0.42 * paddle, 0, side * (outward + 0.12 * _air))
		shins[i].rotation.x = bend + 0.19 * _swim * (1.0 - side * cos(_stroke))
		legs[i].position.y = HIP + 0.045 * lift + dip * 0.55
