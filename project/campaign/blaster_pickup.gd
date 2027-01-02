extends "res://campaign/pickup_view.gd"
## Weapon pickups reuse their first-person models with a visible grip.
const Blaster := preload("res://player/blaster.gd")
const Twin := preload("res://player/twin.gd")
const Launcher := preload("res://player/launcher.gd")
const Rotary := preload("res://player/rotary.gd")
const Rocket := preload("res://player/rocket_launcher.gd")
const Rifle := preload("res://player/rifle.gd")
const Pistol := preload("res://player/water_pistol.gd")
@export_enum("Blaster:2", "Double barrel:3", "Launcher:4", "Rotary:5", "Rocket:6", "Rifle:7") var slot := Pistol.BLASTER
var _face := Node3D.new()
var _time := 0.0


func _ready() -> void:
	add_child(_face)
	var gun: Node3D
	match slot:
		Pistol.TWIN:
			gun = Twin.new()
		Pistol.LAUNCHER:
			gun = Launcher.new()
		Pistol.ROTARY:
			gun = Rotary.new()
		Pistol.ROCKET:
			gun = Rocket.new()
		Pistol.RIFLE:
			gun = Rifle.new()
		_:
			gun = Blaster.new()
	var angled := slot != Pistol.BLASTER
	gun.scale = Vector3.ONE * 2.1
	gun.rotation.y = 2.27 if angled else PI * 0.5 + 0.15
	gun.position = Vector3(-0.33, 0.08, 0.26) if angled else Vector3(-0.43, 0.08, 0.065)
	if slot == Pistol.RIFLE:
		gun.rotation.y = PI*0.5 + 0.38
		gun.position = -(gun.basis * Vector3.BACK) * 0.285 + Vector3.UP*0.08
		_piece(gun, Vector3(0,-0.079,0.216), Vector3(0.036,0.056,0.106), Blaster.SEAL)
	_face.add_child(gun)
	# The handle slopes back under the tank, behind the orange trigger.
	_piece(gun, Vector3(0, -0.158, 0.328), Vector3(0.068, 0.168, 0.088), Blaster.SEAL, -0.32)
	_piece(gun, Vector3(0, -0.16, 0.329), Vector3(0.072, 0.105, 0.059), Blaster.BLUE, -0.32)
	_piece(gun, Vector3(0, -0.239, 0.355), Vector3(0.074, 0.024, 0.096), Blaster.ORANGE, -0.32)
	_piece(gun, Vector3(0, -0.125, 0.225), Vector3(0.024, 0.058, 0.023), Blaster.ORANGE, -0.28)
	_piece(gun, Vector3(0, -0.131, 0.186), Vector3(0.022, 0.085, 0.016), Blaster.SEAL, -0.36)
	_piece(gun, Vector3(0, -0.166, 0.246), Vector3(0.022, 0.016, 0.10), Blaster.SEAL)

	var at := Vector3(-0.24, 0.35, 0.27) if angled else Vector3(-0.30, 0.35, 0.08)
	if slot == Pistol.RIFLE:
		at = Vector3(-0.49,0.39,0.28)
	_disc(_face, at, 0.147, 0.025, TRIM)
	_disc(_face, at + Vector3.BACK * 0.024, 0.126, 0.015, INK)
	var number := Label3D.new()
	number.text = str(slot)
	number.font_size = 96
	number.pixel_size = 0.0023
	number.position = at + Vector3.BACK * 0.044
	number.double_sided = false
	_face.add_child(number)


func _piece(gun: Node3D, at: Vector3, size: Vector3, tint: Color, tilt := 0.0) -> void:
	var part := MeshInstance3D.new()
	var box := BoxMesh.new()
	var paint := StandardMaterial3D.new()
	paint.albedo_color = tint
	box.size = size
	box.material = paint
	part.mesh = box
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	part.position = at
	part.rotation.x = tilt
	gun.add_child(part)


func advance(delta: float, player_position: Vector3) -> void:
	_time += delta
	var offset := player_position - global_position
	_face.rotation.y = atan2(offset.x, offset.z) + 0.11 * sin(_time * 2.1)
	_face.position.y = 0.047 * sin(_time * 2.8) - (0.13 if slot != Pistol.BLASTER else 0.0)
