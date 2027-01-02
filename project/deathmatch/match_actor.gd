extends Node3D
## One visible participant. The shooter sees their own grip. Other players
## see a simple coloured capsule holding the same weapon.
const Pistol := preload("res://player/water_pistol.gd")
const Grip := preload("res://player/pistol_view.gd")
const Spray := preload("res://player/spray.gd")
const Sound := preload("res://player/sound_settings.gd")
const COLOURS := [Color("e96145"), Color("129aa8"), Color("c8497c"), Color("e99522"),
		Color("545acc"), Color("5eab49"), Color("2c86ed"), Color("a86fcc")]
const MODELS := {
	Pistol.STARTER: Grip.Starter, Pistol.BLASTER: Grip.Blaster,
	Pistol.TWIN: Grip.Twin, Pistol.LAUNCHER: Grip.Launcher,
	Pistol.ROTARY: Grip.Rotary, Pistol.ROCKET: Grip.Rocket,
}
var _eyes: Node3D
var _hand: Grip
var _body: MeshInstance3D
var _paint: StandardMaterial3D
var _tag: Label3D
var _weapon: Node3D
var _arm: MeshInstance3D
var _jets: Array[Spray] = []
var _p := {}
var _hit := 0.0
var _recoil := 0.0


static func tint(id: int) -> Color:
	return COLOURS[id % COLOURS.size()]


func setup(colour: int, local: bool, profile: Grip.Hero, nickname: String) -> void:
	if local:
		var camera := Camera3D.new()
		camera.fov = 70
		camera.near = 0.02
		camera.far = 120
		add_child(camera)
		camera.make_current()
		_eyes = camera
		_hand = Grip.new()
		_hand.scale = Vector3.ONE * 0.3
		_eyes.add_child(_hand)
		_hand.wear(profile)
	else:
		_eyes = Node3D.new()
		add_child(_eyes)
		_capsule(tint(colour), nickname)
	for i in 2:
		var jet := Spray.new()
		# Spray coordinates are world-space even as the shooter moves.
		jet.top_level = true
		add_child(jet)
		_jets.append(jet)


func _capsule(colour: Color, nickname: String) -> void:
	var shape := CapsuleMesh.new()
	shape.radius = 0.34
	shape.height = 1.8
	_paint = StandardMaterial3D.new()
	_paint.albedo_color = colour
	_paint.emission_enabled = true
	_paint.emission = Color("7dfaff")
	shape.material = _paint
	_body = MeshInstance3D.new()
	_body.mesh = shape
	add_child(_body)
	# The sleeve pivots with the gun. Its rounded ends meet the mitt and body.
	_arm = MeshInstance3D.new()
	var sleeve := CapsuleMesh.new()
	sleeve.radius = 0.095
	sleeve.height = 0.44
	sleeve.material = _paint
	_arm.mesh = sleeve
	_arm.position = Vector3(0.26, -0.32, -0.245)
	_arm.rotation.x = PI * 0.5
	_eyes.add_child(_arm)
	# A pair of narrow, cream bands wrap the capsule.
	for y: float in [-0.36, 0.36]:
		var band := MeshInstance3D.new()
		var stripe := CylinderMesh.new()
		stripe.top_radius = 0.343
		stripe.bottom_radius = stripe.top_radius
		stripe.height = 0.065
		var material := StandardMaterial3D.new()
		material.albedo_color = Grip.SHELL
		stripe.material = material
		band.mesh = stripe
		band.position.y = y
		_body.add_child(band)
	_tag = Label3D.new()
	_tag.text = nickname
	_tag.font_size = 56
	_tag.outline_size = 10
	_tag.outline_modulate = Grip.SEAL
	_tag.pixel_size = 0.0039
	_tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(_tag)


func _equip(slot: int) -> void:
	if _hand:
		_hand.equip(slot)
		return
	if _weapon:
		_weapon.hide()
		_weapon.queue_free()
	_weapon = MODELS[slot].new()
	_eyes.add_child(_weapon)
	_weapon.scale = Vector3.ONE * (1.7 if slot == Pistol.STARTER else 1.3)
	_weapon.position = Vector3(0.26, -0.20, -0.83)
	var mitt := MeshInstance3D.new()
	var glove := SphereMesh.new()
	var leather := StandardMaterial3D.new()
	leather.albedo_color = Grip.SEAL
	glove.material = leather
	mitt.mesh = glove
	mitt.position = Vector3(0, -0.10, 0.25 if slot == Pistol.STARTER else 0.33)
	mitt.scale = Vector3(0.17, 0.16, 0.26)
	_weapon.add_child(mitt)


func look(aim: Vector2) -> void:
	rotation.y = aim.x
	_eyes.rotation.x = aim.y


func update_pose(p: Dictionary) -> void:
	if _p.is_empty() or _p.life != p.life:
		position = p.pos
		_eyes.position.y = p.eye
		look(p.aim)
		_hit = 0.0
	if _p.is_empty() or _p.slot != p.slot:
		_equip(p.slot)
	if _hand:
		_hand.set_fill(float(p.water) / Pistol.LARGE_CAPACITY)
		_hand.visible = p.soak < 5
	else:
		visible = p.soak < 5
		_tag.modulate = Color("7dfaff") if p.protection > 0 else Color.WHITE
	_p = p


func _nozzle(i: int) -> Vector3:
	if _hand:
		return _hand.nozzle(i)
	var side := 2 * i - 1 if _p.slot == Pistol.TWIN else 0
	return _weapon.to_global(Vector3.RIGHT * Pistol.HALF_GAP * side)


func fire(slot: int, strength: int, streams: Array) -> void:
	sound(slot)
	if _hand:
		_hand.kick()
	else:
		_recoil = 0.085
	for i in streams.size():
		var jet := _jets[i]
		var point: Dictionary = streams[i]
		jet.show_shot(_nozzle(i), point.point, point.normal, strength, _eyes.global_transform, slot)


func sound(slot: int) -> void:
	if _hand:
		Sound.fire(self, slot)
	elif DisplayServer.get_name() != "headless":
		var effect := AudioStreamPlayer3D.new()
		effect.stream = Sound.Clips.clip(slot)
		effect.bus = Sound.EFFECTS
		effect.unit_size = 3.0
		effect.max_distance = 32.0
		effect.finished.connect(effect.queue_free)
		_eyes.add_child(effect)
		effect.play()


func flash() -> void:
	_hit = 0.17


func _process(delta: float) -> void:
	if _p.is_empty():
		return
	var t := minf(1.0, delta * 20.0)
	position = position.lerp(_p.pos, t)
	_eyes.position.y = lerpf(_eyes.position.y, _p.eye, t)
	if _hand:
		_hand.advance(delta, _p.dip, _p.tip)
	else:
		look(_p.aim)
		var height := clampf(_eyes.position.y + 0.19, 0.88, 1.8)
		_body.scale.y = height / 1.8
		_body.position.y = height * 0.5
		_tag.position.y = height + 0.19
		_hit = maxf(0, _hit - delta)
		_paint.emission_energy_multiplier = 0.6 if _p.protection > 0 else _hit * 7.0
		_recoil = move_toward(_recoil, 0.0, delta * 0.6)
		_weapon.position.z = -0.83 + _recoil
	for i in _jets.size():
		if _jets[i].visible:
			_jets[i].advance(delta, _nozzle(i), _eyes.global_transform, _p.slot)
