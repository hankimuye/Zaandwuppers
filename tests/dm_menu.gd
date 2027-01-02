extends "menu_flow.gd"
## Drive the real LAN form up to the point of opening a socket.


func _fill(id: String, value: String) -> void:
	var field: LineEdit = menu.frame.get_node(id)
	field.grab_focus()
	field.edit()
	field.select_all()
	for character in value:
		var event := InputEventKey.new()
		event.keycode = character.to_upper().unicode_at(0) as Key
		event.unicode = character.unicode_at(0)
		event.pressed = true
		root.push_input(event)
	field.unedit()
	await process_frame


func _run() -> void:
	change_scene_to_file("res://title/menu.tscn")
	await scene_changed
	menu = current_scene
	await process_frame
	await _press(KEY_DOWN)
	await _press(KEY_DOWN)
	await _press(KEY_ENTER)
	var setup = menu.match_setup
	_check(menu.page == &"deathmatch" and root.gui_get_focus_owner().name == &"Host", "open from main")
	var options: Dictionary = setup._options()
	_check(options.mode == "host" and options.limit == 4 and options.seconds == 300
			and options.port == 24680 and options.map == 2 and options.hero == 0
			and not options.auto_recharge, "hosting defaults")
	await _click("Naatjen")
	await _click("Arena")
	_check(menu.page == &"arenas" and root.gui_get_focus_owner().name == &"Ginkies",
			"list opens at current selection")
	await _click("De Bult")
	_check(setup._options().map == 5 and setup._options().hero == 1, "choose De Bult without losing hero")
	await _click("Arena")
	await _press(JOY_BUTTON_DPAD_DOWN, true)
	await _press(JOY_BUTTON_A, true)
	_check(setup._options().map == 6 and root.gui_get_focus_owner().name == &"Arena",
			"controller selects Ommelebommelestien")
	await _click("Arena")
	await _press(KEY_ESCAPE)
	_check(setup._options().map == 6 and menu.page == &"deathmatch", "cancel keeps first arena")
	await _click("Arena")
	_check(menu.frame.get_node("Breakwater").get_rect().end.y < menu.frame.get_node("Back").position.y,
			"all eight arenas fit above Back")
	await _press(JOY_BUTTON_DPAD_DOWN, true)
	await _press(JOY_BUTTON_A, true)
	_check(setup._options().map == 7 and menu.frame.get_node("Arena").caption.contains("Kotter"),
			"controller selects Kotter after Ommelebommelestien")
	await _click("Arena")
	await _click("Havenkom")
	_check(setup._options().map == 4 and menu.frame.get_node("Arena").caption.contains("Havenkom"), "select Havenkom")
	await _click("Arena")
	await _click("Westhaven")
	await _click("RechargeAuto")
	_check(setup._options().map == 3 and setup._options().auto_recharge
			and setup._hint.text.contains("drops"), "select harbour and walk-through water")
	await _click("RechargeOn")
	_check(not setup._options().auto_recharge and setup._hint.text.contains("barrel"), "return to manual")
	await _click("RechargeAuto")
	await _click("Arena")
	await _click("Breakwater")
	await _click("PlayersLess")
	await _click("MinutesMore")
	await _fill("Nickname", "Marit")
	await _fill("Port", "24681")
	options = setup._options()
	_check(options.limit == 3 and options.seconds == 360 and options.port == 24681 and options.map == 1,
			"set limits, port and first arena")
	_check(options.nickname == "Marit" and options.hero == 1, "choose a player independently")
	await _press(KEY_DOWN)
	_check(root.gui_get_focus_owner().name == &"Play", "arrow exits the port field")
	await _press(JOY_BUTTON_DPAD_UP, true)
	await _press(JOY_BUTTON_DPAD_UP, true)
	_check(root.gui_get_focus_owner().name == &"RechargeOn", "D-pad crosses the port field")
	await _press(JOY_BUTTON_DPAD_UP, true)
	_check(root.gui_get_focus_owner().name == &"Arena", "D-pad reaches arenas")
	await _fill("Minutes", "61")
	await _click("Play")
	_check(root.gui_get_focus_owner().name == &"Minutes", "reject a long round")
	await _fill("Minutes", "1")
	await _fill("Players", "9")
	await _click("Play")
	_check(root.gui_get_focus_owner().name == &"Players", "reject player overflow")
	await _click("Join")
	_check(not menu.frame.has_node("Players") and menu.frame.has_node("Address")
			and not menu.frame.has_node("RechargeAuto"), "host sets the rules")
	await _click("Play")
	_check(root.gui_get_focus_owner().name == &"Address", "require an address")
	await _fill("Address", "127.0.0.1")
	await _fill("Port", "65536")
	await _click("Play")
	_check(root.gui_get_focus_owner().name == &"Port", "reject invalid port")
	await _fill("Port", "24680")
	options = setup._options()
	_check(options.mode == "join" and options.address == "127.0.0.1" and options.port == 24680
			and options.nickname == "Marit" and options.hero == 1, "join with shared identity")
	await _fill("Address", "arena.local")
	_check(setup._options().address == "arena.local", "LAN hostname")
	await _press(JOY_BUTTON_B, true)
	_check(menu.page == &"main" and root.gui_get_focus_owner().name == &"Deathmatch"
			and not menu.run, "leave without starting a campaign")
	print("Deathmatch menu: %d checks, %d failed" % [checks, failures])
	quit(1 if failures else 0)
