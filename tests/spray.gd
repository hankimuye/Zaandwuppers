extends SceneTree
## Check the shape of the cosmetic water separately from the confirmed hit.
const Spray := preload("res://player/spray.gd")
const Pistol := preload("res://player/water_pistol.gd")
const TICK := 1.0 / 60.0
const TIP := Pistol.MUZZLE * 0.3
const TARGET := Vector3(0, 0, -7)
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
	print("PASS " if ok else "FAIL ", label)


func _sweep(direction: float) -> void:
	var spray := Spray.new()
	root.add_child(spray)
	spray.show_shot(TIP, TARGET, Vector3.BACK, 1, Transform3D.IDENTITY, Pistol.ROTARY)
	var pulse := spray._pulses[0]
	var aim := Transform3D.IDENTITY
	for i in 5:
		aim.basis = Basis(Vector3.UP, direction * 0.04 * (i + 1))
		spray.advance(TICK, aim * TIP, aim, Pistol.ROTARY)
	var head := pulse.position_at(pulse.time)
	var tail := pulse.position_at(0.0)
	var middle := pulse.position_at(pulse.time * 0.5)
	var line := TIP.lerp(TARGET, (head.z - TIP.z) / (TARGET.z - TIP.z))
	_check(tail.is_equal_approx(aim * TIP) and is_equal_approx(head.x, line.x) and head.y > line.y,
			"a turn moves the fresh water while the leading water stays on course")
	var chord := tail.lerp(head, (middle.z - tail.z) / (head.z - tail.z))
	_check((middle.x - chord.x) * direction > 0.003 and spray._drops.visible_instance_count > 0,
			"the jet bends with the sweep and sheds drops")
	var released := pulse.last_target
	aim.basis = Basis(Vector3.UP, -direction * 0.27)
	for i in 2:
		spray.advance(TICK, aim * TIP, aim, Pistol.ROTARY)
	_check(pulse.last_target == released and pulse.position_at(pulse.flight).is_equal_approx(TARGET),
			"reversing aim after release cannot pull the first splash off its target")
	spray.free()


func _run() -> void:
	_sweep(-1.0)
	_sweep(1.0)
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var session = current_scene
	session.player.position = session.rotary.position - Vector3.UP * 0.89
	for i in 3:
		await physics_frame
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	root.push_input(click)
	for i in 9:
		await physics_frame
	var spray: Spray = session.spray
	_check(session.pistol.water == 10 and spray._pulses.size() == 2,
			"the next rotary shot does not erase the previous one")
	var age := spray._pulses[0].time
	root.focus_exited.emit()
	for i in 15:
		await physics_frame
	_check(session.paused and spray._pulses[0].time == age, "pause freezes the airborne water")
	click.pressed = false
	root.push_input(click)
	var key := InputEventKey.new()
	key.physical_keycode = KEY_ESCAPE
	key.pressed = true
	root.push_input(key)
	key.physical_keycode = KEY_1
	root.push_input(key)
	await physics_frame
	_check(session.pistol.slot == 1 and spray._pulses[-1].detached,
			"a weapon switch leaves the existing water behind")
	for i in 15:
		await physics_frame
	_check(not spray.visible and spray._pulses.is_empty() and spray._drops.visible_instance_count == 0
			and spray._water.get_surface_count() == 0 and session.pistol.water == 10,
			"both trails fade without spending extra water")
	session.eyes.look_at(session.korrels[0].position + Vector3.UP * 0.55)
	click.pressed = true
	root.push_input(click)
	click.pressed = false
	root.push_input(click)
	await physics_frame
	session.eyes.look_at(session.korrels[1].position + Vector3.UP * 0.55)
	for i in 14:
		await physics_frame
	_check(session.korrels[0]._soak == 1 and session.korrels[1]._soak == 0 and session.pistol.water == 9,
			"turning across a second Korrel does not transfer or duplicate a pistol hit")
	session.player.position = session.twin.position - Vector3.UP * 0.89
	for i in 3:
		await physics_frame
	session.eyes.look_at(Vector3(-0.25, 0.54, 0.55))
	click.pressed = true
	root.push_input(click)
	await physics_frame
	var other: Spray = session.second_spray
	_check(spray.visible and other.visible and spray._pulses[0].first_tip != other._pulses[0].first_tip
			and session.pistol.water == 6, "the double barrel emits two independent streams for a single charge")
	print("ZA-04F.1 spray failures: ", failures)
	quit(0 if failures == 0 else 1)
