@abstract
extends SceneTree
## Staged single-guard checks. Only advance when the test requests a tick.
const TICK := 1.0 / 60.0
var checks := 0
var failures := 0
var game


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	checks += 1
	failures += int(not ok)
	print("PASS " if ok else "FAIL ", label)


func _load_trial(trial: PackedScene, mode: int) -> void:
	if game:
		game.free()
	game = trial.instantiate()
	game.difficulty = mode
	root.add_child(game)
	game.set_physics_process(false)
	await physics_frame


func _step(count := 1) -> void:
	for i in count:
		game._physics_process(TICK)
		await physics_frame


func _until(phase: int, limit: int) -> int:
	for i in limit:
		if game.guards[0].phase == phase:
			return i
		await _step()
	return -1


func _trace(start: Vector3, at: Vector3) -> int:
	var ray := PhysicsRayQueryParameters3D.create(start, at, 4)
	ray.collide_with_areas = true
	ray.collide_with_bodies = false
	var contact := root.world_3d.direct_space_state.intersect_ray(ray)
	if contact.get("collider") == game.guards[0]._zones:
		return game.guards[0]._zones.zone(contact.shape)
	return -1


func _shoot(at: Vector3) -> void:
	game._aim = Basis.looking_at(at - game.eyes.global_position)
	game._sequence += 1
	game._act(&"fire")


@abstract func _run() -> void
