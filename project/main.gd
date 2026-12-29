extends Node3D
## Single local practice session. Only the local view owns mouse capture.
const Motor := preload("res://player/motor.gd")
const Overlay := preload("res://player/overlay.gd")
const Pistol := preload("res://player/water_pistol.gd")
const Barrel := preload("res://levels/refill.gd")
const ROUND_ID := 1
const LIFE_ID := 1
const SENSITIVITY := 0.002
const PITCH_LIMIT := deg_to_rad(85.0)
const HELD_ACTIONS := [&"move_forward", &"move_back", &"move_left", &"move_right", &"run"]

@onready var player: Motor = $Player
@onready var eyes: Camera3D = $Player/Eyes
@onready var overlay: Overlay = $Canvas/Overlay
@onready var pistol := Pistol.new(player, ROUND_ID, LIFE_ID)
@onready var view: Node3D = $Player/Eyes/PistolView
@onready var station: Barrel = $Practice/Refill
@onready var targets: Node3D = $Practice/Targets
@onready var spray: Node3D = $Spray
var _pending: StringName
var _aim := Basis.IDENTITY
var _sequence := 0
# Practice starts awake. Only the game session can change drowsiness.
var drowsiness := 0.0:
	set(value):
		drowsiness = clampf(value, 0.0, 100.0)
		if is_node_ready():
			overlay.set_drowsiness(drowsiness)
var paused := false
var _held := {}
var _jump := false


func _ready() -> void:
	get_window().focus_exited.connect(_pause.bind(true))
	overlay.set_water(pistol.water)
	overlay.set_drowsiness(drowsiness)
	_pause(false)


func _exit_tree() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _pause(value: bool) -> void:
	paused = value
	_held.clear()
	_pending = &""
	_jump = false
	# Do not carry a grounded run across a focus change and slide off a ledge.
	if value and player.is_on_floor():
		player.velocity = Vector3.ZERO
	overlay.paused = paused
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if paused else Input.MOUSE_MODE_CAPTURED


func _input(event: InputEvent) -> void:
	if event.is_echo():
		return
	if event.is_action_pressed(&"pause"):
		_pause(not paused)
		return
	if paused:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_pause(false)
		elif event is InputEventKey and event.pressed and event.keycode == KEY_Q:
			get_tree().quit()
		return
	if event is InputEventMouseMotion:
		player.rotation.y = wrapf(player.rotation.y - event.screen_relative.x * SENSITIVITY, -PI, PI)
		eyes.rotation.x = clampf(eyes.rotation.x - event.screen_relative.y * SENSITIVITY,
				-PITCH_LIMIT, PITCH_LIMIT)
		return
	# Keep the aim at press time. Resolve the request once on the next physics tick.
	if _pending.is_empty():
		for action in [&"fire", &"use"]:
			if event.is_action_pressed(action):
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
	if paused:
		return
	var axis := Vector2(
			int(_held.has(&"move_right")) - int(_held.has(&"move_left")),
			int(_held.has(&"move_back")) - int(_held.has(&"move_forward")))
	if _jump or not axis.is_zero_approx():
		overlay.hints = false
	player.simulate(axis, _held.has(&"run"), _jump, delta)
	_jump = false

	pistol.advance(delta)
	spray.advance(delta)
	for target in targets.get_children():
		target.advance(delta)
	if not _pending.is_empty():
		_act(_pending)
		_pending = &""
	pistol.update_dip(delta, station, eyes.global_basis)
	view.advance(delta, pistol.dip, pistol.tip_local)
	station.show_contact(pistol.submerged, eyes.to_global(pistol.tip_local))
	var nearby := player.global_position.distance_to(station.global_position) < 1.65
	overlay.advance(delta, nearby, pistol.submerged)


func _act(action: StringName) -> void:
	overlay.hints = false
	if action == &"use":
		if pistol.refill(ROUND_ID, LIFE_ID, _sequence, station, _aim):
			overlay.feedback("Refilled")
		elif pistol.water == Pistol.CAPACITY:
			overlay.feedback("Tank full")
		else:
			overlay.feedback("Dip the nozzle in the barrel first")
	else:
		var shot := pistol.fire(ROUND_ID, LIFE_ID, _sequence, _aim)
		if shot.status == "rejected":
			return
		if shot.status == "empty":
			overlay.feedback("Tank empty")
			return
		view.kick()
		spray.show_shot(eyes.global_position + _aim * (view.scale * Pistol.MUZZLE),
				shot.point, shot.normal)
		var hit: Node = shot.collider
		if hit != null and hit.is_in_group(&"practice_target"):
			hit.splash()
			overlay.feedback("Hit!")
		else:
			overlay.feedback("Miss")
	view.set_fill(float(pistol.water) / Pistol.CAPACITY)
	overlay.set_water(pistol.water)
