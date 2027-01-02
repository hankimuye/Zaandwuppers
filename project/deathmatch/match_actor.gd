extends Node3D
## One visible participant. The shooter sees their own grip. Other players
## see their chosen outfit holding the same weapon.
const DressedPlayer := preload("dressed_player.gd")
const Outfit := preload("outfit.gd")
const Pistol := preload("res://player/water_pistol.gd")
const Grip := preload("res://player/pistol_view.gd")
const Spray := preload("res://player/spray.gd")
const Sound := preload("res://player/sound_settings.gd")
const ActionAudio := preload("res://player/action_audio.gd")
const COLOURS := [Color("e96145"), Color("129aa8"), Color("c8497c"), Color("e99522"),
		Color("545acc"), Color("5eab49"), Color("2c86ed"), Color("a86fcc")]
const MODELS := {
	Pistol.STARTER: Grip.Starter, Pistol.BLASTER: Grip.Blaster,
	Pistol.TWIN: Grip.Twin, Pistol.LAUNCHER: Grip.Launcher,
	Pistol.ROTARY: Grip.Rotary, Pistol.ROCKET: Grip.Rocket, Pistol.RIFLE: Grip.Rifle,
}
var _eyes: Node3D
var _hand: Grip
var _zoomed := false
var _body: DressedPlayer
var _mitt: MeshInstance3D
var _colour: Color
var _tag: Label3D
var _shoulder: Node3D
var _weapon: Node3D
var _arm: MeshInstance3D
var _jets: Array[Spray] = []
var _p := {}
var _hit := 0.0
var _recoil := 0.0
var _pace := 0.0
var _sway := 0.0
var _steps := ActionAudio.new()


static func tint(id: int) -> Color:
	return COLOURS[id % COLOURS.size()]


func setup(colour: int, local: bool, profile: Grip.Hero, nickname: String,
		hero: int, code: int) -> void:
	var cloth := DressedPlayer.sleeve(Outfit.choice(code, Outfit.SHIRT))
	_colour = tint(colour)
	if local:
		var camera := Camera3D.new()
		camera.fov = 70
		camera.near = 0.02
		# Keep the distant shore and submerged banks in view across Kotter.
		# Jet range is handled separately by the weapon rules.
		camera.far = 200
		add_child(camera)
		camera.make_current()
		_eyes = camera
		_hand = Grip.new()
		_hand.scale = Vector3.ONE * 0.3
		_eyes.add_child(_hand)
		_hand.wear(profile, cloth)
	else:
		_eyes = Node3D.new()
		add_child(_eyes)
		_dress(hero, code, cloth, nickname)
	for i in 2:
		var jet := Spray.new()
		# Spray coordinates are world-space even as the shooter moves.
		jet.top_level = true
		add_child(jet)
		_jets.append(jet)


func _dress(hero: int, code: int, cloth: Material, nickname: String) -> void:
	_body = DressedPlayer.new()
	_body.rotation.y = PI
	add_child(_body)
	_body.build(hero, code, true)
	_shoulder = Node3D.new()
	add_child(_shoulder)
	_arm = MeshInstance3D.new()
	var sleeve := CapsuleMesh.new()
	sleeve.radius = 0.095
	sleeve.height = 1.0
	sleeve.radial_segments = 16
	sleeve.rings = 6
	sleeve.material = cloth
	_arm.mesh = sleeve
	add_child(_arm)
	_tag = Label3D.new()
	_tag.text = nickname
	_tag.font_size = 44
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
	_shoulder.add_child(_weapon)
	_weapon.scale = Vector3.ONE * (1.7 if slot == Pistol.STARTER else 1.3)
	_weapon.position = Vector3(0.071, 0.116, -0.91)
	_mitt = MeshInstance3D.new()
	var glove := SphereMesh.new()
	var leather := StandardMaterial3D.new()
	leather.albedo_color = _colour
	glove.material = leather
	_mitt.mesh = glove
	_mitt.position = Vector3(0, -0.10, 0.25 if slot == Pistol.STARTER else 0.33)
	_mitt.scale = Vector3(0.17, 0.16, 0.26)
	_weapon.add_child(_mitt)


func look(aim: Vector2) -> void:
	rotation.y = aim.x
	_eyes.rotation.x = aim.y


func set_zoom(zoomed: bool, fov: float) -> void:
	if _hand:
		_zoomed = zoomed
		(_eyes as Camera3D).fov = fov
		_hand.visible = not zoomed and not _p.is_empty() and _p.soak < 5


func update_pose(p: Dictionary) -> void:
	if _p.is_empty() or _p.life != p.life:
		position = p.pos
		_eyes.position.y = p.eye
		look(p.aim)
		_hit = 0.0
		_recoil = 0.0
		_sway = 0.0
		_pace = 0.0
		_steps = ActionAudio.new()
		if _body:
			_body.motion.reset()
	if _p.is_empty() or _p.slot != p.slot:
		_equip(p.slot)
	if _hand:
		_hand.set_fill(float(p.water) / Pistol.LARGE_CAPACITY)
		_hand.visible = p.soak < 5 and not _zoomed
		_hand.rifle_reload(p.get("rifle_reload", 0.0))
	else:
		visible = p.soak < 5
		if p.slot == Pistol.RIFLE:
			_weapon.cycle(1.0 - p.get("rifle_reload", 0.0) / Pistol.RIFLE_INTERVAL)
		_tag.modulate = Color("7dfaff") if p.protection > 0 else _colour.lightened(0.52)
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
		effect.max_distance = 90.0 if slot == Pistol.RIFLE else 32.0
		effect.finished.connect(effect.queue_free)
		_eyes.add_child(effect)
		effect.play()


func flash() -> void:
	_hit = 0.17


func _process(delta: float) -> void:
	if _p.is_empty():
		return
	var t := 1.0 - exp(-27.0 * delta)
	var previous := position
	position = position.lerp(_p.pos, t)
	var velocity := (position - previous) / maxf(delta, 0.00001)
	if _p.soak < 5:
		_steps.travel(self, position - previous, _p.grounded, _p.swimming,
				_p.eye < 0.8, delta, _hand == null)
	_eyes.position.y = lerpf(_eyes.position.y, _p.eye, t)
	if _hand:
		# The local camera stays steady. Fade sway completely for a barrel dip.
		var speed := minf(Vector2(velocity.x, velocity.z).length(), 7.0)
		var moving := speed if _p.grounded or _p.swimming else 0.0
		_sway = lerpf(_sway, moving / 7.0, 1.0 - exp(-9.0 * delta))
		_pace += delta * (5.0 if _p.swimming else 15.0) * _sway
		_hand.position = Vector3(sin(_pace), cos(2 * _pace) * 0.78, 0) * 0.006 * _sway * (1.0 - _p.dip)
		_hand.advance(delta, _p.dip, _p.tip)
	else:
		look(_p.aim)
		var height := clampf(_eyes.position.y + 0.19, 0.88, 1.8)
		var low := clampf((1.8 - height) / 0.92, 0.0, 1.0)
		_body.scale.y = lerpf(1.0, 0.565, low)
		var motion := _body.motion
		var travel := Basis(Vector3.UP, PI - rotation.y) * velocity
		motion.advance(delta, travel, _p.grounded, _p.swimming, low, _eyes.rotation.x,
				_recoil / 0.085, _hit / 0.17)
		_tag.position.y = height * 1.1 + 0.16
		_hit = maxf(0, _hit - delta)
		_body.flash(0.32 if _p.protection > 0 else _hit * 4.0)
		_recoil = move_toward(_recoil, 0.0, delta * 0.6)
		_weapon.position.z = -0.91 + _recoil
		# Aim and recoil move the mitt, while the shoulder stays on the torso.
		var socket := DressedPlayer.Motion.SHOULDER - DressedPlayer.Motion.WAIST
		_shoulder.position = to_local(motion.torso.to_global(socket))
		_shoulder.rotation.x = _eyes.rotation.x + _recoil * 0.85 - _p.dip * 0.46
		var reach := _shoulder.basis * (_weapon.transform * _mitt.position)
		_arm.position = _shoulder.position + reach * 0.5
		_arm.basis = Basis(Quaternion(Vector3.UP, reach.normalized()))
		_arm.scale.y = reach.length() + 0.13
	for i in _jets.size():
		if _jets[i].visible:
			_jets[i].advance(delta, _nozzle(i), _eyes.global_transform, _p.slot)
