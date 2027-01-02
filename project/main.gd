extends Node3D
## The local session applies hits. The courtyard and pistol remain mode-independent.
signal retry_requested
signal level_finished
signal menu_requested

const Controls := preload("res://player/controls.gd")
const Hero := preload("res://player/hero.gd")
const Gear := preload("res://campaign/entry_gear.gd")
const Motor := preload("res://player/motor.gd")
const Overlay := preload("res://player/overlay.gd")
const Pistol := preload("res://player/water_pistol.gd")
const ActionAudio := preload("res://player/action_audio.gd")
const CreatureAudio := preload("res://campaign/creature_audio.gd")
const WaterAudio := preload("res://player/sound_settings.gd")
const Projectile := preload("res://player/water_projectile.gd")
const Crate := preload("res://levels/wooden_crate.gd")
const Barrel := preload("res://levels/refill.gd")
const Objective := preload("res://campaign/courtyard_objective.gd")
const Guard := preload("res://campaign/sand_guard.gd")
const Watch := preload("res://campaign/korrel_watch.gd")
const Sandball := preload("res://campaign/sandball.gd")
const SELECT := {
	&"weapon_1": Pistol.STARTER, &"weapon_2": Pistol.BLASTER,
	&"weapon_3": Pistol.TWIN, &"weapon_4": Pistol.LAUNCHER,
	&"weapon_5": Pistol.ROTARY, &"weapon_6": Pistol.ROCKET, &"weapon_7": Pistol.RIFLE,
}
const ROUND_ID := 1
const LIFE_ID := 1
const SENSITIVITY := 0.002
const PITCH_LIMIT := deg_to_rad(85.0)
const HELD_ACTIONS := [&"move_forward", &"move_back", &"move_left", &"move_right", &"run", &"crawl", &"jump"]
const DOUBLE_SECONDS := 15.0
const DROWSY_THRESHOLD := 90.0
const SAFE_DROP := 2.0
const DROWSINESS_PER_METRE := 5.0

@export var play_encounter := true
# Separate overrides allow controlled weapon comparisons before a session starts.
var large_tank := false
var strong_blaster := false
@export var campaign_combat := false:
	set(value):
		campaign_combat = value
		large_tank = value
		strong_blaster = value
@export var encounter_scene: PackedScene = preload("res://campaign/encounter.tscn")
@export var guard_roster: PackedScene = preload("res://campaign/korrels.tscn")

@onready var player: Motor = $Player
@onready var eyes: Camera3D = $Player/Eyes
@onready var _normal_fov := eyes.fov
@onready var overlay: Overlay = $Canvas/Overlay
@onready var _vision: ColorRect = $Canvas/DrowsyVision
@onready var _underwater: ColorRect = $Canvas/Underwater
@onready var pistol := Pistol.new(player, ROUND_ID, LIFE_ID, large_tank, strong_blaster)
@onready var view: Node3D = $Player/Eyes/PistolView
@onready var station: Barrel = $Practice/Refill
@onready var targets: Node3D = $Practice/Targets
@onready var _crates: Array[Crate] = $Courtyard.crates
@onready var spray: Node3D = $Spray
@onready var second_spray: Node3D = $SecondSpray
@onready var projectiles: Node3D = $Projectiles
@onready var gate: Objective.Gate = $Courtyard/ExitGate
var objective: Objective
var _vats: Array[Barrel] = []
var _breaking: Array[Crate] = []
var guards: Array[Guard] = []
var watch: Watch
var difficulty := Watch.Difficulty.MEDIUM
var supplies: Node3D
var blaster: Node3D
var twin: Node3D
var launcher: Node3D
var rotary: Node3D
var rocket: Node3D
var rifle: Node3D
var _weapon_pickups: Array[Node3D] = []
var shield := 0
var entry_gear: Gear
var hero: Hero:
	set(value):
		hero = value
		if is_node_ready():
			_apply_hero()
var double_left := 0.0
var _weapon_actions := [&"fire", &"use"] + SELECT.keys()
var _pending: StringName
var _aim := Basis.IDENTITY
var _sequence := 0
var _steps := ActionAudio.new()
var _fatigue := 0.0
var _blur := 0.0
# Practice starts awake. Only the game session can change drowsiness.
var drowsiness := 0.0:
	set(value):
		var awake := drowsiness < 100.0
		drowsiness = clampf(value, 0.0, 100.0)
		if is_node_ready():
			_sync_drowsiness()
			if awake and drowsiness >= 100.0:
				ActionAudio.snore(self)
var paused := false
var _sticks := Controls.new()
var _held := {}
var _jump := false


func _apply_hero() -> void:
	player.ground_pace = hero.pace if hero else 1.0
	player.ground_agility = hero.agility if hero else 1.0
	if hero:
		view.wear(hero)
		overlay.hero = hero


func _ready() -> void:
	Controls.ensure_loaded()
	overlay.can_return = menu_requested.has_connections()
	Input.joy_connection_changed.connect(_controller_changed)
	_apply_hero()
	overlay.set_capacity(pistol.capacity)
	player.bind_water($Courtyard)
	_vats.append(station)
	if play_encounter:
		var encounter := encounter_scene.instantiate()
		var roster := guard_roster.instantiate()
		# Filter before anyone resolves a partner, starts a patrol or counts the score.
		for member in roster.get_children():
			if member is Watch.Sentry and member.minimum_difficulty > difficulty:
				member.free()
		watch = roster as Watch
		if watch:
			watch.difficulty = difficulty
		encounter.add_child(roster)
		add_child(encounter)
		if campaign_combat and watch:
			watch.guide($Courtyard)
		guards.assign(roster.get_children())
		if watch or overlay.visual_refill:
			overlay.difficulty = difficulty
		for guard in guards:
			guard.hunt.mode = difficulty
			guard.set_difficulty(difficulty)
			if not (watch and guard is Watch.Sentry) and difficulty != Watch.Difficulty.MEDIUM:
				guard.rest_adjustment = Watch.SETTINGS[difficulty].rest - Watch.SETTINGS[Watch.Difficulty.MEDIUM].rest
			guard.warning.connect(overlay.feedback)
			CreatureAudio.listen(guard)
		twin = encounter.get_node_or_null("Twin")
		launcher = encounter.get_node_or_null("Launcher")
		rotary = encounter.get_node_or_null("Rotary")
		rocket = encounter.get_node_or_null("Rocket")
		rifle = encounter.get_node_or_null("Rifle")
		supplies = encounter.get_node("Supplies")
		blaster = encounter.get_node_or_null("Blaster")
		for pickup in [blaster, twin, launcher, rotary, rocket, rifle]:
			if pickup:
				_weapon_pickups.append(pickup)
		objective = encounter.get_node("Objective")
		objective.bind_level(gate, player)
		overlay.show_goal(objective.exit_ready, objective.has_first, objective.lever_hint())
		_vats.append_array(encounter.get_node("Vats").get_children())
		player.set_collision_mask_value(3, true)
		player.set_collision_mask_value(4, true)
		if entry_gear:
			_restore_gear()
	get_window().focus_exited.connect(_pause.bind(true))
	overlay.show_weapon(pistol, pistol.strength() * _soak_multiplier())
	overlay.set_water(pistol.water, pistol.pack)
	_sync_drowsiness()
	_pause(false)


func _restore_gear() -> void:
	for slot in entry_gear.slots:
		pistol.collect_weapon(slot)
	pistol.slot = entry_gear.selected
	pistol.water = entry_gear.water_for(pistol.capacity)
	pistol.pack = entry_gear.pack
	shield = entry_gear.shield
	drowsiness = entry_gear.drowsiness
	for pickup in _weapon_pickups:
		if pistol.owns(pickup.slot):
			pickup.hide()
	view.equip(pistol.slot)
	view.set_fill(float(pistol.water) / pistol.capacity)
	overlay.encounter(shield, 0)


func _sync_drowsiness() -> void:
	if drowsiness >= 100:
		_sync_scope()
	var warning := play_encounter and drowsiness >= DROWSY_THRESHOLD and drowsiness < 100.0
	_fatigue = 0.0
	if warning:
		_fatigue = lerpf(0.6, 1.0, inverse_lerp(DROWSY_THRESHOLD, 100.0, drowsiness))
	else:
		_blur = 0.0
		_vision.hide()
	overlay.set_drowsiness(drowsiness, warning)


func _advance_vision(delta: float) -> void:
	if _blur == _fatigue:
		return
	_blur = move_toward(_blur, _fatigue, delta * 3.0)
	_vision.material.set_shader_parameter("severity", _blur)
	_vision.show()


func _exit_tree() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _pause(value: bool) -> void:
	if objective and objective.complete:
		return
	paused = value
	_sticks.clear()
	_sync_scope()
	_held.clear()
	_pending = &""
	_jump = false
	# Do not carry a grounded run across a focus change and slide off a ledge.
	if value and player.is_on_floor():
		player.velocity = Vector3.ZERO
	overlay.paused = paused
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if paused else Input.MOUSE_MODE_CAPTURED


func _retry() -> void:
	if retry_requested.has_connections():
		retry_requested.emit()
	else:
		get_tree().reload_current_scene()


func _controller_changed(_device: int, connected: bool) -> void:
	if Controls.controller and not connected:
		_pause(true)


func _sync_scope() -> void:
	if pistol.slot != Pistol.RIFLE or pistol.dip > 0.0 or drowsiness >= 100 or (objective and objective.complete):
		_sticks.zoomed = false
	if overlay.zoomed != _sticks.zoomed:
		eyes.fov = Controls.scope_fov(_sticks.zoomed, _normal_fov)
		view.visible = not _sticks.zoomed
		overlay.zoomed = _sticks.zoomed


func _look(turn: Vector2) -> void:
	turn *= _sticks.turn_scale()
	player.rotation.y = wrapf(player.rotation.y - turn.x, -PI, PI)
	eyes.rotation.x = clampf(eyes.rotation.x - turn.y, -PITCH_LIMIT, PITCH_LIMIT)


func _cycle_weapon(direction: int) -> void:
	for step in range(1, SELECT.size()):
		var slot := wrapi(pistol.slot + step * direction, 1, SELECT.size() + 1)
		if pistol.owns(slot):
			_pending = SELECT.find_key(slot)
			_sequence += 1
			return


func _input(event: InputEvent) -> void:
	if event.is_echo():
		return
	if event is InputEventJoypadMotion:
		if not Controls.controller or not _sticks.motion(event):
			return
	var key := Controls.menu_key(event)
	if key == KEY_M and (paused or drowsiness >= 100 or (objective and objective.complete)) \
			and menu_requested.has_connections():
		get_viewport().set_input_as_handled()
		menu_requested.emit()
		return
	if objective and objective.complete:
		if event.is_action_pressed(&"retry"):
			_retry()
		elif key == KEY_Q:
			get_tree().quit()
		return
	if event.is_action_pressed(&"pause"):
		_pause(not paused)
		return
	if paused:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_pause(false)
		elif key == KEY_Q:
			get_tree().quit()
		return
	if event.is_action_pressed(&"retry") and play_encounter and (drowsiness >= 100 or objective.results().kills > 0):
		_retry()
		return
	if drowsiness >= 100:
		return
	if _sticks.scope_input(event, pistol.slot == Pistol.RIFLE and pistol.dip == 0.0):
		_sync_scope()
		return
	if event is InputEventMouseMotion:
		_look(event.screen_relative * SENSITIVITY)
		return
	# Release cancels repetition, but a tap between ticks still has its first shot.
	if event.is_action_released(&"fire"):
		_held.erase(&"fire")
		return
	# Keep the aim at press time. Resolve the request once on the next physics tick.
	if _pending.is_empty():
		if event.is_action_pressed(&"previous_weapon") or event.is_action_pressed(&"next_weapon"):
			_cycle_weapon(-1 if event.is_action_pressed(&"previous_weapon") else 1)
			return
		for action in _weapon_actions:
			if event.is_action_pressed(action):
				if action == &"fire" and pistol.slot == Pistol.ROTARY and pistol.dip == 0.0:
					_held[&"fire"] = true
				_pending = action
				_aim = eyes.global_basis
				_sequence += 1
				return
	if event.is_action_pressed(&"jump"):
		_jump = true
	for action in HELD_ACTIONS:
		if event.is_action_pressed(action):
			_held[action] = true
		elif event.is_action_released(action):
			_held.erase(action)


func _physics_process(delta: float) -> void:
	if paused or drowsiness >= 100 or (objective and objective.complete):
		return
	var previous := player.global_position
	var axis := Vector2(
			int(_held.has(&"move_right")) - int(_held.has(&"move_left")),
			int(_held.has(&"move_back")) - int(_held.has(&"move_forward")))
	if Controls.controller:
		axis += _sticks.movement()
		_look(_sticks.look(delta))
	if _jump or not axis.is_zero_approx():
		overlay.hints = false
	var drop := player.simulate(axis, _held.has(&"run"), _jump, delta, 1.0 - 0.6 * _fatigue,
			_held.has(&"crawl"), _held.has(&"jump"))
	_jump = false
	if play_encounter and drop > 0.0:
		_land(drop)
		if drowsiness >= 100:
			# A fatal landing takes precedence over a drink or exit on this tick.
			_held.clear()
			_pending = &""
			return
	_steps.travel(player, player.global_position - previous, player.is_on_floor(),
			player.swimming, player.crawling, delta)
	pistol.eye_offset = eyes.position
	_underwater.visible = player.underwater
	overlay.show_air(player.air / Motor.AIR_SECONDS, player.underwater, player.swimming)
	if pistol.swim_refill(delta, player.swimming) > 0:
		view.set_fill(float(pistol.water) / pistol.capacity)
		overlay.set_water(pistol.water, pistol.pack)
	if player.underwater and player.air <= 0.0:
		drowsiness += 25.0 * delta

	pistol.advance(delta)
	for target in targets.get_children():
		target.advance(delta)
	if play_encounter:
		_collect(delta)
	if not _pending.is_empty():
		_act(_pending)
		_pending = &""
	elif _held.has(&"fire") and pistol.ready_to_fire():
		# A fresh numbered request per jet. A switch on this tick takes priority.
		_aim = eyes.global_basis
		_sequence += 1
		_act(&"fire")
	for i in range(_breaking.size() - 1, -1, -1):
		if _breaking[i].advance(delta):
			_breaking.remove_at(i)
	if play_encounter:
		for pickup in _weapon_pickups:
			_collect_weapon(delta, pickup)
		for projectile: Projectile in projectiles.get_children():
			if projectile.advance(delta):
				_splash(projectile)
		for guard in guards:
			guard.advance(delta, player)
			var damage := guard.sand.advance(delta, player)
			if damage > 0:
				_sand_hit(damage)
		overlay.encounter(shield, ceili(double_left))
		overlay.show_weapon(pistol, pistol.strength() * _soak_multiplier())
		if drowsiness < 100:
			_advance_vision(delta)
			_advance_goal(delta, previous)
		else:
			_held.clear()
	pistol.update_dip(delta, eyes.global_basis)
	if pistol.dip > 0.0:
		_held.erase(&"fire")
	_sync_scope()
	view.rifle_reload(pistol.rifle_reload())
	overlay.rifle_time = pistol.rifle_reload()
	view.advance(delta, pistol.dip, pistol.tip_local)
	if spray.visible:
		spray.advance(delta, view.nozzle(0), eyes.global_transform, pistol.slot)
	if second_spray.visible:
		second_spray.advance(delta, view.nozzle(1), eyes.global_transform, pistol.slot)
	_show_water(delta)


func _land(drop: float) -> void:
	# Ignore millimetre contact differences at a ledge. Shells block sand only.
	var excess := snappedf(drop, 0.01) - SAFE_DROP
	if excess <= 0.0:
		return
	var cost := maxi(1, roundi(excess * DROWSINESS_PER_METRE))
	drowsiness += cost
	view.land(cost)


func _sand_hit(damage: int) -> void:
	if shield > 0:
		shield -= 1
		overlay.feedback("Shell blocked the sand!")
		return
	# Keep fractional gains. Report the change shown on the HUD.
	var before := floori(drowsiness)
	drowsiness += damage * (hero.sand_gain if hero else 1.0)
	overlay.feedback("Sand hit!   +%d%% drowsiness" % (floori(drowsiness) - before))


func _advance_goal(delta: float, previous: Vector3) -> void:
	var message := objective.advance(delta, previous, player.global_position, gate, player.half_height())
	if not message.is_empty():
		overlay.feedback(message)
	overlay.show_goal(objective.exit_ready, objective.has_first, objective.lever_hint())
	var control := objective.focus(eyes.global_position, -eyes.global_basis.z)
	overlay.lever_prompt = Controls.binding(&"use") + ("   Push button" if control.button else "   Pull lever") if control else ""
	if objective.has_key and objective.exit_guard:
		var guardian := objective.exit_guard
		overlay.show_guardian(guardian.species, guardian.strength_remaining())
	if objective.complete:
		_vision.hide()
		_held.clear()
		player.velocity = Vector3.ZERO
		view.hide()
		spray.hide()
		second_spray.hide()
		for projectile in projectiles.get_children():
			projectile.queue_free()
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		overlay.finish(objective.results(), objective.totals())
		level_finished.emit()


func _show_water(delta: float) -> void:
	# Proximity is only a hint. The pistol chooses the source by contact.
	var nearby := pistol.source
	var distance := 1.65
	var tip := eyes.to_global(pistol.tip_local)
	for vat in _vats:
		vat.show_contact(pistol.submerged and vat == pistol.source, tip)
		var gap := player.global_position.distance_to(vat.global_position)
		if overlay.visual_refill:
			vat.show_splashes(delta, pistol.water < pistol.capacity and gap > 1.65 and gap < 14)
		if pistol.source == null and gap < distance:
			nearby = vat
			distance = gap
	overlay.advance(delta, nearby != null, pistol.submerged, nearby.remaining if nearby else -1)


func _collect(delta: float) -> void:
	double_left = maxf(0, double_left - delta)
	for item in supplies.get_children():
		if not item.in_reach(delta, player.global_position):
			continue
		if item.is_pack:
			if not pistol.collect_pack():
				continue
			overlay.set_water(pistol.water, pistol.pack)
			overlay.feedback("Waterpack   +%d" % pistol.pack)
		elif item.relief > 0:
			if drowsiness == 0:
				continue
			var relief := minf(drowsiness, item.relief)
			drowsiness -= relief
			overlay.feedback("Drowsiness   −%d%%" % int(relief))
		elif item.tier == 0:
			double_left = DOUBLE_SECONDS
			overlay.feedback("Double damage!")
		elif item.tier > shield:
			shield = item.tier
			overlay.feedback(["Turquoise shell", "Coral shell", "Gold shell"][shield - 1])
		else:
			continue
		item.hide()


func _collect_weapon(delta: float, pickup: Node3D) -> void:
	var slot: int = pickup.slot
	if pistol.owns(slot):
		return
	pickup.advance(delta, player.global_position)
	var center := player.global_position + Vector3.UP * player.half_height()
	if center.distance_to(pickup.global_position) <= 0.84:
		pistol.collect_weapon(slot)
		pickup.hide()
		_held.erase(&"fire")
		view.equip(pistol.slot)
		if slot in [Pistol.ROCKET, Pistol.LAUNCHER]:
			var name_text := "Rocket" if slot == Pistol.ROCKET else "Bomb"
			overlay.feedback("%s jump    ·    Aim down and press %s + %s" % [
					name_text, Controls.keycap(&"jump"), Controls.keycap(&"fire")])
		elif slot == Pistol.RIFLE:
			overlay.feedback("Water rifle    ·    %s   4× scope" % Controls.keycap(&"zoom"))
		elif slot == Pistol.ROTARY:
			overlay.feedback("Rotary gun!    ·    Hold fire and sweep")
		elif slot == Pistol.TWIN:
			overlay.feedback("Double barrel!    ·    Land both streams up close")
		else:
			overlay.feedback("Pressure blaster found!")


func _soak_multiplier() -> int:
	return 2 if double_left > 0.0 else 1


func _act(action: StringName) -> void:
	overlay.hints = false
	if SELECT.has(action):
		if not play_encounter:
			return
		var requested: int = SELECT[action]
		if pistol.select_weapon(ROUND_ID, LIFE_ID, _sequence, requested):
			_held.erase(&"fire")
			view.equip(pistol.slot)
		elif not pistol.owns(requested):
			var weapons := {Pistol.BLASTER: "pressure blaster", Pistol.TWIN: "double barrel",
					Pistol.LAUNCHER: "water-bomb launcher", Pistol.ROTARY: "rotary water gun",
					Pistol.ROCKET: "water-rocket launcher", Pistol.RIFLE: "water rifle"}
			overlay.feedback("Find the " + weapons[requested])
		return
	if action == &"use":
		if objective:
			var control := objective.focus(eyes.global_position, -_aim.z)
			if control:
				overlay.feedback(objective.operate(control))
				return
		if player.swimming:
			return
		var amount := pistol.refill(ROUND_ID, LIFE_ID, _sequence, _aim)
		if amount > 0:
			WaterAudio.refill(self)
			var left := pistol.source.remaining
			var note := "Water   +%d" % amount
			if left >= 0:
				note += "    ·    Vat empty" if left == 0 else "    ·    %d left" % left
			overlay.refill_feedback(note)
		elif pistol.water == pistol.capacity:
			overlay.refill_feedback("Tank full")
		else:
			overlay.refill_hint()
	else:
		var shot := pistol.fire(ROUND_ID, LIFE_ID, _sequence, _aim)
		if pistol.available() == 0:
			_held.erase(&"fire")
		if shot.status == "rejected":
			return
		if shot.status == "empty":
			overlay.refill_feedback("Tank empty" if pistol.available() == 0 else
					"Low water    ·    Switch to the pistol")
			return
		if watch and pistol.slot != Pistol.STARTER:
			watch.noise.emit(player.global_position, 18.0)
		view.kick()
		WaterAudio.fire(self, pistol.slot)
		if shot.status == "projectile":
			var projectile := Projectile.new()
			projectiles.add_child(projectile)
			projectile.launch(shot, _soak_multiplier(), player.get_rid())
		else:
			_fire_streams(shot)
	view.set_fill(float(pistol.water) / pistol.capacity)
	overlay.set_water(pistol.water, pistol.pack)


func _splash(projectile: Projectile) -> void:
	if watch:
		watch.noise.emit(projectile.point, 24.0)
	var report := Overlay.GuardHits.new()
	var disc_power := 0
	for guard in guards:
		if not guard.splashable():
			continue
		var power := projectile.power_at(guard, guard.splash_center())
		if power > 0:
			guard.hunt.attacked(projectile.point)
			var blocked := guard.blocks_splash(projectile.point, projectile.direct_shape(guard))
			if blocked:
				guard.deflect()
			else:
				guard.soak(power)
			report.add(guard.species, guard.sleeping, blocked or guard.armoured)
	for target in targets.get_children():
		var power := projectile.power_at(target, target.to_global(target.CENTRE))
		if power > 0:
			target.splash(power)
			disc_power = maxi(disc_power, power)
	var lifted := projectile.can_lift(player.global_position) and player.boost_jump(
			projectile.point, projectile.rocket)
	# Read all sightlines while even the crates about to burst still provide cover.
	var wet := {}
	for crate in _crates:
		if not crate.broken:
			var power := projectile.power_at(crate, crate.splash_center())
			if power > 0:
				wet[crate] = power
	var crate_note := ""
	for crate: Crate in wet:
		var note := _wet_crate(crate, wet[crate])
		if crate_note.is_empty() or crate.broken:
			crate_note = note
	if not report.is_empty() or disc_power > 0:
		overlay.splash_feedback(report, disc_power)
	elif lifted:
		overlay.feedback("Rocket jump!" if projectile.rocket else "Bomb jump!")
	else:
		overlay.feedback(crate_note if not crate_note.is_empty() else "Miss")


func _wet_crate(crate: Crate, power: int) -> String:
	if crate.soak(power):
		_breaking.append(crate)
		if supplies:
			for item in supplies.get_children():
				if item.inside_crate == crate.name:
					item.reveal(crate.global_position)
					return "Crate broken!    ·    Supply found"
		return "Crate broken!"
	return "Crate    ·    Soak %d / %d" % [crate.soak_points, Crate.SOAK_REQUIRED]


func _fire_streams(shot: Dictionary) -> void:
	var hits := {}
	var balls := {}
	var bases := {}
	var heads := 0
	var belly := false
	var bodies := 0
	for i in shot.streams.size():
		var stream: Dictionary = shot.streams[i]
		if watch:
			watch.jet(eyes.global_position, stream.point)
		var effect := spray if i == 0 else second_spray
		effect.show_shot(view.nozzle(i), stream.point, stream.normal, shot.strength,
				Transform3D(_aim, eyes.global_position), pistol.slot)
		var hit: Node = stream.collider
		var strength: int = shot.strength
		if hit is Guard.Zones:
			var zone: Guard.Zones.Zone = hit.zone(stream.shape)
			# Keep a blocked path in the batch for feedback. A second barrel
			# reaching the same guard's open side still contributes its own power.
			if zone == Guard.Zones.Zone.SHELL:
				strength = 0
			elif zone != Guard.Zones.Zone.BODY:
				strength *= Guard.Zones.WEAK_MULTIPLIER
			if zone == Guard.Zones.Zone.BASE:
				bases[hit.get_parent()] = true
			elif zone == Guard.Zones.Zone.BELLY:
				belly = true
			elif zone == Guard.Zones.Zone.HEAD:
				heads += 1
			elif strength > 0 and not hit.get_parent().armoured:
				bodies += 1
			hit = hit.get_parent()
		elif hit is Area3D and hit.get_parent() is Sandball:
			balls[hit.get_parent()] = true
			continue
		elif hit == null or (not hit is Crate and not hit.is_in_group(&"practice_target")):
			continue
		hits[hit] = hits.get(hit, 0) + strength
	# Resolve both paths before disabling any target's collision.
	var stopped := false
	for ball: Sandball in balls:
		if ball.intercept(eyes.global_position):
			stopped = true
	var report := Overlay.GuardHits.new()
	var interrupted := false
	var feedback := "Miss"
	for hit in hits:
		var power: int = hits[hit] * _soak_multiplier()
		if hit is Guard:
			hit.hunt.attacked(player.global_position)
			if power == 0:
				hit.deflect()
			elif hit.soak(power, bases.has(hit)):
				interrupted = true
			report.add(hit.species, hit.sleeping, power == 0 or hit.armoured)
		elif hit is Crate:
			feedback = _wet_crate(hit, power)
		else:
			hit.splash(power)
			feedback = "Hit!   Soak %d" % power if power > 1 else "Hit!"
	if stopped:
		overlay.interception(report)
	elif not report.is_empty():
		overlay.soak_feedback(heads, bodies, report, Guard.Zones.WEAK_MULTIPLIER,
				not bases.is_empty(), interrupted, belly)
	else:
		overlay.feedback(feedback)
