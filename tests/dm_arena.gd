extends "sun_gate.gd"
## Walk the same 0.25 m grid and movement capsule used for solo level checks.
const Arena := preload("res://deathmatch/arena.gd")
const Gun := preload("res://player/water_pistol.gd")


func _has_screen(arena: Arena, start: Vector3) -> bool:
	var space := arena.get_world_3d().direct_space_state
	for other in arena.starts:
		if other == start:
			continue
		var ray := PhysicsRayQueryParameters3D.create(start + Gun.EYE, other + Gun.EYE, STATIC_MASK)
		if not space.intersect_ray(ray).is_empty():
			return true
	return false


func _refill(player: CharacterBody3D, vat: StaticBody3D, floor_map: Dictionary) -> bool:
	var gun := Gun.new(player, 1, 1, true, true)
	gun.water = 0
	for approach in DIRECTIONS:
		var stand: Vector3 = vat.position + approach
		if not floor_map.has(_cell(stand)):
			continue
		player.position = stand + Vector3.UP * 0.01
		var to: Vector3 = vat.position + Vector3.UP * vat.water_y - player.position - Gun.EYE
		var aim := Basis.looking_at(to)
		gun.update_dip(Gun.DIP_SECONDS, aim)
		if gun.source == vat and gun.submerged:
			return gun.refill(1, 1, 1, aim) == gun.capacity and vat.remaining == -1
	return false


func _check_weapons(arena: Arena, reached: Dictionary) -> void:
	for slot: int in Gun.WEAPONS:
		if slot != Gun.STARTER:
			_check(arena.pickups.has(slot) and reached.has(_cell(arena.pickups[slot])),
					"reachable weapon " + str(slot))


func _run() -> void:
	var yard := preload("res://main.tscn").instantiate()
	var player: CharacterBody3D = yard.get_node("Player")
	yard.remove_child(player)
	yard.free()
	root.add_child(player)
	for layout in 2:
		var arena := Arena.new()
		arena.variant = layout
		root.add_child(arena)
		player.position = arena.starts[0]
		await _ticks(2)
		for out: Vector3 in DIRECTIONS:
			var start := out * (23 if out.x else 20) + Vector3.UP * 7
			var shot := PhysicsRayQueryParameters3D.create(start, start + out * 4, Gun.SOLIDS)
			var blocked := player.test_move(Transform3D(Basis.IDENTITY, start), out * 4)
			_check(blocked and arena.get_world_3d().direct_space_state.intersect_ray(shot).is_empty(),
					"boosted capsule stays in, shots pass above wall " + str(out))
		var reached := _walking_surface(player)
		var area := reached.size() * CELL * CELL
		_check(area > 1500, "%s %.2f m² connected standing area" % [arena.level_id, area])
		_check(arena.starts.size() >= 10, "spare starts for eight players")
		for start in arena.starts:
			var separate := true
			for other in arena.starts:
				if start != other and start.distance_to(other) < 3.0:
					separate = false
			_check(separate and reached.has(_cell(start)) and _has_screen(arena, start),
					"connected start with a screened alternative at " + str(start))
		_check_weapons(arena, reached)
		_check(arena.vats.size() == 4, "four renewable barrels")
		for vat in arena.vats:
			_check(_refill(player, vat, reached), "dip and fill at " + str(vat.position))
		for i in range(0, arena.stairs.size(), 2):
			var foot := arena.stairs[i]
			var crest := arena.stairs[i+1]
			var climb := (crest - foot) * Vector3(1, 0, 1)
			player.position = foot - climb.normalized() * 0.6 + Vector3.UP * 0.01
			player.velocity = Vector3.ZERO
			for j in ceili((climb.length()+2.65)*60/player.RUN_SPEED):
				await physics_frame
				player.simulate(Vector2(climb.x, climb.z).normalized(), true, false, 1.0/60)
			_check(player.position.y > crest.y - 0.05 and (player.position - crest).dot(climb) > 0,
					"run to landing above " + str(foot))
		_check(reached.has(_cell(Vector3.ZERO)) and reached.has(_cell(Vector3(0, 3, 0))) == (layout == 1),
				"central lane with upper crossing only on Breakwater")
		if layout == 0:
			await _cross_tunnel(player, [Vector3(17, 0, -18.75), Vector3(4, -4, -18.75),
					Vector3(4, -4, 0), Vector3(-4, -4, 0), Vector3(-4, -4, 18.75),
					Vector3(-17, 0, 18.75)])
		else:
			await _cross_tunnel(player, [Vector3(-20, 0, -14), Vector3(-20, -4, -3),
					Vector3(0, -4, -3), Vector3(0, -4, 3), Vector3(20, -4, 3),
					Vector3(20, 0, 14)])
		arena.free()
	print("Arena failures: ", failures)
	quit(1 if failures else 0)


# Probe in vessel coordinates so a reversed mooring gets the same checks.
# At full eye height the low working deck offers an exposed firing lane.
func _check_kotter(boat: StaticBody3D) -> void:
	var space := boat.get_world_3d().direct_space_state
	for probe: Vector2 in [Vector2(-3.6, 2.45), Vector2(0, 0.6), Vector2(5.2, 0.86),
			Vector2(0, 2.45), Vector2(0, -1.84)]:
		var centre := Vector3(probe.x, probe.y, 0)
		var ray := PhysicsRayQueryParameters3D.create(boat.to_global(centre - Vector3.BACK*2.39),
				boat.to_global(centre + Vector3.BACK*2.39), Gun.SOLIDS)
		var hit := space.intersect_ray(ray)
		if probe.y < 0 or (probe.x == 0 and probe.y > 2):
			_check(hit.is_empty(), "%s clear passage at %s" % [boat.name, probe])
		else:
			_check(hit.get("collider") == boat, "%s stops a jet at %s" % [boat.name, probe])


# Use an independent street-to-street line, so moving a stair or blocking a
# landing fails here even if a different way around still reaches the pickups.
func _cross_tunnel(player: CharacterBody3D, waypoints: Array, back: Array = []) -> void:
	if back.is_empty():
		back = waypoints.duplicate()
		back.reverse()
	for route: Array in [waypoints, back]:
		player.position = route[0] + Vector3.UP*0.01
		player.velocity = Vector3.ZERO
		player.rotation.y = 0
		for target: Vector3 in route.slice(1):
			var dry := true
			for i in ceili(60 * (player.position.distance_to(target)/5.0 + 1.0)):
				var to := target - player.position
				if to.length() < 0.25:
					break
				await physics_frame
				var direction := Vector2(to.x, to.z).normalized()
				player.simulate(direction, true, false, 1.0/60)
				dry = dry and not player.swimming
			var ok := dry and target.distance_to(player.position) < 0.25
			_check(ok, "dry run to %s from %s, reached %s" % [target, route[0], player.position])
			if not ok:
				break
