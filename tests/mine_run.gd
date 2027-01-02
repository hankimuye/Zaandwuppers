@abstract
extends "campaign_run.gd"
## Shared live input for the mine routes. Track a climber through the drop.
var route: String
var mode: int


func _vat(id: String) -> void:
	if game.pistol.water < game.pistol.capacity:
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


func _roller(id: String) -> void:
	var guard = game.get_node("Encounter/Guards/" + id)
	var dodges := 0
	var shots := 0
	for tick in 550:
		if guard.sleeping:
			break
		var target: Vector3 = guard.splash_center()
		if guard.phase == guard.Phase.BELLY:
			target = guard.belly_center()
		elif guard.phase == guard.Phase.PROWL:
			target = guard.head_center()
		var to := target - eyes.global_position
		var change := Vector2(angle_difference(player.rotation.y, atan2(-to.x, -to.z)),
				asin(to.normalized().y) - eyes.rotation.x)
		var mouse := InputEventMouseMotion.new()
		mouse.screen_relative = -(change * 0.34).limit_length(0.10) / game.SENSITIVITY
		root.push_input(mouse)
		if guard.armoured and guard.winding_up:
			_key(KEY_A, true)
			await _wait(35)
			_key(KEY_A, false)
			dodges += 1
		elif (guard.phase == guard.Phase.BELLY or guard.phase == guard.Phase.PROWL) \
				and to.length() <= 9.9 and change.length() < 0.055 and game.pistol.ready_to_fire():
			_click()
			shots += 1
			await _wait(16)
		else:
			await _wait(1)
	_check(guard.sleeping, "soak " + id + " at " + str(guard.position))
	print("%.1f s  " % (ticks / 60.0), id, " shots ", shots, " water ", game.pistol.available(),
			" drowsy ", game.drowsiness, " sidesteps ", dodges, " at ", player.position)


func _ambush(id: String) -> void:
	var guard = game.get_node("Encounter/Guards/" + id)
	var sidestep := false
	for i in 490:
		if guard.sleeping:
			break
		var target: Vector3 = guard.global_position + Vector3.UP * 0.42
		if guard.splashable():
			target = guard.head_center()
		var to := target - eyes.global_position
		var turn := Vector2(angle_difference(player.rotation.y, atan2(-to.x, -to.z)),
				asin(to.normalized().y) - eyes.rotation.x)
		var mouse := InputEventMouseMotion.new()
		mouse.screen_relative = -(turn * 0.27).limit_length(0.058) / game.SENSITIVITY
		root.push_input(mouse)
		if not sidestep and guard.phase == guard.Phase.TUNNEL and guard._travel >= 4.5:
			sidestep = true
			_key(KEY_A, true)
		elif sidestep and guard.phase == guard.Phase.STRIKE:
			sidestep = false
			_key(KEY_A, false)
		if guard.splashable() and not guard.winding_up and to.length() <= 9.9 \
				and turn.length() < 0.058 and game.pistol.ready_to_fire():
			_click()
		await _wait(1)
	_key(KEY_A, false)
	_check(guard.sleeping, "soak " + id + " at " + str(guard.position))
	print("%.1f s  " % (ticks / 60.0), id, " water ", game.pistol.available(), " peak ", peak)


func _moth(id: String, wait_for_dive := false) -> void:
	var guard = game.get_node("Encounter/Guards/" + id)
	var dodged := false
	var shots := 0
	for i in 530:
		if guard.sleeping:
			break
		var to: Vector3 = guard.head_center() - eyes.global_position
		var change := Vector2(angle_difference(player.rotation.y, atan2(-to.x, -to.z)),
				asin(to.normalized().y) - eyes.rotation.x)
		var mouse := InputEventMouseMotion.new()
		mouse.screen_relative = -(change * 0.34).limit_length(0.10) / game.SENSITIVITY
		root.push_input(mouse)
		if not dodged and guard.phase == guard.Phase.DIVE:
			_key(KEY_A, true)
			await _wait(22)
			_key(KEY_A, false)
			dodged = true
		elif (not wait_for_dive or shots < 2 or dodged) and guard.phase in [guard.Phase.HOVER, guard.Phase.FLARE] \
				and change.length() < 0.055 and to.length() < 9.85 and game.pistol.ready_to_fire():
			_click()
			shots += 1
		await _wait(1)
	_check(guard.sleeping, "soak " + id + " at " + str(guard.position))
	print("%.1f s  " % (ticks / 60.0), id, " water ", game.pistol.available(), " peak ", peak)
