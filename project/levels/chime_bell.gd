@tool
extends "res://levels/foundry_bell.gd"
## The bell from the foundry hangs from the tower beams. Its old freestanding
## frame would put columns in the middle of the playable bell circle.


func _frame(body: StaticBody3D) -> void:
	var beam := Vector3(0, 30, 0)
	_solid(body, beam, Vector3(62, 3.8, 3.6))
	_box(beam, Vector3(62, 3.8, 3.6), OAK)
	for y in [-1.6, 1.6]:
		_box(beam + Vector3.UP * y, Vector3(62, 0.6, 3.9), BRASS)
	for i in range(-3, 4):
		var brace := beam + Vector3.RIGHT * i * 8
		_box(brace, Vector3(2.1, 4.8, 4.1), IRON)
		_box(brace, Vector3(1.7, 5.2, 4.2), JADE)
		_box(brace, Vector3(1.1, 1.1, 4.4), GOLD, Basis(Vector3.BACK, PI / 4))
	for s in [-1, 1]:
		_box(Vector3(4 * s, 27.1, 0), Vector3(1.1, 3, 2), BRASS)
		_box(Vector3(23 * s, 25.7, 0), Vector3(17, 1.6, 2.4), OAK,
				Basis(Vector3.BACK, -s * 0.45))
