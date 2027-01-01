extends ColorRect
## Only the application launch passes through this scene.
const ISLAND := preload("res://island_run.tscn")


func _input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	var skip: bool = event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT
	if event is InputEventKey:
		var key: Key = event.keycode if event.keycode else event.physical_keycode
		skip = key in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_ESCAPE]
	if skip:
		get_viewport().set_input_as_handled()
		_start()


func _start() -> void:
	get_tree().change_scene_to_packed(ISLAND)
