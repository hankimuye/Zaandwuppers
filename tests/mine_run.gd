@abstract
extends "campaign_run.gd"
## Shared live input for the mine routes. Track a climber through the drop.
var route: String
var mode: int


func _vat(id: String) -> void:
	if game.pistol.water < game.pistol.CAPACITY:
		await super._vat(id)


func _follow(guard, count: int) -> void:
	for i in count:
		var to: Vector3 = guard.head_center() - eyes.global_position
		var yaw := atan2(-to.x, -to.z)
		var pitch := asin(to.normalized().y)
		var turn := Vector2(angle_difference(player.rotation.y, yaw), pitch - eyes.rotation.x)
		var mouse := InputEventMouseMotion.new()
		mouse.screen_relative = -(turn * 0.26).limit_length(0.06) / game.SENSITIVITY
		root.push_input(mouse)
		await _wait(1)


func _climber(id: String) -> void:
	var guard = game.get_node("Encounter/Guards/" + id)
	for i in 315:
		if i >= 14 and guard.winding_up and eyes.global_position.distance_to(guard.head_center()) < 9.9:
			break
		await _follow(guard, 1)
	await _follow(guard, 10)
	for i in 5:
		if guard.sleeping:
			break
		await _aim(guard.head_center())
		_click()
		await _follow(guard, 17)
		if guard.phase == guard.Phase.DROP:
			await _follow(guard, 34)
	_check(guard.sleeping, "soak " + id + " at " + str(guard.position))
	print("%.1f s  " % (ticks / 60.0), id, " water ", game.pistol.available(), " peak ", peak)
