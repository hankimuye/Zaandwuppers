extends "campaign_run.gd"
## One full tank against two regulars, a veteran and its Pinnevoegel.
## The fixture brings Port and Tack in from the west, beside Sailor and
## SailorWing. After staging, use normal mouse and key events for up to 8 s.
## Aim for the body. Movement and the twin's two jets can cause headshots.
const Pistol := preload("res://player/water_pistol.gd")
const Gear := preload("res://campaign/entry_gear.gd")
const ORDER := ["Sailor", "Port", "Tack", "SailorWing"]
const LIMIT := 480
var dried := 0
var held := false


class Meter:
	extends "res://main.gd"
	var hits := 0
	var heads := 0
	var bodies := 0
	var other := 0

	# A twin pull sends two jets. Count their actual contacts before the
	# session resolves the batch and disables any sleeping guard's zones.
	func _fire_streams(shot: Dictionary) -> void:
		for stream in shot.streams:
			var zone = stream.collider
			if not zone is Guard.Zones:
				other += 1
			elif zone.zone(stream.shape) == Guard.Zones.Zone.HEAD:
				heads += 1
			else:
				bodies += 1
		super(shot)

	func _sand_hit(damage: int) -> void:
		hits += 1
		super(damage)


func _target():
	for id in ORDER:
		var g = game.watch.get_node(id)
		if not g.sleeping:
			return g
	return null


func _hold_rotary(value: bool) -> void:
	if held == value:
		return
	held = value
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = value
	root.push_input(event)


func _track(g, slot: int, cost: int) -> void:
	var to: Vector3 = g.splash_center() - eyes.global_position
	var pitch := asin(to.normalized().y)
	if slot == Pistol.LAUNCHER:
		pitch -= 0.2
	var turn := Vector2(angle_difference(player.rotation.y, atan2(-to.x, -to.z)), pitch - eyes.rotation.x)
	var mouse := InputEventMouseMotion.new()
	mouse.screen_relative = -turn.limit_length(0.10) / game.SENSITIVITY
	root.push_input(mouse)
	var reach: float = Pistol.WEAPONS[slot].get("reach", 15.0)
	var aligned := turn.length() < 0.11 and to.length() < reach
	if slot == Pistol.ROTARY:
		_hold_rotary(aligned and game.pistol.available() > 0)
	elif aligned and game.pistol.available() >= cost and game.pistol.ready_to_fire():
		_click()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 3 or args[0] not in ["medium", "hard"] \
			or args[1] not in ["1", "2", "3", "4", "5", "6"] \
			or args[2] not in ["base", "tank", "blaster", "both"]:
		print("Expected -- medium|hard 1..6 base|tank|blaster|both")
		quit(1)
		return
	var slot := args[1].to_int()
	game = load("res://midnight_nursery_trial.tscn").instantiate()
	var encounter: PackedScene = game.encounter_scene
	var combat: bool = game.campaign_combat
	game.set_script(Meter)
	game.campaign_combat = combat
	game.encounter_scene = encounter
	game.large_tank = args[2] in ["tank", "both"]
	game.strong_blaster = args[2] in ["blaster", "both"]
	game.difficulty = 1 if args[0] == "medium" else 2
	game.guard_roster = load(get_script().resource_path.get_base_dir().path_join("nursery_firefight.tscn"))
	game.get_node("Player").position = Vector3(0, 0.01, 39)
	var gun := Pistol.new(game.get_node("Player"), 1, 1, game.large_tank, game.strong_blaster)
	gun.collect_weapon(slot)
	game.entry_gear = Gear.new(gun, 0, 0)
	root.add_child(game)
	player = game.player
	eyes = game.eyes
	var wing = game.watch.get_node("SailorWing")
	_check(wing.partner == game.watch.get_node("Sailor") and game.guards.size() == 4, "cooperating patrol")
	wing.dried.connect(func(): dried += 1)
	var start: int = game.pistol.water
	var cost: int = game.pistol.shot_cost()
	_check(start == game.pistol.capacity and start == (24 if game.large_tank else 12), "full test tank")
	if slot == Pistol.BLASTER:
		_check(game.pistol.strength() == (3 if game.strong_blaster else 2) and cost == game.pistol.strength(),
				"blaster cost and strength")
	if slot in [Pistol.LAUNCHER, Pistol.ROCKET]:
		_check(start == cost * (3 if slot == Pistol.LAUNCHER else 2), "unchanged launcher allowance")
	print("Tank ", start, " strength ", game.pistol.strength(), " cost ", cost)
	var dry := 0
	var last_kills := 0
	for tick in LIMIT:
		var target = _target()
		if target == null or game.drowsiness >= 100:
			break
		# Short alternating strafes. Finish the same drill under fire even if dry.
		if tick % 30 == 0:
			_key(KEY_A, tick % 60 == 0)
			_key(KEY_D, tick % 60 != 0)
		var before: int = game.pistol.water
		_track(target, slot, cost)
		await _observe_tick()
		if slot == Pistol.ROTARY and game.pistol.water < before:
			fired += 1
		if dry == 0 and game.pistol.water < cost:
			dry = ticks
		_check(game.pistol.slot == slot and game.pistol.pack == 0 and game.pistol.water == start - fired * cost,
				"no free shot, pack or refill")
		var kills: int = game.objective.results().kills
		if kills != last_kills:
			print("At %.2f s " % (ticks / 60.0), kills, " soaked in ", fired, " shots")
			last_kills = kills
	_hold_rotary(false)
	_key(KEY_A, false)
	_key(KEY_D, false)
	var left := 0
	for g in game.guards:
		left += roundi(g.strength_remaining() * g._soak_required)
	_check(fired > 0 and distance > 1 and not game.paused and game.shield == 0 and game.double_left == 0,
			"live, unassisted combat")
	if slot != Pistol.ROCKET and slot != Pistol.LAUNCHER:
		_check(game.heads + game.bodies + game.other == fired * (2 if slot == Pistol.TWIN else 1), "jet contacts")
		print("Contacts   head ", game.heads, " body ", game.bodies, " other ", game.other)
	print("FIREFIGHT ", args, " time %.2f " % (ticks / 60.0), "shots ", fired, " water ", start - game.pistol.water,
			" dry ", "%.2f" % (dry / 60.0) if dry else "never", " kills ", game.objective.results().kills,
			" soak left ", left, " attacks ", throws, " hits ", game.hits, " peak ", peak, " rescues ", dried)
	quit(1 if failed else 0)
