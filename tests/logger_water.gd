extends "guard_trial.gd"
## Resolve actual jets and projectiles against the animated poses in Jolt.
const Trial := preload("res://bell_yard_trial.tscn")
const Heavy := preload("res://campaign/ouwe_logger.gd")
const Zone := Heavy.Zones.Zone
const Pistol := preload("res://player/water_pistol.gd")
const Projectile := preload("res://player/water_projectile.gd")
var actor: Heavy
var calls := 0


func _start(slot := Pistol.STARTER, exposed := false) -> void:
	await _load_trial(Trial, 1)
	actor = game.guards[0]
	if exposed:
		await _until(Heavy.Phase.REST, 340)
		await _step(6)
	calls = 0
	actor.splashed.connect(func(_at: Vector3): calls += 1)
	game.pistol.collect_weapon(slot)
	game.view.equip(slot)


func _stand(offset: Vector3) -> void:
	game.player.global_position = actor.to_global(offset + Vector3.UP * 0.001)


func _jets() -> void:
	await _start()
	_stand(Vector3.BACK * 4.5)
	_shoot(actor.head_center())
	_check(actor._soak == 0 and calls == 1 and game.pistol.water == 11
			and game.overlay._message == "Deflected!", "a closed head costs water and sounds the alarm")
	await _start(Pistol.STARTER, true)
	_stand(Vector3.BACK * 4.5)
	for side in 2:
		var paw := actor.to_global(actor._look.paw_pose(side).origin)
		_check(_trace(game.eyes.global_position, paw) == Zone.SHELL, "moving paw %d has a protected sole" % side)
		_shoot(paw)
		_check(actor._soak == 0 and game.overlay._message == "Deflected!", "forepaw deflects jets during rest")
		await _step(14)
	_shoot(actor.head_center())
	_check(actor._soak == 2 and game.overlay._message.contains("Headshot"), "lowered face takes two")
	await _step(3)
	_check(actor._look._hit_phase < 1 and actor.phase == Heavy.Phase.REST, "recoil during recovery")
	await _step(11)
	_stand(Vector3.RIGHT * 4.5)
	_shoot(actor.splash_center())
	_check(actor._soak == 3 and game.overlay._message.contains("Body hit"), "one on the flank")
	await _step(14)
	_stand(Vector3.BACK * 4.5)
	game.double_left = 5.0
	_shoot(actor.head_center())
	_check(actor._soak == 7 and calls == 5, "doubled headshot adds four")
	await _until(Heavy.Phase.RISE, 75)
	await _step(12)
	_stand(Vector3.BACK * 4.5)
	_shoot(actor.head_center())
	_check(actor._soak == 7 and calls == 6 and game.overlay._message == "Deflected!",
			"dry crust returns immediately without losing earlier soak")


func _profile() -> void:
	await _start(Pistol.STARTER, true)
	_stand(Vector3.BACK * 4.5)
	for side in [-1, 1]:
		var horn := actor.to_global(actor._look.head_pose() * Vector3(0.90 * side, 0.25, 0.30))
		_check(_trace(game.eyes.global_position, horn) == Zone.SHELL, "horn follows the lowered head")
		_shoot(horn)
		_check(actor._soak == 0 and game.overlay._message == "Deflected!", "horn deflects a jet")
		await _step(14)
	_stand(Vector3.RIGHT * 4.5)
	var crest := actor.to_global(actor._look.body_pose() * Vector3(0, 1.23, 0.15))
	_shoot(crest)
	_check(actor._soak == 1 and game.overlay._message.contains("Body hit"), "the solid crest takes body damage")


func _twin() -> void:
	await _start(Pistol.TWIN, true)
	_stand(Vector3.BACK * 3.4)
	game.double_left = 5.0
	_shoot(actor.head_center())
	_check(actor._soak == 16 and calls == 1 and not actor.sleeping, "both boosted streams count, one alarm")
	await _step(41)
	_stand(Vector3.BACK * 3.4)
	_shoot(actor.head_center())
	await _step(4)
	_check(actor.sleeping and calls == 2 and not actor.splashable() and actor.collision_layer == 0
			and not actor.sand.visible and game.objective.results().kills == 1, "one sleep removes guard and wave")
	await _step(37)
	_stand(Vector3.BACK * 3.4)
	_shoot(actor.head_center())
	await _step(3)
	_check(calls == 2 and game.objective.results().kills == 1, "no repeat score or alarm")


func _projectiles(slot: int) -> void:
	var rocket := slot == Pistol.ROCKET
	var label := "rocket" if rocket else "bomb"
	for exposed in [false, true]:
		await _start(slot, exposed)
		_stand(Vector3.BACK * 7.5)
		game.double_left = 5.0
		_shoot(actor.head_center())
		var shot: Projectile = game.projectiles.get_child(0)
		var landed := false
		for i in 90:
			if shot.advance(TICK):
				landed = true
				game._splash(shot)
				break
		if not landed:
			_check(false, label + " failed to land")
			continue
		var shape := shot.direct_shape(actor)
		_check(shape >= 0 and actor._zones.zone(shape) == Zone.HEAD,
				"%s reaches face in flight" % label)
		var power := 12 if rocket else 8
		_check(actor._soak == (power if exposed else 0) and calls == 1,
				"boosted %s obeys armour without a second head bonus, open %s" % [label, exposed])


func _run() -> void:
	await _jets()
	await _profile()
	await _twin()
	await _projectiles(Pistol.LAUNCHER)
	await _projectiles(Pistol.ROCKET)
	game.free()
	print("Ouwe logger water %d/%d" % [checks - failures, checks])
	quit(1 if failures else 0)
