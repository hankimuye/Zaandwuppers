extends "market_interceptions.gd"
## Use the real roster on both climbs. Stage the wing and storm checks, then
## run across each defended lane with the rest of the encounter active.
const Trial := preload("res://last_chime_trial.tscn")
const Wing := preload("res://campaign/pinnevoegel.gd")
const Skipper := preload("res://campaign/funnel_skipper.gd")
const STEP := 1.0 / 60.0


func _support(pair_name: String, interrupt: bool) -> void:
	var wing: Wing = game.watch.get_node(pair_name + "Wing")
	var ally = game.watch.get_node(pair_name)
	_check(wing.partner == ally and ally.veteran, pair_name + " is protected")
	ally.soak(2)
	wing.advance(STEP, player)
	_check(wing.phase == Wing.Phase.FAN, pair_name + " can be reached by its wing")
	if interrupt:
		wing.soak(1)
		_check(wing.phase == Wing.Phase.STAGGER, "break " + pair_name + " rescue")
	for i in 80:
		wing.advance(STEP, player)
	_check(ally.can_dry() == interrupt, pair_name + " stays wet only on interruption")


func _storm(id: String, feet: Vector3) -> void:
	var guard: Skipper = game.watch.get_node(id)
	player.position = feet
	for i in 100:
		guard.advance(STEP, player)
		if guard.winding_up:
			break
	_check(guard.winding_up and guard.sand.visible
			and guard.sand.global_position.distance_to(feet) < 0.1, id + " marks the correct floor")
	_check(guard.soak(1, true) and not guard.sand.visible, id + " interrupted at base")


func _run() -> void:
	game = Trial.instantiate()
	game.difficulty = 2
	root.add_child(game)
	player = game.player
	await _wait(180)
	_check(throws == 0 and peak == 0, "time to look around on Hard")
	game.free()

	game = Trial.instantiate()
	game.difficulty = 1
	root.add_child(game)
	game.set_physics_process(false)
	player = game.player
	await physics_frame
	_support("WestPendulum", false)
	_support("EastPendulum", true)
	_support("InnerChime", true)
	_support("OuterChime", false)
	_storm("InnerStorm", Vector3(0, 6, -12))
	_storm("OuterStorm", Vector3(16, 18, -38))
	_storm("LastStorm", Vector3(0, 18, -24))
	game.free()

	for lane in [[Vector3(-36, 0, 9), Vector3(-36, 0, -7)],
			[Vector3(12, 12, -26), Vector3(-5, 12, -26)],
			[Vector3(22, 18, -39), Vector3(6, 18, -39)]]:
		for mode in 3:
			await _cross("last_chime", mode, lane[0], lane[1])
	quit(1 if failed else 0)
