extends SceneTree
## Hit poses use the encounter clock, including patrol, committed attacks and pause.
var failures := 0
var checks := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
	print("PASS " if ok else "FAIL ", label)


func _wait(frames: int) -> void:
	for i in frames:
		await physics_frame


func _run() -> void:
	change_scene_to_file("res://sun_gate_trial.tscn")
	await scene_changed
	await _wait(20)
	var guard = current_scene.guards[0]
	var view = guard._model
	var start: Vector3 = guard.position
	guard.soak(1)
	await _wait(4)
	var peak: Transform3D = view._head.transform
	_check(start != guard.position and absf(view._head.rotation.z) > 0.1
			and current_scene.guards[1]._model._head.transform == Transform3D.IDENTITY,
			"only the struck Korrel recoils, without breaking stride")
	current_scene._pause(true)
	await _wait(18)
	_check(view._head.transform == peak, "pause holds the impact pose")
	current_scene._pause(false)
	await _wait(16)
	_check(view._head.transform.is_equal_approx(Transform3D.IDENTITY), "patrol pose fully recovers")

	current_scene.player.position = guard.position + Vector3(0, 0.01, 5)
	var release: float = guard.REST + guard.WARNING + guard.RELEASE
	for i in 210:
		if guard._time >= release - 0.06:
			break
		await physics_frame
	guard.soak(1)
	await _wait(4)
	_check(guard.sand.visible and guard._time < release + 0.025
			and absf(view._head.rotation.z) > 0.1, "Korrel throws on time during recoil")
	var origin: Vector3 = view.release_point()
	var zones: Transform3D = guard._zones.global_transform
	view.advance_hit(0.07)
	_check(view.release_point() == origin and guard._zones.global_transform == zones,
			"recoil leaves release point and hit zones unchanged")
	guard.soak(1)
	await _wait(32)
	_check(guard.sleeping and view._pool.visible and not view._open.visible
			and view._head.transform.is_equal_approx(Transform3D.IDENTITY),
			"sleep settles a pending hit")

	change_scene_to_file("res://drulepuul_trial.tscn")
	await scene_changed
	guard = current_scene.guards[0]
	view = guard._model
	current_scene.player.position = Vector3(0, 0.01, 7.2)
	await _wait(46)
	var wind: float = guard.sand.wind
	var heading: Vector3 = guard.sand.direction
	guard.soak(1)
	await _wait(4)
	_check(guard.winding_up and guard.sand.wind > wind and absf(view._head.rotation.x) > 0.12,
			"Drulepuul rocks back as the warning continues")
	for i in 90:
		if guard.sand.rushing:
			break
		await physics_frame
	start = guard.position
	guard.soak(1)
	await _wait(4)
	_check(guard.position.distance_to(start) > 0.15 and guard.sand.direction == heading
			and absf(view._head.rotation.x) > 0.12, "second hit preserves rush speed and heading")
	await _wait(40)
	_check(current_scene.drowsiness == 15 and guard._recover > 0.0, "rush still lands once")
	print("Hit reaction ", checks - failures, "/", checks)
	quit(1 if failures else 0)
