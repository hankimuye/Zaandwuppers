extends "guard_trial.gd"
## Inject real Godot events into a live session. Never write the player's files.
const Controls := preload("res://player/controls.gd")
const Trial := preload("res://main.tscn")
var returned := false


func _key(code: Key, down := true) -> InputEventKey:
	var key := InputEventKey.new()
	key.physical_keycode = code
	key.pressed = down
	return key


func _pad(code: JoyButton, down := true) -> InputEventJoypadButton:
	var button := InputEventJoypadButton.new()
	button.button_index = code
	button.pressed = down
	button.device = 2
	return button


func _axis(code: JoyAxis, value: float) -> void:
	var motion := InputEventJoypadMotion.new()
	motion.device = 2
	motion.axis = code
	motion.axis_value = value
	root.push_input(motion)


func _tap(button: JoyButton) -> void:
	root.push_input(_pad(button))
	root.push_input(_pad(button, false))


func _run() -> void:
	var original := Controls.settings_path
	Controls.settings_path = "user://test-controls-%s.cfg" % Time.get_ticks_usec()
	if FileAccess.file_exists(Controls.settings_path):
		quit(1)
		return
	Controls.load_settings()
	_check(not Controls.controller and Controls.actions().size() == 17, "keyboard defaults")
	_check(not Controls.bind(&"jump", _key(KEY_W)).is_empty(), "prevent duplicate binding")
	_check(not Controls.bind(&"jump", _key(KEY_ESCAPE)).is_empty(), "protect escape")
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_RIGHT
	click.pressed = true
	_check(Controls.bind(&"fire", click).is_empty() and Controls.bind(&"jump", _key(KEY_F)).is_empty(),
			"rebind mouse and keyboard")
	Controls.load_settings()
	_check(_key(KEY_F).is_action_pressed(&"jump") and not _key(KEY_SPACE).is_action_pressed(&"jump")
			and click.is_action_pressed(&"fire"), "only replacement bindings restored")
	await _load_trial(Trial, 1)
	game.menu_requested.connect(func(): returned = true)
	await _step(3)
	_axis(JOY_AXIS_LEFT_Y, -1.0)
	_axis(JOY_AXIS_TRIGGER_RIGHT, 1.0)
	await _step()
	_check(game.pistol.water == 12 and game.player.velocity.is_zero_approx(), "controller off")
	root.push_input(click)
	root.push_input(_key(KEY_F))
	await _step(3)
	_check(game.pistol.water == 11 and game.player.velocity.y > 0, "play with rebound controls")
	root.push_input(_key(KEY_F, false))
	_check(Controls.set_controller(true).is_empty() and Controls.actions().size() == 9,
			"select controller")
	_check(Controls.bind(&"crawl", _pad(JOY_BUTTON_RIGHT_STICK)).is_empty(), "rebind pad")
	_check(not Controls.bind(&"use", _pad(JOY_BUTTON_BACK)).is_empty(), "protect View")
	Controls.load_settings()
	_check(Controls.controller and _pad(JOY_BUTTON_RIGHT_STICK).is_action_pressed(&"crawl")
			and not _pad(JOY_BUTTON_B).is_action_pressed(&"crawl")
			and _key(KEY_F).is_action_pressed(&"jump"), "both layouts survive reload")
	await _step(42)
	_axis(JOY_AXIS_LEFT_Y, -0.14)
	_axis(JOY_AXIS_RIGHT_X, 0.07)
	var start: Vector3 = game.player.position
	var yaw: float = game.player.rotation.y
	await _step(5)
	_check(game.player.position.distance_to(start) < 0.01 and game.player.rotation.y == yaw, "stick drift rejected")
	_axis(JOY_AXIS_LEFT_Y, -1.0)
	_axis(JOY_AXIS_RIGHT_X, 0.8)
	_axis(JOY_AXIS_TRIGGER_LEFT, 0.9)
	await _step(18)
	_check(game.player.position.z < start.z - 0.8 and game.player.velocity.length() > 5
			and game.player.rotation.y < yaw, "run, turn and walk")
	_axis(JOY_AXIS_LEFT_Y, 0)
	_axis(JOY_AXIS_RIGHT_X, 0)
	_axis(JOY_AXIS_TRIGGER_LEFT, 0)
	_axis(JOY_AXIS_TRIGGER_RIGHT, 0.8)
	await _step(15)
	_axis(JOY_AXIS_TRIGGER_RIGHT, 0.9)
	await _step()
	_check(game.pistol.water == 10 and not game._held.has(&"run"), "trigger squeeze counts once")
	_axis(JOY_AXIS_TRIGGER_RIGHT, 0.0)
	_axis(JOY_AXIS_TRIGGER_RIGHT, 1.0)
	await _step()
	_check(game.pistol.water == 9, "trigger release allows fresh shot")
	game.pistol.collect_weapon(5)
	_tap(JOY_BUTTON_RIGHT_SHOULDER)
	await _step()
	_check(game.pistol.slot == 1, "next weapon wraps to starter")
	_tap(JOY_BUTTON_LEFT_SHOULDER)
	await _step()
	_check(game.pistol.slot == 5, "previous weapon skips unowned slots")
	_axis(JOY_AXIS_TRIGGER_RIGHT, 0.0)
	_axis(JOY_AXIS_TRIGGER_RIGHT, 1.0)
	await _step(26)
	var left: int = game.pistol.water
	_axis(JOY_AXIS_TRIGGER_RIGHT, 0.0)
	await _step(14)
	_check(left < 8 and left == game.pistol.water, "rotary release stops automatic fire")
	root.push_input(_pad(JOY_BUTTON_RIGHT_STICK))
	await _step(3)
	_check(game.player.crawling, "rebound crawl")
	root.push_input(_pad(JOY_BUTTON_RIGHT_STICK, false))
	_tap(JOY_BUTTON_START)
	_check(game.paused, "pause")
	_tap(JOY_BUTTON_BACK)
	_check(returned, "request main menu")
	_tap(JOY_BUTTON_START)
	_check(not game.paused and game._sticks.movement().is_zero_approx(), "resume at rest")
	_check(Controls.menu_key(_pad(JOY_BUTTON_A)) == KEY_ENTER and Controls.menu_key(_pad(JOY_BUTTON_B)) == KEY_H,
			"scorecard continue and return")
	Controls.reset()
	_check(_pad(JOY_BUTTON_B).is_action_pressed(&"crawl") and click.is_action_pressed(&"fire"),
			"pad reset keeps mouse")
	Controls.set_controller(false)
	Controls.reset()
	_check(_key(KEY_SPACE).is_action_pressed(&"jump") and not click.is_action_pressed(&"fire")
			and not _pad(JOY_BUTTON_A).is_action_pressed(&"jump"), "default bindings restored")
	DirAccess.remove_absolute(Controls.settings_path)
	Controls.settings_path = original
	Controls.load_settings()
	game.free()
	print("Player controls ", checks, " checks, ", failures, " failures")
	quit(1 if failures else 0)
