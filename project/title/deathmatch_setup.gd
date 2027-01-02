extends RefCounted
## Transient LAN choices. Neither tab reads or updates campaign saves.
const Editor := preload("outfit_editor.gd")
const Preview := preload("outfit_preview.gd")
const Controls := preload("res://player/controls.gd")
const Choice := preload("res://title/menu_button.gd")
const ServerOptions := preload("res://deathmatch/server_options.gd")
const ARENAS := ServerOptions.MAPS
const LIMITS := {"Players": ServerOptions.RANGES["--players"],
		"Minutes": ServerOptions.RANGES["--minutes"], "Port": ServerOptions.RANGES["--port"]}
const NAV := {&"ui_up": SIDE_TOP, &"ui_down": SIDE_BOTTOM, &"ui_left": SIDE_LEFT, &"ui_right": SIDE_RIGHT}
const RULES := ["On", "Auto"]
const ROUTES := ["Two raised galleries", "Central crossing", "Tight village lanes",
		"Quays and swimming", "Lookout and tunnels", "Hilltop, roof and cellars",
		"Botters, kotters and a dive beneath the stone", "Wheelhouse, hold and a swim to the botter"]
const JOIN_NOTE := "Use the host’s LAN address and port. You can join a round in progress."
var outfit_path := "user://deathmatch_outfits.cfg"
var _outfits: Array[int]
var _menu
var _hosting := true
var _hero := 0
var _first := ServerOptions.DEFAULT_MAP
var _auto_recharge := false
var _values := {"Nickname": "", "Players": "4", "Minutes": "5", "Port": "24680", "Address": ""}
var _hint: Label


func open(menu: Control) -> void:
	_menu = menu
	_outfits = Editor.load_outfits(outfit_path)
	_show(_hosting)


func _show(host: bool) -> void:
	_hosting = host
	_menu._clear(&"deathmatch")
	_menu._heading("Deathmatch")
	var host_tab: Choice = _menu._button("Host", "Host a match", Rect2(354, 125, 280, 50), _show.bind(true))
	var join_tab: Choice = _menu._button("Join", "Join a match", Rect2(646, 125, 280, 50), _show.bind(false))
	host_tab.active = host
	join_tab.active = not host
	for i in 2:
		var title: String = _menu._heroes[i].display_name
		var card: Choice = _menu._button(title, title, Rect2(118 + 236*i, 197, 214, 181),
				_select_hero.bind(i), Choice.Kind.AVATAR)
		var portrait := Preview.new()
		portrait.position = Vector2(4, 1)
		portrait.size = Vector2(206, 140)
		card.add_child(portrait)
		portrait.setup(i, _outfits[i])
		card.focus_neighbor_bottom = ^"../Customise"
		if i == 1:
			card.focus_neighbor_right = ^"../PlayersLess" if host else ^"../Address"
	var edit: Choice = _menu._button("Customise", "Customise player", Rect2(118, 390, 450, 52), _edit)
	edit.focus_neighbor_bottom = ^"../Nickname"
	_caption("Player name", 118, 453)
	_field("Nickname", "Player name", Rect2(118, 502, 450, 52), 16)
	_select_hero(_hero)
	if host:
		_number("Players", "Players incl. you", 197)
		_number("Minutes", "Round (min)", 258)
		_caption("First arena", 646, 332)
		var select: Choice = _menu._button("Arena", ARENAS[_first] + "   ›",
				Rect2(856, 323, 306, 70), _arenas)
		select.accessibility_name = "Choose first arena, " + ARENAS[_first]
		_menu._label(ROUTES[_first], Rect2(646, 395, 516, 38), 19, Choice.FOAM)
		_caption("Recharge", 646, 441)
		for i in RULES.size():
			_menu._button("Recharge" + RULES[i], RULES[i], Rect2(856 + i * 158, 441, 148, 52),
					_select_recharge.bind(i == 1))
		_caption("UDP port", 646, 502)
		_field("Port", "UDP port", Rect2(856, 502, 306, 52), 5)
	else:
		_caption("Server address", 646, 231)
		var server := _field("Address", "Server address", Rect2(646, 284, 516, 52), 253)
		server.placeholder_text = "IP address or host name"
		_caption("UDP port", 646, 363)
		_field("Port", "UDP port", Rect2(646, 416, 516, 52), 5)
	_hint = _menu._label(JOIN_NOTE, Rect2(50, 570, 1180, 40), 20, Choice.FOAM)
	if host:
		_select_recharge(_auto_recharge)
	_menu._back_button()
	_menu._button("Play", "Start server" if host else "Join server", Rect2(906, 630, 256, 52), _play)
	(host_tab if host else join_tab).grab_focus()


func _edit() -> void:
	_menu._clear(&"outfit")
	var editor := Editor.new()
	_menu.frame.add_child(editor)
	editor.open(_menu, _hero, _outfits)


func close_editor(hero := -1, outfits: Array[int] = []) -> void:
	if hero >= 0:
		_hero = hero
		_outfits = outfits
	_show(_hosting)
	_menu.frame.get_node("Customise").grab_focus()


func _caption(text: String, x: int, y: int) -> void:
	_menu._label(text, Rect2(x, y, 208, 52), 24, Choice.CREAM, HORIZONTAL_ALIGNMENT_LEFT)


func _select_hero(index: int) -> void:
	_hero = index
	for i in 2:
		var card: Choice = _menu.frame.get_node(_menu._heroes[i].display_name)
		card.active = index == i
		card.queue_redraw()
	_menu.frame.get_node("Nickname").placeholder_text = _menu._heroes[index].display_name


func _arenas() -> void:
	_menu._clear(&"arenas")
	_menu._heading("First arena", "Choose where the match starts. The other arenas follow in order.")
	for row in ARENAS.size():
		var index := (ServerOptions.DEFAULT_MAP + row) % ARENAS.size()
		var y := 171 + row*57
		var title: String = ARENAS[index]
		var item: Choice = _menu._button(title, title, Rect2(175, y, 352, 52), close_arenas.bind(index))
		item.accessibility_name = title + ", " + ROUTES[index]
		_mark(title, title, index == _first)
		_menu._label(ROUTES[index], Rect2(566, y, 640, 52), 22, Choice.FOAM, HORIZONTAL_ALIGNMENT_LEFT)
	_menu._back_button()
	_menu.frame.get_node(ARENAS[_first]).grab_focus()


func close_arenas(index := -1) -> void:
	if index >= 0:
		_first = index
	_show(true)
	_menu.frame.get_node("Arena").grab_focus()


func _select_recharge(automatic: bool) -> void:
	_auto_recharge = automatic
	for i in RULES.size():
		_mark("Recharge" + RULES[i], RULES[i], i == int(automatic))
	_refresh_hint()


func _mark(id: String, title: String, active: bool) -> void:
	var item: Choice = _menu.frame.get_node(id)
	item.active = active
	item.caption = ("✓  " if active else "") + title
	item.queue_redraw()


func _refresh_hint() -> void:
	var rule := "Run through water drops to refill." if _auto_recharge else \
			"Dip the nozzle in a barrel and press %s." % Controls.keycap(&"use")
	_hint.text = rule if _hosting else JOIN_NOTE
	_hint.add_theme_color_override("font_color", Choice.FOAM)


func _field(id: String, title: String, rect: Rect2, length: int) -> LineEdit:
	var field := LineEdit.new()
	field.name = id
	field.accessibility_name = title
	field.select_all_on_focus = true
	field.max_length = length
	field.text = _values[id]
	field.position = rect.position
	field.size = rect.size
	field.add_theme_font_size_override("font_size", 22)
	field.add_theme_color_override("font_color", Choice.CREAM)
	field.add_theme_color_override("font_placeholder_color", Color("9abaca"))
	for style in ["normal", "focus"]:
		var border := StyleBoxFlat.new()
		border.bg_color = Choice.INK if style == "normal" else Color.TRANSPARENT
		border.border_color = Color("49738b") if style == "normal" else Choice.GOLD
		border.set_border_width_all(2)
		border.content_margin_left = 14
		border.content_margin_right = 14
		field.add_theme_stylebox_override(style, border)
	field.text_changed.connect(_edited.bind(id))
	field.gui_input.connect(_navigate.bind(field))
	_menu.frame.add_child(field)
	return field


# A single-line editor otherwise consumes the D-pad and vertical arrows.
func _navigate(event: InputEvent, field: LineEdit) -> void:
	var pad := event is InputEventJoypadButton or event is InputEventJoypadMotion
	for action in NAV:
		if not pad and NAV[action] in [SIDE_LEFT, SIDE_RIGHT]:
			continue
		if event.is_action_pressed(action):
			var neighbor := field.find_valid_focus_neighbor(NAV[action])
			if neighbor:
				field.accept_event()
				neighbor.grab_focus()
			return


func _number(id: String, title: String, y: int) -> void:
	_caption(title, 646, y)
	_menu._button(id + "Less", "−", Rect2(856, y, 52, 52), _step.bind(id, -1))
	var field := _field(id, title, Rect2(918, y, 182, 52), 2)
	field.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_menu._button(id + "More", "+", Rect2(1110, y, 52, 52), _step.bind(id, 1))


func _edited(text: String, id: String) -> void:
	_values[id] = text
	_refresh_hint()


func _step(id: String, delta: int) -> void:
	var value := clampi(int(_values[id]) + delta, LIMITS[id][0], LIMITS[id][1])
	_edited(str(value), id)
	_menu.frame.get_node(id).text = _values[id]


func _invalid(id: String, message: String) -> Dictionary:
	_menu.frame.get_node(id).grab_focus()
	_hint.text = message
	_hint.add_theme_color_override("font_color", Choice.GOLD)
	return {}


func _in_range(id: String) -> bool:
	var value: String = _values[id]
	return value.is_valid_int() and int(value) >= LIMITS[id][0] and int(value) <= LIMITS[id][1]


func _options() -> Dictionary:
	var address: String = _values.Address.strip_edges()
	if not _hosting and (address.is_empty() or address.contains(" ") or address.contains("/")
			or (address.contains(":") and not address.is_valid_ip_address())):
		return _invalid("Address", "Enter an IP address or host name. Use the separate field for the port.")
	if not _in_range("Port"):
		return _invalid("Port", "Choose a UDP port from %d to %d." % LIMITS.Port)
	if _hosting:
		if not _in_range("Players"):
			return _invalid("Players", "Choose a limit from %d to %d players, including yourself." % LIMITS.Players)
		if not _in_range("Minutes"):
			return _invalid("Minutes", "Choose a round length from %d to %d minutes." % LIMITS.Minutes)
	return {"mode": "host" if _hosting else "join", "port": int(_values.Port),
			"address": "" if _hosting else address, "limit": int(_values.Players) if _hosting else 4,
			"seconds": int(_values.Minutes) * 60 if _hosting else 300, "map": _first,
			"auto_recharge": _hosting and _auto_recharge,
			"nickname": _values.Nickname.strip_edges(), "hero": _hero, "outfit": _outfits[_hero]}


func _play() -> void:
	if not _menu.is_inside_tree() or _menu.page != &"deathmatch":
		return
	var options := _options()
	if options.is_empty():
		return
	var match_node = load("res://deathmatch/session.tscn").instantiate()
	match_node.configure(options)
	if _menu.get_tree().change_scene_to_node(match_node) != OK:
		match_node.free()
		_invalid("Play", "Could not open the match. Please try again.")
