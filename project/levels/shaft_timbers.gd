@tool
extends "res://levels/chalk_mine.gd"
## Decks, open stairs and ironwork. The same beams mark traversable edges from above and below.
const RUST := Color("bd512d")
const GREEN := Color("128982")
const GILT := Color("ecaa39")
const PINE := Color("835739")
const INK := Color("193e48")
const AZURE := Color("54dbdc")


# The limits are also the inside edges used for the wall-climber anchors.
func _rock_block(x1: int, x2: int, z1: int, z2: int, h: float, tint := SHALE, base := 0.0) -> void:
	var mid := Vector3((x1 + x2) * 0.5, base + h * 0.5, (z1 + z2) * 0.5)
	_block(mid, Vector3(x2 - x1, h, z2 - z1), tint, true)


func _beam(a: Vector3, b: Vector3, width: float, height: float, paint: Color) -> void:
	var direction := b - a
	var frame := Basis.looking_at(direction, Vector3.UP)
	_trim.append([Transform3D(frame.scaled_local(Vector3(width, height, direction.length())), (a + b) / 2), paint])


func _deck(x1: int, x2: int, z1: int, z2: int, y: int, paint: Color) -> void:
	var at := Vector3((x1 + x2) / 2.0, y, (z1 + z2) / 2.0)
	var span := Vector3(x2 - x1, 0, z2 - z1)
	_block(at + Vector3.DOWN * 0.35, span + Vector3.UP * 0.7, OIL, true)
	for j in (z2 - z1) * 2:
		var z := z1 + 0.25 + 0.5 * j
		var stain := 0.022 * ((7 * j + 3) % 5)
		_slat(Vector3(at.x, y - 0.050, z), Vector3(span.x, 0.11, 0.495), PINE.lightened(stain))
		for edge in [x1 + 0.25, x2 - 0.25]:
			_slat(Vector3(edge, y + 0.002, z), Vector3(0.13, 0.009, 0.13), IRON, 0, 0, 0.78)
		if j % 7 == 0:
			_slat(Vector3(at.x, y - 0.9, z), Vector3(span.x, 0.38, 0.28), OAK)
	_slat(at + Vector3.DOWN * 0.42, span + Vector3(0.11, 0.37, 0.11), paint)
	_slat(at + Vector3.DOWN * 0.19, span + Vector3(0.15, 0.06, 0.15), BRASS)


func _guardrail(a: Vector3, b: Vector3, paint: Color) -> void:
	var up := Vector3.UP
	var length := a.distance_to(b)
	var shape := BoxShape3D.new()
	shape.size = (b - a).abs() + Vector3(0.21, 1.08, 0.21)
	_collision((a + b) / 2 + up * 0.54, shape)
	for y in [0.19, 0.95]:
		_beam(a + up * y, b + up * y, 0.24, 0.21, paint)
	_beam(a + up * 1.08, b + up * 1.08, 0.26, 0.07, BRASS)
	var count := ceili(length / 3.5)
	for i in count + 1:
		var p := a.lerp(b, float(i) / count)
		_slat(p + up * 0.56, Vector3(0.34, 1.12, 0.34), OIL)
		_slat(p + up * 1.14, Vector3(0.38, 0.1, 0.38), paint)
		if i < count:
			_beam(p + up * 0.24, p + (b - a) / count + up * 0.89, 0.13, 0.16, OAK)


# Six metres rise, fourteen run. The continuous underside leaves a passage
# beneath suspended flights. Ground flights have closed, solid foundations.
func _steps(foot: Vector3, heading: Vector3, paint: Color) -> void:
	var cross := heading.cross(Vector3.UP)
	var slope := heading * 14 + Vector3.UP * 6
	var hull := ConvexPolygonShape3D.new()
	var points := PackedVector3Array()
	for sign_x in [-1, 1]:
		var edge: Vector3 = cross * sign_x * 4
		points.append(edge)
		points.append(edge + slope)
		if foot.y > 0.0:
			points.append(edge + Vector3.DOWN * 0.55)
			points.append(edge + slope + Vector3.DOWN * 0.55)
		else:
			points.append(edge + heading * 14)
		var offset := foot + edge * 0.965
		_beam(offset - Vector3.UP * 0.27, offset + slope - Vector3.UP * 0.27, 0.32, 0.49, OIL)
		_beam(offset + Vector3.UP * 0.99, offset + slope + Vector3.UP * 0.99, 0.18, 0.16, paint)
		for j in 9:
			var stake := offset + slope * (j / 8.0)
			_slat(stake + Vector3.UP * 0.37, Vector3(0.18, 1.51, 0.18), OAK)
			_slat(stake + Vector3.UP * 1.10, Vector3(0.23, 0.09, 0.23), BRASS)
		var fence := ConvexPolygonShape3D.new()
		var ends := PackedVector3Array()
		for q in [edge * 0.94, edge]:
			for h in [0.0, 1.04]:
				ends.append(q + Vector3.UP * h)
				ends.append(q + Vector3.UP * h + slope)
		fence.points = ends
		_collision(foot, fence)
	hull.points = points
	_collision(foot, hull)
	_stairway(foot, slope)
	for j in 32:
		var at := foot + slope * ((j + 0.5) / 32.0)
		var width := cross.abs() * 8 + heading.abs() * 0.44
		var depth := (j + 1) * 0.1875 if foot.y == 0 else 0.55
		_slat(at + Vector3.UP * (0.092 - depth / 2), width + Vector3.UP * depth, PINE if j % 2 else OAK)
		_slat(at + Vector3.UP * 0.064 - heading * 0.16, cross.abs() * 8 + heading.abs() * 0.125 + Vector3.UP * 0.065, SALT)
		for side in [-1, 1]:
			_slat(at + cross * side * 3.35, cross.abs() * 0.63 + heading.abs() * 0.46 + Vector3.UP * 0.20, paint)


func _gantry(x: float, z: float, y: float, radius: float, paint: Color) -> void:
	var origin := Vector3(x, y, z)
	for side in [-1, 1]:
		var leg: Vector3 = origin + EAST * side * radius
		_prop(leg, 5.6)
		_slat(leg + Vector3(-0.88 * side, 4.32, 0), Vector3(0.32, 2.52, 0.34), paint, side * 0.81)
	_slat(origin + Vector3.UP * 5.45, Vector3(radius * 2 + 1.6, 0.52, 0.58), OAK)
	_slat(origin + Vector3.UP * 5.69, Vector3(radius * 2 + 1.82, 0.13, 0.72), paint)


func _rails(a: Vector3, b: Vector3) -> void:
	var across := a.direction_to(b).cross(Vector3.UP)
	for side in [-1, 1]:
		var off: Vector3 = across * side * 0.88 + Vector3.UP * 0.042
		_beam(a + off, b + off, 0.13, 0.072, IRON)
		_beam(a + off + Vector3.UP * 0.04, b + off + Vector3.UP * 0.04, 0.058, 0.01, BRASS)
	var count := ceili(a.distance_to(b) / 0.88)
	for i in count:
		var at := a.lerp(b, (i + 0.5) / count)
		_beam(at - across * 1.26, at + across * 1.26, 0.23, 0.035, OAK)


func _ore(x: float, y: float, z: float, paint: Color) -> void:
	var mid := Vector3(x, y, z)
	_block(mid + Vector3.UP * 0.96, Vector3(2.4, 1.86, 3.8), paint, true)
	for h in [0.18, 1.13, 1.87]:
		_slat(mid + Vector3.UP * h, Vector3(2.54, 0.14, 3.94), BRASS)
	for i in [-1, 0, 1]:
		_slat(mid + Vector3(0, 0.98, 1.6 * i), Vector3(2.52, 1.82, 0.15), IRON)
		for side in [-1, 1]:
			var p := mid + Vector3(0.49 * side, 1.87, 1.08 * i)
			_slat(p, Vector3(1.05, 0.85, 1.12), CREAM, 0.51 * i, 0.35 * side, 0.34 * i)


func _face_lamps(x: float, y: float, z: float, yaw: float, tint: Color) -> void:
	var frame := Transform3D(Basis(Vector3.UP, yaw), Vector3(x, y, z))
	for side in [-1, 1]:
		var base := frame * Vector3(5.45 * side, 0, 0.42)
		_prop(base, 8.35)
		_slat(base + Vector3.UP * 3.64, Vector3(0.3, 0.26, 1.98), tint, 0, 0, yaw)
		_lantern(base + frame.basis.z * 0.79 + Vector3.UP * 3.08)
	_slat(frame * Vector3(0, 8.23, 0.42), Vector3(12.1, 0.45, 0.7), tint, 0, 0, yaw)


# Retaining ties on the reverse side of a chalk climbing face.
func _shoring(base: Vector3, radius: float, height: float, paint: Color) -> void:
	for i in range(-2, 3):
		var at := base + Vector3(i * (radius - 0.21) / 2, 0, -0.23)
		_slat(at + Vector3.UP * height / 2, Vector3(0.39, height, 0.43), OIL)
		for h in [0.53, height * 0.52, height - 0.4]:
			_slat(at + Vector3.UP * h, Vector3(0.51, 0.62, 0.51), paint)
			_slat(at + Vector3.UP * h, Vector3(0.22, 0.22, 0.61), BRASS, PI / 4)
		if i < 2:
			_beam(at + Vector3.UP * 0.4, at + Vector3((radius - 0.21) / 2, height * 0.5, 0), 0.29, 0.34, OAK)
	for h in [0.54, height * 0.52, height - 0.4]:
		_slat(base + Vector3(0, h, -0.12), Vector3(radius * 2, 0.47, 0.44), OAK)
	_slat(base + Vector3.UP * height, Vector3(radius * 2 + 0.2, 0.22, 1.28), paint)
