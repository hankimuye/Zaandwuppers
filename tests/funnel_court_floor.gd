extends "mine_floor.gd"
const Skipper := preload("res://campaign/funnel_skipper.gd")
const Zones := preload("res://campaign/korrel_zones.gd")
const STAIRS := [
	[Vector3(-25, 0, 44), Vector3(-25, 6, 30)],
	[Vector3(-34, 0, -23), Vector3(-34, 6, -9)],
	[Vector3(-35, 6, 8), Vector3(-35, 12, -6)],
	[Vector3(26, 0, -48), Vector3(26, 6, -34)],
	[Vector3(8, 0, -23), Vector3(22, 6, -23)],
]


func _run() -> void:
	if change_scene_to_file("res://funnel_court_trial.tscn") != OK:
		quit(1)
		return
	await scene_changed
	session = current_scene
	await _ticks(4)
	var reached := _survey([["Palm", "Sail"], ["Brass", "Rust"]], STAIRS,
			[Vector3(-29, 6, 0), Vector3(0, 6, -4), Vector3(28, 6, -22)])
	var missed := PackedStringArray()
	for guard in session.guards:
		if not _line_of_fire(guard, reached):
			missed.append(guard.name)
	_check(missed.is_empty(), "pistol access to all guards" if missed.is_empty() else "unreachable " + ", ".join(missed))
	_supplies(reached, [session.blaster, session.twin, session.launcher, session.rotary, session.rocket])
	await _exit_checks(reached, Vector3(0, 0.01, 61))
	_check(_blocked(), "reload closes the sluice")
	var pack = session.get_node("Encounter/Supplies/Pack7")
	_check(pack.visible and session.pistol.pack == 0, "drain pearl and waterpack are separate finds")
	session.player.global_position = pack.global_position - Vector3.UP * 0.73
	await _ticks(2)
	_check(not pack.visible and session.pistol.pack == Pistol.PACK_CAPACITY,
			"collect all six units in the spill pipe")
	var casters := 0
	for guard in session.guards:
		if guard is Skipper:
			casters += 1
			_check(guard.notice_range > 0, "local sight range for " + guard.name)
		if guard.get("partner"):
			var partner = guard.partner
			partner.soak(1)
			_check(guard.alarm_left > 0 and partner.alarm_left == 0, partner.name + " calls " + guard.name)
			guard.deflect()
			_check(partner.alarm_left > 0, guard.name + " calls " + partner.name)
	_check(casters == 11, "eleven storm casters")
	print("Funnel Court failures ", failures)
	quit(1 if failures else 0)


# Trace the real sight ray and muzzle from the connected surface, with
# all crates intact. The torso alone is insufficient to stop a storm.
func _line_of_fire(guard, reached: Dictionary) -> bool:
	var target: Vector3 = guard.splash_center()
	if guard is Skipper:
		target = guard.global_position + Vector3.UP * 0.53
	for metres in [6, 4, 8, 2]:
		for i in 12:
			var candidate: Vector3 = target + Vector3.RIGHT.rotated(Vector3.UP, TAU * i / 12) * metres
			for floor_y in [0, 6, 12]:
				candidate.y = floor_y
				var feet: Vector3 = reached.get(_cell(candidate), Vector3.INF)
				if not feet.is_finite():
					continue
				var eye := feet + Pistol.EYE
				var jet: Dictionary = session.pistol._stream(eye, Basis.looking_at(target - eye),
						Pistol.WEAPONS[Pistol.STARTER].reach, 0)
				if jet.collider is Zones and jet.collider.get_parent() == guard:
					if not guard is Skipper or jet.collider.zone(jet.shape) == Zones.Zone.BASE:
						return true
	return false


func _blocked() -> bool:
	var start := Transform3D(Basis.IDENTITY, Vector3(0, 0.02, 39))
	return session.player.test_move(start, Vector3.FORWARD * 4)


func _locked() -> void:
	_check(_blocked(), "closed sluice from the entrance apron")
	_check(session.get_node("Courtyard/SpiralPump")._startup == 0, "dry pump waits for the key")


func _running() -> void:
	var gate = session.get_node("Courtyard/Sluice")
	var pump = session.get_node("Courtyard/SpiralPump")
	var opening: float = gate.open_amount
	var angle: float = pump._rotor.rotation.z
	_check(opening > 0 and opening < 1 and angle < 0, "key and both levers start the mechanisms")
	session._pause(true)
	await _ticks(28)
	_check(gate.open_amount == opening and pump._rotor.rotation.z == angle, "pause stops both")
	session._pause(false)
	await _ticks(72)
	_check(is_equal_approx(gate.open_amount, 1.0) and not _blocked(), "sluice is passable")
	_check(pump._rotor.rotation.z < angle, "wheel keeps turning")
