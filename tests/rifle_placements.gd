extends "sun_gate.gd"
## Find the pickup with gates closed and crates intact. The four high positions
## must also give a clean shot at a real guard beyond the blaster's reach.
const Gun := preload("res://player/water_pistol.gd")
const SITES := ["main", "corner_trial", "pennant_run_trial", "chalk_shaft_trial",
		"shell_breakwater_trial", "quilt_gardens_trial"]


func _run() -> void:
	for site in SITES:
		session = load("res://%s.tscn" % site).instantiate()
		root.add_child(session)
		session.set_physics_process(false)
		await _ticks(2)
		var pickup: Node3D = session.rifle
		_check(pickup != null and session._weapon_pickups.has(pickup)
				and pickup.slot == Gun.RIFLE, site + " registers rifle")
		if pickup:
			var floor_map := _walking_surface(session.player)
			var cell := _cell(pickup.global_position - Vector3.UP*0.9)
			_check(floor_map.has(cell), site + " connected to entry")
			if floor_map.has(cell):
				session.player.position = floor_map[cell] + Vector3.UP*0.01
				session._collect_weapon(1.0/60, pickup)
				_check(not pickup.visible and session.pistol.slot == Gun.RIFLE,
						site + " collect and equip")
				if session.campaign_combat:
					var distance := _long_shot()
					_check(distance > 40.0, "%s fires a clear %.1f m shot" % [site, distance])
		session.free()
	print("Rifle placement failures: ", failures)
	quit(1 if failures else 0)


func _long_shot() -> float:
	var from: Vector3 = session.player.global_position + Gun.EYE
	var longest := 0.0
	for guard in session.guards:
		var to: Vector3 = guard.splash_center()
		if from.distance_to(to) < 40:
			continue
		var aim := Basis.looking_at(to-from)
		var trace := Gun.new(session.player, 1, 1, true)
		trace.collect_weapon(Gun.RIFLE)
		var hit := trace.fire(1, 1, 1, aim)
		if hit.status == "shot" and hit.streams[0].collider == guard._zones:
			longest = maxf(longest, from.distance_to(hit.streams[0].point))
	return longest
