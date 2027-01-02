extends "menu_flow.gd"
## Exercise both LAN forms and the shared wardrobe without opening a socket.
const Outfit := preload("res://deathmatch/outfit.gd")
const Editor := preload("res://title/outfit_editor.gd")
var profile := "user://dm-outfit-test-%d-%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]


func _open() -> void:
	change_scene_to_file("res://title/menu.tscn")
	await scene_changed
	menu = current_scene
	menu.match_setup.outfit_path = profile
	await process_frame
	await _click("Deathmatch")


func _fill(id: String, text: String) -> void:
	var field: LineEdit = menu.frame.get_node(id)
	field.grab_focus()
	field.edit()
	field.select_all()
	for letter in text:
		var event := InputEventKey.new()
		event.keycode = letter.to_upper().unicode_at(0) as Key
		event.unicode = letter.unicode_at(0)
		event.pressed = true
		root.push_input(event)
	field.unedit()
	await process_frame


func _preview() -> int:
	return menu.frame.get_node("Preview").model.outfit


func _turn() -> void:
	var preview: Control = menu.frame.get_node("Preview")
	var start: float = preview.model.rotation.y
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.position = preview.get_global_rect().get_center()
	click.pressed = true
	root.push_input(click, true)
	var drag := InputEventMouseMotion.new()
	drag.relative = Vector2(70, 0)
	drag.position = click.position + drag.relative
	drag.button_mask = MOUSE_BUTTON_MASK_LEFT
	root.push_input(drag, true)
	click.pressed = false
	click.position = drag.position
	root.push_input(click, true)
	await process_frame
	_check(absf(preview.model.rotation.y - start) > 0.5, "drag turns the live model")


func _run() -> void:
	var defaults := [Outfit.defaults(0), Outfit.defaults(1)]
	_check(Editor.load_outfits(profile) == defaults, "absent wardrobe uses both hero defaults")
	var config := ConfigFile.new()
	config.set_value("outfits", "Grubbelt", 4095)
	config.set_value("outfits", "Naatjen", "585")
	config.save(profile)
	_check(Editor.load_outfits(profile) == defaults, "ignore invalid parts and non-integer codes")
	var old := Outfit.pack(4, 0, 7, 0)
	config.set_value("outfits", "Naatjen", old)
	config.save(profile)
	await _open()
	var setup = menu.match_setup
	_check(setup._outfits == [defaults[0], old], "preserve a valid outfit beside an invalid one")
	await _click("PlayersLess")
	await _click("MinutesMore")
	await _click("Arena")
	await _click("Westhaven")
	await _click("RechargeAuto")
	await _fill("Nickname", "Marit")
	await _fill("Port", "24681")
	var host: Dictionary = setup._options()
	_check(host.nickname == "Marit" and host.port == 24681 and host.map == 3 and host.auto_recharge
			and host.limit == 3 and host.seconds == 360, "stage non-default host rules")
	await _click("Customise")
	_check(menu.page == &"outfit" and root.gui_get_focus_owner().name == &"HatNext"
			and _preview() == defaults[0], "open on the selected hero with hat controls focused")
	await _press(KEY_RIGHT)
	await _press(KEY_DOWN)
	await _press(KEY_LEFT)
	await _press(KEY_DOWN)
	await _press(KEY_LEFT)
	await _press(KEY_LEFT)
	_check(_preview() == Outfit.pack(3, 1, 0, 0, 3, 7), "plaits with green hair")
	await _press(KEY_DOWN)
	await _press(KEY_LEFT)
	_check(_preview() == Outfit.pack(3, 0, 0, 0, 3, 7), "keyboard changes hat and skin independently")
	await _press(JOY_BUTTON_DPAD_DOWN, true)
	await _press(JOY_BUTTON_DPAD_LEFT, true)
	await _press(JOY_BUTTON_DPAD_UP, true)
	await _press(JOY_BUTTON_DPAD_RIGHT, true)
	_check(_preview() == Outfit.pack(3, 1, 9, 0, 3, 7), "D-pad navigates rows and wraps shirts")
	await _click("LowerPrev")
	await _press(KEY_RIGHT)
	_check(Outfit.choice(_preview(), Outfit.LOWER) == 0, "Right increments even on a previous button")
	await _press(KEY_LEFT)
	var grubbelt := Outfit.pack(3, 1, 9, 6, 3, 7)
	_check(_preview() == grubbelt and setup._outfits == [defaults[0], old], "draft stays in the editor")
	await _click("EditNaatjen")
	_check(_preview() == old, "second hero starts with her stored outfit")
	await _click("ShirtNext")
	await _click("Reset")
	_check(_preview() == defaults[1], "reset restores Naatjen")
	await _click("EditGrubbelt")
	_check(_preview() == grubbelt, "reset leaves Grubbelt’s draft untouched")
	await _click("EditNaatjen")
	await _click("HatNext")
	await _click("SkinPrev")
	await _click("HairNext")
	await _click("HairNext")
	for i in 3:
		await _click("ColourPrev")
		await _click("ShirtNext")
		await _click("LowerNext")
	var naatjen := Outfit.pack(0, 7, 8, 5, 2, 6)
	_check(_preview() == naatjen, "mouse mixes pieces and wraps both hat and skin")
	await _turn()
	await _press(JOY_BUTTON_DPAD_DOWN, true)
	_check(root.gui_get_focus_owner().name == &"Save", "D-pad reaches Save from the lower row")
	await _press(JOY_BUTTON_A, true)
	host.hero = 1
	host.outfit = naatjen
	_check(menu.page == &"deathmatch" and setup._options() == host, "host keeps rules and takes last edited hero")
	_check(Editor.load_outfits(profile) == [grubbelt, naatjen], "one save persists both designs")
	await _click("Join")
	await _fill("Address", "arena.local")
	var guest: Dictionary = setup._options()
	_check(guest.mode == "join" and guest.address == "arena.local" and guest.port == 24681
			and guest.hero == 1 and guest.outfit == naatjen, "join shares the selected outfit and port")
	for cancel in [true, false]:
		await _click("Customise")
		await _click("EditGrubbelt")
		await _click("Reset")
		if cancel:
			await _click("Cancel")
		else:
			await _press(KEY_ESCAPE)
		_check(menu.page == &"deathmatch" and setup._options() == guest
				and setup._outfits == [grubbelt, naatjen] and Editor.load_outfits(profile) == setup._outfits,
				("Cancel" if cancel else "Escape") + " discards the draft and keeps the join form")
	await _click("Customise")
	await _click("EditGrubbelt")
	await _click("SkinNext")
	await _click("Save")
	grubbelt = Outfit.pack(3, 2, 9, 6, 3, 7)
	guest.hero = 0
	guest.outfit = grubbelt
	_check(setup._options() == guest, "join keeps its address and uses the updated hero and outfit")
	await _click("Host")
	host.hero = 0
	host.outfit = grubbelt
	_check(setup._options() == host, "switching back preserves host rules")
	await _open()
	_check(menu.match_setup._outfits == [grubbelt, naatjen] and menu.match_setup._options().outfit == grubbelt,
			"fresh menu restores saved choices independently")
	DirAccess.remove_absolute(profile)
	print("Deathmatch outfits: %d checks, %d failed" % [checks, failures])
	quit(1 if failures else 0)
