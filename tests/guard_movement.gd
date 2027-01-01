extends SceneTree
## Observe two real combat cycles at each entrance and exercise an unsafe lane.
const Lane := preload("res://campaign/guard_lane.gd")
const Keeper := preload("res://campaign/kiln_keeper.gd")
var checks := 0
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	checks += 1
	failures += int(not ok)
	print("PASS " if ok else "FAIL ", label)


func _fight(light: bool) -> void:
	var map := "sun_gate" if light else "kiln_steps"
	var scene = load("res://%s_trial.tscn" % map).instantiate()
	scene.get_node("Player").position = Vector3(0, 0.01, 41.6 if light else 40.25)
	root.add_child(scene)
	var actor = scene.guards[0]
	var origin: Vector3 = actor.position
	var releases: Array[Vector3] = []
	var in_flight := false
	var span := Vector2(origin.x, origin.x)
	var on_lane := true
	var braced := true
	var leap := 0.0
	var starts := {}
	var patrols := {}
	for other in scene.guards:
		if other is Keeper:
			starts[other] = other.global_position
			patrols[other] = 0.0
	for tick in 480:
		var last: Vector3 = actor.position
		if tick == 24:
			scene._pause(true)
			for frame in 8:
				await physics_frame
			_check(actor.position == last, "%s stops on pause" % actor.species)
			scene._pause(false)
		await physics_frame
		var here: Vector3 = actor.position
		span.x = minf(span.x, here.x)
		span.y = maxf(span.y, here.x)
		on_lane = on_lane and is_equal_approx(here.z, origin.z)
		if here.y > 0 or last.y > 0:
			leap += (here - last).slide(Vector3.UP).length()
		if not light and actor._time >= actor.WIND_UP and actor._time <= actor.RELEASE + 0.4:
			braced = braced and here == last
		if actor.sand.visible and not in_flight:
			releases.append(here)
		in_flight = actor.sand.visible
		for other in patrols:
			patrols[other] = maxf(patrols[other], other.global_position.distance_to(starts[other]))
	print(map, " range ", span, " releases ", releases, " damage ", scene.drowsiness)
	_check(releases.size() == 2 and scene.drowsiness == (36 if light else 60),
			"two Korrel hits and one from the responding patrol" if light else "two Zaandkieper hits")
	if light:
		_check(scene.guards[1].hunt.committed and scene.guards[1].position.z > 31.0,
				"the second patrol closes in without the player firing")
		_check(not on_lane and span.y - span.x > 2.4 and actor.hunt.remaining > 0.0,
				"Korrel breaks patrol to circle a visible target")
		_check(leap > 3.0 and releases.all(func(p): return p.y > 0.8),
				"two travelling jumps with airborne releases")
	else:
		_check(on_lane and span.x >= -2.11 and span.y <= 2.11 and braced,
				"Zaandkieper braces for the full wind-up and follow-through")
		_check(releases.size() == 2 and releases[0].distance_to(releases[1]) > 1.5,
				"second lob comes from another position")
		_check(patrols.size() == 7 and patrols.values().min() > 1.0,
				"all seven Kiln Steps throwers can move at least a metre")
	actor.soak(20)
	var asleep: Vector3 = actor.position
	for frame in 30:
		await physics_frame
	_check(actor.sleeping and actor.position == asleep, "%s stays put asleep" % actor.species)
	scene.free()
	await physics_frame


func _box(stage: Node3D, at: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collider.shape = shape
	body.add_child(collider)
	body.position = at
	stage.add_child(body)


func _obstacles() -> void:
	var stage := Node3D.new()
	_box(stage, Vector3(0, -0.5, 0), Vector3(5, 1, 6))
	_box(stage, Vector3(-1.5, 0.25, 0), Vector3(0.6, 0.5, 3))
	var actor := Keeper.new()
	stage.add_child(actor)
	root.add_child(stage)
	await physics_frame
	var lane := Lane.new(Vector3.ZERO, Vector2(6, 0))
	var farthest := 0.0
	for step in 68:
		lane.walk(actor, 0.05)
		farthest = maxf(farthest, actor.position.x)
	_check(farthest > 2 and farthest < 2.25 and actor.position.x < 1.5,
			"guard turns before an unprotected edge")
	actor.position = Vector3.UP * 0.91
	for step in 20:
		lane.sweep(actor, Vector3.LEFT * 0.08)
	_check(actor.position.x < -0.3 and actor.position.x >= -0.65,
			"lifted guard cannot land inside a low crate")
	stage.free()


func _run() -> void:
	await _fight(true)
	await _fight(false)
	await _obstacles()
	print("Guard movement %d/%d" % [checks - failures, checks])
	quit(1 if failures else 0)
