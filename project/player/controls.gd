extends RefCounted
## Preferences belong to this installation. The sticks and trigger edges belong
## to one player session. Keyboard and mouse stay available with a pad enabled.
const NAMES := {
	&"move_forward": "Move forward", &"move_back": "Move back",
	&"move_left": "Strafe left", &"move_right": "Strafe right",
	&"run": "Run", &"jump": "Jump / Surface", &"crawl": "Crawl / Dive",
	&"use": "Use / Refill", &"fire": "Fire",
	&"weapon_1": "Water pistol", &"weapon_2": "Pressure blaster",
	&"weapon_3": "Double barrel", &"weapon_4": "Water bombs",
	&"weapon_5": "Rotary gun", &"weapon_6": "Water rockets",
	&"weapon_7": "Water rifle", &"zoom": "Hold scope",
	&"retry": "Retry", &"pause": "Pause",
}
# Negative values encode a trigger axis or a mouse button.
const PAD := {
	&"run": -JOY_AXIS_TRIGGER_LEFT, &"jump": JOY_BUTTON_A, &"crawl": JOY_BUTTON_B,
	&"use": JOY_BUTTON_X, &"fire": -JOY_AXIS_TRIGGER_RIGHT,
	&"previous_weapon": JOY_BUTTON_LEFT_SHOULDER, &"next_weapon": JOY_BUTTON_RIGHT_SHOULDER,
	&"zoom": JOY_BUTTON_RIGHT_STICK, &"retry": JOY_BUTTON_Y, &"pause": JOY_BUTTON_START,
}
const BUTTONS := ["A", "B", "X", "Y", "View", "Guide", "Start", "LS", "RS", "LB", "RB",
		"D-pad Up", "D-pad Down", "D-pad Left", "D-pad Right"]
const MOUSE := {1: "Left click", 2: "Right click", 3: "Middle click", 8: "Mouse 4", 9: "Mouse 5"}
const SCOPE_POWER := 4.0
const BASE_FOV := 70.0
static var settings_path := "user://controls.cfg"
static var controller := false
static var _keys := {}
static var _pad := {}
var zoomed := false
var _move := Vector2.ZERO
var _aim := Vector2.ZERO
var _triggers := {}


static func actions() -> Array[StringName]:
	var result: Array[StringName] = []
	result.assign(PAD.keys() if controller else NAMES.keys())
	return result


static func label(action: StringName) -> String:
	if action == &"zoom" and controller:
		return "Toggle scope"
	if action == &"previous_weapon":
		return "Previous weapon"
	if action == &"next_weapon":
		return "Next weapon"
	return NAMES[action]


static func binding(action: StringName) -> String:
	ensure_loaded()
	var pad := controller and PAD.has(action)
	var code: int = _pad[action] if pad else _keys[action]
	if pad:
		return BUTTONS[code] if code >= 0 else ("LT" if code == -JOY_AXIS_TRIGGER_LEFT else "RT")
	if code < 0:
		return MOUSE[-code]
	var key := code as Key
	if DisplayServer.get_name() != "headless":
		key = DisplayServer.keyboard_get_keycode_from_physical(key)
	return OS.get_keycode_string(key)


static func keycap(action: StringName) -> String:
	var title := binding(action)
	var short := {"Left click": "LMB", "Right click": "RMB", "Middle click": "MMB",
			"Mouse 4": "M4", "Mouse 5": "M5", "Escape": "Esc", "D-pad Up": "D↑",
			"D-pad Down": "D↓", "D-pad Left": "D←", "D-pad Right": "D→"}
	return short.get(title, title)


static func ensure_loaded() -> void:
	if _keys.is_empty():
		load_settings()


static func menu_key(event: InputEvent) -> Key:
	if not event.is_pressed() or event.is_echo():
		return KEY_NONE
	if event is InputEventKey:
		return event.keycode if event.keycode else event.physical_keycode
	if controller and event is InputEventJoypadButton:
		return {JOY_BUTTON_A: KEY_ENTER, JOY_BUTTON_B: KEY_H, JOY_BUTTON_X: KEY_T,
				JOY_BUTTON_BACK: KEY_M}.get(event.button_index, KEY_NONE)
	return KEY_NONE


static func _code(event: InputEvent, pad: bool) -> int:
	if pad:
		if event is InputEventJoypadButton:
			return event.button_index
		if event is InputEventJoypadMotion and event.axis_value >= 0.6:
			return -event.axis
	else:
		if event is InputEventKey:
			return event.physical_keycode if event.physical_keycode else event.keycode
		if event is InputEventMouseButton:
			return -event.button_index
	return -100


static func _event(code: int, pad: bool) -> InputEvent:
	if pad:
		if code < 0:
			var trigger := InputEventJoypadMotion.new()
			trigger.axis = -code as JoyAxis
			trigger.axis_value = 1.0
			trigger.device = -1
			return trigger
		var button := InputEventJoypadButton.new()
		button.button_index = code as JoyButton
		button.device = -1
		return button
	if code < 0:
		var mouse := InputEventMouseButton.new()
		mouse.button_index = -code as MouseButton
		return mouse
	var key := InputEventKey.new()
	key.physical_keycode = code as Key
	return key


static func _valid(action: StringName, code: int, pad: bool) -> bool:
	if pad:
		if code < 0:
			return code in [-JOY_AXIS_TRIGGER_LEFT, -JOY_AXIS_TRIGGER_RIGHT]
		if code >= BUTTONS.size() or code in [JOY_BUTTON_BACK, JOY_BUTTON_GUIDE]:
			return false
		if action == &"retry" and code in [JOY_BUTTON_A, JOY_BUTTON_B, JOY_BUTTON_X]:
			return false
		return action != &"pause" or code != JOY_BUTTON_B
	if code < 0:
		return MOUSE.has(-code)
	if code == KEY_ESCAPE:
		return action == &"pause"
	if action in [&"retry", &"pause"] and code in [KEY_Q, KEY_H, KEY_M]:
		return false
	if action == &"retry" and code in [KEY_T, KEY_ENTER, KEY_KP_ENTER, KEY_P]:
		return false
	return code > 0 and code < KEY_UNKNOWN and not OS.get_keycode_string(code as Key).is_empty()


static func _defaults() -> Dictionary:
	var keys := {}
	for action: StringName in NAMES:
		var setting: Dictionary = ProjectSettings.get_setting("input/" + action)
		keys[action] = _code(setting.events[0], false)
	return keys


static func _apply() -> void:
	for action: StringName in NAMES.keys() + [&"previous_weapon", &"next_weapon"]:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		InputMap.action_erase_events(action)
		if _keys.has(action):
			InputMap.action_add_event(action, _event(_keys[action], false))
		if controller and _pad.has(action):
			InputMap.action_add_event(action, _event(_pad[action], true))


static func _read(config: ConfigFile, defaults: Dictionary, pad: bool) -> Dictionary:
	var section := "pad" if pad else "keyboard"
	var loaded := {}
	for action: StringName in defaults:
		if not config.has_section_key(section, action):
			continue
		var code = config.get_value(section, action)
		if not code is int or not _valid(action, code, pad) or loaded.values().has(code):
			return defaults
		loaded[action] = code
	# Keep previous bindings, even if an older profile already uses the new
	# defaults for the scope or slot 7. Assign only vacant inputs to new actions.
	for action: StringName in defaults:
		if loaded.has(action):
			continue
		var choices := [defaults[action]] + defaults.values()
		for code: int in choices:
			if not loaded.values().has(code) and _valid(action, code, pad):
				loaded[action] = code
				break
		if not loaded.has(action):
			return defaults
	return loaded


static func load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(settings_path) != OK:
		config.clear()
	controller = config.get_value("device", "controller", false) == true
	_keys = _read(config, _defaults(), false)
	_pad = _read(config, PAD.duplicate(), true)
	_apply()


static func _save() -> String:
	var config := ConfigFile.new()
	config.set_value("device", "controller", controller)
	for action in _keys:
		config.set_value("keyboard", action, _keys[action])
	for action in _pad:
		config.set_value("pad", action, _pad[action])
	if config.save(settings_path) != OK:
		load_settings()
		return "Could not save your control settings."
	_apply()
	return ""


static func set_controller(enabled: bool) -> String:
	ensure_loaded()
	controller = enabled
	return _save()


static func bind(action: StringName, event: InputEvent) -> String:
	ensure_loaded()
	var code := _code(event, controller)
	var table := _pad if controller else _keys
	if not table.has(action) or not _valid(action, code, controller):
		return "Choose another button or trigger." if controller else "Choose another key or mouse button."
	for other in table:
		if other != action and table[other] == code:
			return "Already assigned to " + label(other) + "."
	table[action] = code
	return _save()


static func reset() -> String:
	ensure_loaded()
	if controller:
		_pad = PAD.duplicate()
	else:
		_keys = _defaults()
	return _save()


func clear() -> void:
	zoomed = false
	_move = Vector2.ZERO
	_aim = Vector2.ZERO
	_triggers.clear()


# Unlike button presses, an analogue trigger emits many values while held.
# Forward a single press and a single release, with a gap to avoid chatter.
func motion(event: InputEventJoypadMotion) -> bool:
	var value := event.axis_value
	match event.axis:
		JOY_AXIS_LEFT_X: _move.x = value
		JOY_AXIS_LEFT_Y: _move.y = value
		JOY_AXIS_RIGHT_X: _aim.x = value
		JOY_AXIS_RIGHT_Y: _aim.y = value
		JOY_AXIS_TRIGGER_LEFT, JOY_AXIS_TRIGGER_RIGHT:
			if value >= 0.6 and not _triggers.has(event.axis):
				_triggers[event.axis] = true
				return true
			if value < 0.4:
				return _triggers.erase(event.axis)
	return false


func _stick(raw: Vector2) -> Vector2:
	var strength := clampf((raw.length() - 0.2) / 0.8, 0.0, 1.0)
	return raw.normalized() * strength


func movement() -> Vector2:
	return _stick(_move)


func look(delta: float) -> Vector2:
	var stick := _stick(_aim)
	return stick * (0.32 + 0.68 * stick.length()) * Vector2(3.2, 2.4) * delta


## Clicking the right stick leaves it free to aim. Mouse or keyboard users hold.
func scope_input(event: InputEvent, available: bool) -> bool:
	if not event.is_action(&"zoom"):
		return false
	if event is InputEventJoypadButton or event is InputEventJoypadMotion:
		if event.is_action_pressed(&"zoom"):
			zoomed = available and not zoomed
	else:
		zoomed = available and event.is_action_pressed(&"zoom")
	return true


func turn_scale() -> float:
	return 1.0 / SCOPE_POWER if zoomed else 1.0


static func scope_fov(active: bool, normal := BASE_FOV) -> float:
	# Projection is proportional to cotangent of the half angle.
	return rad_to_deg(2.0 * atan(tan(deg_to_rad(normal * 0.5)) / SCOPE_POWER)) if active else normal
