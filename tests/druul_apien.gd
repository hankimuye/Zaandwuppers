extends SceneTree
## Step the live guard and both throws separately from player input and scoring.
const Trial := preload("res://druul_apien_trial.tscn")
const Guard := preload("res://campaign/druul_apien.gd")
const Zone := Guard.Zones.Zone
const TICK := 1.0 / 60.0
const COVER := Vector3(7, 0.01, 2)
var game
var guard: Guard
var checks := 0
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	checks += 1
	failures += int(not ok)
	print("PASS " if ok else "FAIL ", label)


func _start() -> void:
	if game:
		game.free()
	game = Trial.instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.player.position = Vector3(0, 0.01, 3)
	guard = game.guards[0]
	await physics_frame


func _step() -> int:
	guard.advance(TICK, game.player)
	var damage := guard.sand.advance(TICK, game.player)
	await physics_frame
	return damage


func _perch(label: String) -> void:
	for tick in 300:
		if guard.winding_up:
			break
		await _step()
	_check(guard.winding_up and guard.position.y > 3.0 and not guard.sand.visible, label)


func _trace(at: Vector3) -> int:
	var ray := PhysicsRayQueryParameters3D.create(at + Vector3.BACK, at + Vector3.FORWARD, 4)
	ray.collide_with_areas = true
	ray.collide_with_bodies = false
	var hit := root.world_3d.direct_space_state.intersect_ray(ray)
	return guard._zones.zone(hit.shape) if hit.get("collider") == guard._zones else -1


func _run() -> void:
	await _start()
	var start := guard.head_center()
	await _perch("climb above the player before winding up")
	var perch := guard.position
	_check(absf(perch.x) > 1.0 and _trace(start) == -1, "climb sideways and clear the old hit zone")
	_check(_trace(guard.head_center()) == Zone.HEAD and _trace(guard.splash_center()) == Zone.BODY,
			"head and torso follow the moving model")
	var shadow := guard._look._shade.global_position
	_check(guard._look._shade.is_visible_in_tree() and shadow.y > 0.0 and shadow.y < 0.03
			and shadow.slide(Vector3.UP).distance_to(perch.slide(Vector3.UP)) < 0.04,
			"shadow follows the perch on the floor")
	var release := -1
	var impacts: Array[int] = []
	var hits: Array[int] = []
	for tick in range(1, 181):
		var damage := await _step()
		if guard.sand.visible and release < 0:
			release = tick
		if damage > 0:
			hits.append(damage)
			impacts.append(tick)
	_check(release >= 42 and release <= 75, "at least 0.7 seconds of warning before release")
	_check(hits == [12, 12] and absi(impacts[1] - impacts[0] - roundi(Guard.GAP / TICK)) <= 3,
			"two distinct light hits on a stationary player")

	# At the entrance the first shot is still travelling when the next is thrown.
	await _start()
	game.player.position.z = 8.5
	await _perch("wind up at the entrance")
	for tick in 75:
		if guard.sand.visible:
			break
		await _step()
	game.player.position.x = -1.7
	var second_hit := -1
	var total := 0
	for tick in 145:
		var damage := await _step()
		if damage > 0:
			second_hit = tick
			total += damage
	_check(total == 12 and second_hit > 90, "step once and stop, only the newly aimed second shot hits")

	await _start()
	await _perch("prepare a second-shot interruption")
	for tick in 75:
		if guard.sand.visible:
			break
		await _step()
	guard.soak(2)
	total = 0
	for tick in 115:
		total += await _step()
	_check(total == 12 and not guard.sleeping, "knockdown cancels the raised pinch but keeps the released one")

	await _start()
	await _perch("target exposed player before cover test")
	for tick in 20:
		await _step()
	_check(guard._look._pinch.is_visible_in_tree() and not guard.sand.visible,
			"show the clump in the raised hand before launch")
	game.player.position = COVER
	await physics_frame
	var fired := false
	for tick in 125:
		var damage := await _step()
		fired = fired or guard.sand.visible or damage > 0
	_check(not fired and not guard.winding_up, "shelter during windup cancels the pair")

	await _start()
	await _perch("reach the perch before the knockdown test")
	guard.soak(2)
	var landed := false
	for tick in 60:
		await _step()
		if guard.position.y <= 0.01:
			landed = true
			break
	_check(landed and not guard.winding_up and not guard.sand.visible and not guard.sleeping,
			"two soak points interrupt the throw and bring the climber down within a second")
	await _perch("recover and climb again after the interrupted throw")
	guard.soak(99)
	await _step()
	_check(guard.sleeping and guard.position.y > 2.0 and _trace(guard.head_center()) == -1,
			"full soak disables the hit zones before landing")
	for tick in 150:
		await _step()
	_check(guard.sleeping and absf(guard.position.y) < 0.01 and not guard.sand.visible,
			"the sleeping guard stays on the floor")

	# Difficulty is chosen once at session setup.
	for mode in 3:
		var actor := Guard.new()
		actor.set_difficulty(mode)
		game.add_child(actor)
		actor.soak(3 + mode)
		var awake := not actor.sleeping
		actor.soak(1)
		_check(awake and actor.sleeping, "soak budget %d for mode %d" % [4 + mode, mode])
		actor.free()

	# The same player distance and elevation out in empty space offer no handholds.
	guard = Guard.new()
	guard.position = Vector3(25, 0, -3.3)
	game.add_child(guard)
	game.player.position.x = 25
	await physics_frame
	var unsupported := guard.position
	var detached := false
	for tick in 180:
		await _step()
		detached = detached or guard.winding_up or guard.sand.visible or guard.position != unsupported
	_check(not detached, "no climbing or overhead throw without a wall")
	print("Druul apien %d/%d" % [checks - failures, checks])
	quit(1 if failures else 0)
