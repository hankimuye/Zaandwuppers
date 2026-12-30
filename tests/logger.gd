extends "guard_trial.gd"
## Staged timing, real player collision and local alarms. The full route
## exercises the same interactions without staging player positions.
const Trial := preload("res://bell_yard_trial.tscn")
const Heavy := preload("res://campaign/ouwe_logger.gd")
const Phase := Heavy.Phase
const Wave := Heavy.Wave
var actor: Heavy


func _start(mode := 1) -> void:
	await _load_trial(Trial, mode)
	actor = game.guards[0]


func _timing(mode: int) -> void:
	await _start(mode)
	var start := actor.position
	var foot := actor._look._feet[0].transform
	var paw := actor._look.paw_pose(0)
	await _step(24)
	_check(actor.phase == Phase.PRESS and actor.position.distance_to(start) > 0.6
			and foot != actor._look._feet[0].transform and paw != actor._look.paw_pose(0),
			"mode %d strides towards player on all four feet" % mode)
	_check(await _until(Phase.LIFT, 230) > 0, "mode %d starts warning" % mode)
	var left := actor._look._feet[0].position
	var right := actor._look._feet[1].position
	var fixed := actor.transform
	var origin := actor.sand.global_position
	_check(actor.armoured and actor.winding_up and actor.sand.visible
			and origin.distance_to(actor.to_global(Vector3(0, 0, Heavy.PLANT))) < 0.01,
			"mode %d fixes the impact point before the lift" % mode)
	game.player.position = origin + Vector3(5.5, 0.001, 0)
	var wait := await _until(Phase.STRIKE, 70)
	var expected := ceili([1.04, 0.80, 0.58][mode] / TICK)
	_check(absi(wait - expected) <= 1 and actor._look.paw_pose(0).origin.y > 3.5
			and actor._look.paw_pose(1).origin.y > 3.5, "mode %d raises both forepaws on time" % mode)
	_check(actor.head_center().y > 2.5 and is_equal_approx(left.y, 0.26)
			and left.is_equal_approx(actor._look._feet[0].position)
			and right.is_equal_approx(actor._look._feet[1].position),
			"mode %d rears on two planted hind feet" % mode)
	_check(await _until(Phase.IMPACT, 15) == 13 and fixed.is_equal_approx(actor.transform)
			and actor.sand.global_position.is_equal_approx(origin), "mode %d cannot steer the blow" % mode)
	var planted := actor._look.paw_pose(0).origin.lerp(actor._look.paw_pose(1).origin, 0.5)
	_check(actor.to_global(planted).distance_to(origin + Vector3.UP * 0.38) < 0.04
			and not actor.winding_up and actor.armoured, "paw contact matches the marked spot")
	await _until(Phase.REST, 25)
	_check(game.drowsiness == 0 and not actor.armoured and actor.head_center().y < 1.4,
			"mode %d clears the rim and exposes a lowered head" % mode)
	var recovery := await _until(Phase.RISE, 92)
	var duration := ceili([1.42, 1.10, 0.86][mode] / TICK)
	_check(absi(recovery - duration) <= 1 and actor.armoured, "mode %d closes after %d ticks" % [mode, recovery])
	_check(await _until(Phase.PRESS, 40) > 0 and not actor.sand.visible, "mode %d pursues again" % mode)


func _contact() -> void:
	await _start()
	await _until(Phase.LIFT, 230)
	await _step(26)
	var paw := actor._look.paw_pose(1)
	game._pause(true)
	await _step(25)
	_check(actor.winding_up and paw == actor._look.paw_pose(1), "pause freezes raised forelegs")
	game._pause(false)
	await _until(Phase.IMPACT, 60)
	await _step(2)
	var elapsed := actor._wave._age
	game._pause(true)
	await _step(28)
	_check(actor._wave._age == elapsed and game.drowsiness == 0, "pause freezes the wave before contact")
	game._pause(false)
	await _until(Phase.REST, 25)
	await _step(30)
	_check(actor._wave._passed and game.drowsiness == 38, "standing still takes exactly one hit")
	game.shield = 2
	await _until(Phase.IMPACT, 210)
	await _step(44)
	_check(game.shield == 1 and game.drowsiness == 38, "second slam consumes only one shield charge")
	game.shield = 0
	for expected in [76, 100]:
		await _until(Phase.IMPACT, 230)
		await _step(44)
		_check(game.drowsiness == expected and game.objective.results().kills == 0,
				"unguarded repeat slams reach %d drowsiness" % expected)


func _wave_cost(origin: Vector3, feet: Vector3, land := false) -> int:
	actor.sand.launch(actor.global_position, origin, actor.get_rid())
	actor._wave.touchdown()
	game.player.position = feet
	var cost := 0
	for i in 45:
		if land and i == 13:
			game.player.position.y = 0.001
		cost += actor.sand.advance(TICK, game.player)
	return cost


func _cover() -> void:
	await _start()
	var origin := Vector3(0, 0, 7)
	_check(_wave_cost(origin, Vector3(5.19, 0.001, 7)) == Wave.HIT, "standing near the outer edge is unsafe")
	_check(_wave_cost(origin, Vector3(5.21, 0.001, 7)) == 0, "step outside 5.2 metres")
	_check(_wave_cost(origin, Vector3(2.4, 0.44, 7)) == Wave.HIT, "a late jump still takes the wave")
	_check(_wave_cost(origin, Vector3(2.4, 0.46, 7), true) == 0, "jump over the rim and land inside it")
	_check(_wave_cost(origin, Vector3(2.4, -2, 7)) == 0, "no damage to the storey below")
	_check(_wave_cost(Vector3(3.1, 0, -3), Vector3(8.1, 0.001, -3)) == 0, "brick pier screens the slam")
	_check(_wave_cost(Vector3(3.1, 0, -6), Vector3(8.1, 0.001, -6)) == Wave.HIT, "open lane beyond the pier")
	_check(_wave_cost(Vector3(-11.6, 0, 13.8), Vector3(-11.6, 0.001, 18)) == 0, "intact crate screens the slam")
	_check(_wave_cost(Vector3(0, 0, 1.5), Vector3(4, 0.001, 1.5)) == 0, "refill barrel screens the slam")
	_check(not actor.sand.visible, "last crest fades without a second hit")


func _breaking_cover() -> void:
	await _start()
	var crate = game._crates[0]
	var origin: Vector3 = crate.position + Vector3.FORWARD * 2.2
	var feet: Vector3 = crate.position + Vector3(0, 0.001, 2)
	actor.sand.launch(actor.global_position, origin, actor.get_rid())
	actor._wave.touchdown()
	game.player.position = feet
	var cost := 0
	for tick in 35:
		if tick == 6:
			crate.soak(6)
			await physics_frame
		cost += actor.sand.advance(TICK, game.player)
	_check(crate.broken and cost == 0, "a crate that breaks behind the crest still screens this wave")
	_check(_wave_cost(origin, feet) == Wave.HIT, "the next wave passes through the broken crate")


func _support() -> void:
	await _start(2)
	var founder: Heavy = game.guards[1]
	var wing = game.guards[2]
	var start: Vector3 = wing.position
	game.player.position = Vector3(0, 0.001, -6.1)
	founder.deflect()
	_check(wing.alarm_left > 0 and actor.alarm_left == 0, "a blocked shot calls the local Korrel alone")
	await _step(20)
	_check(wing.position.distance_to(start) > 1.1 and wing.position.x < start.x,
			"the supporting guard runs to help")
	await _start(2)
	founder = game.guards[1]
	wing = game.guards[2]
	game.player.position = Vector3(0, 0.001, 0)
	wing.soak(1)
	_check(founder.alarm_left > 0 and actor.alarm_left == 0 and wing.alarm_left == 0,
			"Korrel brings the heavy into the fight without an alarm cascade")
	await _step(27)
	_check(founder.phase == Phase.PRESS and founder.position.x < -0.15 and founder.position.z > -12,
			"alerted heavy closes outside normal sight range on the opposite side")
	await _start()
	founder = game.guards[1]
	wing = game.guards[2]
	wing.position = Vector3(5, 0, -6.5)
	founder.position = Vector3(5, 0, 0.5)
	wing.soak(1)
	_check(founder.alarm_left == 0, "the solid pier breaks the call")


func _run() -> void:
	for mode in 3:
		await _timing(mode)
	await _contact()
	await _cover()
	await _breaking_cover()
	await _support()
	game.free()
	print("Ouwe logger %d/%d" % [checks - failures, checks])
	quit(1 if failures else 0)
