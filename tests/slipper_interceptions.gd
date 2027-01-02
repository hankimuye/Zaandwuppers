extends "market_interceptions.gd"
## Run with the full roster. Cover calls belong to the runner's floor.
const Trial := preload("res://lost_slippers_trial.tscn")
const Roller := preload("res://campaign/beddezeiker.gd")
const Bearer := preload("res://campaign/inkel.gd")


func _entry() -> void:
	game = Trial.instantiate()
	game.difficulty = 2
	player = game.get_node("Player")
	root.add_child(game)
	await _wait(180)
	_check(throws == 0 and peak == 0, "time to look around on Hard")
	game.free()


func _sidestep() -> void:
	# Bait the two guards beside the low moon with the same target. Back
	# away only after both have marked it. The shell checks the rolling body.
	game = Trial.instantiate()
	game.difficulty = 1
	player = game.get_node("Player")
	player.position = Vector3(-1, 0.01, -13)
	root.add_child(game)
	var roller: Roller = game.watch.get_node("Spin")
	var bearer: Bearer = game.watch.get_node("Moonstone")
	for i in 60:
		await physics_frame
		if roller.winding_up and bearer.winding_up:
			break
	_check(roller.winding_up and bearer.winding_up, "both attacks signalled")
	_key(KEY_S, true)
	for i in 41:
		await physics_frame
	_key(KEY_S, false)
	for i in 100:
		await physics_frame
		if roller.phase == Roller.Phase.BELLY:
			break
	_check(not roller.sand.struck and not bearer.sand.struck and game.drowsiness == 0,
			"backstep leaves the player clear of both attacks")
	_check(roller.phase == Roller.Phase.BELLY and bearer.phase == Bearer.Phase.REST
			and roller.position.distance_to(bearer.position) < 1.75,
			"the stopped roller and shell bearer are open together")
	game.free()


func _run() -> void:
	await _entry()
	await _sidestep()
	for lane: Vector3 in [Vector3(9, 0, -1), Vector3(8, 6, 1), Vector3(8, 6, -40)]:
		for mode in 3:
			await _cross("lost_slippers", mode, lane * Vector3(-1, 1, 1), lane)
	quit(1 if failed else 0)
