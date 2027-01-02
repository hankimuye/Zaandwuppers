@abstract
extends "campaign_run.gd"
## Compare a fresh pistol with a pressure blaster carried from the previous
## map. The sprint probe skips combat and refills to look for shortcuts.
const Gear := preload("res://campaign/entry_gear.gd")
const Difficulty := preload("res://campaign/korrel_watch.gd").Difficulty
var carry := false
var sprint := false
var spent := 0
var blasts := 0
var refills := 0


func _start_route(scene: PackedScene, first := "west", second := "east") -> String:
	var args := OS.get_cmdline_user_args()
	var route: String = first if args.is_empty() else args[0]
	var difficulty := ["easy", "medium", "hard"].find(args[1] if args.size() > 1 else "medium")
	var mode: String = args[2] if args.size() > 2 else "pistol"
	if difficulty < 0 or route not in [first, second, "full"] or args.size() > 3 \
			or mode not in ["pistol", "carry", "sprint"] or (route == "full" and mode != "pistol"):
		printerr("Expected %s/%s/full, easy/medium/hard, pistol/carry/sprint. Full requires pistol." % [first, second])
		quit(1)
		return ""
	game = scene.instantiate()
	game.difficulty = difficulty
	carry = mode == "carry"
	sprint = mode == "sprint"
	if carry:
		var gun := Gear.Pistol.new(null, 0, 0, true, true)
		gun.collect_weapon(gun.BLASTER)
		gun.water = 18
		game.entry_gear = Gear.new(gun, 0, 0)
	root.add_child(game)
	player = game.player
	eyes = game.eyes
	return route


func _observe_tick() -> void:
	var before: int = game.pistol.available()
	await super()
	var cost: int = before - game.pistol.available()
	if cost > 0:
		spent += cost
		blasts += int(game.pistol.slot == game.pistol.BLASTER)
	# Only the optional no-fire probe measures a defeat. Scored combat
	# runs still fail the moment the meter fills.
	if sprint and game.drowsiness >= 100:
		print("SPRINT asleep %.2f s at " % (ticks / 60.0), player.position,
				" gate ready ", game.objective.exit_ready, " attacks ", throws)
		quit(1 if failed or fired > 0 or throws == 0 else 0)
		# SceneTree quits at frame end. Suspend the route until shutdown.
		await process_frame
		await process_frame


func _vat(id: String) -> void:
	if sprint or game.pistol.water == game.pistol.capacity:
		return
	await super(id)
	refills += 1


func _duel(id: String, delay := 10) -> void:
	if sprint:
		return
	var guard = game.get_node("Encounter/Guards/" + id)
	await _aim(guard.splash_center())
	await _wait(delay)
	for i in 240:
		if guard.sleeping:
			break
		var gun = game.pistol
		var use_blaster: bool = carry and gun.available() >= 3
		var slot: int = gun.BLASTER if use_blaster else gun.STARTER
		if gun.slot != slot:
			var key := KEY_2 if use_blaster else KEY_1
			_key(key, true)
			_key(key, false)
			await _wait(1)
			continue
		var target := _eyes_of(guard)
		if guard.species == "Zaandwupper":
			target = guard.position + Vector3.UP * guard._look.head_height()
		elif guard.species == "Drulepuul":
			target = guard.position + Vector3.UP * 0.81
		var to := target - eyes.global_position
		var change := Vector2(angle_difference(player.rotation.y, atan2(-to.x, -to.z)),
				asin(to.normalized().y) - eyes.rotation.x)
		var mouse := InputEventMouseMotion.new()
		mouse.screen_relative = -(change * 0.62).limit_length(0.095) / game.SENSITIVITY
		root.push_input(mouse)
		if change.length() < 0.026 and gun.ready_to_fire() and gun.available() >= gun.shot_cost() \
				and to.length() < (19.9 if use_blaster else 9.95):
			_click()
		await _wait(1)
	_check(guard.sleeping, "soak " + id + " at " + str(guard.position))
	print("%.1f s  " % (ticks / 60.0), id, "  water ", game.pistol.available(),
			"  drowsy ", game.drowsiness, " attacks ", throws)


func _finish_route(route: String) -> void:
	_check(game.objective.complete and throws > 0, "finish under attack")
	_check(spent == fired + 2 * blasts, "one payment per shot")
	_check((blasts > 0) == carry and (fired == 0) == sprint, "use the requested loadout")
	print("RESOURCES ", spent, " spent, refills ", refills, ", blaster shots ", blasts,
			", exit ", game.drowsiness)
	print("RESULT ", route, " mode ", game.difficulty, " %.1f s, %.1f m, " % [ticks / 60.0, distance],
			fired, " shots, ", throws, " attacks, peak ", peak, " water ", game.pistol.available(),
			" score ", game.objective.results(), "/", game.objective.totals())
	await _wait(72)
	quit(1 if failed else 0)
