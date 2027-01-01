extends SceneTree
## Inspect the actual campaign roster after filtering, before any guard can move.
const Campaign := preload("res://campaign/island_run.gd")
const Sentry := preload("res://campaign/patrolling_korrel.gd")
const Watch := preload("res://campaign/korrel_watch.gd")
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		print("FAIL ", label)


func _clear(session, sentry: Sentry, at: Vector3, items: Array) -> String:
	# Leave standing room around pickups and steer clear of the player's start.
	var sight: float = sentry.notice_range * Watch.SETTINGS[Watch.Difficulty.HARD].vision
	if at.distance_to(session.player.global_position) < sight + 2.0:
		return "spawn"
	for item in items:
		if item and at.distance_to(item.global_position) < 1.6:
			return item.name
	for guard in session.guards:
		if guard != sentry and at.distance_to(guard.global_position) < 3.1:
			return guard.name
	var space := sentry.get_world_3d().direct_space_state
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = sentry._collider.shape
	query.collision_mask = 1 | 2 | 32
	query.transform = Transform3D(Basis.IDENTITY, at + sentry._collider.position + Vector3.UP * 0.02)
	if not space.intersect_shape(query, 1).is_empty():
		return "scenery"
	for offset: Vector3 in [Vector3.ZERO, Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]:
		var foot := at + offset * sentry._shape.radius
		var ray := PhysicsRayQueryParameters3D.create(foot + Vector3.UP * 0.11, foot - Vector3.UP * 0.11, 1)
		var hit := space.intersect_ray(ray)
		if hit.is_empty() or hit.normal.y < 0.99 or absf(hit.position.y - at.y) > 0.02:
			return "floor"
	return ""


func _pace(session, guard: Sentry) -> String:
	var items: Array = session.supplies.get_children() + session._weapon_pickups + session._vats
	items.append_array(session.objective.get_node("Treasures").get_children())
	for key in ["GalleryKey", "ExitKey"]:
		items.append(session.objective.get_node_or_null(key))
	var beat := Vector3(guard.beat.x, 0, guard.beat.y)
	var steps := maxi(1, ceili(beat.length() / 0.25))
	for i in steps + 1:
		var problem := _clear(session, guard, guard.global_position + beat * i / steps, items)
		if problem:
			return problem
	return ""


func _partner(session, guard: Sentry) -> bool:
	for ally in session.guards:
		if ally == guard or not ally is Sentry or ally.squad != guard.squad:
			continue
		if ally.minimum_difficulty > guard.minimum_difficulty:
			continue
		if absf(guard.position.y - ally.position.y) <= Watch.HEIGHT_TOLERANCE \
				and guard.position.distance_to(ally.position) <= Watch.CALL_RANGE and guard.sees(ally.splash_center()):
			return true
	return false


func _run() -> void:
	for slot in Campaign.LEVELS:
		var counts := []
		var expected := [0, 0, 0]
		for mode in [Watch.Difficulty.EASY, Watch.Difficulty.MEDIUM, Watch.Difficulty.HARD]:
			var level = Campaign.LEVELS[slot].instantiate()
			level.difficulty = mode
			root.add_child(level)
			level.set_physics_process(false)
			await physics_frame
			var total: int = level.guards.size()
			counts.append(total)
			var label := "%s mode %d " % [level.name, mode]
			_check(level.objective.totals().kills == total, label + "score matches active guards")
			_check(level.watch.get_child_count() == total, label + "watch matches active guards")
			for guard in level.guards:
				var minimum: int = guard.minimum_difficulty if guard is Sentry else 0
				_check(minimum <= mode, label + guard.name)
				if mode != Watch.Difficulty.HARD:
					continue
				for tier in range(minimum, 3):
					expected[tier] += 1
				if minimum > 0:
					var problem := _pace(level, guard)
					_check(problem.is_empty(), label + guard.name + " " + problem)
					if not guard.squad.is_empty():
						_check(_partner(level, guard), label + guard.name + " can call a squadmate")
			level.free()
		_check(counts == expected, "all available guards for slot %d" % slot)
		_check(counts[0] < counts[1] and counts[1] < counts[2], "increasing counts for slot %d" % slot)
		print("Slot ", slot, "  ", counts)
	print("Difficulty roster failures: ", failures)
	quit(1 if failures else 0)
