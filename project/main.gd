extends Node3D
## Single local practice session. Only the local view owns mouse capture.
const Motor := preload("res://player/motor.gd")
const Overlay := preload("res://player/overlay.gd")
const SENSITIVITY := 0.002
const PITCH_LIMIT := deg_to_rad(85.0)
const HELD_ACTIONS := [&"move_forward", &"move_back", &"move_left", &"move_right", &"run"]

@onready var player: Motor = $Player
@onready var eyes: Camera3D = $Player/Eyes
@onready var overlay: Overlay = $Canvas/Overlay
var paused := false
var _held := {}
var _jump := false


func _ready() -> void:
	get_window().focus_exited.connect(_pause.bind(true))
	_pause(false)


func _exit_tree() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _pause(value: bool) -> void:
	paused = value
	_held.clear()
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
		player.rotate_y(-event.screen_relative.x * SENSITIVITY)
		eyes.rotation.x = clampf(eyes.rotation.x - event.screen_relative.y * SENSITIVITY,
				-PITCH_LIMIT, PITCH_LIMIT)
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
