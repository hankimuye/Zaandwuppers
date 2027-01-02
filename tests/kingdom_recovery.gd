extends "route_comparison.gd"
## Start with an empty blaster and 80% drowsiness on the previous map.
## Test just the opening fight in each arena, using the normal checkpoint limits.


func _opening(scene: PackedScene, approach: Vector2, landing: Vector2, shell: int, id: String) -> void:
	var gun := Gear.Pistol.new(null, 0, 0, true, true)
	gun.collect_weapon(gun.BLASTER)
	gun.water = 0
	carry = true
	game = scene.instantiate()
	game.difficulty = Difficulty.HARD
	game.entry_gear = Gear.new(gun, 0, 80)
	root.add_child(game)
	player = game.player
	eyes = game.eyes
	await _wait(30)
	_check(game.pistol.water == 12 and game.drowsiness == 50, "checkpoint recovery")
	await _go(approach.x, approach.y)
	await _refill(game.station)
	_check(game.pistol.water == 24, "top up at the entrance")
	await _go(landing.x, landing.y)
	_check(game.shield == shell, "take the shell")
	var before := blasts
	await _duel(id)
	_check(blasts > before, "use the carried gun")
	game.free()
	last_sand.clear()


func _run() -> void:
	await _opening(preload("res://pennant_run_trial.tscn"),
			Vector2(-22, 46), Vector2(-20, 45), 1, "Pennon")
	await _opening(preload("res://sandglass_trial.tscn"),
			Vector2(-2, 47), Vector2(0, 42), 2, "First")
	quit(1 if failed else 0)
