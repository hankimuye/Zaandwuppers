extends "res://campaign/sand_guard_view.gd"
## Concept A. +Z faces the player. The large pincer is on the viewer's right.
const Bucket := preload("res://campaign/drulepuul_bucket.gd")
const Sculpt := preload("res://campaign/drulepuul_sculpt.gd")
const REST := Vector3(0, 0.626, 0.052)
const SCUTTLE_CYCLE := 0.71 # Matches the guard's distance-driven stride.
const RUSH_CYCLE := 1.24
var _previous_time := 0.0
var _travel_axis := Vector3.ZERO
var _rush_phase := 0.0
var _drive := 0.0
var _raised := 0.0
var _drawn := 0.0
var _stun := 0.0
var _pail := Bucket.new()
var _enamel := Color.TRANSPARENT
var _claws: Array[Node3D] = []
var _jaws: Array[Node3D] = []
var _forearms: Array[Node3D] = []
var _shins: Array[Node3D] = []


func _ready() -> void:
	_assemble(Sculpt.new().meshes())
	_piece(_head, &"head")
	_crest.position = REST
	_crest.add_child(_pail)
	for i in 2:
		_arms.append(_piece(self, &"arm"))
		_forearms.append(_piece(self, &"arm"))
		var claw := hand if i == 1 else Node3D.new()
		add_child(claw)
		_claws.append(claw)
		_piece(claw, &"claw")
		var jaw := _piece(claw, &"jaw")
		jaw.position = Vector3(0, 0.091, 0.232)
		_jaws.append(jaw)
	for i in 6:
		_feet.append(_piece(self, &"arm"))
		_shins.append(_piece(self, &"shin"))
	_blob(_pool, Vector3(0, 0.011, 0), Vector3(1.37, 0.015, 1.17), Color("58696a"))


func _bone(part: Node3D, base: Vector3, tip: Vector3, length: float, width := 1.0) -> void:
	var axis := tip - base
	var z := axis.normalized()
	var x := Vector3.UP.cross(z).normalized()
	var y := z.cross(x)
	part.transform = Transform3D(Basis(x * width, y * width, axis / length), base)


# Each tripod supports the body for 58% of its cycle. The small stagger
# between rows still leaves three toes planted at every change of support.
func _walk(swing: Vector3, stride: float, brace: float, rest: float) -> void:
	var pace := swing.length()
	var cycle := lerpf(SCUTTLE_CYCLE, RUSH_CYCLE, _drive)
	for i in 6:
		var side := -1.0 if i < 3 else 1.0
		var row := float(i % 3 - 1)
		var hip := _body.transform * Vector3(side * 0.35, 0.397, row * 0.194 - 0.068)
		var phase := fposmod(stride / TAU + 0.5 * (i % 2) - 0.033 * row, 1.0)
		var lift := sin(PI * maxf(0, phase - 0.58) / 0.42) * pace
		var toe := Vector3(side * (1.114 - absf(row)*0.122 - row*0.08), 0.002, row * 0.651 - 0.082)
		toe.x += side * (0.073 * brace - 0.25 * rest)
		# Cancel forward travel while planted, then flick the toes past the hip.
		toe += swing * cycle * (0.29 - phase + smoothstep(0.58, 1.0, phase))
		toe.y += lift * lift * 0.139
		var knee := hip.lerp(toe, 0.539)
		knee.y = 0.565 - row * 0.094 + 0.075 * lift - 0.074 * brace - 0.287 * rest
		_bone(_feet[i], hip, knee, 0.315)
		_bone(_shins[i], knee, toe, 0.502)


func _pincers(time: float, brace: float, draw: float, dash: float, dazed: float, rest: float,
		sway := 0.0) -> void:
	for i in 2:
		var big := i == 1
		var side := 1.0 if big else -1.0
		var size := 1.08 if big else 0.58
		var wobble := sin(time * 4.3 + i * 2.5) * (1.0 - rest)
		# The small claw leads. The heavy one follows through the swing.
		var reach := brace if big else 0.73 * smoothstep(0, 0.82, brace)
		var balance := side * sway * (0.047 if big else 0.088)
		var base := Vector3(side * 0.304, 0.467, 0.209)
		var wrist := Vector3(side * (0.621 if big else 0.493), 0.407 if big else 0.324, 0.633)
		wrist.x += side * (0.275 * reach - 0.109 * dash + 0.058 * dazed)
		wrist.z += 0.028 * wobble - 0.212 * reach - 0.08 * draw + 0.184 * dash - balance
		wrist.y += 0.028 * wobble + 0.526 * reach + 0.064 * draw - 0.063 * dash - 0.098 * dazed + balance
		wrist.y = lerpf(wrist.y, 0.204 * size, rest)
		var shoulder := _body.transform * base
		var elbow := shoulder.lerp(wrist, 0.47)
		elbow += Vector3(side * (0.109 + 0.079 * reach), -0.047, -0.14 + 0.145 * reach)
		_bone(_arms[i], shoulder, elbow, 0.315, 1.18)
		_bone(_forearms[i], elbow, wrist, 0.315, 1.28 if big else 1.0)
		var claw := _claws[i]
		claw.position = wrist
		claw.scale = Vector3.ONE * size
		claw.rotation = Vector3(lerpf(0.356 - 0.535 * reach - 0.241 * dash - 0.185 * dazed, 0.0, rest),
				-side * (0.837 + 0.06 * wobble + 0.51 * reach - 0.535 * dash - 0.27 * rest),
				side * (0.608 - 0.52 * reach + 0.3 * dazed))
		_jaws[i].rotation.x = lerpf(-0.134 - 0.38 * reach + 0.15 * dash + 0.05*wobble, 0.092, rest)


func animate(time: float, stride: float, travel: Vector3, wind: float, rushing: bool,
		dazed: float, paint: Color) -> void:
	if _enamel != paint:
		_enamel = paint
		_pail.set_patina(paint)
	var dt := maxf(0, time - _previous_time)
	_previous_time = time
	var step := travel.slide(Vector3.UP)
	_travel_axis = _travel_axis.lerp(step.normalized(), 1.0 - exp(-31.0 * dt))
	# Lengthen the stride during the rush. Eight metres per second with the
	# patrol stride makes the bucket vibrate and the feet hard to follow.
	if rushing:
		_rush_phase = fposmod(_rush_phase + TAU * step.length() / RUSH_CYCLE, TAU)
	elif _drive == 0:
		_rush_phase = stride
	var phase := _rush_phase
	_drive = move_toward(_drive, 1.0 if rushing else 0.0, 10.0 * dt)
	_stun = move_toward(_stun, dazed, 10.0 * dt)
	# The warning ends on the simulation tick. Let the raised claw finish
	# swinging down over the first part of the charge.
	var warning := smoothstep(0.0, 0.52, wind)
	_sand.set_shader_parameter("brace", warning)
	_raised = warning if wind > 0 else move_toward(_raised, 0.0, 5.8 * dt)
	_drawn = smoothstep(0.54, 0.96, wind) if wind > 0 else move_toward(_drawn, 0.0, 7.5 * dt)
	var brace := smoothstep(0, 1, _raised)
	var draw := smoothstep(0, 1, _drawn)
	var pace := _travel_axis.length() * (1.0 - 0.72 * _drive)
	var sway := sin(phase - 0.36) * pace
	var wobble := sin(24 * (1.0 - dazed)) * _stun * _stun
	var lean := -0.082 * _travel_axis.x
	var dip := -0.073 * draw + 0.062 * _drive + 0.053 * wobble
	_body.rotation = Vector3(dip, 0.093 * sway + 0.098 * draw, lean - 0.058 * sway + 0.093 * wobble)
	# Tilt about the shell centre to keep the eyes over the fixed target.
	var pivot := Vector3.UP * 0.49
	_body.position = pivot - _body.basis * pivot + Vector3(0.045 * sway - 0.038 * draw,
			sin(4.5*time)*0.008 + sway*sway*0.033 - 0.047*brace - 0.036*wobble,
			-0.058 * draw + 0.054 * _drive)
	# The loose pail trails a sidestep and rocks forward as the crab stops.
	_crest.rotation = Vector3(-0.072 - 0.10 * brace + 0.064 * _drive + 0.14 * wobble, -0.06,
			0.102 + 0.109 * sin(phase - 1.42) * pace - 0.19 * wobble - 0.61 * lean)
	_pincers(time, brace, draw, _drive, _stun, 0.0, sway)
	_walk(_travel_axis, phase, brace, 0.0)


func doze() -> void:
	_open.hide()
	# Fold from the actual pose, even when soaked in the middle of a charge.
	for piece in [_body, _crest] + _claws + _jaws + _arms + _forearms + _feet + _shins:
		_last_pose[piece] = piece.transform


func settle(time: float) -> void:
	var t := smoothstep(0.0, 0.42, time)
	_sand.set_shader_parameter("wet", lerpf(_wet, 1.0, t))
	_body.position = Vector3(0, t * (-0.265 + 0.012 * sin(time * 3.1)), 0)
	_body.rotation = Vector3.ZERO
	_crest.rotation = Vector3(-0.12 + 0.39 * t, 0, 0.095 + t * 0.26)
	_pincers(time, 0.0, 0.0, 0.0, 0.0, t)
	_walk(Vector3.ZERO, 0.0, 0.0, t)
	_fold_from_pose(t)
	_pool.visible = time > 0.09
