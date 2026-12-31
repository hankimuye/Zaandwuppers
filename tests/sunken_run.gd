@abstract
extends "mine_run.gd"
## Shared pistol manoeuvres for Sunken World route tests. Each map supplies
## its own approach, choice of targets, refill stops and victory checks.
const Heavy := preload("res://campaign/ouwe_logger.gd")
const Phase := Heavy.Phase
var stopped := 0


func _slam(id: String) -> void:
	var guard: Heavy = game.watch.get_node(id)
	var jumped := false
	var help := guard.partner
	await _aim(guard.head_center())
	for i in 1200:
		if guard.sleeping:
			break
		if guard.phase == Phase.STRIKE and not jumped:
			jumped = true
			_key(KEY_SPACE, true)
			_key(KEY_SPACE, false)
		if guard.phase == Phase.REST:
			jumped = false
			if help and not help.sleeping:
				await _duel(help.name, 0)
			elif game.pistol.ready_to_fire():
				var to := guard.head_center() - eyes.global_position
				if -eyes.global_basis.z.dot(to.normalized()) > 0.999 and to.length() < 9.95:
					_click()
		await _follow(guard, 1)
	_check(guard.sleeping, "soak %s at %s, soak %s" % [id, guard.position, guard._soak])
	print("%.1f s  " % (ticks / 60.0), id, " water ", game.pistol.available(),
			" drowsy ", game.drowsiness, " attacks ", throws, " at ", player.position)


func _gnat(id: String) -> void:
	var guard = game.watch.get_node(id)
	await _aim(guard.head_center())
	for i in 8:
		if guard.sleeping:
			break
		_click()
		await _follow(guard, 14)
	_check(guard.sleeping, "soak " + id)


func _fill(id: String, x: float, z: float) -> void:
	await _go(x, z)
	await _vat(id)


func _storm(id: String) -> void:
	var guard = game.watch.get_node(id)
	await _aim(guard.global_position + Vector3.UP * 0.53)
	for i in 12:
		if guard.sleeping:
			break
		var marked: bool = guard.winding_up and guard.sand.visible
		_click()
		await _wait(2)
		if marked and not guard.sleeping and not guard.sand.visible:
			stopped += 1
		await _wait(18)
	_check(guard.sleeping, "soak caster " + id)
	print("%.1f s  " % (ticks / 60.0), id, " water ", game.pistol.available(),
			" drowsy ", game.drowsiness, " interrupted ", stopped)


func _shell(id: String, side := KEY_A) -> void:
	var crab = game.get_node("Encounter/Guards/" + id)
	await _aim(crab.shell_center())
	for i in 550:
		if crab.sleeping:
			break
		if crab.winding_up:
			_key(side, true)
			await _follow(crab, 39)
			_key(side, false)
			# One dodge per flash. On Easy the warning outlasts the step.
			for frame in 15:
				if not crab.winding_up:
					break
				await _follow(crab, 1)
			side = KEY_D if side == KEY_A else KEY_A
		var to: Vector3 = crab.head_center() - eyes.global_position
		var flank: bool = crab.global_basis.z.dot(-to.normalized()) < 0.53
		if (crab._opening > 0.65 or flank) and to.length() < 9.9 \
				and -eyes.global_basis.z.dot(to.normalized()) > 0.999 and game.pistol.ready_to_fire():
			_click()
		await _follow(crab, 1)
	_check(crab.sleeping, "soak " + id + " at " + str(crab.position) + " soak " + str(crab._soak))
	print("%.1f s  " % (ticks / 60.0), id, " water ", game.pistol.available(),
			" drowsy ", game.drowsiness, " attacks ", throws, " at ", player.position)
