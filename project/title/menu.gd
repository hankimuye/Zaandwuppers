extends Control
## The launch scene owns navigation. A LAN session replaces it on launch.
const Island := preload("res://island_run.tscn")
const Library := preload("res://campaign/save_library.gd")
const Controls := preload("res://player/controls.gd")
const Sound := preload("res://player/sound_settings.gd")
const Choice := preload("res://title/menu_button.gd")
const MatchSetup := preload("res://title/deathmatch_setup.gd")
const Lettering := preload("res://title/lettering.gd")
const POSTER := preload("res://title/zaandwuppers.png")
const ICON := preload("res://title/Urker.png")
const PER_PAGE := 4
const GOLD := Choice.GOLD
const CREAM := Choice.CREAM
const FOAM := Choice.FOAM
const DESIGN := Vector2(1280, 720)

@onready var frame: Control = $Frame
@onready var fanfare: AudioStreamPlayer = $Fanfare
var sound := Sound.new()
var match_setup := MatchSetup.new()
var run: Node
var page := &""
var _quit_focus := "NewGame"
var _shade := GradientTexture2D.new()
var _heroes: Array
var _picked := {}
var _offset := 0
var _binding: StringName
var _hint: Label
var _loading := false


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	# Keep navigation available even before controller gameplay is enabled.
	for action in [&"ui_accept", &"ui_cancel"]:
		var button := InputEventJoypadButton.new()
		button.device = -1
		button.button_index = JOY_BUTTON_A if action == &"ui_accept" else JOY_BUTTON_B
		if not InputMap.action_has_event(action, button):
			InputMap.action_add_event(action, button)
	Controls.load_settings()
	sound.load_settings()
	fanfare.bus = Sound.MUSIC
	var roster := Island.instantiate()
	_heroes = roster.heroes
	roster.free()
	_shade.gradient = Gradient.new()
	_shade.gradient.offsets = PackedFloat32Array([0.0, 0.21, 0.53, 0.76, 1.0])
	_shade.gradient.colors = PackedColorArray([Color("051424"), Color("051930fc"),
			Color("07213eef"), Color("062444ae"), Color("06234300")])
	resized.connect(_layout)
	_layout()
	_main()
	_music()


func _layout() -> void:
	frame.position = ((size - DESIGN) * 0.5).round()
	queue_redraw()


func _draw() -> void:
	if run:
		return
	var art := POSTER.get_size()
	var full := art * maxf(size.x / art.x, size.y / art.y)
	var origin := (size - full) * 0.5
	if page == &"main":
		origin.x += 115
	draw_rect(Rect2(Vector2.ZERO, size), Choice.INK)
	draw_texture_rect(POSTER, Rect2(origin, full), false)
	if page == &"main":
		var width := frame.position.x + 660
		draw_texture_rect(_shade, Rect2(0, 0, width, size.y), false)
	else:
		draw_rect(Rect2(Vector2.ZERO, size), Color("041328e6"))
		var y := frame.position.y + 105
		for side in [-1, 1]:
			var x := size.x * 0.5
			draw_line(Vector2(x + side * 16, y), Vector2(x + side * 342, y), Color("be9c56"), 2)
		draw_set_transform(Vector2(size.x * 0.5, y), PI * 0.25)
		draw_rect(Rect2(-6, -6, 12, 12), GOLD)
		draw_set_transform(Vector2.ZERO)


func _clear(next: StringName) -> void:
	page = next
	_binding = &""
	for node in frame.get_children():
		frame.remove_child(node)
		node.queue_free()
	queue_redraw()


func _label(words: String, rect: Rect2, px: int, tint := CREAM,
		align := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var item := Label.new()
	item.text = words
	item.horizontal_alignment = align
	item.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	item.add_theme_color_override("font_color", tint)
	item.add_theme_font_size_override("font_size", px)
	item.position = rect.position
	item.size = rect.size
	item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(item)
	return item


func _button(id: String, title: String, rect: Rect2, action: Callable,
		kind := Choice.Kind.ACTION, detail := "") -> Choice:
	var item := Choice.new()
	item.name = id
	item.caption = title
	item.detail = detail
	item.kind = kind
	item.position = rect.position
	item.size = rect.size
	item.pressed.connect(action, CONNECT_DEFERRED)
	frame.add_child(item)
	return item


func _heading(title: String, subtitle := "") -> void:
	var head := _label(title, Rect2(50, 20, 1180, 76), 49)
	head.add_theme_constant_override("outline_size", 2)
	head.add_theme_color_override("font_outline_color", CREAM)
	if not subtitle.is_empty():
		_label(subtitle, Rect2(40, 116, 1200, 46), 21, FOAM)


func _back_button() -> Choice:
	return _button("Back", "Back", Rect2(118, 630, 154, 52), _back)


func _main(focus := "NewGame") -> void:
	_clear(&"main")
	_picked = {}
	_offset = 0
	var logo := Lettering.new()
	logo.name = "Logo"
	logo.size = DESIGN
	logo.position = Vector2(-5, 95)
	logo.scale = Vector2.ONE * 0.465
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bevel := ShaderMaterial.new()
	bevel.shader = preload("res://title/metal.gdshader")
	logo.material = bevel
	frame.add_child(logo)
	var actions := {
		"New Game": _choose, "Load Game": _load_list, "Deathmatch": match_setup.open.bind(self),
		"Settings": _settings, "About": _about, "Quit": _ask_quit,
	}
	var y := 222
	for title: String in actions:
		_button(title.replace(" ", ""), title, Rect2(81, y, 392, 62), actions[title], Choice.Kind.COMMAND)
		y += 74
	frame.get_node(focus).grab_focus()


func _hero_card(i: int, rect: Rect2, action: Callable, prefix := "") -> Choice:
	var title: String = _heroes[i].display_name
	var card := _button(title, prefix + title, rect, action.bind(i), Choice.Kind.HERO)
	card.portrait = POSTER if i == 0 else ICON
	card.crop = Rect2(378, 104, 542, 591) if i == 0 else Rect2(0, 0, 711, 775)
	return card


func _choose() -> void:
	_clear(&"heroes")
	_heading("Choose your hero", "This choice stays with your game." if _picked.is_empty()
			else "Choose a hero for a new copy. Your original save will stay intact.")
	for i in 2:
		var card := _hero_card(i, Rect2(238 + i * 428, 186, 376, 410), _play, "Play as ")
		if i == 0:
			card.grab_focus()
	_back_button()


func _load_list(message := "") -> void:
	_clear(&"load")
	_picked = {}
	var rows := Library.games()
	_offset = mini(_offset, maxi(0, rows.size() - 1))
	_offset -= _offset % PER_PAGE
	_heading("Load Game", message if not message.is_empty() else
			"Choose a checkpoint to continue." if rows else "")
	if rows.is_empty():
		_label("No saved games yet.", Rect2(80, 271, 1120, 60), 34)
		_label("Cross a bridge to save your first game.", Rect2(80, 337, 1120, 42), 22, FOAM)
		_button("NewGame", "New Game", Rect2(507, 416, 266, 56), _choose).grab_focus()
	for i in mini(PER_PAGE, rows.size() - _offset):
		var row := rows[_offset + i]
		var y := 175 + 107 * i
		var text := _description(row)
		if row.recovered:
			text += "    ·    Recovered"
		var item := _button("Save%d" % i, row.location, Rect2(148, y, 805, 91),
				_select.bind(row, false), Choice.Kind.ROW, text)
		if not row.legacy:
			item.portrait = _heroes[row.hero].portrait
		if i == 0:
			item.grab_focus()
		_button("Delete%d" % i, "Delete", Rect2(967, y+16, 158, 59), _select.bind(row, true)).danger = true
	_back_button()
	if _offset > 0:
		_button("Previous", "Previous", Rect2(425, 630, 150, 52), _turn.bind(-PER_PAGE))
	if rows.size() > PER_PAGE:
		_label("%d / %d" % [1 + floori(float(_offset) / PER_PAGE), ceili(float(rows.size()) / PER_PAGE)],
				Rect2(578, 630, 124, 52), 20)
	if _offset + PER_PAGE < rows.size():
		_button("Next", "Next", Rect2(705, 630, 150, 52), _turn.bind(PER_PAGE))


func _description(row: Dictionary) -> String:
	var time := Time.get_datetime_dict_from_unix_time(row.modified + Time.get_time_zone_from_system().bias * 60)
	var stamp := "%02d-%02d-%d   %02d:%02d:%02d" % [time.day, time.month, time.year,
			time.hour, time.minute, time.second]
	var hero: String = "Earlier save" if row.legacy else _heroes[row.hero].display_name
	return "%s    ·    %s    ·    %s" % [hero, Library.MODES[row.difficulty].capitalize(), stamp]


func _turn(step: int) -> void:
	_offset += step
	_load_list()


func _select(row: Dictionary, deleting: bool) -> void:
	_picked = row
	if deleting:
		_confirm("Delete saved game?", row.location + "     ·     " + _description(row),
				"Delete", _delete, &"delete")
	elif row.legacy:
		_choose()
	else:
		_play(row.hero)


func _confirm(title: String, body: String, verb: String, action: Callable, state: StringName) -> void:
	_clear(state)
	_heading(title)
	_label(body, Rect2(20, 232, 1240, 90), 22)
	if state == &"delete":
		_label("This permanently removes the save and its backup.", Rect2(45, 332, 1190, 46), 21, FOAM)
	_button("Cancel", "Cancel", Rect2(395, 421, 229, 62), _back).grab_focus()
	_button("Confirm", verb, Rect2(656, 421, 229, 62), action).danger = true


func _delete() -> void:
	_load_list("Saved game deleted." if Library.erase(_picked).is_empty()
			else "Could not delete that checkpoint. Check the list and try again.")


func _play(index: int) -> void:
	if run or _loading:
		return
	_loading = true
	var next := Island.instantiate()
	var error: String = next.new_game(index) if _picked.is_empty() else next.load_game(_picked, index)
	if not error.is_empty():
		next.free()
		_loading = false
		_load_list("Could not open this save. The list has been refreshed.")
		return
	run = next
	fanfare.stop()
	_clear(&"playing")
	frame.hide()
	set_process_input(false)
	run.menu_requested.connect(_return, CONNECT_DEFERRED)
	add_child(run)
	_loading = false


func _return() -> void:
	if not run:
		return
	run.free()
	run = null
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	frame.show()
	set_process_input(true)
	_main("LoadGame")


func _about() -> void:
	_clear(&"about")
	_heading("About")
	_label("Attack of the Zaandwuppers", Rect2(0, 157, 1280, 60), 34, GOLD)
	_label("A bedtime warning on Urk has come to life. The Zaandwuppers have built\n"
			+ "a giant sandcastle in Het Verdronken Land. Grab a water gun, find a way\n"
			+ "into the castle and wake up four realms under the spell of Klaas Vaak.",
			Rect2(70, 221, 1140, 117), 23)
	_label("About us", Rect2(0, 374, 1280, 52), 31, GOLD)
	_label("At Urk 3D we make places you can explore. This time we’ve turned\n"
			+ "a story from our island into a water fight for the whole family.",
			Rect2(50, 430, 1180, 85), 23)
	_label("A game in development     ·     Made with Godot", Rect2(50, 526, 1180, 44), 18, FOAM)
	_label("Urk arena references     ·     © OpenStreetMap contributors     ·     openstreetmap.org/copyright",
			Rect2(50, 566, 1180, 40), 17, FOAM)
	_back_button().grab_focus()


func _settings(focus := "Controls", note := "") -> void:
	_clear(&"settings")
	_heading("Settings", note)
	_button("Controls", "Controls", Rect2(442, 243, 396, 70), _controls, Choice.Kind.COMMAND)
	_button("Sound", "Sound", Rect2(442, 345, 396, 70), _sound, Choice.Kind.COMMAND)
	_back_button()
	frame.get_node(focus).grab_focus()


func _controls(focus := "", note := "") -> void:
	_clear(&"controls")
	_heading("Controls")
	var pad := Controls.controller
	for i in 2:
		var tab := _button("Pad" if i else "Keys", "Controller" if i else "Keyboard & mouse",
				Rect2(354 + i * 292, 125, 280, 50), _device.bind(i == 1))
		tab.active = (i == 1) == pad
		if tab.active:
			tab.caption = "✓  " + tab.caption
	var actions := Controls.actions()
	var count := ceili(actions.size() * 0.5)
	var gap := 59 if pad else 37
	for i in actions.size():
		var action := actions[i]
		var x := 118 if i < count else 651
		_button(action, Controls.label(action), Rect2(x, 201 + (i % count) * gap, 511, gap - 5),
				_listen.bind(action), Choice.Kind.BINDING, Controls.binding(action))
	if pad:
		_label("Left stick moves     ·     Right stick looks", Rect2(68, 502, 1144, 56), 21, FOAM)
	_hint = _label("Choose an action to change its binding." if note.is_empty() else note,
			Rect2(50, 575, 1180, 40), 19, FOAM if note.is_empty() else GOLD)
	_back_button()
	_button("Defaults", "Reset bindings", Rect2(934, 630, 228, 52), _ask_reset)
	if focus.is_empty():
		focus = "Pad" if pad else "Keys"
	frame.get_node(focus).grab_focus()


func _device(pad: bool) -> void:
	var error := Controls.set_controller(pad)
	_controls("", error)


func _ask_reset() -> void:
	var device := "controller" if Controls.controller else "keyboard and mouse"
	_confirm("Reset bindings?", "Restore the original " + device + " controls?", "Reset", _reset, &"reset")


func _reset() -> void:
	var error := Controls.reset()
	_controls("Defaults", "Default bindings restored." if error.is_empty() else error)


func _listen(action: StringName) -> void:
	_binding = action
	var item: Choice = frame.get_node(NodePath(action))
	item.detail = "…"
	item.queue_redraw()
	_hint.text = "Press a button or trigger.    View or Esc cancels." if Controls.controller else \
			"Press a key or mouse button.    Esc cancels."
	_hint.add_theme_color_override("font_color", GOLD)


func _capture(event: InputEvent) -> void:
	if event.is_echo():
		return
	if event.is_action_pressed("ui_cancel") and event is InputEventKey \
			or event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_BACK:
		_controls(_binding)
		return
	if Controls.controller:
		if event is InputEventJoypadMotion:
			if event.axis not in [JOY_AXIS_TRIGGER_LEFT, JOY_AXIS_TRIGGER_RIGHT] or event.axis_value < 0.6:
				return
		elif not event is InputEventJoypadButton or not event.pressed:
			return
	elif not (event is InputEventKey or event is InputEventMouseButton) or not event.is_pressed():
		return
	var action := _binding
	var error := Controls.bind(action, event)
	_controls(action, error)


func _sound() -> void:
	_clear(&"sound")
	_heading("Sound")
	for i in 2:
		var y := 202 + 164 * i
		var id := "Music" if i else "Effects"
		_label("Music" if i else "Sound effects", Rect2(220, y, 560, 50), 29, CREAM, HORIZONTAL_ALIGNMENT_LEFT)
		var value := _label("", Rect2(770, y, 92, 48), 25, FOAM, HORIZONTAL_ALIGNMENT_RIGHT)
		var slider := HSlider.new()
		slider.name = id
		slider.accessibility_name = id
		slider.position = Vector2(220, y+64)
		slider.size = Vector2(643, 47)
		slider.value = sound.music if i else sound.effects
		slider.step = 1
		slider.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		for style: String in ["slider", "grabber_area", "grabber_area_highlight"]:
			var bar := StyleBoxFlat.new()
			bar.bg_color = {"slider": Color("365573"), "grabber_area": FOAM, "grabber_area_highlight": GOLD}[style]
			bar.set_corner_radius_all(7)
			bar.content_margin_top = 8
			bar.content_margin_bottom = 8
			slider.add_theme_stylebox_override(style, bar)
		frame.add_child(slider)
		value.text = "%d%%" % int(slider.value)
		slider.value_changed.connect(_adjust.bind(i, value))
		var preview := _music if i else sound.preview.bind(self)
		_button("Test" + id, "Preview", Rect2(906, y+58, 158, 56), preview)
		if i == 0:
			slider.grab_focus()
	_label("Changes are saved on return.", Rect2(50, 533, 1180, 56), 19, FOAM)
	var back := _back_button()
	# Horizontal input changes volume. Go down the sliders, then right from Back
	# to reach the previews with a D-pad. Tab also follows creation order.
	frame.get_node("Effects").focus_neighbor_bottom = ^"../Music"
	frame.get_node("Music").focus_neighbor_top = ^"../Effects"
	frame.get_node("Music").focus_neighbor_bottom = ^"../Back"
	back.focus_neighbor_top = ^"../Music"
	back.focus_neighbor_right = ^"../TestMusic"
	frame.get_node("TestMusic").focus_neighbor_top = ^"../TestEffects"
	frame.get_node("TestEffects").focus_neighbor_bottom = ^"../TestMusic"


func _music() -> void:
	if DisplayServer.get_name() != "headless" or AudioServer.get_driver_name() != "Dummy":
		fanfare.play()


func _adjust(amount: float, channel: int, value: Label) -> void:
	value.text = "%d%%" % roundi(amount)
	if channel == 0:
		sound.set_effects(amount)
		sound.preview(self)
	else:
		sound.set_music(amount)
		if not fanfare.playing:
			_music()


func _ask_quit() -> void:
	var focused := get_viewport().gui_get_focus_owner()
	_quit_focus = String(focused.name) if focused and focused.get_parent() == frame else "NewGame"
	_confirm("Quit game?", "Close Attack of the Zaandwuppers?", "Quit", get_tree().quit, &"quit")


func _back() -> void:
	match page:
		&"main": _ask_quit()
		&"quit": _main(_quit_focus)
		&"heroes":
			if _picked.is_empty():
				_main()
			else:
				_load_list()
		&"delete": _load_list()
		&"reset": _controls("Defaults")
		&"load": _main("LoadGame")
		&"deathmatch": _main("Deathmatch")
		&"outfit": match_setup.close_editor()
		&"arenas": match_setup.close_arenas()
		&"settings": _main("Settings")
		&"controls": _settings()
		&"sound":
			var saved := sound.save_settings() == OK
			_settings("Sound", "" if saved else "Could not save your volume settings.")
		&"about": _main("About")
		_: _main()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and page == &"sound":
		sound.save_settings()


func _input(event: InputEvent) -> void:
	if _binding != &"":
		get_viewport().set_input_as_handled()
		_capture(event)
	elif event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_back.call_deferred()
