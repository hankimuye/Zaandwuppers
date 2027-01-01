extends SceneTree
## Staged contact tests. See drulepuul_run.gd for continuous input-only routes.
const TRIAL := preload("res://drulepuul_trial.tscn")
var game
var scout
var checks := 0
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
	print("PASS " if condition else "FAIL ", label)


func _tap(key: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = key
	event.physical_keycode = key
	for down in [true, false]:
		event.pressed = down
		root.push_input(event)


func _wait(frames: int) -> void:
	for i in frames:
		await physics_frame


func _start(mode: int) -> void:
	if current_scene:
		current_scene.free()
	game = TRIAL.instantiate()
	game.difficulty = mode
	root.add_child(game)
	current_scene = game
	scout = game.guards[0]
	game.player.position = Vector3(0, 0.01, 7.2)
	await _wait(46)


func _shoot(guard: Node3D, height: float, wait_ticks := 15) -> void:
	var aim: Vector3 = guard.global_position + Vector3.UP * height - game.eyes.global_position
	game.player.rotation.y = atan2(-aim.x, -aim.z)
	game.eyes.rotation.x = asin(aim.normalized().y)
	var shot := InputEventMouseButton.new()
	shot.button_index = MOUSE_BUTTON_LEFT
	for down in [true, false]:
		shot.pressed = down
		root.push_input(shot)
	await _wait(wait_ticks)


func _trace(x: float, y: float) -> int:
	var ray := PhysicsRayQueryParameters3D.create(
			scout.to_global(Vector3(x, y, 1.4)), scout.to_global(Vector3(x, y, -0.8)), 4)
	ray.collide_with_bodies = false
	ray.collide_with_areas = true
	var hit := root.world_3d.direct_space_state.intersect_ray(ray)
	return scout._zones.zone(hit.shape) if hit.get("collider") == scout._zones else -1


func _run() -> void:
	await _start(1)
	_check(scout.winding_up and scout.sand.visible and game.drowsiness == 0,
			"scout winds up before contact")
	var claw_mesh: MeshInstance3D = scout._model.hand.get_child(0)
	var other: MeshInstance3D = game.guards[1]._model.hand.get_child(0)
	_check(claw_mesh.mesh == other.mesh and claw_mesh.material_override != other.material_override,
			"guards share the sculpt but keep independent wetness and warning colours")
	_check(_trace(0, 0.42) == scout._zones.Zone.BODY and _trace(0.52, 0.66) == scout._zones.Zone.HEAD,
			"belly and flared bucket brim have distinct hit zones")
	_check(_trace(0, 0.16) == -1 and _trace(0.79, 0.44) == -1,
			"water passes underneath the shell and outside it through the limbs")
	var before: Vector3 = scout.position
	var wind: float = scout.sand.wind
	var claw: Vector3 = scout._model.hand.global_position
	_check(scout.sand.find_children("*", "VisualInstance3D", true, false).is_empty()
			and scout.find_children("*", "Label3D", true, false).is_empty(),
			"charge carries no floor graphics or floating text")
	_tap(KEY_ESCAPE)
	await _wait(60)
	_check(game.paused and scout.position == before and scout.sand.wind == wind
			and scout._model.hand.global_position == claw,
			"pause freezes wind-up")
	_tap(KEY_ESCAPE)
	await _wait(44)
	_check(scout.position == before and game.drowsiness == 0, "warning does no damage")
	_check(scout._model.hand.global_position.y > claw.y + 0.30 and scout.winding_up,
			"pincer lifts visibly before launch")
	await _wait(45)
	_check(game.drowsiness == 15 and scout._recover > 0 and not scout.sand.visible,
			"first contact adds fifteen and ends the charge")
	await _wait(65)
	_check(game.drowsiness == 15 and scout._recover > 0, "no repeated damage during recovery")

	await _start(0)
	game.shield = 1
	await _wait(160)
	_check(game.drowsiness == 0 and game.shield == 0 and scout._recover > 0,
			"one shell absorbs contact and Easy recovery lasts longer")

	await _start(2)
	await _wait(160)
	_check(game.drowsiness == 15 and scout._recover == 0 and game.overlay.difficulty == 2,
			"Hard shortens recovery without changing damage")

	await _start(2)
	await _shoot(scout, 0.89)
	await _shoot(scout, 0.25)
	_check(scout.winding_up and scout._soak == 3 and not scout.sleeping,
			"Hard survives a bucket hit and a body hit")
	await _shoot(scout, 0.25)
	_check(scout.sleeping and scout._soak == 4 and game.pistol.water == 9,
			"four points put a Hard scout to sleep")

	await _start(1)
	var midway: Vector3 = scout.position.lerp(game.player.position, 0.5)
	midway.y = 0
	game.get_node("Courtyard")._crate(&"Cover", midway, 1.35)
	await _wait(90)
	_check(scout._recover > 0 and scout.position.z < midway.z and game.drowsiness == 0,
			"solid crate stops the rush after the heading locks")
	_check(not scout._clear(scout.splash_center(), game.player.position + Vector3.UP * 0.9),
			"cover blocks sight after the rush")
	for step in 130:
		await _wait(1)
		if scout.sand.visible:
			break
	_check(scout.sand.visible and game.drowsiness == 0 and absf(scout.position.x - midway.x) > 0.68
			and scout._clear(scout.splash_center(), game.player.position + Vector3.UP * 0.9),
			"the scout rounds the crate before charging again")

	await _start(1)
	await _wait(55)
	_check(scout.sand.rushing and game.drowsiness == 0, "rush has travel time")
	var moving: Vector3 = scout._model.hand.position
	scout.soak(3)
	await _wait(1)
	_check(scout._model.hand.position.distance_to(moving) < 0.01,
			"soaking mid-rush folds the claw from its current pose")
	await _wait(69)
	_check(scout.sleeping and not scout.sand.visible and game.drowsiness == 0
			and game.objective.results().kills == 1, "sleep cancels a moving rush and scores once")
	_tap(KEY_R)
	for i in 30:
		await process_frame
		if current_scene and current_scene != game:
			break
	_check(current_scene and current_scene != game and not current_scene.guards[0].sleeping
			and current_scene.objective.results().kills == 0, "retry resets enemies and score")

	# On Easy one accurate shot still alerts the partner even as the first guard sleeps.
	await _start(0)
	scout.soak(2)
	game.player.position = Vector3(0, 0.01, -0.6)
	await _wait(4)
	var left = game.guards[1]
	var right = game.guards[2]
	_check(left._alert_left == 0 and right._alert_left == 0 and right._engaged == 0,
			"the scout does not wake the far pair")
	await _shoot(left, 0.89, 3)
	_check(left.sleeping and left._soak == 2 and right._alert_left > 0 and right._engaged > 0,
			"one Easy bucket hit soaks the guard and alerts its distant partner")
	for i in 150:
		if right.winding_up:
			break
		await _wait(1)
	_check(right.winding_up, "partner closes to charging distance")
	game.player.position = Vector3(0, 0.01, 11)
	await _wait(250)
	_check(right._alert_left == 0 and not right.sand.visible, "the alert expires after retreat")

	await _start(1)
	game.get_node("Courtyard")._block(Vector3(0, 1, -8.4), Vector3(0.15, 2, 2), Color.WHITE, true)
	await _wait(2)
	game.guards[2].soak(1)
	_check(game.guards[2]._alert_left > 0 and game.guards[1]._alert_left == 0,
			"a solid wall isolates the other guard")
	print("Drulepuul ", checks - failures, "/", checks)
	quit(1 if failures else 0)
