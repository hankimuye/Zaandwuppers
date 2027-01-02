extends SceneTree
## Exercise the same presentation with a host or a guest as local player.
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
	var match_state := Match.new()
	root.add_child(match_state)
	for id in [1, 142]:
		match_state.join(id, "Player " + str(id), int(id == 142))
		var player := match_state.fighters[id]
		player.spawn(Vector3(0, 0, 5 if id == 1 else -5), 1, 1)
	for id in [1, 142]:
		var other: int = 142 if id == 1 else 1
		var view := View.new()
		root.add_child(view)
		view.setup(id, {2: Vector3.ZERO})
		view.display(match_state.snapshot(), [], "Tideworks", 300, "", 4)
		await process_frame
		var local = view._actors[id]
		var rival = view._actors[other]
		_check(root.get_camera_3d() == local._eyes and rival._body.mesh is CapsuleMesh,
				"only local camera and visible rival")
		_check(view._hud.hero.display_name == ("Grubbelt" if id == 1 else "Naatjen"), "hero")
		_check(view._pickups[2].visible and local._hand.visible, "spawn equipment")
		var p := match_state.fighters[id]
		p.gun.collect_weapon(2)
		p.gun.water = 21
		view.display(match_state.snapshot(), [2], "Tideworks", 299, "", 4)
		view.shot(id, 2, 3, [{"point": rival.position, "normal": Vector3.UP}], other)
		_check(not view._pickups[2].visible and local._jets[0].visible
				and view._hud.shots_left() == 7, "blaster jet, available shots and cooldown")
		p.receive_soak(5)
		view.display(match_state.snapshot(), [], "Tideworks", 297, "", 4)
		_check(not local._hand.visible, "hide gun on knockout")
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
