extends SceneTree
## Drive the real controls with input events. Run with an empty user data directory.
const Library := preload("res://campaign/save_library.gd")
const Controls := preload("res://player/controls.gd")
const Sound := preload("res://player/sound_settings.gd")
var menu
var failures := 0
var checks := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	checks += 1
	failures += int(not ok)
	print("PASS " if ok else "FAIL ", label)


func _press(code: int, pad := false) -> void:
	for down in [true, false]:
		if pad:
			var button := InputEventJoypadButton.new()
			button.button_index = code as JoyButton
			button.pressed = down
			root.push_input(button)
		else:
			var key := InputEventKey.new()
			key.keycode = code as Key
			key.physical_keycode = key.keycode
			key.pressed = down
			root.push_input(key)
	await process_frame
	await process_frame


func _click(id: String) -> void:
	var target: Control = menu.frame.get_node(id)
	for down in [true, false]:
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.position = target.get_global_rect().get_center()
		click.pressed = down
		root.push_input(click, true)
	await process_frame
	await process_frame


func _run() -> void:
	if not Library.games().is_empty() or FileAccess.file_exists(Controls.settings_path) \
			or FileAccess.file_exists("user://sound.cfg"):
		print("Use an isolated, empty user data directory for menu_flow.")
		quit(1)
		return
	change_scene_to_file("res://title/menu.tscn")
	await scene_changed
	menu = current_scene
	await process_frame
	await _press(KEY_DOWN)
	await _press(KEY_ENTER)
	_check(menu.page == &"load" and menu.frame.has_node("NewGame"), "empty load page")
	await _press(KEY_ESCAPE)
	await _click("Settings")
	await _press(KEY_ENTER)
	_check(menu.page == &"controls" and menu.frame.has_node("weapon_7") and menu.frame.has_node("zoom"), "keyboard controls")
	await _click("jump")
	await _press(KEY_F)
	_check(Controls.binding(&"jump") == "F", "capture a new key")
	await _click("use")
	await _press(KEY_F)
	_check(Controls.binding(&"use") == "E" and menu._hint.text.contains("Jump"), "show conflict")
	await _click("jump")
	await _press(KEY_ESCAPE)
	_check(Controls.binding(&"jump") == "F" and menu.page == &"controls", "cancel capture")
	await _click("Defaults")
	await _press(KEY_RIGHT)
	await _press(KEY_ENTER)
	_check(Controls.binding(&"jump") == "Space", "reset confirmed")
	await _click("Pad")
	_check(Controls.controller and menu.frame.has_node("next_weapon"), "enable gamepad")
	await _press(JOY_BUTTON_B, true)
	await _press(JOY_BUTTON_DPAD_DOWN, true)
	await _press(JOY_BUTTON_A, true)
	_check(menu.page == &"sound", "gamepad menu navigation")
	await _press(KEY_LEFT)
	await _press(KEY_DOWN)
	await _press(KEY_RIGHT)
	await _press(KEY_ESCAPE)
	var audio := Sound.new()
	_check(audio.load_settings() == OK and audio.effects < Sound.DEFAULT_EFFECTS
			and audio.music > Sound.DEFAULT_MUSIC, "both sliders save independently")
	await _press(KEY_ESCAPE)
	await _click("About")
	_check(menu.page == &"about", "read about the game and project")
	await _press(KEY_ENTER)
	await _press(KEY_ESCAPE)
	_check(menu.page == &"quit" and root.gui_get_focus_owner().name == &"Cancel", "Escape offers a safe exit")
	await _press(KEY_ENTER)
	_check(menu.page == &"main" and root.gui_get_focus_owner().name == &"About", "cancel restores prior focus")
	await _press(JOY_BUTTON_DPAD_DOWN, true)
	_check(root.gui_get_focus_owner().name == &"Quit", "Quit follows About")
	await _press(JOY_BUTTON_A, true)
	_check(menu.page == &"quit" and root.gui_get_focus_owner().name == &"Cancel", "Quit defaults to cancel")
	await _press(JOY_BUTTON_B, true)
	_check(menu.page == &"main" and root.gui_get_focus_owner().name == &"Quit", "B returns to Quit")
	await _click("Quit")
	await _press(KEY_RIGHT)
	_check(menu.page == &"quit" and root.gui_get_focus_owner().name == &"Confirm"
			and menu.frame.get_node("Confirm").caption == "Quit", "mouse opens the explicit quit choice")
	await _click("Cancel")
	_check(menu.page == &"main" and root.gui_get_focus_owner().name == &"Quit", "click Cancel returns to Quit")
	await _click("NewGame")
	await _press(KEY_RIGHT)
	_check(root.gui_get_focus_owner().name == &"Naatjen", "select Naatjen")
	await _press(KEY_ENTER)
	await _press(KEY_V)
	_check(menu.run and menu.run.session.hero.display_name == "Naatjen" and menu.run.bridge == -1
			and not menu.run.session.paused and not menu.run.session._jump, "start with locked hero")
	menu.run._lock_bridge(2)
	var id: String = menu.run.save.id
	await _press(KEY_ESCAPE)
	_check(menu.run.session.paused, "pause game")
	await _press(KEY_M)
	_check(menu.run == null and menu.page == &"main" and root.gui_get_focus_owner().name == &"LoadGame",
			"return directly to menu")
	await _press(KEY_ENTER)
	_check(menu.frame.get_node("Save0").detail.contains("Naatjen") and Library.games()[0].id == id,
			"named save is listed")
	await _press(KEY_ENTER)
	_check(menu.run.bridge == 2 and menu.run.session.hero.display_name == "Naatjen"
			and menu.run.save.id == id, "load Hard checkpoint")
	await _press(JOY_BUTTON_START, true)
	await _press(JOY_BUTTON_BACK, true)
	_check(menu.run == null and menu.page == &"main", "return with gamepad")
	await _press(KEY_ENTER)
	await _click("Delete0")
	_check(root.gui_get_focus_owner().name == &"Cancel", "delete defaults to cancel")
	await _press(KEY_ENTER)
	_check(menu.page == &"load" and Library.games().size() == 1, "cancel keeps save")
	await _click("Delete0")
	if menu._picked.get("id") != id:
		quit(1)
		return
	await _click("Confirm")
	_check(Library.games().is_empty() and menu.frame.has_node("NewGame"), "delete only the new save")
	DirAccess.remove_absolute(Controls.settings_path)
	DirAccess.remove_absolute("user://sound.cfg")
	print("Menu flow: %d checks, %d failed" % [checks, failures])
	quit(1 if failures else 0)
