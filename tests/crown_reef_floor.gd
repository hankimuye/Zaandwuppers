extends "mine_floor.gd"
const Skipper := preload("res://campaign/funnel_skipper.gd")
const Bearer := preload("res://campaign/inkel.gd")
const Zones := preload("res://campaign/korrel_zones.gd")
const STAIRS := [
	[Vector3(-31, 0, 36), Vector3(-31, 6, 22)],
	[Vector3(-43, 6, 8), Vector3(-43, 12, -6)],
	[Vector3(36, 0, -2), Vector3(36, 6, -16)],
	[Vector3(28, 6, -21), Vector3(28, 12, -35)],
	[Vector3(0, 6, -21), Vector3(0, 12, -35)],
	[Vector3(-11, 0, -31), Vector3(-11, 6, -17)],
	[Vector3(0, 6, -59), Vector3(14, 12, -59)],
	# The closed north barrier covers the last half metre of this stair.
	# Check the join with the causeway separately once both bars lower.
	[Vector3(0, 3.0 / 14.0, 15.5), Vector3(0, 6, 2)],
]


func _run() -> void:
	if change_scene_to_file("res://crown_reef_trial.tscn") != OK:
		quit(1)
		return
	await scene_changed
	session = current_scene
	await _ticks(4)
	var reached := _survey([["Pearl", "Foam"], ["Mint", "Flute"]], STAIRS,
			[Vector3(-6, 6, -9), Vector3(0, 6, -10)])
	_check(reached.has(_cell(Vector3(-6, 6, -46))) and reached.has(_cell(Vector3(-6, 12, -46))),
			"crypt and summit both accessible below the crown")
	var missed := PackedStringArray()
	for guard in session.guards:
		if not _line_of_fire(guard, reached):
			missed.append(guard.name)
	_check(missed.is_empty(), "pistol access to every guard, including bases and exposed flanks"
			if missed.is_empty() else "unreachable " + ", ".join(missed))
	_supplies(reached, [session.blaster, session.twin, session.launcher, session.rotary, session.rocket])
	await _exit_checks(reached, Vector3(50.5, 0.01, 60))
	_check(_closed(), "reload lowers the piers and both pearls and closes the banks")
	await _alarms()
	print("Crown Reef failures ", failures)
	quit(1 if failures else 0)


# Require a damaging line around each raised shell and a base hit for each
# caster. Test the real muzzle path, with breakable cover still in place.
func _line_of_fire(guard, reached: Dictionary) -> bool:
	var target: Vector3 = guard.splash_center()
	if guard is Skipper:
		target = guard.global_position + Vector3.UP * 0.53
	for metres in [6, 4, 8, 2]:
		for i in 12:
			var spot: Vector3 = target + Vector3.RIGHT.rotated(Vector3.UP, TAU * i / 12) * metres
			for floor_y in [0, 6, 12]:
				spot.y = floor_y
				var feet: Vector3 = reached.get(_cell(spot), Vector3.INF)
				if not feet.is_finite():
					continue
				var eye := feet + Pistol.EYE
				var jet: Dictionary = session.pistol._stream(eye, Basis.looking_at(target - eye),
						Pistol.WEAPONS[Pistol.STARTER].reach, 0)
				if not jet.collider is Zones or jet.collider.get_parent() != guard:
					continue
				var zone: int = jet.collider.zone(jet.shape)
				if zone != Zones.Zone.SHELL and (not guard is Skipper or zone == Zones.Zone.BASE):
					return true
	return false


func _alarms() -> void:
	var casters := 0
	var bearers := 0
	var pairs := 0
	for guard in session.guards:
		if guard is Skipper:
			casters += 1
			_check(guard.notice_range > 0, "local sight range for " + guard.name)
		if guard is Bearer:
			bearers += 1
		var partner = guard.get("partner")
		if partner:
			pairs += 1
			var waiting: bool = guard.alarm_left == 0
			partner.soak(1)
			_check(waiting and guard.alarm_left > 0, partner.name + " calls " + guard.name)
	_check(casters == 8 and bearers == 5 and pairs == 6,
			"eight casters, five shell bearers and six mixed patrols")
	# A hit may have alerted other nearby Korrels. Start with a fresh patrol
	# to check the reverse calls independently.
	reload_current_scene()
	await scene_changed
	session = current_scene
	await _ticks(4)
	for guard in session.guards:
		var partner = guard.get("partner")
		if partner:
			var waiting: bool = partner.alarm_left == 0
			guard.deflect()
			_check(waiting and partner.alarm_left > 0, guard.name + " calls " + partner.name)


# Sweep the movement capsule just beside the final stair. A single stop
# on the far bank cannot pass the two short approach checks.
func _blocked(from_north: bool, distance := 2.0) -> bool:
	var shape := session.player.get_node("Capsule") as CollisionShape3D
	var sweep := PhysicsShapeQueryParameters3D.new()
	sweep.shape = shape.shape
	sweep.collision_mask = STATIC_MASK
	var start := Vector3(5, 0.02, 15 if from_north else 37)
	sweep.transform = Transform3D(Basis.IDENTITY, start + shape.position)
	sweep.motion = (Vector3.BACK if from_north else Vector3.FORWARD) * distance
	return root.world_3d.direct_space_state.cast_motion(sweep)[0] < 1.0


func _floor_at(z: float) -> bool:
	var ray := PhysicsRayQueryParameters3D.create(Vector3(0, 0.4,z), Vector3(0, -0.2,z), 1)
	var hit := root.world_3d.direct_space_state.intersect_ray(ray)
	var expected := maxf(0.0, 16.0 - z) * 6.0 / 14.0
	return not hit.is_empty() and hit.normal.y > 0.9 and absf(hit.position.y - expected) < 0.02


func _closed() -> bool:
	return session.get_node("Courtyard/Crown").open_amount == 0.0 \
			and session.get_node("Courtyard/Causeway").open_amount == 0.0 \
			and _blocked(true) and _blocked(false) and not _floor_at(26)


func _locked() -> void:
	_check(_closed(), "crown waits and both banks block the open lagoon")


func _running() -> void:
	# Return to cover while inspecting the bridge instead of waiting
	# under fire on the exposed crown.
	session.player.global_position = Vector3(0, 0.01, 61)
	var crown = session.get_node("Courtyard/Crown")
	var bridge = session.get_node("Courtyard/Causeway")
	var height: float = crown._pearls.position.y
	var opening: float = bridge.open_amount
	_check(crown.open_amount > 0 and crown.open_amount < 1 and opening > 0 and opening < 1,
			"key starts the crown and causeway together")
	_check(bridge._piers.front().position.y > bridge._piers.back().position.y,
			"the north end rises first")
	session._pause(true)
	await _ticks(24)
	_check(crown._pearls.position.y == height and bridge.open_amount == opening,
			"pause holds the pearls and causeway")
	session._pause(false)
	await _ticks(55)
	_check(crown.open_amount == 1 and bridge.open_amount < 1 and _blocked(true) and _blocked(false)
			and not _floor_at(26), "both banks remain shut until the last tread rises")
	await _ticks(36)
	_check(bridge.open_amount == 1 and not _blocked(true, 22) and not _blocked(false, 22),
			"capsule clears the finished causeway from either bank")
	var level := true
	for i in ceili(21.0 / CELL):
		if not _floor_at(15.5 + (i + 0.5) * CELL):
			level = false
			break
	_check(level, "continuous floor from the stair foot to the far bank")
