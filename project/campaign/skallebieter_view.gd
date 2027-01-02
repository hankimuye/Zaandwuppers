extends "res://campaign/sand_guard_view.gd"
## A raised forebody on a tapering spiral. The ring frames drive plates,
## hips and hit zones together. Time comes only from the encounter.
const Sculpt := preload("res://campaign/skallebieter_sculpt.gd")
const RAISED := 8
const COIL := 11
var _rings: Array[Node3D] = []
var _jaws: Array[Node3D] = []
var _feelers: Array[Node3D] = []
var _kick := 0.0


func _ready() -> void:
	_assemble(Sculpt.new().meshes())
	_piece(_head, &"casque")
	_piece(_closed, &"closed")
	_head.add_child(hand)
	hand.position = Vector3(0, -0.365, 1.05)
	_pinch = _piece(hand, &"charge")
	for side in [-1, 1]:
		var jaw := _piece(_head, &"left" if side < 0 else &"right")
		jaw.position = Vector3(side * 0.532, -0.251, 0.49)
		_jaws.append(jaw)
		var whisker := _piece(_head, &"feeler")
		whisker.position = Vector3(side * 0.628, 0.483, 0.482)
		_feelers.append(whisker)
	for i in RAISED + COIL:
		_rings.append(_piece(_body, &"ring"))
		for j in 2:
			_arms.append(_piece(_body, &"thigh"))
			_feet.append(_piece(_body, &"claw"))
	_blob(_pool, Vector3(-0.15, 0.015, 0.41), Vector3(5.36, 0.025, 4.75), Color("427f92"))
	animate(0.0, 0.0, 0.0)


func head_pose() -> Transform3D:
	return _head.transform.orthonormalized()


func ring_pose(i: int) -> Transform3D:
	return _rings[i].transform.orthonormalized()


func advance_hit(delta: float) -> void:
	_hit_phase = minf(1.0, _hit_phase + delta / HIT_SECONDS)
	_kick = _hit_weight * sin(_hit_phase * TAU) * (1.0 - _hit_phase)


func glance() -> void:
	_hit_phase = 0.0
	_hit_weight = 0.66
	_hit_side *= -1.0


func _span(part: Node3D, a: Vector3, b: Vector3, radius: float, up: Vector3) -> void:
	var axis := b - a
	var frame := Basis.looking_at(axis, up, true)
	part.transform = Transform3D(frame.scaled_local(Vector3(radius, radius, axis.length())), a)


# Each pair of hooked legs follows the previous pair with a phase lag.
# The supporting claws stay planted, the front pairs flare out to brace a shot.
func _legs(i: int, time: float, flare: float, rest: float) -> void:
	var joint := _rings[i].transform
	var origin := joint.origin
	var radius := joint.basis.x.length()
	var ground := i >= RAISED or i == 0
	var height := minf(1.0, i / 7.0)
	for j in 2:
		var side := 2.0 * j - 1.0
		var idx := i * 2 + j
		var wave := sin(time * 6.4 - i * 0.89 + j * 0.57)
		var hip := joint * Vector3(side * 0.64, -0.12, -0.04)
		var reach := joint.basis.x * side
		var knee := origin + reach * (1.37 + 0.21 * height + 0.21 * flare)
		var toe := origin + reach * (1.73 + 0.14 * height + 0.59 * flare)
		if ground:
			# Put the inner feet close to the coil to leave room for the tail.
			if i >= RAISED and side > 0.0:
				knee = origin + reach * 0.818
				toe = origin + reach * 0.916
			knee.y = (0.66 + 0.074 * wave - 0.31 * rest) * radius
			toe.y = 0.0015
			toe -= joint.basis.z.slide(Vector3.UP) * 0.32
		else:
			var lift := height * (0.51 + flare * 0.46) + 0.19 * wave
			knee += Vector3(0, lift - 0.16, 0.23 + 0.16 * wave)
			toe += Vector3(0, lift - 0.81 + 0.45 * flare, 0.99 + 0.24 * wave)
			toe.y = maxf(0.024, toe.y)
			knee = knee.lerp(origin + reach * 1.15 + Vector3.UP * 0.11, rest)
			toe = toe.lerp(origin + reach * 1.33 + Vector3(0, -0.53, 0.34), rest)
			toe.y = maxf(0.023, toe.y)
		# Keep the hook facing out of the coil through the entire wave.
		_span(_arms[idx], hip, knee, radius, Vector3.UP)
		_span(_feet[idx], knee, toe, radius, reach)


func _tail(time: float, rest: float) -> void:
	# The lower run curls behind the rearing animal. Shorten successive links
	# as the abdomen tapers, keeping the outer shell rims overlapped.
	var pivot := Vector3(0, 0, -0.58)
	for i in COIL:
		var t := float(i) / (COIL - 1)
		var r := 0.93 - 0.62 * t * t
		var angle := -0.12 - 4.38 * t + 0.22 * sin(time * 3.2) * t * t * (1.0 - rest)
		var basis_ring := Basis(Vector3.UP, angle)
		pivot.y = r * (0.625 - 0.079 * rest)
		pivot.y += 0.36 * smoothstep(0.79, 1.0, t) * (1.0 - rest)
		var length := 1.06 - 0.32 * t
		var link := basis_ring.scaled_local(Vector3(r, r, length))
		_rings[RAISED + i].transform = Transform3D(link, pivot)
		_legs(RAISED + i, time, 0, rest)
		pivot -= basis_ring.z * (0.53 * length)


func _spine(time: float, flare: float, snap: float, rest: float) -> void:
	var live := 1.0 - rest
	for i in RAISED:
		var t := i / 7.0
		var wave := sin(time * 2.3 + 1.02 - 1.02 * t)
		var x := t * (0.191 * wave + _hit_side * _kick * 0.12)
		var y := 0.56 + i * 0.51 + t * (0.069 * sin(time * 3.2) + 0.126 * flare - 0.103 * snap)
		var z := -0.32 * sin(t * PI) - 0.21 * flare * t + (0.28 * snap - 0.25 * _kick) * t * t
		var center := Vector3(x, y, z)
		# Fold down into a small second loop as the creature dozes.
		var turn := 1.73 * t
		var sleeping := Vector3(-1.61 * sin(turn), 0.55, 1.61 * (1.0 - cos(turn)))
		var upright := Basis(Vector3.RIGHT, -PI * 0.5 - cos(t * PI) * 0.23)
		var curve := Basis(Vector3.UP, turn - PI / 2.0)
		var radius := 0.92 + 0.12 * t + 0.024 * sin(time * 4.1 + t * 5.3) * live
		var axis := upright.slerp(curve, rest).scaled_local(Vector3(radius, radius, 1))
		_rings[i].transform = Transform3D(axis, _uncoil(center, sleeping, rest))
		_legs(i, time, flare * t, rest)


func _head_motion(time: float, flare: float, snap: float, rest: float) -> void:
	var sway := sin(time * 2.3)
	var at := Vector3(0.195 * sway + _hit_side * _kick * 0.17, 4.86, 0.24)
	at.y += 0.069 * sin(time * 3.2) + 0.16 * flare - 0.19 * snap + 0.082 * _kick
	at.z += 0.34 * snap - 0.23 * flare - 0.29 * _kick
	var tilt := Vector3(0.22 - 0.14 * flare + 0.17 * snap - 0.24 * _kick,
			-0.053 * sway, _kick * _hit_side * 0.15 - 0.061 * sway)
	_head.rotation = tilt.lerp(Vector3(-0.081, 0.24, 0.17), rest)
	_head.position = _uncoil(at, Vector3(-1.46, 0.836 + 0.04 * sin(time * 3.6), 2.27), rest)
	for j in 2:
		var s := j * 2 - 1
		var tap := sin(time * 5.7 + 1.46 * j)
		var spread := 0.098 + 0.052 * tap + 0.806 * flare - 0.071 * snap
		_jaws[j].rotation = Vector3(-0.175 * rest, s * spread * (1.0 - rest), -s * 0.24 * flare)
		var flick := Vector3(s * (0.82 + 0.12 * tap), 0.36 + 0.14 * tap + 0.3 * flare, 0.44)
		flick = flick.lerp(Vector3(s, -0.36, 0.45), rest)
		_feelers[j].basis = Basis.looking_at(flick, Vector3.UP, true)


func animate(time: float, wind: float, release: float) -> void:
	var flare := smoothstep(0.0, 1.0, wind)
	if release > 0.0:
		flare = 1.0 - smoothstep(0.0, 0.74, release)
	var snap := sin(release * PI)
	_tail(time, 0.0)
	_spine(time, flare, snap, 0.0)
	_head_motion(time, flare, snap, 0.0)
	_pinch.visible = wind > 0.035 and release <= 0.0
	_pinch.scale = Vector3.ONE * (0.061 + 0.866 * wind)
	_sand.set_shader_parameter("brace", maxf(flare, absf(_kick)))


# Move links on an arc so the body keeps its length when standing up or folding.
func _uncoil(upright: Vector3, curled: Vector3, rest: float) -> Vector3:
	var center := upright.lerp(curled, sin(rest * PI * 0.5))
	center.y = lerpf(curled.y, upright.y, cos(rest * PI * 0.5))
	return center


func rise(t: float) -> void:
	var rest := 1.0 - smoothstep(0.0, 1.0, t)
	_open.visible = t > 0.08
	_closed.visible = not _open.visible
	_pinch.hide()
	_sand.set_shader_parameter("brace", sin(PI * t))
	_tail(0.0, rest)
	_spine(0.0, 0.0, 0.0, rest)
	_head_motion(0.0, 0.0, 0.0, rest)


func doze() -> void:
	_open.hide()
	_closed.show()
	_pinch.hide()
	_sand.set_shader_parameter("brace", 0.0)
	for part in [_head] + _rings + _jaws + _feelers + _arms + _feet:
		_last_pose[part] = part.transform


func settle(time: float) -> void:
	var rest := smoothstep(0.0, 0.91, time)
	_sand.set_shader_parameter("wet", lerpf(_wet, 1.0, rest))
	_tail(0.0, rest)
	_spine(0.0, 0.0, 0.0, rest)
	_head_motion(time, 0.0, 0.0, rest)
	_fold_from_pose(smoothstep(0.0, 0.28, time))
	_pool.visible = time > 0.29
