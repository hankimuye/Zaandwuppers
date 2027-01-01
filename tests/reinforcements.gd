extends "guard_trial.gd"
## Use resolved impacts, independent of the Korrel near-miss alarm.
const Trial := preload("res://stien_trial.tscn")


func _tunnel() -> void:
	var keeper = game.watch.get_node("Water")
	var patrol = game.watch.get_node("Scoop")
	var post: Vector3 = patrol.position
	var call: Vector3 = keeper.position
	keeper.soak(0)
	_check(patrol.alarm_left == 0.0, "zero soak makes no call")
	keeper.soak(100)
	_check(keeper.sleeping and patrol.alarm_left > 0.0 and patrol.squad.is_empty(),
			"the last hit on a keeper alerts an unpaired Korrel")
	await _step(34)
	game._pause(true)
	var stopped: Vector3 = patrol.position
	var memory: float = patrol.alarm_left
	await _step(15)
	_check(patrol.position == stopped and patrol.alarm_left == memory, "pause freezes run and alert")
	game._pause(false)
	await _step(42)
	_check(patrol.position.distance_to(call) < post.distance_to(call) - 3.0,
			"run at least three metres towards the keeper")

	# Roll curls on the approach to the player. The shell still rejects all damage.
	var roller = game.watch.get_node("Roll")
	var partner = game.watch.get_node("Tray")
	game.player.position = Vector3(-22, 0.01, 64)
	await _step(98)
	partner.position = Vector3(-17, 0, 58)
	roller.soak(100)
	_check(roller.armoured and roller._soak == 0 and partner.alarm_left > 0.0,
			"a splash on a rolling shell still brings help")
	await _step(56)
	_check(patrol.hunt.remaining > 0.0 and patrol.hunt.last_seen.distance_to(game.player.position) < 0.2,
			"an unpaired Korrel keeps pursuing after its relief run while the player is visible")
	var late = game.watch.get_node("Coal")
	late.position = call + Vector3.LEFT * 4
	keeper.soak(1)
	_check(late.alarm_left == 0.0, "an already sleeping keeper cannot call again")


func _fork() -> void:
	var keeper = game.watch.get_node("Shine")
	var first = game.watch.get_node("Drift")
	var second = game.watch.get_node("Pin")
	var near = game.watch.get_node("Grain")
	var far = game.watch.get_node("Tine")
	keeper.position = Vector3(-6, 0, 20)
	near.position = Vector3(-11, 0, 20)
	far.position = Vector3(1, 0, 20)
	keeper.soak(1)
	_check(first.alarm_left > 0.0 and second.alarm_left == 0.0,
			"the nearby Korrel answers without relaying to its squad")
	_check(near._alert_left > 0.0 and far._alert_left == 0.0,
			"the Drulepuul five metres away answers, the one at seven stays quiet")
	second.position = first.position + Vector3.LEFT * 16
	first.soak(1)
	_check(second.alarm_left > 0.0, "a direct hit still calls the paired Korrel at sixteen metres")


func _barriers() -> void:
	var keeper = game.watch.get_node("Lane")
	var sentry = game.watch.get_node("Bar")
	keeper.position = Vector3(21, 0, -4)
	sentry.position = Vector3(15, 0, -4)
	keeper.soak(1)
	_check(sentry.alarm_left == 0.0, "the east wall stops a six-metre call")
	# The open ramp has line of sight across a three-metre height difference.
	keeper.position = Vector3(0, 3, -23)
	sentry.position = Vector3(0, 6, -31)
	keeper.soak(1)
	_check(sentry.sees(keeper.splash_center()) and sentry.alarm_left == 0.0,
			"no call between different heights even in clear sight")
	sentry.soak(100)
	keeper.position = Vector3(0, 6, -37)
	keeper.soak(1)
	_check(sentry.sleeping and sentry.alarm_left == 0.0, "a sleeper cannot answer")


func _run() -> void:
	await _load_trial(Trial, 1)
	await _tunnel()
	_fork()
	_barriers()
	game.free()
	print("Reinforcements %d/%d" % [checks - failures, checks])
	quit(1 if failures else 0)
