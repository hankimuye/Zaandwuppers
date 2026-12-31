extends "guard_trial.gd"
## Staged boundaries and impacts. The separate route test uses only player input.
const Trial := preload("res://pinnevoegel_trial.tscn")
const Butterfly := preload("res://campaign/pinnevoegel.gd")
const Sentry := preload("res://campaign/patrolling_korrel.gd")
const Phase := Butterfly.Phase
var bird: Butterfly
var ally: Sentry
var dries := 0
var stops := 0


func _start(mode := 1) -> void:
	await _load_trial(Trial, mode)
	bird = game.get_node("Encounter/Guards/Loom")
	ally = bird.partner
	dries = 0
	stops = 0
	bird.dried.connect(func(): dries += 1)
	bird.interrupted.connect(func(): stops += 1)


func _fan(mode: int) -> void:
	await _start(mode)
	var soak: int = [2, 4, 5][mode]
	ally.soak(soak)
	_check(bird.alarm_left > 0 and game.get_node("Encounter/Guards/Satin").alarm_left == 0.0, "impact calls only the nearby butterfly")
	await _step()
	var start := bird.position
	var pose := bird._look.wing_pose(0)
	_check(bird.phase == Phase.FAN and bird.winding_up and bird._gust.visible,
			"mode %d starts fanning the wet partner" % mode)
	var frames := ceili([1.50, 1.18, 0.90][mode] * 60.0)
	await _step(frames - 2)
	_check(bird.position.distance_to(start) > 0.4 and bird._look.wing_pose(0) != pose,
			"the butterfly closes in with moving wings")
	_check(ally._soak == soak and dries == 0, "no early transfer")
	game._pause(true)
	pose = bird._look.wing_pose(0)
	var age := bird._age
	await _step(12)
	_check(bird._age == age and bird._look.wing_pose(0) == pose and dries == 0, "pause holds the last beat")
	game._pause(false)
	await _step(3)
	var left: int = soak - [2, 3, 3][mode]
	_check(dries == 1 and ally._soak == left and bird.phase == Phase.CAST,
			"one bounded dry followed by an amber warning")
	_check(is_equal_approx(ally._look._wet, float(left) / ally._soak_required)
			and ally._look._hit_phase == 1.0, "wetness updates without a second recoil")
	ally.soak(1)
	await _step(64)
	_check(dries == 1 and ally._soak == left + 1 and not bird._gust.visible,
			"cooldown excludes back-to-back rescues")
	_check(bird._soak_required == [8, 10, 12][mode] and game.objective.results().kills == 0,
			"soak scales with bridge difficulty and no sleep has scored")


func _interrupt() -> void:
	await _start()
	ally.soak(2)
	await _step(71)
	_check(bird.phase == Phase.FAN and bird._age + TICK >= bird._fan_time,
			"one frame before a completed fan")
	game.player.position = bird.position + Vector3(0, -bird.position.y + 0.01, 5)
	_shoot(bird.head_center())
	await _step()
	_check(game.pistol.water == 11 and bird._soak == 2 and bird.phase == Phase.STAGGER,
			"one paid pistol headshot lands before the final wingbeat")
	_check(stops == 1 and dries == 0 and ally._soak == 2 and not bird._gust.visible,
			"the whole transfer is cancelled and the stream vanishes")
	await _step(48)
	_check(not bird.winding_up and not bird.sand.visible and bird.phase == Phase.STAGGER,
			"there is time for follow-up shots")
	await _step(20)
	_check(bird.phase == Phase.TRACK and not bird.sleeping, "survivor returns to combat")
	await _start()
	ally.soak(1)
	await _step(24)
	var tip := bird.to_global(bird._look.wing_pose(1) * Vector3(0.94, 0.62, 0))
	game.player.position = tip + Vector3(0, -tip.y + 0.01, 4)
	_shoot(tip)
	_check(stops == 1 and bird._soak == 1 and bird._look._hit_phase == 0.0,
			"the moving wing takes normal damage and also interrupts")
	_check(ally.alarm_left > 0, "the assigned ground partner hears the hit above it")


func _limits() -> void:
	await _start()
	_check(ally.dry(4) == 0, "a dry guard cannot bank protection")
	ally.soak(2)
	_check(ally.dry(-2) == 0 and ally.dry(9) == 2 and ally._soak == 0, "drying clamps at zero")
	ally.soak(1)
	await _step(8)
	bird.position = Vector3(5, 2.4, 0.2)
	ally.position = Vector3(5, 0, -6.2)
	await _step()
	_check(ally._soak == 1 and bird.phase != Phase.FAN and not bird._gust.visible,
			"the observatory breaks an active fan")
	await _start()
	ally.soak(1)
	await _step(8)
	ally.position = Vector3(-11, 0, 6)
	await _step()
	_check(ally._soak == 1 and bird.phase != Phase.FAN, "the fan also breaks at range")
	await _start()
	game.get_node("Encounter/Guards/Needle").soak(1)
	await _step(18)
	_check(game.get_node("Encounter/Guards/Satin").phase != Phase.FAN, "a nearby unpaired guard receives no transfer")


func _sleep() -> void:
	await _start()
	ally.soak(1)
	await _step(67)
	ally.soak(4)
	await _step(12)
	_check(ally.sleeping and ally.dry(5) == 0 and not ally.splashable() and dries == 0,
			"finishing the partner cancels the fan permanently")
	ally.soak(10)
	await _step(95)
	_check(game.objective.results().kills == 1 and ally.sleeping and not ally.can_dry(),
			"later hits and a drying attempt cannot score twice")
	await _start()
	ally.soak(1)
	await _step(10)
	bird.soak(10)
	bird.soak(10)
	await _step(95)
	_check(bird.sleeping and not bird.splashable() and not bird._gust.visible and not bird.sand.visible,
			"the last hit disables the wings, gust and attack")
	_check(stops == 1 and dries == 0 and ally._soak == 1 and game.objective.results().kills == 1,
			"the butterfly scores once and the partner stays damp")
	_check(bird._grounded and absf(bird.position.y - Butterfly.Look.LANDING) < 0.01
			and bird._look._pool.visible, "the sleeping butterfly lands on the court")
	await _start()
	_check(not bird.sleeping and not ally.sleeping and not ally.can_dry()
			and bird._fan_left == 0.0 and game.objective.results().kills == 0, "fresh encounter clears the pair")


func _dodge(move: bool) -> void:
	await _start()
	ally.soak(10)
	game.player.position = Vector3(2.6, 0.01, 12)
	for i in 95:
		await _step()
		if bird.phase == Phase.CAST:
			break
	_check(bird.phase == Phase.CAST and not bird.sand.visible, "a lone butterfly lines up its own shot")
	var mark := bird._mark
	if move:
		game.player.position.x += 3.0
	await _step(42)
	_check(bird._mark == mark and bird.sand.visible, "the pinch leaves on the original line")
	await _step(35)
	_check(game.drowsiness == (0 if move else 16), "sidestep after the warning" if move else "stationary hit")


func _run() -> void:
	for mode in 3:
		await _fan(mode)
	await _interrupt()
	await _limits()
	await _sleep()
	await _dodge(false)
	await _dodge(true)
	print("Pinnevoegel ", checks, " checks, ", failures, " failures")
	quit(1 if failures else 0)
