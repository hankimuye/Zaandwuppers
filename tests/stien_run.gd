@abstract
extends "mine_run.gd"
## Strafe across the open space while keeping the rising head in view.
## Shelter behind the nearer pillar to dip the pistol when the tank runs dry.


func _duel_boss(boss) -> void:
	var direction := 1
	var moving := false
	for i in 1150:
		if boss.sleeping:
			break
		if game.pistol.available() == 0:
			_key(KEY_A, false)
			_key(KEY_D, false)
			_key(KEY_SHIFT, false)
			moving = false
			var side := 1 if player.position.x >= 0 else -1
			await _go(8.0 * side, -34)
			await _vat("Last" if side > 0 else "Wake")
			await _go(3.0 * side, -34.5)
			direction = -side
			await _aim(boss.head_center())
		if moving and player.position.x * direction > 3.65:
			_key(KEY_D if direction > 0 else KEY_A, false)
			direction *= -1
			moving = false
		if not moving and boss.splashable():
			_key(KEY_SHIFT, true)
			_key(KEY_D if direction > 0 else KEY_A, true)
			moving = true
		var to: Vector3 = boss.head_center() - eyes.global_position
		var change := Vector2(angle_difference(player.rotation.y, atan2(-to.x, -to.z)),
				asin(to.normalized().y) - eyes.rotation.x)
		var mouse := InputEventMouseMotion.new()
		mouse.screen_relative = -change.limit_length(0.06) / game.SENSITIVITY
		root.push_input(mouse)
		if boss.splashable() and change.length() < 0.045 and game.pistol.ready_to_fire() and to.length() < 10.1:
			_click()
		await _wait(1)
	_key(KEY_SHIFT, false)
	_key(KEY_A, false)
	_key(KEY_D, false)
