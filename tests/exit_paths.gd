extends "campaign_run.gd"
## Staged, live final approaches. Spawn at the real pickup, then at the
## last junction. Share the rest of the walk with the full combat routes.
const PATHS := {
	"bucket_bazaar": [Vector3(0, 0, 34), [4.5, 24], [5, 13], [12.75, 13]],
	"pennant_run": [Vector3(-20, 0, 25), [-12, 21], [-12, -5], [1, -5], [25, -5], [34.25, -5]],
	"rattleworks": [Vector3(0, 6, -7), [-17, -7], [-17, -27], [-13, -31], [-9, -31], [-9, -36.75]],
	"reed_locks": [Vector3(0, 0, 38), [-4, 45], [-26, 45], [-33, 40], [-39, 39.4], [-46, 38.5], [-46, 43.75]],
	"bell_foundry": [Vector3(0, 0, 32), [0, 49], [16, 49], [16, 43.25]],
	"crown_reef": [Vector3(0, 0, 38), [5, 41], [9, 49], [31, 49], [44, 46], [50.75, 46], [50.75, 60], [47.25, 60]],
}


static func finish(driver, level: String) -> void:
	for point in PATHS[level].slice(1):
		await driver._go(point[0], point[1])


func _run() -> void:
	for level in PATHS:
		game = load("res://%s_trial.tscn" % level).instantiate()
		game.difficulty = 1
		root.add_child(game)
		player = game.player
		eyes = game.eyes
		await _wait(4)
		var spawn := player.global_position
		var goal = game.objective
		player.global_position = goal.get_node("GalleryKey").global_position - Vector3.UP * 1.14
		await _wait(65)
		_check(goal.has_key and game.gate.is_open(), level + " real pickup opens the exit")
		_check(spawn.distance_to(game.gate.global_position) > 15.0, level + " finish away from start")
		player.velocity = Vector3.ZERO
		player.global_position = PATHS[level][0] + Vector3.UP * 0.01
		await _wait(4)
		var before := throws
		await finish(self, level)
		_check(goal.complete and throws > before, level + " finish under fire")
		print(level, " exit reached, sand attacks on approach ", throws - before)
		game.free()
		last_sand.clear()
		peak = 0
	quit(1 if failed else 0)
