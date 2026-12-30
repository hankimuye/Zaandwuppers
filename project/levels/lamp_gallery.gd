@tool
extends "res://levels/shaft_timbers.gd"
## The skylights alternate with copper vaults. A single cold lamp marks the east recess.
const Pendant := preload("res://levels/pendant_lamp.gd")
const PEACOCK := Color("0e5060")
const TILE := Color("1f8080")
const MIDNIGHT := Color("162a3a")
const BAYS := [-10, -6, -2, 2, 6, 10]
var _lamps := Pendant.new()


func _ready() -> void:
	_stonework()
	_materials[FLOOR].set_shader_parameter("tint", Color("bd9974"))
	_materials[CHALK].set_shader_parameter("tint", Color("a59983"))
	_materials[FLOOR].set_shader_parameter("court_half_extent", Vector2(7.5, 14))
	$ExitGate.position = Vector3(0, 0, 14)
	_block(Vector3(0, -0.25, 0), Vector3(20, 0.5, 28), FLOOR, true)
	_inlays()
	_ends()
	for side in [-1, 1]:
		_arcade(side, -6 if side < 0 else 2)
	_vault()
	_lamps.hang(self, Vector3(0, 6.8, -2), 1.0, 11.75)
	var cage := CylinderShape3D.new()
	cage.radius = 0.83
	cage.height = 1.63
	_collision(Vector3(0, 6.9, -2), cage)
	_batch(BoxMesh.new(), _trim)
	_batch(_drum(0.5), _bands)


# Concentric brass bands echo the cage over the flight lane. Flush inlays have no collision.
func _inlays() -> void:
	for side in [-1, 1]:
		for strip in [[5.61, 0.62, PEACOCK], [5.17, 0.081, BRASS], [6.05, 0.081, BRASS]]:
			_slat(Vector3(strip[0] * side, 0.003, 0), Vector3(strip[1], 0.01, 28), strip[2])
		for i in range(-13, 14):
			_slat(Vector3(5.61 * side, 0.012, i), Vector3(0.31, 0.01, 0.31), GILT, 0, 0, PI/4)
	for ring in [[3.71, 0.055, BRASS], [3.98, 0.32, PEACOCK], [4.25, 0.055, BRASS]]:
		for i in 80:
			var a := TAU * i/80
			var at: Vector3 = Vector3(0, 0.004, -2) + Vector3.BACK.rotated(Vector3.UP, a) * ring[0]
			_slat(at, Vector3(0.079 * (ring[0] + ring[1]/2), 0.01, ring[1]), ring[2], 0, 0, a)
	for i in 20:
		var a := TAU * i/20
		var at := Vector3(0, 0.013, -2) + Vector3.BACK.rotated(Vector3.UP, a) * 3.98
		_slat(at, Vector3(0.16, 0.01, 0.16), GILT, 0, 0, a + PI/4)


func _ends() -> void:
	_block(Vector3(0, 6, -14.5), Vector3(16, 12, 1), CHALK, true)
	_block(Vector3(0, 7.5, 14.5), Vector3(16, 9, 1), SHALE, true)
	_block(Vector3(0, -0.25, 14.8), Vector3(3.6, 0.5, 1.6), FLOOR, true)
	_block(Vector3(0, 1.5, 15.7), Vector3(3.6, 3, 0.2), SHALE, true)
	for side in [-1, 1]:
		_block(Vector3(side * 4.7, 1.5, 14.5), Vector3(6.6, 3, 1), SHALE, true)
		_block(Vector3(side * 1.6, 1.5, 15.3), Vector3(0.4, 3, 0.6), SHALE, true)
	for end in [-1, 1]:
		var wall := Vector3(0, 0, end * 13.8)
		_ogee(wall + Vector3.UP * 4, 3.8, 0)
		for side in [-1, 1]:
			_fluted_pier(wall + EAST * side * 3.8, 4.0)
			var arm := wall + Vector3(2.83 * side, 4.23, -0.32 * end)
			_slat(arm, Vector3(0.14, 0.18, 1.22), BRASS)
			_lamps.hang(self, wall + Vector3(2.83 * side, 2.94, -0.84 * end), 0.52, 4.23)
			_slat(wall + Vector3(5.84 * side, 3, 0), Vector3(3.54, 6, 0.5), PEACOCK)
			for j in 5:
				var h := 3.4 + 1.5 * cos((j - 2) * PI/5)
				var at := wall + Vector3(side * (4.66 + j * 0.56), 2.9, -0.26 * end)
				_slat(at, Vector3(0.4, h, 0.16), INK)
				_slat(at + Vector3.UP * h/2, Vector3(0.29, 0.29, 0.18), BRASS, PI/4)
		_slat(wall + Vector3.UP * 8.6, Vector3(15, 0.86, 0.56), PEACOCK)
		for y in [8.17, 9.03]:
			_slat(wall + Vector3.UP * y, Vector3(15, 0.11, 0.59), BRASS)
	# A low dark dado frames the gold key, with the light stone above it
	# left clear for the silhouette of the hovering moth.
	for rail in [[0.81, 1.62, PEACOCK], [0.19, 0.38, MIDNIGHT],
			[0.44, 0.076, BRASS], [1.44, 0.09, BRASS], [1.62, 0.14, INK]]:
		var z := -13.94 if rail[2] == PEACOCK else -13.87
		_slat(Vector3(0, rail[0], z), Vector3(7.54, rail[1], 0.17), rail[2])
	_slat(Vector3(0, 3.45, 13.77), Vector3(7.54, 0.34, 0.46), INK)
	_slat(Vector3(0, 3.62, 13.77), Vector3(7.54, 0.08, 0.48), GILT)


func _fluted_pier(at: Vector3, h: float) -> void:
	_ring(at + Vector3.UP * (h/2), 0.72, h, TILE)
	var shape := CylinderShape3D.new()
	shape.radius = 0.43
	shape.height = h
	_collision(at + Vector3.UP * h/2, shape)
	for section in [[0.38, 0.76, 0.95, MIDNIGHT], [0.86, 0.22, 0.82, BRASS],
			[1.11, 0.074, 0.76, GILT], [h-0.61, 0.08, 0.76, GILT],
			[h-0.37, 0.22, 0.85, MIDNIGHT], [h-0.11, 0.19, 0.96, BRASS]]:
		_ring(at + Vector3.UP * section[0], section[2], section[1], section[3])
	for i in 8:
		var a := TAU * i/8
		var line := at + Vector3.BACK.rotated(Vector3.UP, a) * 0.346
		_slat(line + Vector3.UP * (h/2 + 0.21), Vector3(0.061, h-1.21, 0.045), INK, 0, 0, a)


func _arcade(side: int, opening: int) -> void:
	var x := side * 7.65
	for end in [-1, 1]:
		var edge: int = opening + 2 * end
		var length := absi(14 * end - edge)
		_block(Vector3(x, 6, edge + length * 0.5 * end), Vector3(1, 12, length), SHALE, true)
		_block(Vector3(side * 9.075, 2.7, edge + end * 0.37), Vector3(1.85, 5.4, 0.74), CHALK, true)
	_block(Vector3(x, 8.7, opening), Vector3(1, 6.6, 4), SHALE, true)
	_block(Vector3(side * 10.2, 2.7, opening), Vector3(0.4, 5.4, 4), CHALK, true)
	_block(Vector3(side * 8.8, 5.6, opening), Vector3(2.45, 0.4, 4), INK, true)
	for z in BAYS:
		var foot := Vector3(side * 6.99, 0, z)
		_ogee(foot + Vector3.UP * 3.5, 2, PI/2)
		if z == opening:
			_lamps.hang(self, Vector3(side * 8, 3.15, z), 0.6, 5.4, side < 0)
		elif z == -10 or z == 6:
			_slat(foot + Vector3(-0.25 * side, 4.43, 0), Vector3(1.51, 0.14, 0.14), BRASS)
			_lamps.hang(self, foot + Vector3(-0.95 * side, 3, 0), 0.48, 4.43)
		else:
			for edge in [-1, 1]:
				_slat(foot + Vector3(0, 1.8, edge * 1.04), Vector3(0.09, 3.6, 0.08), BRASS)
			_slat(foot + Vector3.UP * 2.25, Vector3(0.22, 1.09, 1.09), INK, 0, PI/4)
			_slat(foot + Vector3.UP * 2.25, Vector3(0.26, 0.71, 0.71), BRASS, 0, PI/4)
			_slat(foot + Vector3.UP * 2.25, Vector3(0.29, 0.45, 0.45), PATINA, 0, PI/4)
	for z in range(-12, 13, 4):
		_fluted_pier(Vector3(side * 6.99, 0, z), 3.5)
		_slat(Vector3(side * 6.94, 5.35, z), Vector3(0.57, 3.7, 0.62), PEACOCK)
	for strip in [[6.36, 0.29, BRASS], [6.84, 0.71, INK], [7.22, 0.092, GILT]]:
		_slat(Vector3(side * 7.0, strip[0], 0), Vector3(0.97, strip[1], 28), strip[2])


# A scalloped inner edge, with a continuous gold thread on each side of the arch.
func _ogee(start: Vector3, radius: float, yaw: float) -> void:
	var across := EAST.rotated(Vector3.UP, yaw)
	var depth := Vector3.BACK.rotated(Vector3.UP, yaw)
	var last := start + across * radius
	for i in range(1, 25):
		var angle := PI * i/24
		var bulge := 0.125 * absf(sin(angle * 6))
		var point := start + across * (radius + bulge) * cos(angle)
		point.y += (radius + 0.27 + bulge) * sin(angle)
		_beam(last, point, 0.54, 0.43, PEACOCK)
		for side in [-1, 1]:
			var edge: Vector3 = depth * 0.27 * side
			_beam(last + edge, point + edge, 0.048, 0.065, GILT)
		last = point
	_slat(last + across * radius + Vector3.UP * (radius + 0.28), Vector3(0.44, 0.44, 0.58), BRASS, PI/4, 0, yaw)


func _vault() -> void:
	for z in BAYS:
		var last := Vector3(7.0, 7.14, z)
		for i in range(1, 21):
			var a := PI * i/20
			var point := Vector3(7 * cos(a), 7.14 + 4.38 * sin(a), z)
			_beam(last, point, 0.62, 0.52, INK)
			_beam(last + Vector3.BACK * 0.31, point + Vector3.BACK * 0.31, 0.10, 0.12, GILT)
			_beam(last + NORTH * 0.31, point + NORTH * 0.31, 0.10, 0.12, GILT)
			last = point
		for side in [-1, 1]:
			_ring(Vector3(6.98 * side, 7.26, z), 0.93, 0.19, BRASS)
	for side in [-1, 1]:
		for i in 6:
			var a := (i + 0.5) * PI/20
			var mid := Vector3(7.05 * side * cos(a), 7.3 + 4.38 * sin(a), 0)
			var tangent := atan2(-side * 4.38 * cos(a), 7 * sin(a))
			var width := 0.16 * Vector2(4.38 * cos(a), 7 * sin(a)).length()
			_slat(mid, Vector3(width, 0.22, 28), TILE if i % 2 else PEACOCK, tangent)
		_slat(Vector3(3.94 * side, 10.78, 0), Vector3(0.56, 0.46, 28), MIDNIGHT)
	for z in [-13, -6, 2, 10]:
		_slat(Vector3(0, 11.97, z), Vector3(8.8, 0.26, 3.7), SHALE)
