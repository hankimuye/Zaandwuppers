extends RefCounted
## The host and the guests sample exactly the same controls. Never send a position.
const Controls := preload("res://player/controls.gd")
const Fighter := preload("res://deathmatch/fighter.gd")
const HELD := [&"move_forward", &"move_back", &"move_left", &"move_right", &"run", &"crawl", &"jump"]
const ACTIONS := {&"fire": Fighter.FIRE, &"use": Fighter.USE, &"jump": Fighter.JUMP,
	&"weapon_1": 1, &"weapon_2": 2, &"weapon_3": 3,
	&"weapon_4": 4, &"weapon_5": 5, &"weapon_6": 6, &"weapon_7": 7}

signal pressed(code: int, angle: Vector2)
var aim := Vector2.ZERO
var _held := {}
var _pad := Controls.new()
var _repeat := false


func clear() -> void:
	_held.clear()
	_pad.clear()
	_repeat = false


func zoomed() -> bool:
	return _pad.zoomed


func sync_scope(player: Dictionary, active: bool) -> void:
	if not active or player.slot != Fighter.Gun.RIFLE or player.dip > 0:
		_pad.zoomed = false


func _turn(offset: Vector2) -> void:
	offset *= _pad.turn_scale()
	aim.x = wrapf(aim.x - offset.x, -PI, PI)
	aim.y = clampf(aim.y - offset.y, -Fighter.PITCH, Fighter.PITCH)


func accept(event: InputEvent, player: Dictionary) -> void:
	if event is InputEventMouseMotion:
		_turn(event.screen_relative * 0.002)
		return
	if event is InputEventJoypadMotion and (not Controls.controller or not _pad.motion(event)):
		return
	if _pad.scope_input(event, player.get("slot") == Fighter.Gun.RIFLE and player.get("dip", 0.0) == 0.0):
		return
	for key in HELD:
		if event.is_action_pressed(key):
			_held[key] = true
		elif event.is_action_released(key):
			_held.erase(key)
	if event.is_action_released(&"fire"):
		_repeat = false
	for key in ACTIONS:
		if event.is_action_pressed(key):
			if key == &"fire":
				_repeat = player.slot == 5 and player.dip == 0.0
			elif ACTIONS[key] > 0:
				_repeat = false
			pressed.emit(ACTIONS[key], aim)
			return
	var step := int(event.is_action_pressed(&"next_weapon")) - int(event.is_action_pressed(&"previous_weapon"))
	if event is InputEventMouseButton and event.pressed:
		if event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			step = 1 if event.button_index == MOUSE_BUTTON_WHEEL_DOWN else -1
	if step != 0:
		_repeat = false
		var count := Fighter.Gun.WEAPONS.size()
		for i in range(1, count):
			var slot := wrapi(player.slot + i * step, 1, count + 1)
			if player.owned & (1 << slot):
				pressed.emit(slot, aim)
				break


func movement(delta: float) -> Vector2:
	var axis := Vector2(int(_held.has(&"move_right")) - int(_held.has(&"move_left")),
			int(_held.has(&"move_back")) - int(_held.has(&"move_forward")))
	if Controls.controller:
		axis += _pad.movement()
		_turn(_pad.look(delta))
	return axis.limit_length()


func flags() -> int:
	return int(_held.has(&"run")) * Fighter.RUN + int(_held.has(&"crawl")) * Fighter.CROUCH \
			+ int(_repeat) * Fighter.REPEAT + int(_held.has(&"jump")) * Fighter.RISE
