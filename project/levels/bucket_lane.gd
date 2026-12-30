@tool
extends "res://levels/market.gd"


func _ready() -> void:
	_paved_yard()
	for side in [-1, 1]:
		_chest(4.1 * side, 5)
		for row in 3:
			_stall(side, (row - 1) * 8, CANVAS[(row + int(side > 0)) % 3])
	# Screen the west pearl. Slip around the crates or soak a way through.
	_crate(&"StockLeft", Vector3(-8.86, 0, -6.9), 1.56)
	_crate(&"StockRight", Vector3(-7.24, 0, -6.9), 1.56)
	_landmark()
	_batch(BoxMesh.new(), _trim)
	_batch(_drum(0.41), _buckets)
	_batch(_drum(0.5), _bands)


func _paved_yard() -> void:
	$ExitGate.position.z = 14
	# Grey limestone pavers separate golden sand from the street.
	var street := _block(Vector3(0, -0.25, 0), Vector3(24, 0.5, 28), FLOOR, true)
	var paving := street.mesh.material as ShaderMaterial
	paving.shader = MASONRY
	paving.set_shader_parameter("tint", Color("ab9e88"))
	var walls := _material(SAND) as ShaderMaterial
	walls.shader = MASONRY
	walls.set_shader_parameter("tint", Color("cd9960"))
	_perimeter()


func _perimeter() -> void:
	_block(Vector3(0, 2.5, -14.4), Vector3(25.6, 5, 0.8), SAND, true)
	for side in [-1, 1]:
		_block(Vector3(side * 12.4, 2.5, 0), Vector3(0.8, 5, 28), SAND, true)
		_block(Vector3(side * 7.1, 2.5, 14.4), Vector3(11.4, 5, 0.8), SAND, true)
		_block(Vector3(side * 1.6, 1.5, 15), Vector3(0.4, 3, 1.2), SAND, true)
		# Corbelled parapets and cut stone courses.
		for angle in [0.0, PI / 2]:
			var edge := 14.4 if angle == 0 else 12.4
			var length := 25.6 if angle == 0 else 28.0
			var across := Vector3.RIGHT.rotated(Vector3.UP, angle)
			var out: Vector3 = Vector3.BACK.rotated(Vector3.UP, angle) * side
			var top := out * edge + Vector3.UP * 5
			_slat(top, Vector3(length, 0.33, 1.16), SALT, 0, 0, angle)
			_slat(top + Vector3.DOWN * 0.25, Vector3(length, 0.18, 1.0), OAK, 0, 0, angle)
			for i in range(-5, 6):
				var at := top + across * (i * 2.35)
				_slat(at + Vector3.UP * 0.5, Vector3(1.5, 0.82, 0.91), Color("bc8752"), 0, 0, angle)
				_slat(at + Vector3.UP * 0.95, Vector3(1.61, 0.17, 1.02), SALT, 0, 0, angle)
				_slat(at + Vector3.DOWN * 0.55, Vector3(0.47, 0.48, 1.08), SALT, 0, 0, angle)
		for bay in [4.2, 8.4]:
			_arcade(bay * side)
		_slat(Vector3(side * 6.94, 0.002, 0), Vector3(0.26, 0.008, 28), Color("84725f"))
		_slat(Vector3(side * 6.74, 0.003, 0), Vector3(0.045, 0.009, 28), SALT)
	_block(Vector3(0, 4, 14.4), Vector3(2.8, 2, 0.8), SAND, true)
	_block(Vector3(0, -0.25, 14.8), Vector3(3.6, 0.5, 1.6), FLOOR, true)
	_block(Vector3(0, 1.5, 15.6), Vector3(3.6, 3, 0.2), SAND, true)


func _arcade(x: float) -> void:
	# High openings leave the key as the only goal at ground level.
	_slat(Vector3(x, 2.47, -13.99), Vector3(2.76, 0.95, 0.04), OIL)
	for i in range(-6, 7):
		var h := sqrt(1.38 * 1.38 - pow(i * 0.21, 2.0))
		_slat(Vector3(x + i * 0.21, 2.94 + h/2, -13.99), Vector3(0.215, h, 0.04), OIL)
	for i in range(-5, 6):
		var angle := i * PI / 11
		var at := Vector3(x + sin(angle) * 1.52, 2.94 + cos(angle) * 1.52, -13.94)
		_slat(at, Vector3(0.426, 0.42 if i == 0 else 0.34, 0.21), SALT, -angle)
		if i % 2 == 0:
			_slat(Vector3(x + 0.21 * i, 2.74, -13.94), Vector3(0.06, 1.56, 0.08), IRON)
	for side in [-1, 1]:
		_slat(Vector3(x + side * 1.52, 2.45, -13.94), Vector3(0.34, 1.0, 0.21), SALT)
	_slat(Vector3(x, 1.99, -13.94), Vector3(3.6, 0.19, 0.34), SALT)


func _landmark() -> void:
	# A single banded reservoir on the fortified hoist house.
	_block(Vector3(0, 3.86, -17), Vector3(5.6, 7.72, 5.6), SAND)
	_slat(Vector3(0, 7.7, -17), Vector3(6.5, 0.42, 6.5), OIL)
	for s in [-1, 1]:
		_slat(Vector3(1.97 * s, 4.0, -13.99), Vector3(0.32, 7.93, 0.42), OAK)
		_slat(Vector3(1.35 * s, 6.89, -13.94), Vector3(0.27, 2.32, 0.28), OIL, s * 0.81)
		_slat(Vector3(0.76 * s, 6.73, -14.17), Vector3(0.37, 1.31, 0.11), IRON)
	_slat(Vector3(0, 5.99, -13.96), Vector3(6.04, 0.31, 0.42), OIL)
	_slat(Vector3(0, 7.61, -13.96), Vector3(6.44, 0.41, 0.49), OAK)
	_pail(Vector3(0, 7.91, -17), 5.25, VERDIGRIS, 0)
	# Timber crane and suspended lifting bucket.
	_slat(Vector3(2.35, 10.28, -15.55), Vector3(0.48, 5.72, 0.48), OIL)
	_slat(Vector3(5.26, 10.23, -15.55), Vector3(8.16, 0.34, 0.4), OAK, 0.22)
	_slat(Vector3(3.81, 9.4, -15.55), Vector3(4.01, 0.26, 0.28), OIL, 0.68)
	_slat(Vector3(5.6, 11.93, -15.55), Vector3(6.91, 0.08, 0.08), OIL, -0.28)
	_slat(Vector3(1.04, 11.02, -15.55), Vector3(4.49, 0.09, 0.09), OIL, 0.95)
	_slat(Vector3(8.94, 9.65, -15.55), Vector3(0.07, 2.86, 0.07), OIL)
	_pail(Vector3(8.94, 6.54, -15.55), 1.64, COPPER, 0)
	for s in [-1, 1]:
		_slat(Vector3(8.94 + s * 0.41, 7.94, -15.55), Vector3(1.10, 0.058, 0.07), OIL, -s * 0.76)
	# Worn engraved rim around the key.
	for i in 2:
		var width := 3.1 - i * 0.25
		_bands.append([Transform3D(Basis.from_scale(Vector3(width, 0.01, width)),
				Vector3(0, 0.003 + 0.003 * i, -10.4)), BRASS if i == 0 else VERDIGRIS])
