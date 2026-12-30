@tool
extends "res://levels/bucket_lane.gd"
## One open throwing lane, one solid kiln and a sheltered path behind it.
const Kiln := preload("res://levels/firing_kiln.gd")
const Palms := preload("res://levels/bazaar_palms.gd")


func _ready() -> void:
	_paved_yard()
	Kiln.new().build(self, Vector3(-5.2, 0, 6))
	Palms.new().build(self, Vector3(9.6, 0, -10.5), -0.5)
	_chest(7.2, 2.9)
	_chest(-6, -5)
	_stall(-1, -1, CANVAS[0])
	_stall(1, -4, CANVAS[2])
	_crate(&"Clay", Vector3(6.3, 0, -7.5), 1.6)
	_crate(&"Fuel", Vector3(-7.5, 0, -5), 1.35)
	# Iron-clad key arch above the far hearth, visible from the throwing lane.
	for side in [-1, 1]:
		_block(Vector3(side * 2, 3, -13.38), Vector3(1, 6, 1.24), SAND, true)
		for y in [0.3, 3.8, 5.6]:
			_slat(Vector3(side * 2, y, -13.38), Vector3(1.18, 0.34, 1.42), OIL)
		_slat(Vector3(side * 2, 2.09, -12.74), Vector3(0.57, 3.05, 0.1), VERDIGRIS)
	_slat(Vector3(0, 5.1, -13.3), Vector3(5.32, 0.74, 1.32), OAK)
	_slat(Vector3(0, 5.6, -13.3), Vector3(5.69, 0.32, 1.55), SALT)
	for i in range(-6, 7):
		var a := PI * i / 13
		_slat(Vector3(1.58 * sin(a), 3 + 1.58 * cos(a), -12.88),
				Vector3(0.39, 0.46 if i == 0 else 0.36, 0.28), BRASS, -a)
	_batch(BoxMesh.new(), _trim)
	_batch(_drum(0.41), _buckets)
	_batch(_drum(0.5), _bands)
