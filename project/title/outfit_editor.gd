extends Control
## A draft for each player. Leaving without saving discards both drafts.
const Outfit := preload("res://deathmatch/outfit.gd")
const Preview := preload("outfit_preview.gd")
const Choice := preload("menu_button.gd")
const HEROES := ["Grubbelt", "Naatjen"]
const ROWS := ["Hat", "Skin", "Shirt", "Lower"]
const TITLES := ["Hat", "Skin", "Shirt", "Pants / apron"]
const CENTRES := [225, 325, 425, 525]
var _menu
var _hero: int
var _draft: Array[int]
var _preview := Preview.new()
var _names: Array[Label] = []
var _hint: Label
var _tabs: Array[Choice] = []


static func load_outfits(path: String) -> Array[int]:
	var prefs := ConfigFile.new()
	var found := prefs.load(path) == OK
	var result: Array[int] = []
	for i in HEROES.size():
		var code: Variant = prefs.get_value("outfits", HEROES[i], -1) if found else -1
		result.append(code if code is int and Outfit.valid(code) else Outfit.defaults(i))
	return result


func open(menu: Control, hero: int, choices: Array[int]) -> void:
	_menu = menu
	_hero = hero
	_draft = choices.duplicate()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = _menu.frame.size
	_menu._heading("Player configurator")
	for i in HEROES.size():
		var tab: Choice = _menu._button("Edit" + HEROES[i], HEROES[i],
				Rect2(434 + 212*i, 123, 200, 46), _select.bind(i))
		tab.focus_neighbor_bottom = ^"../HatNext"
		_tabs.append(tab)
	for part in ROWS.size():
		var y: int = CENTRES[part]
		_menu._label(TITLES[part], Rect2(95, y-28, 255, 56), 28, Choice.FOAM, HORIZONTAL_ALIGNMENT_RIGHT)
		_names.append(_menu._label("", Rect2(930, y-34, 320, 44), 27, Choice.CREAM, HORIZONTAL_ALIGNMENT_LEFT))
		for step in [-1, 1]:
			var suffix := "Next" if step > 0 else "Prev"
			var arrow: Choice = _menu._button(ROWS[part]+suffix, "Next" if step > 0 else "Previous",
					Rect2(609 + step*233, y-31, 62, 62), _cycle.bind(part, step), Choice.Kind.STEP)
			arrow.gui_input.connect(_navigate.bind(arrow, part))
			if part:
				arrow.focus_neighbor_top = NodePath("../" + ROWS[part-1] + suffix)
			arrow.focus_neighbor_bottom = NodePath("../" + ROWS[part+1] + suffix) if part < 3 else ^"../Save"
	_preview.name = "Preview"
	_preview.size = Vector2(358, 434)
	_preview.position = Vector2(461, 174)
	_menu.frame.add_child(_preview)
	_preview.setup(_hero, _draft[_hero], true)
	_hint = _menu._label("Drag to turn", Rect2(380, 590, 520, 38), 18, Choice.FOAM)
	_menu._button("Cancel", "Cancel", Rect2(118, 630, 178, 52), _menu._back)
	_menu._button("Reset", "Reset", Rect2(518, 630, 244, 52), _reset)
	_menu._button("Save", "Save outfits", Rect2(918, 630, 244, 52), _save)
	_refresh(false)
	_menu.frame.get_node("HatNext").grab_focus()


func _refresh(redraw_model := true) -> void:
	var code := _draft[_hero]
	for i in HEROES.size():
		_tabs[i].active = i == _hero
		_tabs[i].caption = ("✓  " if i == _hero else "") + HEROES[i]
		_tabs[i].queue_redraw()
	for part in ROWS.size():
		_names[part].text = Outfit.OPTIONS[part][Outfit.choice(code, part)]
		for suffix in ["Prev", "Next"]:
			var arrow: Choice = _menu.frame.get_node(ROWS[part] + suffix)
			arrow.accessibility_name = "%s %s, %s" % [arrow.caption, TITLES[part], _names[part].text]
			if part == Outfit.HAT:
				arrow.focus_neighbor_top = NodePath("../Edit" + HEROES[_hero])
	var reset: Choice = _menu.frame.get_node("Reset")
	reset.caption = "Reset " + HEROES[_hero]
	reset.queue_redraw()
	if redraw_model:
		_preview.show_outfit(_hero, code)
	queue_redraw()


func _navigate(event: InputEvent, arrow: Choice, part: int) -> void:
	if event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right"):
		arrow.accept_event()
		_cycle(part, 1 if event.is_action_pressed("ui_right") else -1)


func _select(hero: int) -> void:
	_hero = hero
	_refresh()


func _cycle(part: int, step: int) -> void:
	_draft[_hero] = Outfit.cycle(_draft[_hero], part, step)
	_refresh()


func _reset() -> void:
	_draft[_hero] = Outfit.defaults(_hero)
	_refresh()


func _save() -> void:
	var prefs := ConfigFile.new()
	for i in HEROES.size():
		prefs.set_value("outfits", HEROES[i], _draft[i])
	if prefs.save(_menu.match_setup.outfit_path) != OK:
		_hint.text = "Could not save your outfits. Please try again."
		_hint.add_theme_color_override("font_color", Choice.GOLD)
		return
	_menu.match_setup.close_editor(_hero, _draft)


func _draw() -> void:
	var centre := Vector2(640, 381)
	# A compass behind the player and a pool of shadow under the shoes.
	draw_circle(centre, 182, Color("10516d76"), true, -1, true)
	draw_arc(centre, 182, 0, TAU, 144, Color("338199"), 1.5, true)
	for i in 72:
		var axis := Vector2.RIGHT.rotated(i*TAU/72)
		var major := i % 6 == 0
		draw_line(centre+axis*187, centre+axis*(197 if major else 191),
				Color("c59f63") if major else Color("458297"), 2, true)
	draw_set_transform(Vector2(640, 590), 0, Vector2(1, 0.095))
	draw_circle(Vector2.ZERO, 105, Color("041328ba"), true, -1, true)
	draw_set_transform(Vector2.ZERO)
	for part in ROWS.size():
		var y: int = CENTRES[part]
		for i in Outfit.OPTIONS[part].size():
			var selected: bool = Outfit.choice(_draft[_hero], part) == i
			draw_rect(Rect2(932 + i*24, y+20, 19, 5), Choice.GOLD if selected else Color("39627c"))
