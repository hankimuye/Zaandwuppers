extends SceneTree
## The headless run exercises cadence, streams and attack timing. With a
## display, also check the actual audio nodes added to a live encounter.
const Feet := preload("res://player/footsteps.gd")
const Actions := preload("res://player/action_audio.gd")
const Voices := preload("res://campaign/creature_audio.gd")
const Sound := preload("res://player/sound_settings.gd")
const Guard := preload("res://campaign/sand_guard.gd")
const TYPES := ["korrel", "drulepuul", "druul_apien", "mogge", "kraolesketer",
	"zaandwupper", "zaandkieper", "ouwe_logger", "inkel", "zaandskipper",
	"pinnevoegel", "beddezeiker", "oorwurm", "skallebieter", "klaas_vaak"]
var failures := 0
var checks := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	checks += 1
	failures += int(not ok)
	print("PASS " if ok else "FAIL ", label)


func _cadence() -> void:
	for fps in [30, 60, 120]:
		var delta: float = 1.0 / fps
		for gait in [[2.1, &"crawl", 7], [4.0, &"walk", 11], [7.0, &"run", 16]]:
			var feet := Feet.new()
			var events := []
			for i in 4 * fps:
				var cue := feet.advance(gait[0] * delta, true, false, gait[1] == &"crawl", delta)
				if cue:
					events.append(cue)
			_check(events.size() == gait[2] and events.count(gait[1]) == gait[2],
					"%s cadence at %d fps" % [gait[1], fps])

	var feet := Feet.new()
	var events := []
	for phase in ["blocked", "jump", "land", "swim", "bank"]:
		for tick in 60:
			var distance := 0.1 if phase in ["jump", "swim"] else 0.0
			var cue := feet.advance(distance, phase != "jump", phase == "swim", false, 1.0 / 60)
			if cue:
				events.append([phase, tick, cue])
	_check(events == [["land", 0, &"land"]], "one landing, no other steps")
	_check(not feet.advance(24, true, false, false, 0.05), "a warp is silent")


func _attack(id: String, player: CharacterBody3D) -> void:
	var guard: Guard = load("res://campaign/" + id + ".gd").new()
	root.add_child(guard)
	if id in ["klaas_vaak", "skallebieter"]:
		guard.awaken()
		for i in 180:
			if guard.splashable():
				break
			guard.advance(1.0 / 60, player)
	Voices.listen(guard)
	var calls := []
	guard.attack_cue.connect(func(kind): calls.append(kind))
	guard.succumbed.connect(func(): calls.append(&"defeat"))
	var attack := guard.sand
	attack.launch(Vector3.UP * 0.5, player.position, guard.get_rid())
	var expected := [&"attack"]
	match id:
		"zaandskipper", "drulepuul":
			_check(calls.is_empty(), id + " warning")
			for i in 121:
				attack.advance(1.0 / 60, player)
		"druul_apien", "skallebieter":
			for i in 2:
				attack.launch(Vector3.UP * 0.5, player.position, guard.get_rid())
			expected.append(&"attack")
			if id == "skallebieter":
				expected.append(&"attack")
		"oorwurm":
			_check(calls.is_empty(), "dig before snap")
			attack.snap(player.position)
		"ouwe_logger":
			attack.touchdown()
			expected.append(&"slam")
		"zaandwupper":
			attack.touchdown(player.position)
			expected.append(&"slam")
	_check(Voices.VOICES.has(guard.species) and calls == expected, id + " release")
	guard.armoured = true
	guard.soak(999)
	_check(calls == expected, id + " armour")
	guard.armoured = false
	guard.soak(999)
	guard.soak(999)
	expected.append(&"defeat")
	_check(calls == expected, id + " one collapse")
	guard.free()


func _playback() -> void:
	var session := preload("res://main.tscn").instantiate()
	root.add_child(session)
	session.set_physics_process(false)
	var sound := Sound.new()
	var played := []
	var sounds := []
	var capture := func(node: Node):
		if node is AudioStreamPlayer or node is AudioStreamPlayer3D:
			sounds.append(node)
			played.append([node.stream, node.bus, node is AudioStreamPlayer3D])
	node_added.connect(capture)
	var guard: Guard = session.guards[0]
	sound.set_effects(0)
	guard.attack_cue.emit(&"attack")
	Actions.snore(session)
	_check(played.is_empty(), "effects mute both 3D and local cues")
	sound.set_effects(80)
	session.drowsiness = 99
	_check(played.is_empty(), "nearly asleep stays quiet")
	var remote := Actions.new()
	for i in 20:
		remote.travel(guard, Vector3.RIGHT * 0.07, true, false, false, 1.0 / 60, true)
	guard.attack_cue.emit(&"attack")
	guard.soak(999)
	session.drowsiness = 100
	session.drowsiness += 10
	var bus := Sound.EFFECTS
	_check(played == [[Actions.BOOTS[0], bus, true], [Voices.THROW, bus, true],
			[Voices.CRUMBLE, bus, true], [Actions.SNORE, bus, false]],
			"remote step, attack, defeat and one local snore on Effects")
	node_added.disconnect(capture)
	# Audio drivers mix in real time even when simulation is running faster.
	var limit := Time.get_ticks_msec() + 4000
	while sounds.any(is_instance_valid) and Time.get_ticks_msec() < limit:
		await process_frame
	_check(not sounds.any(is_instance_valid), "playback frees its own speakers")
	session.free()


func _run() -> void:
	_cadence()
	for clip in Actions.BOOTS + [Actions.LAND, Actions.SNORE, Voices.THROW,
			Voices.GROWL, Voices.RUSH, Voices.WINGS, Voices.CRUMBLE]:
		_check(clip.get_length() > 0.15 and not clip.loop, clip.resource_path)
	var floor_body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(80, 1, 80)
	shape.shape = box
	floor_body.add_child(shape)
	floor_body.position.y = -0.5
	root.add_child(floor_body)
	var player := CharacterBody3D.new()
	player.position.z = 6.0
	root.add_child(player)
	await physics_frame
	await physics_frame
	for id in TYPES:
		_attack(id, player)
	var skipper := preload("res://campaign/zaandskipper.gd").new()
	root.add_child(skipper)
	var events := []
	skipper.attack_cue.connect(func(kind): events.append(kind))
	skipper.sand.launch(Vector3.UP, player.position, skipper.get_rid())
	skipper.winding_up = true
	var interrupted := skipper.soak(1, true)
	for i in 121:
		skipper.sand.advance(1.0 / 60, player)
	_check(interrupted and events.is_empty(), "interrupted storm never erupts")
	skipper.free()
	player.free()
	floor_body.free()
	if DisplayServer.get_name() != "headless":
		await _playback()
	print("Action audio %d checks, %d failures" % [checks, failures])
	quit(int(failures > 0))
