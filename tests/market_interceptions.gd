extends "campaign_run.gd"
## Start just outside each watched lane. Run into view with all guards
## present, then look for an ally moving to cover the opposite end.
const LANES := {
	"bucket_bazaar": [[Vector3(4, 0, -23), Vector3(4, 0, -5)]],
	"kiln_steps": [
		[Vector3(-39, 6, -5), Vector3(-40, 6, -18)],
		[Vector3(27, 9, -30), Vector3(17, 9, -30)],
	],
}


func _cross(level: String, mode: int, start: Vector3, end: Vector3) -> void:
	game = load("res://%s_trial.tscn" % level).instantiate()
	game.difficulty = mode
	var heading := start.direction_to(end)
	player = game.get_node("Player")
	player.position = start - heading * 4 + Vector3.UP * 0.01
	player.rotation.y = atan2(-heading.x, -heading.z)
	root.add_child(game)
	await physics_frame
	_key(KEY_SHIFT, true)
	_key(KEY_W, true)
	var helper: Node3D
	var origin := Vector3.ZERO
	var moved := false
	for i in 150:
		await physics_frame
		if not helper:
			helper = game.watch._posts.get(end)
			if helper:
				origin = helper.position
		elif helper.position.distance_to(origin) > 0.35:
			moved = true
	_key(KEY_W, false)
	_key(KEY_SHIFT, false)
	var label := "%s mode %d to %s" % [level, mode, end]
	_check((player.position - start).dot(heading) > 4, label + " run through")
	_check((helper == null if mode == 0 else moved), label + " interception")
	print(label, " cover ", helper.name if helper else "none")
	game.free()


func _run() -> void:
	for level: String in LANES:
		for lane in LANES[level]:
			for mode in 3:
				await _cross(level, mode, lane[0], lane[1])
	quit(1 if failed else 0)
