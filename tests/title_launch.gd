extends SceneTree
## Use a fresh launch for each skip. F6 level scenes have no splash dependency.
var failed := false


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	failed = failed or not ok
	print("PASS " if ok else "FAIL ", label)


func _run() -> void:
	var main: String = ProjectSettings.get_setting("application/run/main_scene")
	for key in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE, MOUSE_BUTTON_LEFT, JOY_BUTTON_START, KEY_NONE]:
		if change_scene_to_file(main) != OK:
			quit(1)
			return
		await scene_changed
		await process_frame
		_check(current_scene.name == &"Splash" and current_scene.get_node("Poster").texture != null,
				"launch with the title artwork")
		var ignored := InputEventKey.new()
		ignored.keycode = KEY_SPACE
		ignored.pressed = true
		ignored.echo = true
		root.push_input(ignored)
		await process_frame
		_check(current_scene != null and current_scene.name == &"Splash", "ignore a repeated key")
		if key == MOUSE_BUTTON_LEFT:
			var click := InputEventMouseButton.new()
			click.button_index = MOUSE_BUTTON_LEFT
			click.pressed = true
			root.push_input(click)
		elif key == JOY_BUTTON_START:
			var button := InputEventJoypadButton.new()
			button.button_index = JOY_BUTTON_START
			button.pressed = true
			root.push_input(button)
		elif key != KEY_NONE:
			var press := InputEventKey.new()
			press.keycode = key
			press.physical_keycode = key
			press.pressed = true
			root.push_input(press)
		var frames := 0
		while frames < 310 and (not current_scene or current_scene.name != &"MainMenu"):
			await process_frame
			frames += 1
		var ready: bool = current_scene and current_scene.name == &"MainMenu"
		_check(ready and (frames < 5 if key != KEY_NONE else frames > 80), "start once after skip or timeout")
		if ready:
			_check(current_scene.page == &"main" and current_scene.run == null
					and root.gui_get_focus_owner() == current_scene.frame.get_node("NewGame"),
					"menu is focused without starting a game")
	quit(1 if failed else 0)
