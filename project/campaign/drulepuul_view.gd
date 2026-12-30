extends "res://campaign/korrel_view.gd"
## Concept A. +Z faces the player. The large pincer is on the viewer's right.
const Bucket := preload("res://campaign/drulepuul_bucket.gd")
const Sculpt := preload("res://campaign/drulepuul_sculpt.gd")
const FINISH := preload("res://campaign/drulepuul_surface.gdshader")
const REST := Vector3(0, 0.626, 0.052)
var _pail := Bucket.new()
var _enamel := Color.TRANSPARENT
var _claws: Array[Node3D] = []
var _jaws: Array[Node3D] = []
var _forearms: Array[Node3D] = []
var _shins: Array[Node3D] = []
var _meshes: Dictionary
var _last_pose: Dictionary[Node3D, Transform3D] = {}


func _ready() -> void:
	_sand.shader = FINISH
	_meshes = Sculpt.new().meshes()
	add_child(_body)
	_piece(_body, &"head")
	_body.add_child(_open)
	_piece(_open, &"eyes")
	_body.add_child(_closed)
	_body.add_child(_crest)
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
	add_child(_pool)
	_pool.hide()
	_blob(_pool, Vector3(0, 0.011, 0), Vector3(1.37, 0.015, 1.17), Color("58696a"))


func _piece(parent: Node3D, id: StringName) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = _meshes[id]
	part.material_override = _sand
	parent.add_child(part)
	return part


func _bone(part: Node3D, base: Vector3, tip: Vector3, length: float, width := 1.0) -> void:
	var axis := tip - base
	var z := axis.normalized()
	var x := Vector3.UP.cross(z).normalized()
	var y := z.cross(x)
	part.transform = Transform3D(Basis(x * width, y * width, axis / length), base)


# The shell rocks above the joints. Two alternating tripods lift clear of the floor.
func _walk(swing: Vector3, stride: float, walking: bool, brace: float, rest: float) -> void:
	for i in 6:
		var side := -1.0 if i < 3 else 1.0
		var row := float(i % 3 - 1)
		var hip := _body.transform * Vector3(side * 0.35, 0.397, row * 0.194 - 0.068)
		var phase := stride + PI * (i % 2)
		var lift := maxf(0, sin(phase)) if walking else 0.0
		var toe := Vector3(side * (1.114 - absf(row)*0.122 - row*0.08), 0.002, row * 0.651 - 0.082)
		toe.x += side * (0.073 * brace - 0.25 * rest)
		toe += swing * (-cos(phase) * 0.165)
		toe.y += lift * 0.113
		var knee := hip.lerp(toe, 0.539)
		knee.y = 0.565 - row * 0.094 + 0.075 * lift - 0.074 * brace - 0.287 * rest
		_bone(_feet[i], hip, knee, 0.315)
		_bone(_shins[i], knee, toe, 0.502)


func _pincers(time: float, brace: float, draw: float, dash: float, dazed: float, rest: float) -> void:
	for i in 2:
		var big := i == 1
		var side := 1.0 if big else -1.0
		var size := 1.08 if big else 0.58
		var wobble := sin(time * 4.3 + i * 2.5) * (1.0 - rest)
		var reach := brace * (1.0 if big else 0.73)
		var base := Vector3(side * 0.304, 0.467, 0.209)
		var wrist := Vector3(side * (0.621 if big else 0.493), 0.407 if big else 0.324, 0.633)
		wrist.x += side * (0.275 * reach - 0.109 * dash + 0.058 * dazed)
		wrist.z += 0.028 * wobble - 0.212 * reach - 0.08 * draw + 0.184 * dash
		wrist.y += (0.028 * wobble + 0.526 * reach + 0.064 * draw - 0.079 * dash - 0.12 * dazed)
		wrist.y = lerpf(wrist.y, 0.204 * size, rest)
		var elbow := base.lerp(wrist, 0.47)
		elbow += Vector3(side * (0.109 + 0.079 * reach), -0.047, -0.14 + 0.145 * reach)
		_bone(_arms[i], _body.transform * base, elbow, 0.315, 1.18)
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
	var brace := smoothstep(0.0, 0.52, wind)
	var draw := smoothstep(0.54, 0.96, wind)
	var dash := 1.0 if rushing else 0.0
	var walking := travel.length_squared() > 0.00000001
	var sway := sin(stride) if walking else 0.0
	var wobble := sin(16 * time) * dazed
	_sand.set_shader_parameter("brace", brace)
	_body.position = Vector3(0, sin(4.5*time)*0.008 + absf(sway)*0.017 - 0.047*brace, -0.065*draw + 0.061*dash)
	_body.rotation.z = -0.025 * sway + 0.093 * wobble
	_crest.rotation = Vector3(-0.072 - 0.075 * brace + 0.09 * dash, -0.06,
			0.102 + 0.042 * sway - 0.175 * wobble)
	_pincers(time, brace, draw, dash, dazed, 0.0)
	_walk(travel.normalized() if walking else Vector3.ZERO, stride, walking, brace, 0.0)


func doze() -> void:
	_open.hide()
	# Fold from the actual pose, even when soaked in the middle of a charge.
	for piece in [_body, _crest] + _claws + _jaws + _arms + _forearms + _feet + _shins:
		_last_pose[piece] = piece.transform


func settle(time: float) -> void:
	var t := smoothstep(0.0, 0.42, time)
	_sand.set_shader_parameter("wet", lerpf(_wet, 1.0, t))
	_body.position = Vector3(0, t * (-0.265 + 0.012 * sin(time * 3.1)), 0)
	_body.rotation.z = 0
	_crest.rotation = Vector3(-0.12 + 0.39 * t, 0, 0.095 + t * 0.26)
	_pincers(time, 0.0, 0.0, 0.0, 0.0, t)
	_walk(Vector3.ZERO, 0.0, false, 0.0, t)
	if t < 1.0:
		for piece in _last_pose:
			piece.transform = _last_pose[piece].interpolate_with(piece.transform, t)
	elif not _last_pose.is_empty():
		_last_pose.clear()
	_pool.visible = time > 0.09
