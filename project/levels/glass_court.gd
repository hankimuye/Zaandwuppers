@tool
extends "res://levels/kiln_masonry.gd"
## Outer walls of the timekeepers' court. The domes and gardens beyond them
## form the skyline from the upper galleries and lie outside the play space.
const PalacePalms := preload("res://levels/bazaar_palms.gd")
const ENAMEL := Color("117578")
const BRONZE := Color("a45a26")
const DOME_GOLD := Color("ffc251")


func _glass_court() -> void:
	_lower_floor(Rect2(-50, -52, 100, 104), [
			Vector2(46, 21), Vector2(46, 13), Vector2(46, 7), Vector2(36, 7),
			Vector2(36, -9), Vector2(44, -9), Vector2(44, -15), Vector2(44, -23)],
			Rect2(30, -8, 12, 14), Gallery.Style.SUN)
	var bounds := StaticBody3D.new()
	bounds.collision_layer = 32
	bounds.collision_mask = 0
	add_child(bounds)
	_curtain(bounds, Vector3(0, 0, -53), 104, PI)
	for side in [-1, 1]:
		_curtain(bounds, Vector3(side * 51, 0, 0), 104, side * PI/2)
		_curtain(bounds, Vector3(side * 30, 0, 53), 44, 0)
	_water_gate(bounds)
	_royal_gardens()


# Boosted jumps cannot clear the wall. Leave the space above the stones
# transparent to projectiles, including the gaps between merlons.
func _fence(bounds: StaticBody3D, at: Vector3, size: Vector3) -> void:
	var shape := BoxShape3D.new()
	shape.size = size + Vector3.UP * 58
	var fence := CollisionShape3D.new()
	fence.shape = shape
	fence.position = at + Vector3.UP * 29
	bounds.add_child(fence)


func _curtain(bounds: StaticBody3D, base: Vector3, span: int, yaw: float) -> void:
	var along := EAST.rotated(Vector3.UP, yaw)
	var inside := NORTH.rotated(Vector3.UP, yaw)
	var size := Vector3(2, 0, span) if absf(along.z) > 0.5 else Vector3(span, 0, 2)
	_block(base + Vector3.UP * 3.5, size + Vector3.UP * 7, SAND, true)
	_fence(bounds, base + Vector3.UP * 6.95, size)
	for row in [[0.43, 0.86, CHAR], [0.97, 0.22, BRICK], [5.8, 0.16, SALT],
			[6.17, 0.58, LAPIS], [6.52, 0.12, DOME_GOLD], [6.8, 0.4, BRICK]]:
		_slat(base + Vector3.UP * row[0], Vector3(span, row[1], 2.13), row[2], 0, 0, yaw)
	var stone := BoxShape3D.new()
	stone.size = Vector3(1.54, 1.51, 2.0) if absf(along.z) > 0.5 else Vector3(2.0, 1.51, 1.54)
	var count := roundi(span / 3.45)
	for i in count:
		var foot := base + along * (span * ((i + 0.5) / count - 0.5))
		var at := foot + Vector3.UP * 7.7
		_slat(at, Vector3(2, 1.4, 1.54), SALT, 0, 0, yaw)
		_slat(at + Vector3.UP * 0.74, Vector3(2.15, 0.16, 1.74), BRICK, 0, 0, yaw)
		_collision(at, stone)
		var inset := foot + inside * 1.02
		if i % 3:
			_slat(inset + Vector3.UP * 3.67, Vector3(0.43, 1.82, 0.08), CHAR, 0, 0, yaw)
			_slat(inset + Vector3.UP * 2.71, Vector3(0.79, 0.19, 0.21), BRICK, 0, 0, yaw)
		else:
			_slat(inset + Vector3.UP * 3.43, Vector3(1.46, 4.61, 0.1), BRICK, 0, 0, yaw)
			_slat(inset + Vector3.UP * 3.43 + inside * 0.09, Vector3(0.88, 0.88, 0.1), GLAZE, PI/4, 0, yaw)


func _water_gate(bounds: StaticBody3D) -> void:
	$ExitGate.position = Vector3(0, 0, 52)
	$ExitGate.rotation.y = PI
	_block(Vector3(0, -0.25, 52.8), Vector3(3.6, 0.5, 1.6), FLOOR, true)
	# Stop the player just beyond the trigger without hiding the lit passage.
	var stop := BoxShape3D.new()
	stop.size = Vector3(3.6, 3, 0.2)
	_collision(Vector3(0, 1.5, 53.7), stop)
	_block(Vector3(0, 6, 53), Vector3(16, 6, 2), DEEP, true)
	_fence(bounds, Vector3(0, 8.95, 53), Vector3(16, 0, 2))
	for side in [-1, 1]:
		_block(Vector3(side * 4.7, 1.5, 53), Vector3(6.6, 3, 2), DEEP, true)
		for row in [[3.0, 1.6, ENAMEL], [4.1, 0.35, DOME_GOLD], [4.48, 0.45, BRONZE],
				[6.26, 2.42, ENAMEL], [7.66, 0.24, BRASS]]:
			_slat(Vector3(row[0]*side, 1.78, 51.93), Vector3(row[1], 3.56, 0.12), row[2])
		var field := Vector3(6.26 * side, 3.66, 51.87)
		for dx in [-1.12, 1.12]:
			_slat(field + Vector3(dx, 0, -0.12), Vector3(0.09, 6.64, 0.09), DOME_GOLD)
		for y in [-2.31, 2.31]:
			var stud := field + Vector3(0, y, -0.16)
			_slat(stud, Vector3(0.67, 0.67, 0.21), BRONZE, PI/4)
			_slat(stud + NORTH * 0.11, Vector3(0.4, 0.4, 0.16), GLAZE, PI/4)
		_slat(field, Vector3(2.42, 7.32, 0.16), ENAMEL)
		for y in [0.36, 6.94]:
			_slat(Vector3(field.x, y, 51.81), Vector3(2.65, 0.38, 0.3), BRONZE)
		# The inlaid hourglass is repeated on either side of the gate.
		for sign_y in [-1, 1]:
			for i in 7:
				var point := field + Vector3(0, sign_y * (0.12 + i * 0.22), -0.1)
				_slat(point, Vector3(0.18 + i * 0.25, 0.224, 0.1), DOME_GOLD)
			_slat(field + Vector3(0, sign_y * 1.64, -0.13), Vector3(1.98, 0.21, 0.16), GLAZE)
	for i in range(-12, 13):
		var angle := i * PI / 25
		var radial := Vector3(sin(angle), cos(angle), 0)
		# Long and short marks pick out the dial above the exit.
		var long_tick := i % 3 == 0
		_slat(Vector3(0, 3.22, 51.77) + radial * 3.35,
				Vector3(0.115, 0.86 if long_tick else 0.38, 0.09), DOME_GOLD if long_tick else GLAZE, -angle)
		for row in [[2.87, 1.94, ENAMEL], [4.10, 0.43, DOME_GOLD], [4.54, 0.42, BRONZE]]:
			var center := Vector3(0, 3.22, 51.91)
			var at: Vector3 = center + radial * row[0]
			var color: Color = GLAZE if row[0] > 4.4 and i % 2 else row[2]
			_slat(at, Vector3(0.486 if row[0] < 3 else PI/25 * row[0], row[1], 0.16), color, -angle)
	for row in [[8.21, 0.23, DOME_GOLD], [8.59, 0.55, ENAMEL], [8.98, 0.24, BRONZE]]:
		_slat(Vector3(0, row[0], 53), Vector3(16.36, row[1], 2.55), row[2])


func _royal_gardens() -> void:
	var palms := PalacePalms.new()
	var domes := []
	for side in [-1, 1]:
		# A second court stands behind each wall, with palms along its roof.
		for angle in [0.0, PI/2]:
			var out: Vector3 = Vector3.BACK.rotated(Vector3.UP, angle) * side
			var along := EAST.rotated(Vector3.UP, angle)
			var base := out * (62 if angle == 0 else 60)
			var h := 12.5 if side == -1 else 10.5
			_slat(base + Vector3.UP * h/2, Vector3(110, h, 13), SALT, 0, 0, angle)
			_slat(base + Vector3.UP * (h - 1.25), Vector3(110, 1.08, 13.3), RUSSET, 0, 0, angle)
			_slat(base + Vector3.UP * h, Vector3(110, 0.36, 13.6), GLAZE, 0, 0, angle)
			for i in range(-16, 17):
				var stone := base + along * (i*3.26) + Vector3.UP * (h + 0.84) + out * 5
				_slat(stone, Vector3(1.77, 1.36, 1.38), SALT, 0, 0, angle)
				_slat(stone + Vector3.UP * 0.69, Vector3(1.97, 0.15, 1.51), BRICK, 0, 0, angle)
			for step in [-41, -31, -9, 7, 30, 42]:
				var bed: Vector3 = base + along * step - out * 4 + Vector3.UP * (h + 0.18)
				palms.build(self, bed, step * 0.43)
			for x in [-21, 20]:
				var height := float(19 + posmod(side * x, 7))
				_turret(base + along * x + Vector3.UP * height, 5, domes, x * side > 0)
		_turret(Vector3(side * 60, 28, -61), 7, domes, true)
		_turret(Vector3(side * 60, 21, 60), 7, domes, false)
		_turret(Vector3(side * 47, 30 + 3 * side, -91), 8, domes, true)
	var dome := SphereMesh.new()
	dome.is_hemisphere = true
	dome.radius = 0.5
	dome.height = 0.54
	dome.radial_segments = 24
	dome.rings = 9
	_batch(dome, domes)


func _turret(rim: Vector3, radius: float, domes: Array, crowned: bool) -> void:
	var d := 2 * radius
	_ring(rim - Vector3.UP * rim.y/2, d, rim.y, SALT)
	for row in [[-1.43, 0.83, 0.23, LAPIS], [-0.87, 0.21, 0.54, DOME_GOLD], [-0.33, 0.86, 0.88, BRICK]]:
		_ring(rim + Vector3.UP * row[0], d + row[2], row[1], row[3])
	for i in 12:
		var angle := TAU * i / 12
		var out := Vector3.BACK.rotated(Vector3.UP, angle)
		var foot := rim + out * (radius - 0.35)
		_slat(foot + Vector3.UP * 0.88, Vector3(radius * 0.28, 1.76, 1.2), GLAZE, 0, 0, angle)
		_slat(foot + Vector3.UP * 1.8, Vector3(radius * 0.31, 0.21, 1.36), ENAMEL, 0, 0, angle)
		var slit := foot + out * 0.36 + Vector3.DOWN * 4.24
		_slat(slit, Vector3(0.52, 2.97, 0.17), DEEP, 0, 0, angle)
		_slat(slit + Vector3.DOWN * 1.53, Vector3(1.13, 0.22, 0.61), BRONZE, 0, 0, angle)
		_slat(slit + Vector3.UP * 1.53, Vector3(0.84, 0.18, 0.46), GLAZE, 0, 0, angle)
	if crowned:
		_ring(rim + Vector3.UP * 1.82, d*0.67, 3.64, LAPIS)
		_ring(rim + Vector3.UP * 3.72, d*0.74, 0.26, GLAZE)
		_ring(rim + Vector3.UP * 3.97, d*0.79, 0.30, BRONZE)
		var crown := rim + Vector3.UP * 4.11
		domes.append([Transform3D(Basis.from_scale(Vector3.ONE * (d*0.76)), crown), DOME_GOLD])
		var tip := crown + Vector3.UP * (d * 0.405)
		_ring(tip + Vector3.UP * 0.82, 0.26, 1.8, BRONZE)
		_ring(tip + Vector3.UP * 0.47, 0.69, 0.63, DOME_GOLD)
