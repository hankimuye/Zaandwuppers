extends "campaign_pursuit.gd"
## Reproduce the copper-bucket guard's search and charge at the crown stair.
const Crab := preload("res://campaign/drulepuul.gd")


func _crab(start: Vector3, target: Vector3) -> Crab:
	var guard := Crab.new()
	guard.position = start
	guard.flank_left = true
	guard.hunt.mode = Difficulty.HARD
	game.watch.add_child(guard)
	game.player.position = target
	await physics_frame
	guard.hunt.spotted(target)
	return guard


func _search() -> void:
	var guard := await _crab(Vector3(-24,18,32), Vector3(-24,16.3,27))
	var reversals := 0
	var last := Vector3.ZERO
	var turn := 0.0
	var travel := 0.0
	var supported := true
	for i in 300:
		var old := guard.position
		var yaw := guard.rotation.y
		guard.advance(TICK, game.player)
		guard.sand.advance(TICK, game.player)
		var step := guard.position - old
		turn = maxf(turn, absf(angle_difference(yaw, guard.rotation.y)))
		if step.length() > 0.01:
			if last.dot(step.normalized()) < -0.8:
				reversals += 1
			last = step.normalized()
		travel += step.length()
		supported = supported and guard._lane.supported(guard, Vector3.ZERO, 0)
	_check(supported and travel > 5, "search on solid ground for five seconds, %.1f m" % travel)
	_check(reversals < 12 and turn < 0.14, "%d reversals, peak turn %.2f rad/tick" % [reversals, turn])
	# Step back onto the crown. The guard should resume its attack immediately
	# after the normal approach time, even if a sidestep was in progress.
	game.player.position = Vector3(-24,18,35)
	await physics_frame
	for i in 45:
		guard.advance(TICK, game.player)
		guard.sand.advance(TICK, game.player)
	_check(guard.winding_up, "reacquire a player coming back up the stair")
	guard.free()


func _charge(dodge: bool) -> void:
	var target := Vector3(-25,17.1,29) if dodge else Vector3(-25,18,34)
	var start := Vector3(-25,18,33.5) if dodge else Vector3(-25,18,38)
	var guard := await _crab(start, target)
	var rushed := false
	var unsupported := 0
	var damage := 0
	for i in 300:
		guard.advance(TICK, game.player)
		if guard.winding_up and dodge:
			game.player.position = target + Vector3.RIGHT * 2
		damage += guard.sand.advance(TICK, game.player)
		rushed = rushed or guard._rush.rushing
		if not guard._lane.supported(guard, Vector3.ZERO, 0):
			unsupported += 1
	_check(rushed and unsupported == 0, "charge stays grounded, %d unsupported ticks" % unsupported)
	_check(damage == (0 if dodge else Crab.Rush.HIT), "charge damage %d, dodge %s" % [damage, dodge])
	guard.free()


func _run() -> void:
	await _prepare(5, Difficulty.HARD)
	await _search()
	await _charge(true)
	await _charge(false)
	# A routed sentry can still use the same stair in either direction.
	await _cross(Vector3(-24,12,16), Vector3(-24,18,32))
	await _cross(Vector3(-24,18,32), Vector3(-24,12,16))
	game.free()
	print("Guard footing ", checks, " checks, ", failures, " failures")
	quit(1 if failures else 0)
