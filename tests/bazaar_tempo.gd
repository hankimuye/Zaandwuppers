extends SceneTree
## Isolate one Korrel from each real watch, seven metres from the same stationary target.
const Watch := preload("res://campaign/korrel_watch.gd")
const SUN := preload("res://campaign/sun_gate_guards.tscn")
const BAZAAR := preload("res://campaign/bazaar_guards.tscn")
const STEP := 1.0 / 60.0
var player := CharacterBody3D.new()


func _initialize() -> void:
	_run.call_deferred()


func _releases(roster: PackedScene, mode: int) -> Array[int]:
	var watch: Watch = roster.instantiate()
	watch.difficulty = mode
	var guard: Watch.Sentry = watch.get_child(0)
	# Place the pair outside either patrol layout and within Easy sight range.
	guard.position = Vector3(100, 0, 0)
	guard.notice_range = 10.0
	root.add_child(watch)
	guard.set_difficulty(mode)
	var ticks: Array[int] = []
	var hits := 0
	for tick in range(1, 721):
		await physics_frame
		var in_flight := guard.sand.visible
		guard.advance(STEP, player)
		if guard.sand.visible and not in_flight:
			ticks.append(tick)
		if guard.sand.advance(STEP, player) > 0:
			hits += 1
		if ticks.size() == 3:
			break
	watch.free()
	if hits != 2:
		ticks.clear()
	return ticks


func _run() -> void:
	var collider := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.34
	capsule.height = 1.8
	collider.shape = capsule
	collider.position.y = 0.9
	player.add_child(collider)
	player.collision_layer = 4
	player.position = Vector3(100, 0, 7)
	root.add_child(player)
	var failures := 0
	for mode in 3:
		var old := await _releases(SUN, mode)
		var new := await _releases(BAZAAR, mode)
		if old.size() != 3 or new.size() != 3:
			print("FAIL missing releases or impacts on ", Watch.Difficulty.keys()[mode])
			failures += 1
			continue
		var a := old[2] - old[1]
		var b := new[2] - new[1]
		var ok := old[0] == new[0] and a == old[1] - old[0] and b == new[1] - new[0]
		ok = ok and (b == a if mode == Watch.Difficulty.EASY else b < a)
		print("PASS " if ok else "FAIL ", Watch.Difficulty.keys()[mode],
				" first %.3f s, Sun Gate %.3f s, Bazaar %.3f s" % [old[0] * STEP, a * STEP, b * STEP])
		if not ok:
			failures += 1
	quit(1 if failures else 0)
