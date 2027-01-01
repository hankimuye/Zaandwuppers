extends "sun_gate.gd"
## Optional route audit on Hard, with intact crates, guards and closed doors.
const MAPS := ["sun_gate", "bucket_bazaar", "kiln_steps", "pennant_run", "sandglass",
		"chalk_shaft", "rattleworks", "whispering_forks", "lantern_vault", "stien",
		"bell_foundry", "funnel_court", "crown_reef"]
const PASSAGES := {
	"sun_gate": [Vector3(-11, 0, 32.5), Vector3(-17.5, 0, 39.5)],
	"chalk_shaft": [Vector3(0, 0, -41)],
}


func _key(code: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = down
	root.push_input(event)


# Approach standing, crawl through and release C under the lintel. The motor
# must keep the player low until there is headroom, in either direction.
func _pass(start: Vector3, end: Vector3, label: String) -> void:
	var actor = session.player
	actor.position = start + Vector3.UP * 0.01
	actor.velocity = Vector3.ZERO
	actor.rotation.y = atan2(start.x - end.x, start.z - end.z)
	await _ticks(2)
	_key(KEY_W, true)
	await _ticks(56)
	var middle := start.lerp(end, 0.5)
	_check(actor.position.distance_to(end) > middle.distance_to(end), label + " blocked standing")
	_key(KEY_C, true)
	await _ticks(36)
	_key(KEY_C, false)
	await _ticks(4)
	_check(actor.crawling and actor.position.distance_to(middle) < 1.55,
			label + " stays low on early release")
	for i in 145:
		if actor.position.distance_to(end) < 0.22:
			break
		await physics_frame
	_key(KEY_W, false)
	await _ticks(12)
	_check(not actor.crawling and actor.position.distance_to(end) < 0.4,
			label + " stands clear of the lintel")


func _cache(level: String, reached: Dictionary, feet: Vector3) -> void:
	var starts: Array = PASSAGES[level]
	for start: Vector3 in starts:
		_check(reached.has(_cell(start)), level + " walk to " + str(start))
	_check(not reached.has(_cell(feet)), level + " unreachable standing")
	session.set_physics_process(true)
	await _pass(starts.front(), feet, level + " entry")
	await _pass(feet, starts.back(), level + " exit")
	session.set_physics_process(false)
	var result: Dictionary = session.objective.results()
	_check(result.secrets == 1 and result.treasure == 1, level + " crawl secret and pearl")


func _run() -> void:
	for level in MAPS:
		session = load("res://%s_trial.tscn" % level).instantiate()
		session.difficulty = session.Watch.Difficulty.HARD
		root.add_child(session)
		session.set_physics_process(false)
		await _ticks(2)
		var reached := _walking_surface(session.player)
		var goal = session.objective
		var pearls: Array = goal.get_node("Treasures").get_children()
		_check(pearls.size() == 4, level + " has four pearls")
		var anchors: Array = session.guards + session.supplies.get_children() + pearls
		anchors.append_array(session._weapon_pickups + session._vats)
		for pearl in pearls.slice(2):
			var label: String = level + " " + pearl.name
			var at: Vector3 = pearl.global_position
			var feet := at - Vector3.UP * 0.75
			var distance := 99.0
			for other in anchors:
				if other != pearl:
					distance = minf(distance, at.distance_to(other.global_position))
			_check(distance > 1.6, label + " clear of guards, supplies and other pearls")
			if pearl.name == &"PearlCrawl":
				await _cache(level, reached, feet)
				continue
			_check(reached.has(_cell(feet)), label + " reachable on foot")
			var count: int = goal.results().treasure
			goal.advance(0.0, feet, feet, session.gate)
			goal.advance(0.0, feet, feet, session.gate)
			_check(goal.results().treasure == count + 1 and not pearl.visible, label + " scores once")
		session.free()
	print("Pearl trail failures: ", failures)
	quit(0 if failures == 0 else 1)
