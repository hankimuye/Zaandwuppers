extends Node3D
## Cosmetic camera attachment. Dimensions are local metres before view-model scaling.
const MUZZLE := preload("res://player/water_pistol.gd").MUZZLE
const ORANGE := Color("ef641e")
const GOLD := Color("eea731")
const SHELL := Color("ebe8cf")
const SEAL := Color("093853")
const BLUE := Color("047a92")
const WATER := Color("009fca")
const TANK_Y := 0.051
const TANK_START := 0.188
const TANK_END := 0.326

var _body := Node3D.new()
var _water: MeshInstance3D
var _paint := {}
var _recoil := 0.0


func _ready() -> void:
	add_child(_body)
	_body.position = MUZZLE
	_body.rotation = Vector3(0.16, 0.19, 0.0)
	_body.scale = Vector3.ONE * 0.84

	# Rounded orange nozzle, ribbed collar and a narrow pump barrel.
	_tube(0.000, 0.012, 0.032, GOLD, 0.0, 0.046)
	_tube(0.012, 0.048, 0.046, ORANGE)
	_tube(0.048, 0.057, 0.046, GOLD, 0.0, 0.038)
	_tube(0.057, 0.125, 0.034, SEAL)
	for i in 3:
		var z := 0.068 + i * 0.015
		_tube(z, z + 0.009, 0.038, BLUE)
	_tube(0.117, 0.141, 0.041, SHELL, 0.0, 0.055)
	_tube(0.141, 0.163, 0.055, BLUE)

	# Broad moulded casing, separated from the reservoir by a rubber seat.
	_tube(0.155, 0.19, 0.057, SHELL, -0.023, 0.08)
	_tube(0.19, 0.37, 0.08, SHELL, -0.023)
	_tube(0.218, 0.241, 0.082, ORANGE, -0.023)
	_tube(0.337, 0.412, 0.084, SEAL, -0.023)
	_tube(0.16, 0.337, 0.065, SEAL, 0.022)
	_tube(0.143, 0.17, 0.032, ORANGE, TANK_Y, 0.066)
	_tube(0.17, TANK_START, 0.066, GOLD, TANK_Y)

	# The water sleeve withdraws towards the cap. No transparency sorting.
	_tube(TANK_START, TANK_END, 0.057, BLUE, TANK_Y)
	_water = _tube(TANK_START, TANK_END, 0.059, WATER, TANK_Y)
	for i in range(1, 4):
		var z := lerpf(TANK_START, TANK_END, i * 0.25)
		_tube(z - 0.0017, z + 0.0017, 0.06, SHELL, TANK_Y)
	_tube(TANK_END, 0.344, 0.067, SEAL, TANK_Y)
	_tube(0.344, 0.365, 0.064, ORANGE, TANK_Y)
	_tube(0.365, 0.376, 0.064, GOLD, TANK_Y, 0.051)
	_tube(0.376, 0.38, 0.043, ORANGE, TANK_Y)
	_tube(0.38, 0.384, 0.028, SHELL, TANK_Y)
	_tube(0.384, 0.386, 0.02, BLUE, TANK_Y)
	_grip()


func _grip() -> void:
	# Keep the mitt and sleeve attached as the pistol reaches over the rim.
	var palm := Vector3(0, -0.127, 0.325)
	var glove := _tube(0.0, 0.15, 0.071, SEAL)
	glove.rotation.x = -0.25
	glove.position = palm
	var thumb := _tube(0.0, 0.086, 0.025, BLUE)
	thumb.position = palm + Vector3(-0.057, 0.008, 0.013)
	thumb.rotation.x = -0.78
	var down := Vector3(-0.06, -0.886, 0.46).normalized()
	for part in [_tube(0.0, 0.087, 0.069, SEAL), _tube(0.087, 0.11, 0.080, GOLD),
			_tube(0.11, 0.15, 0.082, ORANGE), _tube(0.15, 0.17, 0.081, SHELL),
			_tube(0.17, 1.0, 0.080, BLUE, 0.145)]:
		part.position = palm + down * part.position.z
		part.basis = Basis(Quaternion(Vector3.UP, down))


func set_fill(fraction: float) -> void:
	var level := clampf(fraction, 0.0, 1.0)
	_water.visible = level > 0.0
	_water.scale.y = maxf(0.001, level)
	_water.position.z = TANK_END - (TANK_END - TANK_START) * 0.5 * level


func kick() -> void:
	_recoil = 1.0


func advance(delta: float, dip: float, tip: Vector3) -> void:
	_recoil = move_toward(_recoil, 0.0, delta * 6.0)
	var rest := MUZZLE + Vector3(0, 0.016, 0.027) * _recoil * _recoil
	var t := smoothstep(0.0, 1.0, dip)
	# The ordinary view uses a shrunken model to clear walls. At full reach the
	# rendered nozzle and the contact point in the water must occupy the same spot.
	_body.position = rest.lerp(tip / scale, t) + Vector3.UP * sin(PI * t) * 0.46
	_body.rotation = Vector3(0.16, 0.19, 0.0).lerp(Vector3(-0.46, 0.72, -0.12), t)
	_body.scale = Vector3.ONE * lerpf(0.84, 1.15 / scale.x, t)


func _tube(start: float, end: float, radius: float, tint: Color, y := 0.0,
		end_radius := 0.0) -> MeshInstance3D:
	if not _paint.has(tint):
		var paint := StandardMaterial3D.new()
		paint.albedo_color = tint
		paint.roughness = 0.31
		# Keep the plastic readable in the storeroom and out of the level's shadows.
		paint.disable_receive_shadows = true
		paint.emission_enabled = true
		paint.emission = tint
		paint.emission_energy_multiplier = 0.12
		_paint[tint] = paint
	var tube := CylinderMesh.new()
	tube.radial_segments = 24
	tube.rings = 0
	tube.bottom_radius = radius
	tube.top_radius = end_radius if end_radius > 0 else radius
	tube.height = end - start
	tube.material = _paint[tint]
	var part := MeshInstance3D.new()
	part.mesh = tube
	part.rotation.x = PI * 0.5
	part.position = Vector3(0, y, (start + end) * 0.5)
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_body.add_child(part)
	return part
