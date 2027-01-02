extends Node3D
## A shared grip moves each weapon to the accepted dip point.
const Hero := preload("res://player/hero.gd")
const Pistol := preload("res://player/water_pistol.gd")
const Starter := preload("res://player/starter.gd")
const Blaster := preload("res://player/blaster.gd")
const Twin := preload("res://player/twin.gd")
const Launcher := preload("res://player/launcher.gd")
const Rotary := preload("res://player/rotary.gd")
const Rocket := preload("res://player/rocket_launcher.gd")
const Rifle := preload("res://player/rifle.gd")
const RIFLE_REST := Vector3(0.162, -0.104, -0.700)
const MUZZLE := Pistol.MUZZLE
const SEAL := Blaster.SEAL
const BLUE := Blaster.BLUE
const GOLD := Blaster.GOLD
const ORANGE := Blaster.ORANGE
const SHELL := Blaster.SHELL
var _thumb: MeshInstance3D
var _cuff: MeshInstance3D
var _trim: MeshInstance3D
var _sleeve: MeshInstance3D
var _body := Node3D.new()
var _hand := Node3D.new()
var _starter := Starter.new()
var _blaster := Blaster.new()
var _twin := Twin.new()
var _launcher := Launcher.new()
var _rotary := Rotary.new()
var _rocket := Rocket.new()
var _rifle := Rifle.new()
var _cycle_roll := 0.0
var _next_barrel := 0
var _turn_left := 0.0
var _paint := {}
var _recoil := 0.0
var _landing := 0.0
var _angle := Vector3.ZERO


func _ready() -> void:
	add_child(_body)
	_body.add_child(_starter)
	_body.add_child(_blaster)
	_body.add_child(_twin)
	_body.add_child(_launcher)
	_body.add_child(_rotary)
	_body.add_child(_rocket)
	_body.add_child(_rifle)
	_body.add_child(_hand)
	_body.position = MUZZLE
	_body.scale = Vector3.ONE * 0.84
	_grip()
	equip(Pistol.STARTER)


func equip(slot: int) -> void:
	var small := slot == Pistol.STARTER
	_starter.visible = small
	_blaster.visible = slot == Pistol.BLASTER
	_twin.visible = slot == Pistol.TWIN
	_launcher.visible = slot == Pistol.LAUNCHER
	_rotary.visible = slot == Pistol.ROTARY
	_rocket.visible = slot == Pistol.ROCKET
	_rifle.visible = slot == Pistol.RIFLE
	_body.position = RIFLE_REST if _rifle.visible else MUZZLE
	_hand.scale = Vector3.ONE * (0.78 if small else 1.0)
	_hand.position = Vector3(0, -0.014, -0.010) if small else Vector3.ZERO
	_angle = Vector3(0.07, 0.44, -0.08) if small else Vector3(0.16, 0.19, 0.0)
	if _twin.visible:
		_angle = Vector3(0.19, 0.04, -0.12)
	elif _launcher.visible:
		_angle = Vector3(0.20, 0.09, -0.07)
	elif _rotary.visible:
		_angle = Vector3(0.23, 0.19, -0.07)
	elif _rocket.visible:
		_angle = Vector3(0.20, 0.13, -0.07)
	elif _rifle.visible:
		_angle = Vector3(0.09, 0.17, -0.07)
	_body.rotation = _angle
	_recoil = 0.0


func _grip() -> void:
	# Keep the mitt and sleeve attached as the pistol reaches over the rim.
	var palm := Vector3(0, -0.127, 0.325)
	var glove := _pad(palm, Vector3(0.136, 0.184, 0.149), SEAL)
	glove.rotation.x = -0.25
	_thumb = _pad(palm + Vector3(-0.049, 0.008, 0.012), Vector3(0.061, 0.064, 0.134), BLUE)
	_thumb.rotation.x = 0.48
	for i in 3:
		_pad(palm + Vector3(-0.026, 0.013 - i * 0.036, -0.050 + i * 0.008),
				Vector3(0.083, 0.042, 0.060), SEAL)
	var down := Vector3(-0.06, -0.886, 0.46).normalized()
	_cuff = _tube(0.11, 0.15, 0.082, ORANGE)
	_trim = _tube(0.15, 0.17, 0.081, SHELL)
	_sleeve = _tube(0.17, 1.0, 0.080, BLUE, 0.145)
	for part in [_tube(0.0, 0.087, 0.069, SEAL), _tube(0.087, 0.11, 0.080, GOLD),
			_cuff, _trim, _sleeve]:
		part.position = palm + down * part.position.z
		part.basis = Basis(Quaternion(Vector3.UP, down))


func wear(hero: Hero, cloth: Material = null) -> void:
	# Override this grip only. All guns keep their original materials.
	_thumb.material_override = _material(hero.sleeve)
	_cuff.material_override = _material(hero.cuff)
	_trim.material_override = _material(hero.trim)
	_sleeve.material_override = cloth if cloth else _material(hero.sleeve)


func _pad(at: Vector3, size: Vector3, tint: Color) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radial_segments = 16
	mesh.rings = 8
	mesh.material = _material(tint)
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.position = at
	part.scale = size
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_hand.add_child(part)
	return part


func set_fill(fraction: float) -> void:
	_starter.set_fill(fraction)
	_blaster.set_fill(fraction)
	_twin.set_fill(fraction)
	_launcher.set_fill(fraction)
	_rotary.set_fill(fraction)
	_rocket.set_fill(fraction)
	_rifle.set_fill(fraction)


func rifle_reload(seconds_remaining: float) -> void:
	if _rifle.visible:
		var cycle := 1.0 - clampf(seconds_remaining / Pistol.RIFLE_INTERVAL, 0, 1)
		_rifle.cycle(cycle)
		_cycle_roll = smoothstep(0.02, 0.26, cycle) - smoothstep(0.77, 1.0, cycle)


func nozzle(index: int) -> Vector3:
	if _rotary.visible:
		return _body.to_global(Pistol.rotary_tip(index))
	var side := 2 * index - 1 if _twin.visible else 0
	return _body.to_global(Vector3.RIGHT * Pistol.HALF_GAP * side)


func kick() -> void:
	_recoil = 0.56 if _starter.visible else 1.0
	if _rotary.visible:
		_recoil = 0.54
		_next_barrel = (_next_barrel + 1) % 3
		_turn_left = Pistol.ROTARY_INTERVAL
	elif _rocket.visible:
		_recoil = 1.18
	elif _rifle.visible:
		_recoil = 1.38


## A brief dip under the weight of the landing. Leave the aim and camera alone.
func land(cost: int) -> void:
	_landing = lerpf(0.5, 1.0, minf(cost / 40.0, 1.0))


func advance(delta: float, dip: float, tip: Vector3) -> void:
	# Finish the third turn even if the player releases the trigger or switches.
	if _turn_left > 0.0:
		_turn_left = maxf(0.0, _turn_left - delta)
		var remaining := smoothstep(0.0, 0.85, _turn_left / Pistol.ROTARY_INTERVAL)
		_rotary.set_phase((_next_barrel - remaining) * TAU / 3.0)
	_recoil = move_toward(_recoil, 0.0, delta * 6.0)
	var rest := RIFLE_REST if _rifle.visible else MUZZLE
	rest += Vector3(0, 0.016, 0.027) * _recoil * _recoil
	rest.y -= 0.075 * _landing * _landing
	_landing = move_toward(_landing, 0.0, delta * 4.0)
	var t := smoothstep(0.0, 1.0, dip)
	# The ordinary view uses a shrunken model to clear walls. At full reach the
	# rendered nozzle and the contact point in the water must occupy the same spot.
	_body.position = rest.lerp(tip / scale, t) + Vector3.UP * sin(PI * t) * 0.46
	var lowered := Pistol.MULTI_DIP if _twin.visible or _rotary.visible else Vector3(-0.46, 0.72, -0.12)
	_body.rotation = _angle.lerp(lowered, t)
	if _rifle.visible:
		# Tilt the receiver towards the player to show the pump cycling.
		_body.rotation.z -= 0.34 * _cycle_roll
		_body.rotation.x += 0.015 * _cycle_roll
	_body.scale = Vector3.ONE * lerpf(0.84, Pistol.DIP_SCALE / scale.x, t)


func _material(tint: Color) -> StandardMaterial3D:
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
	return _paint[tint]


func _tube(start: float, end: float, radius: float, tint: Color, y := 0.0,
		end_radius := 0.0) -> MeshInstance3D:
	var tube := CylinderMesh.new()
	tube.radial_segments = 24
	tube.rings = 0
	tube.bottom_radius = radius
	tube.top_radius = end_radius if end_radius > 0 else radius
	tube.height = end - start
	tube.material = _material(tint)
	var part := MeshInstance3D.new()
	part.mesh = tube
	part.rotation.x = PI * 0.5
	part.position = Vector3(0, y, (start + end) * 0.5)
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_hand.add_child(part)
	return part
