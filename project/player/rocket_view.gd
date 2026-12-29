extends "res://player/bomb_view.gd"
## A spinning drop with three swept fins and two strands of foam.
const WAKE_STEPS := 18


func fly(point: Vector3, velocity: Vector3) -> void:
	if _beads.visible_instance_count > 0:
		_trail += global_position.distance_to(point)
	global_position = point
	if not velocity.is_zero_approx():
		basis = Basis(Quaternion(Vector3.FORWARD, velocity.normalized()))

	# The nose is the collision point. Let the body emerge from the nozzle.
	var growth := minf(1.0, _trail / 0.78)
	_drop(0, Vector3.BACK * 0.21 * growth, Vector3(0.123, 0.123, 0.21) * growth, BLUE)
	_drop(1, Vector3.BACK * 0.37 * growth, Vector3(0.092, 0.092, 0.094) * growth, AQUA)
	for i in 3:
		var spin := Basis(Vector3.BACK, i * TAU / 3.0 + _trail * 1.35)
		var centre := spin * Vector3(0.13, 0.0, 0.36) * growth
		var fin := spin * Basis(Vector3.UP, 0.79)
		fin = fin.scaled_local(Vector3(0.052, 0.029, 0.156) * growth)
		_beads.set_instance_transform(2 + i, Transform3D(fin, centre))
		_beads.set_instance_color(2 + i, AQUA)
		_drop(5 + i, spin * Vector3(0.222, 0.0, 0.46) * growth, Vector3.ONE * 0.028 * growth, FOAM)

	# Grow only into space already travelled. The twist stays in place as the
	# rocket moves on and the strands break into progressively smaller drops.
	var count := 8
	for i in WAKE_STEPS:
		var distance := 0.43 + 0.105 * i
		if distance + 0.10 > _trail:
			break
		var t := float(i) / WAKE_STEPS
		var angle := (_trail - distance) * 4.4
		var coil := Vector3(cos(angle), sin(angle), 0.0) * (0.035 + 0.11 * t)
		var size := Vector3(0.059, 0.059, 0.095) * (1.0 - 0.92 * t)
		_drop(count, Vector3.BACK * distance + coil, size, FOAM)
		_drop(count + 1, Vector3.BACK * distance - coil, size, AQUA)
		count += 2
	_beads.visible_instance_count = count


func burst(point: Vector3, normal: Vector3) -> void:
	super.burst(point, normal)
	scale = Vector3.ONE * 1.3
