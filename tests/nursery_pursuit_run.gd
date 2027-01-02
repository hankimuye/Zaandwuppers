extends "midnight_nursery_run.gd"
## Same keyboard route from the horse to the west lever. Either sprint straight
## past the opening pair or turn, soak both, then run. Both stop for three
## seconds at the west end of the new bridge. No pickups are staged.
const Sentry := preload("res://campaign/patrolling_korrel.gd")

# Sample actual impacts including simultaneous hits and shell blocks.
class Meter:
	extends "res://main.gd"
	var blocked := 0
	var hits := 0

	func _sand_hit(damage: int) -> void:
		if shield > 0:
			blocked += 1
		else:
			hits += 1
		super(damage)


var downstairs: Array[Sentry] = []
var climbed := {}
var at_post := {}
var highest := 0.0
var last_clear := {}
var first_landing := 0
var regained := ""


# Measure sight to the chest, independent of throw timing. A hunter may see
# the player across a stairwell without ever getting up the stairs.
func _observe_tick() -> void:
	await super()
	if first_landing == 0 and player.position.y >= 5.99:
		first_landing = ticks
	# Keep the instrument usable with the previous build as a control.
	for g in game.guards:
		if g is Sentry and "pursuit" in g and g.pursuit and g.pursuit.task == g.pursuit.Task.COVER:
			if not at_post.has(g.name) and g.position.distance_to(g.pursuit._path[-1]) < 0.6:
				at_post[g.name] = ticks
				print("Cover ", g.name, "  %.2f s  " % (ticks / 60.0), g.position)
	for g in downstairs:
		highest = maxf(highest, g._floor)
		if g._floor >= 5.99 and g.position.z <= 20.0:
			climbed[g.name] = true
		if not g.hunt.committed or g.sleeping or not g.sees(player.position + Vector3.UP * 1.16):
			continue
		if first_landing > 0:
			if not last_clear.has(g):
				continue
			# Same hunter, at least 15 occluded ticks, clear again after the first climb.
			if regained == "" and ticks - last_clear[g] > 15:
				regained = "%s %.2fs after landing" % [g.name, (ticks - first_landing) / 60.0]
		last_clear[g] = ticks


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 2 or args[0] not in ["easy", "medium", "hard"] or args[1] not in ["sprint", "fight"]:
		print("Expected -- easy|medium|hard sprint|fight")
		quit(1)
		return
	mode = ["easy", "medium", "hard"].find(args[0])
	game = load("res://midnight_nursery_trial.tscn").instantiate()
	var encounter: PackedScene = game.encounter_scene
	var roster: PackedScene = game.guard_roster
	var combat: bool = game.campaign_combat
	game.set_script(Meter)
	game.campaign_combat = combat
	game.encounter_scene = encounter
	game.guard_roster = roster
	game.difficulty = mode
	root.add_child(game)
	player = game.player
	eyes = game.eyes
	for guard in game.guards:
		if guard is Sentry and guard.position.y == 0:
			downstairs.append(guard)
	_check(game.watch.routes != null and not downstairs.is_empty() and downstairs[0].pursuit != null,
			"meter keeps campaign pursuit active")
	await _wait(8)
	await _go(0, 40)
	if args[1] == "fight":
		await _fight("SailorWing")
		await _duel("Sailor")
	await _go(0, 38)
	await _go(-23, 38)
	await _go(-22, 19)
	_report("Footboard")
	await _go(-21, 2)
	await _go(-18, 2)
	await _go(-15, -2)
	await _pull("RailLever")
	await _go(-15, 0)
	await _go(-9, 0)
	_report("Bridge")
	# Staying exposed for three seconds can now be fatal. Movement up to
	# this point must still succeed under the normal live route checks.
	var exposed := 0
	for i in 180:
		await _observe_tick()
		exposed += 1
		if game.drowsiness >= 100:
			break
	_check(not game.paused and (exposed == 180 or game.drowsiness == 100), "measured exposure")
	_check(game.objective.rail.travel == 1, "rail lowered")
	_report("After hold")
	var drinks := 0
	var packs := 0
	for p in game.supplies.get_children():
		if not p.visible and p.inside_crate == &"":
			drinks += int(p.relief > 0)
			packs += int(p.is_pack)
	var cost: int = game.pistol.capacity + game.pistol.PACK_CAPACITY * packs - game.pistol.available()
	_check(cost == fired, "pistol clicks paid, no refills")
	var top := 0.0
	for g in downstairs:
		top = maxf(top, g._floor)
	print("CHASE ", args, " exposure %.2fs " % (exposed / 60.0), "hits ", game.hits, " blocked ", game.blocked,
			" kills ", game.objective.results().kills, " water spent ", cost,
			" refills 0 packs ", packs, " drinks ", drinks, " peak ", peak,
			" climbed ", climbed.keys(), " max/end height ", Vector2(highest, top),
			" regained ", regained if regained else "none")
	quit(1 if failed else 0)
