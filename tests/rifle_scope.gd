extends "guard_trial.gd"
## Exercise actual bindings in the courtyard, including profiles saved before
## the scope was added, and check the same controls on a network client.
const Controls := preload("res://player/controls.gd")
const Gun := preload("res://player/water_pistol.gd")
const MatchInput := preload("res://deathmatch/match_input.gd")
const Yard := preload("res://main.tscn")


func _mouse(button: MouseButton, down := true) -> InputEventMouseButton:
	var event := InputEventMouseButton.new()
	event.button_index = button
	event.pressed = down
	return event


func _key(code: Key) -> void:
	for down in [true,false]:
		var event := InputEventKey.new()
		event.physical_keycode = code
		event.pressed = down
		root.push_input(event)


func _stick() -> void:
	for down in [true,false]:
		var event := InputEventJoypadButton.new()
		event.button_index = JOY_BUTTON_RIGHT_STICK
		event.pressed = down
		event.device = 1
		root.push_input(event)


func _migration() -> void:
	var keys := Controls._defaults()
	var cfg := ConfigFile.new()
	for action in keys:
		if action not in [&"zoom", &"weapon_7"]:
			cfg.set_value("keyboard", action, keys[action])
	cfg.set_value("keyboard", "fire", -MOUSE_BUTTON_RIGHT)
	cfg.set_value("keyboard", "use", KEY_7)
	var upgraded := Controls._read(cfg, keys, false)
	_check(upgraded.fire == -MOUSE_BUTTON_RIGHT and upgraded.use == KEY_7
			and upgraded.zoom != upgraded.weapon_7 and upgraded.size() == keys.size(),
			"existing bindings retain priority")
	for code in upgraded.values():
		if upgraded.values().count(code) != 1:
			_check(false, "new action reuses an existing key")
			return
	_check(true, "no duplicate bindings")


func _range() -> void:
	# Stage a target in open space. Measure from the eye, not the offset nozzle.
	var actor := CharacterBody3D.new()
	actor.position = Vector3.UP * 100
	root.add_child(actor)
	var plate := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	plate.add_child(shape)
	var eye := actor.position + Gun.EYE
	plate.position = eye + Vector3.FORWARD * 121
	root.add_child(plate)
	await physics_frame
	var gun := Gun.new(actor, 1, 1, true)
	gun.collect_weapon(Gun.RIFLE)
	var miss := gun.fire(1, 1, 1, Basis.IDENTITY)
	var tip: Vector3 = miss.streams[0].point
	_check(miss.streams[0].collider == null and tip.is_equal_approx(eye + Vector3.FORWARD * 120),
			"shot ends at 120 m before a target just out of reach")
	gun.advance(2.19)
	_check(gun.fire(1, 1, 2, Basis.IDENTITY).status == "rejected" and gun.water == 18,
			"miss still requires a full cycle")
	plate.position.z = -120
	await physics_frame
	gun.advance(0.01)
	var hit := gun.fire(1, 1, 3, Basis.IDENTITY)
	_check(hit.streams[0].collider == plate and absf(hit.streams[0].point.z + 119.5) < 0.01,
			"centre shot hits at 119.5 m")
	var cover := plate.duplicate() as StaticBody3D
	cover.position = eye + Vector3(0.57, 0, -0.5)
	root.add_child(cover)
	await physics_frame
	gun.advance(2.2)
	var blocked := gun.fire(1, 1, 4, Basis.IDENTITY)
	_check(blocked.streams[0].collider == cover, "clear crosshair cannot shoot through muzzle cover")
	cover.free()
	plate.free()
	actor.free()


func _run() -> void:
	await _range()
	var original := Controls.settings_path
	Controls.settings_path = "user://rifle-%d-%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
	Controls.load_settings()
	_migration()
	await _load_trial(Yard, 1)
	var normal: float = game.eyes.fov
	root.push_input(_mouse(MOUSE_BUTTON_RIGHT))
	_check(not game.overlay.zoomed, "pistol cannot use scope")
	root.push_input(_mouse(MOUSE_BUTTON_RIGHT, false))
	game.player.position = game.rifle.position - Vector3.UP*0.89
	await _step(2)
	_check(game.pistol.slot == 7 and game.overlay.shots_left() == 4, "walk over rifle with four shots")
	root.push_input(_mouse(MOUSE_BUTTON_RIGHT))
	var ratio := tan(deg_to_rad(normal/2)) / tan(deg_to_rad(game.eyes.fov/2))
	_check(is_equal_approx(ratio, 4.0) and game.overlay.zoomed and not game.view.visible, "4x optical zoom")
	var motion := InputEventMouseMotion.new()
	motion.screen_relative = Vector2(40,0)
	var yaw: float = game.player.rotation.y
	root.push_input(motion)
	_check(is_equal_approx(yaw - game.player.rotation.y, 0.02), "quarter sensitivity")
	root.push_input(_mouse(MOUSE_BUTTON_LEFT))
	await _step()
	_check(game.pistol.water == 9 and game.overlay.rifle_time == 2.2, "one paid shot starts the cycle")
	root.push_input(_mouse(MOUSE_BUTTON_RIGHT, false))
	_check(game.view.visible and game.eyes.fov == normal and not game.overlay.zoomed, "normal view on release")
	root.push_input(_mouse(MOUSE_BUTTON_RIGHT))
	_key(KEY_1)
	await _step()
	_check(game.pistol.slot == 1 and game.eyes.fov == normal and game.view.visible, "switch clears scope")
	_key(KEY_7)
	await _step()
	_check(game.pistol.slot == 7 and game.overlay.rifle_time > 2.1, "7 returns to cycling rifle")
	await _step(131)
	_check(game.pistol.water == 9 and game.pistol.ready_to_fire(), "held fire never repeats")
	root.push_input(_mouse(MOUSE_BUTTON_LEFT, false))
	Controls.set_controller(true)
	_stick()
	_check(game.overlay.zoomed, "stick click latches scope")
	_stick()
	_check(not game.overlay.zoomed, "second click releases scope")
	_stick()
	_key(KEY_ESCAPE)
	_check(game.paused and not game.overlay.zoomed and game.eyes.fov == normal, "pause restores camera")
	_key(KEY_ESCAPE)
	_stick()
	game.drowsiness = 100
	_check(not game.overlay.zoomed and game.eyes.fov == normal, "defeat restores camera")
	game.free()
	var client := MatchInput.new()
	var state := {"slot": 7, "dip": 0.0, "owned": 130}
	client.accept(_mouse(MOUSE_BUTTON_RIGHT), state)
	client.accept(motion, state)
	_check(client.zoomed() and is_equal_approx(client.aim.x, -0.02), "same zoom sensitivity in LAN play")
	client.sync_scope(state, false)
	_check(not client.zoomed(), "knockout or ending a round closes scope")
	client.accept(_mouse(MOUSE_BUTTON_RIGHT), state)
	state.dip = 0.5
	client.sync_scope(state, true)
	_check(not client.zoomed(), "barrel dip closes scope")
	DirAccess.remove_absolute(Controls.settings_path)
	Controls.settings_path = original
	Controls.load_settings()
	print("Scope ", checks, " checks, ", failures, " failures")
	quit(1 if failures else 0)
