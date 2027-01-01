extends SceneTree
## Measure real input on the quay. island_walk covers the route between scenes.
var failed := false


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	print("PASS " if ok else "FAIL ", label)
	if not ok:
		failed = true


func _key(code: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = down
	root.push_input(event)


func _wait(count: int) -> void:
	for i in count:
		await physics_frame


func _sample(switch_hero: bool, label: String, speed: float, handling: float, sand: float) -> void:
	if change_scene_to_file("res://island_run.tscn") != OK:
		quit(1)
		return
	await scene_changed
	var game = current_scene
	game.adventures[1] = Crypto.new().generate_random_bytes(16).hex_encode()
	await _wait(8)
	if switch_hero:
		_key(KEY_V, true)
		_key(KEY_V, false)
	var chosen = game.session.hero
	var player: CharacterBody3D = game.session.player
	_check(chosen.display_name == label and game.session.overlay.hero == chosen, label + " on Urk")

	var sample_time := 3.0 / Engine.physics_ticks_per_second
	_key(KEY_W, true)
	await _wait(3)
	_check(is_equal_approx(-player.velocity.z, 40.0 * handling * sample_time), label + " acceleration")
	await _wait(8)
	_check(is_equal_approx(-player.velocity.z, 4.0 * speed), label + " walk")
	_key(KEY_SHIFT, true)
	await _wait(10)
	_check(is_equal_approx(-player.velocity.z, 7.0 * speed), label + " run")
	_key(KEY_W, false)
	_key(KEY_SHIFT, false)
	await _wait(3)
	_check(is_equal_approx(7.0 * speed + player.velocity.z, 55.0 * handling * sample_time),
			label + " braking")

	game._lock_bridge(1)
	game._enter_realm(1)
	await _wait(6)
	var stage = game.session
	_check(game.current == 1 and stage.hero == chosen and stage.overlay.hero == chosen,
			label + " in Sun Gate")
	# Walk into the entrance patrol's sight. Let the same Korrel attack twice.
	stage.shield = 1
	_key(KEY_W, true)
	await _wait(96)
	_key(KEY_W, false)
	for i in 240:
		if stage.shield == 0:
			break
		await physics_frame
	_check(stage.shield == 0 and stage.drowsiness == 0.0, label + " shield absorbs one hit")
	for i in 240:
		if stage.drowsiness > 0.0:
			break
		await physics_frame
	_check(is_equal_approx(stage.drowsiness, sand), label + " unshielded sand")


func _run() -> void:
	await _sample(false, "Grubbelt", 1.0, 1.0, 11.4)
	await _sample(true, "Naaltjen", 1.04, 1.08, 12.0)
	quit(1 if failed else 0)
