extends ColorRect
## Only the application launch passes through this scene.
const MENU := preload("res://title/menu.tscn")


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if "--dedicated" not in args:
		return
	set_process_input(false)
	$Delay.stop()
	hide()
	const Options := preload("res://deathmatch/server_options.gd")
	var settings := Options.parse(args)
	if settings.is_empty():
		printerr(Options.USAGE)
		get_tree().quit(2)
		return
	var server = load("res://deathmatch/session.tscn").instantiate()
	server.configure(settings)
	get_tree().change_scene_to_node.call_deferred(server)


func _input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	var skip: bool = event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT
	if event is InputEventKey:
		var key: Key = event.keycode if event.keycode else event.physical_keycode
		skip = key in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_ESCAPE]
	if event is InputEventJoypadButton:
		skip = event.button_index in [JOY_BUTTON_A, JOY_BUTTON_START, JOY_BUTTON_B]
	if skip:
		get_viewport().set_input_as_handled()
		_start()


func _start() -> void:
	get_tree().change_scene_to_packed(MENU)
