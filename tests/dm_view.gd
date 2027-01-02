extends SceneTree
## Exercise the same presentation with a host or a guest as local player.
const Outfit := preload("res://deathmatch/outfit.gd")
const Model := preload("res://deathmatch/dressed_player.gd")
const View := preload("res://deathmatch/view.gd")
const Match := preload("res://deathmatch/battle.gd")
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
	print("PASS " if ok else "FAIL ", label)


func _run() -> void:
	var input := preload("res://deathmatch/match_input.gd").new()
	input.Controls.ensure_loaded()
	var codes := []
	input.pressed.connect(func(code, _aim): codes.append(code))
	var controls := {"slot": 6, "owned": (1 << 1) | (1 << 4) | (1 << 6)}
	for action in [&"next_weapon", &"previous_weapon", &"weapon_4", &"weapon_6"]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = true
		input.accept(event, controls)
	_check(codes == [1, 4, 4, 6], "launcher bindings, wrap and skip missing slots")
	var match_state := Match.new()
	root.add_child(match_state)
	for id in [1, 142]:
		var code := Outfit.pack(1, 5, 2, 1) if id == 1 else Outfit.pack(4, 6, 6, 4)
		match_state.join(id, "Player " + str(id), int(id == 142), code)
		var player := match_state.fighters[id]
		player.spawn(Vector3(0, 0, 5 if id == 1 else -5), 1, 1)
	for id in [1, 142]:
		var other: int = 142 if id == 1 else 1
		var view := View.new()
		root.add_child(view)
		var bonuses := {Match.SHIELD_ID: Vector3.LEFT * 2, Match.POWER_ID: Vector3.RIGHT * 2}
		view.setup(id, {2: Vector3.ZERO, 4: Vector3.LEFT, 6: Vector3.RIGHT}, [Vector3.BACK], bonuses)
		view.display(match_state.snapshot(), [], "Tideworks", 300, "", 4)
		await process_frame
		var local = view._actors[id]
		var rival = view._actors[other]
		_check(root.get_camera_3d() == local._eyes and rival._body is Model and not local._body,
				"only local camera and visible rival")
		var mine := match_state.fighters[id].outfit
		var theirs := match_state.fighters[other].outfit
		_check(rival._body.outfit == theirs and rival._tag.text == "Player " + str(other)
				and rival._arm.mesh.material == Model.sleeve(Outfit.choice(theirs, Outfit.SHIRT))
				and local._hand._sleeve.material_override == Model.sleeve(Outfit.choice(mine, Outfit.SHIRT)),
				"local sleeve and dressed opponent match each player's separate selection")
		var part: MeshInstance3D = rival._body._parts[0]
		rival._body.flash(0.32)
		var lit := part.material_overlay != null
		rival._body.flash(0)
		_check(lit and not part.material_overlay, "protection lights and clears the outfit")
		_check(view._hud.hero.display_name == ("Grubbelt" if id == 1 else "Naatjen"), "hero")
		_check(view._pickups[2].visible and local._hand.visible, "spawn equipment")
		var shell := view._bonuses[Match.SHIELD_ID]
		var power := view._bonuses[Match.POWER_ID]
		view._process(0.1)
		_check(shell.visible and power.visible and shell.position == bonuses[Match.SHIELD_ID]
				and power.position == bonuses[Match.POWER_ID], "bonus pads stay anchored while the art turns")
		var dive := match_state.snapshot()
		dive[id].shield = 2
		dive[id].underwater = true
		dive[id].swimming = true
		dive[id].air = 2
		dive[other].double_time = 8
		view.display(dive, bonuses.keys(), "Havenkom", 300, "", 4)
		var hud := view._hud
		_check(not shell.visible and not power.visible and hud._shield == 2 and hud._double == 0,
				"both pickups disappear, only the local bonus reaches the HUD")
		_check(hud._swimming and hud._submerged and hud._air > 0 and hud._air < 0.25,
				"swimming refill and low air warning")
		var boost := match_state.snapshot()
		boost[id].double_time = 9
		view.display(boost, [Match.POWER_ID], "Havenkom", 299, "", 4)
		_check(not hud._swimming and not hud._submerged and hud._air == 1 and hud._shield == 0
				and hud._double == 9 and hud._strength == 2 * hud._gun.strength()
				and shell.visible and not power.visible, "resurface, clear shield and show double soak countdown")
		var p := match_state.fighters[id]
		p.gun.collect_weapon(2)
		p.gun.water = 21
		view.display(match_state.snapshot(), [2], "Tideworks", 299, "", 4)
		_check(power.visible and hud._double == 0 and hud._strength == hud._gun.strength(),
				"server restores the token and normal strength")
		view.shot(id, 2, 3, [{"point": rival.position, "normal": Vector3.UP}], other)
		_check(not view._pickups[2].visible and local._jets[0].visible
				and view._hud.shots_left() == 7, "blaster jet, available shots and cooldown")
		var drop := view._drops[Match.DROP_ID]
		_check(drop.visible and view._pickups[4].visible and view._pickups[6].visible, "weapons and water")
		for slot in [4, 6]:
			p.gun.collect_weapon(slot)
			match_state.fighters[other].gun.collect_weapon(slot)
			view.display(match_state.snapshot(), [slot, Match.DROP_ID], "Ginkies", 298, "", 4)
			rival._process(0.05)
			var end: Vector3 = rival._arm.transform * (Vector3.UP * 0.5)
			_check(end.distance_to(rival.to_local(rival._mitt.global_position)) < 0.08
					and rival._body.outfit == theirs, "sleeve still meets mitt after weapon change")
			view.shot(id, slot, slot, [], 0)
			view.launch(slot, slot, Vector3.UP, Vector3.FORWARD * 12)
			var flight := view._flights[slot]
			flight._process(0.1)
			_check(not drop.visible and not view._pickups[slot].visible and flight._point.z < -1.0
					and (flight._point.y < 1.0) == (slot == 4), "server flight %d" % slot)
			view.burst(slot, Vector3.ZERO, Vector3.UP, id, [other])
			_check(view._flights.is_empty() and flight._burst, "single confirmed splash")
		view.launch(7, 6, Vector3.ZERO, Vector3.UP)
		var aborted := view._flights[7]
		view.burst(7, Vector3.ZERO, Vector3.ZERO, id, [])
		_check(aborted.is_queued_for_deletion() and not aborted._burst, "silent cancellation")
		p.receive_soak(5)
		view.display(match_state.snapshot(), [], "Tideworks", 297, "", 4)
		_check(not local._hand.visible and drop.visible, "hide gun on knockout, restore drop")
		p.spawn(Vector3(8, 0, 10), 1, 180)
		view.display(match_state.snapshot(), [], "Tideworks", 295, "", 4)
		_check(local.position == p.position and local._hand.visible
				and view._hud.shots_left() == 24, "snap to fresh life")
		var remaining := match_state.snapshot()
		remaining.erase(other)
		view.display(remaining, [], "Tideworks", 0, "Round over", 4)
		await process_frame
		_check(view._actors.size() == 1 and not is_instance_valid(rival)
				and view._hud._result == "Round over", "departure and result")
		view.free()
	match_state.free()
	print("Match view failures: ", failures)
	quit(1 if failures else 0)
