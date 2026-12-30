@tool
extends "res://levels/shaft_timbers.gd"
## Common enamel, fluted piers and scalloped arches for lamp galleries.
const Pendant := preload("res://levels/pendant_lamp.gd")
const PEACOCK := Color("0e5060")
const TILE := Color("1f8080")
const MIDNIGHT := Color("162a3a")
var _lamps := Pendant.new()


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
