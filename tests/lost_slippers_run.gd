extends "route_comparison.gd"
## Follow the upper bridge or use the centre stairs first. Neither run
## requires a new weapon, a damage bonus or a checkpoint weapon.
const Map := preload("res://lost_slippers_trial.tscn")


func _leg(x: float, z: float, pitch := -0.035) -> void:
	await _go(x, z, pitch)
	print("%.1f " % (ticks / 60.0), player.position, " pairs ", game.objective.pairs,
			" water ", game.pistol.available(), " drowsy ", game.drowsiness, " attacks ", throws)


func _run() -> void:
	var route := _start_route(Map, "bridge", "stairs")
	if route.is_empty():
		return
	await _wait(8)
	await _leg(0, 40)
	await _duel("Shears", 15)
	await _leg(-17, 42)
	await _leg(-26, 42)
	await _leg(-26, 30, 0.17)
	await _leg(-26, 12, 0.27)
	if route == "stairs":
		if game.difficulty != Difficulty.EASY:
			await _duel("Lace")
		await _leg(-22, 11)
		await _leg(-26, 10)
		await _leg(-24, 3.6)
	await _leg(-26, 1)
	if route == "bridge":
		await _leg(26, 1)
		await _leg(26, 6, 0.13)
		await _leg(26, -23)
		await _moon(1)
		await _leg(-26, -14, 0.13)
		await _leg(-26, -40)
	else:
		await _leg(-28, -8)
		await _leg(-26, -14, 0.13)
		await _leg(-26, -26)
		await _leg(-26, -23)
		await _moon(-1)
		await _leg(26, -26)
		await _leg(26, 10, 0.13)
		await _leg(22, 11)
		await _leg(26, 10)
		await _leg(26, 1)
		await _leg(24, -1.6)
		await _leg(-16, 3.8)
		await _leg(-26, 1)
		await _leg(-26, -14)
		await _leg(-29, -34)
		await _leg(-26, -40)
	_check(game.objective.exit_ready, "match the two pairs")
	await _leg(0, -40)
	await _leg(0, -53, 0.19)
	await _finish_route(route)


func _moon(side: int) -> void:
	await _leg(5 * side, -23, -0.28)
	if side < 0:
		await _leg(5 * side, -28)
		await _leg(0, -28)
		await _leg(2, -30)
		await _leg(0, -28)
		await _leg(0, -14, 0.15)
		await _leg(-5 * side, -19)
	else:
		await _leg(5, -20)
		await _leg(0, -20)
		await _leg(0, -26, 0.15)
		await _leg(-5, -26)
	await _leg(-5 * side, -23)
	await _leg(-26 * side, -23, 0.28)
