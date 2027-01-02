extends "sun_gate.gd"
## Check physical access with intact crates, a closed exit and combat frozen.
const Barrel := preload("res://levels/refill.gd")


func _rim_clear(vat: Barrel) -> bool:
	var rim := CylinderShape3D.new()
	rim.radius = Barrel.SIZE[vat.capacity].x
	rim.height = 0.1
	var probe := PhysicsShapeQueryParameters3D.new()
	probe.shape = rim
	probe.collision_mask = STATIC_MASK
	probe.exclude = [vat.get_rid()]
	probe.transform.origin = vat.global_position + Vector3.UP * vat.water_y
	return vat.get_world_3d().direct_space_state.intersect_shape(probe, 1).is_empty()


func _approach(vat: Barrel, reached: Dictionary, sequence: int) -> int:
	var gun = session.pistol
	gun.water = 0
	var center := _cell(vat.global_position)
	var surface := vat.global_position + Vector3.UP * vat.water_y
	var radius := ceili(gun.DIP_REACH / CELL)
	var count := 0
	var position: Vector3
	# Try only standing positions connected to spawn on this storey.
	for x in range(-radius, radius + 1):
		for z in range(-radius, radius + 1):
			var cell := center + Vector3i(x, 0, z)
			if not reached.has(cell):
				continue
			session.player.global_position = reached[cell] + Vector3.UP * 0.001
			gun.update_dip(gun.DIP_SECONDS, Basis.looking_at(surface - session.eyes.global_position))
			if gun.source == vat and gun.submerged:
				count += 1
				position = session.player.global_position
	if count == 0:
		return 0
	# Use the actual refill transaction from one successful position.
	session.player.global_position = position
	var aim := Basis.looking_at(surface - session.eyes.global_position)
	gun.update_dip(gun.DIP_SECONDS, aim)
	var amount: int = gun.refill(session.ROUND_ID, session.LIFE_ID, sequence, aim)
	return count if amount == (gun.capacity if vat.capacity == 0 else vat.capacity) else 0


func _run() -> void:
	for level in ["bucket_bazaar", "kiln_steps"]:
		session = load("res://%s_trial.tscn" % level).instantiate()
		root.add_child(session)
		session.set_physics_process(false)
		await _ticks(2)
		var reached := _walking_surface(session.player)
		for i in session._vats.size():
			var vat: Barrel = session._vats[i]
			var clear := _rim_clear(vat)
			var count := _approach(vat, reached, i + 1)
			_check(clear and count > 0, "%s %s rim clear %s, %d dip positions" % [level, vat.name, clear, count])
		session.free()
	print("Market refill failures: ", failures)
	quit(0 if failures == 0 else 1)
