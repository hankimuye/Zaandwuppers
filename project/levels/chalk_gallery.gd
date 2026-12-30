@tool
extends "res://levels/chalk_mine.gd"
## A disused chalk hoist. The encounter owns the climber and all pickups.


func _ready() -> void:
	_stonework()
	_quarry()
	_refuge()
	_hoist()
	_crate(&"Haulage", Vector3(-6.3, 0, 1.56), 1.42)
	_crate(&"Offcuts", Vector3(-5.4, 0, 2.94), 1.12)
	_batch(BoxMesh.new(), _trim)
	_batch(_drum(0.5), _bands)


func _quarry() -> void:
	$ExitGate.position = Vector3(0, 0, 12)
	_block(Vector3(0, -0.25, 4), Vector3(18, 0.5, 16), FLOOR, true)
	_block(Vector3(0, 7, -4.5), Vector3(18, 14, 1), CHALK, true)
	_block(Vector3(0, 8.5, 12.5), Vector3(18, 11, 1), SHALE, true)
	_block(Vector3(0, -0.25, 12.8), Vector3(3.6, 0.5, 1.6), FLOOR, true)
	_block(Vector3(0, 1.5, 13.7), Vector3(3.6, 3, 0.2), SHALE, true)
	for side in [-1, 1]:
		_block(Vector3(9.5 * side, 7, 4), Vector3(1, 14, 18), SHALE, true)
		_block(Vector3(5.2 * side, 1.5, 12.5), Vector3(7.6, 3, 1), SHALE, true)
		_block(Vector3(1.6 * side, 1.5, 13.3), Vector3(0.4, 3, 0.6), SHALE, true)
		# Pit props carry the upper inspection walks and frame the chalk.
		for z in [-3.53, 4.1, 11.52]:
			var x: float = 6.29 * side if z < 0 else 8.61 * side
			_prop(Vector3(x, 0, z), 11.6)
			var lean: float = -side if z < 0 else side
			_slat(Vector3(x - lean * 0.85, 10.1, z), Vector3(0.4, 3.4, 0.44), OAK, lean * 0.74)
		_slat(Vector3(side * 7.6, 11.6, 4), Vector3(2.8, 0.58, 16), OIL)
		# The west walk ends above the hoist to give the ropes clearance.
		var length := 10.4 if side < 0 else 16.0
		var mid := 12.0 - length/2
		_slat(Vector3(side * 7.93, 7.12, mid), Vector3(2.16, 0.39, length), OAK)
		for j in (6 if side < 0 else 9):
			var z := 11.53 - j * 1.88
			_slat(Vector3(side * 7, 7.8, z), Vector3(0.16, 1.21, 0.16), PATINA)
			_slat(Vector3(side * 8, 6.31, z), Vector3(0.23, 2.4, 0.24), OIL, side * 0.79)
		for height in [7.05, 7.72, 8.31]:
			_slat(Vector3(7 * side, height, mid), Vector3(0.24, 0.13, length), BRASS)
		_slat(Vector3(side * 6.03, 3.23, -2.95), Vector3(0.26, 0.17, 1.1), PATINA)
		_lantern(Vector3(side * 5.94, 2.68, -2.63))
		_lantern(Vector3(side * 2.43, 2.58, 11.53))
		_slat(Vector3(side * 2.43, 3.24, 11.65), Vector3(0.23, 0.19, 0.74), OAK)
	# A broad daylight opening over the pit. The north beam is above the climb.
	for z in [-3.53, 4.1, 11.52]:
		_slat(Vector3(0, 11.63, z), Vector3(18, 0.72, 0.82), OAK)
		for x in [-5.7, -4.9, 4.9, 5.7]:
			_slat(Vector3(x, 11.63, z), Vector3(0.25, 0.81, 0.93), PATINA)
	_slat(Vector3(0, 12.3, 10.25), Vector3(18, 0.6, 3.5), SHALE)
	_slat(Vector3(0, 4.12, 11.75), Vector3(18, 0.41, 0.53), OIL)
	_slat(Vector3(0, 4.41, 11.65), Vector3(18, 0.17, 0.67), PATINA)


func _refuge() -> void:
	# Player and incoming sand use the same roof and upright collisions.
	_block(Vector3(6.5, 2.87, 2.5), Vector3(5, 0.44, 5), OIL, true)
	_prop(Vector3(4.35, 0, 0.35), 2.65)
	for j in 12:
		var tint := OAK.lightened(0.03 * (j % 4))
		_slat(Vector3(6.5, 2.87, (j + 0.5) * 5/12), Vector3(5.02, 0.47, 0.396), tint)
	for z in [0.12, 4.87]:
		_slat(Vector3(6.5, 2.99, z), Vector3(5, 0.14, 0.33), OAK)
	_slat(Vector3(4.05, 2.9, 2.5), Vector3(0.19, 0.32, 5), PATINA)
	for j in 8:
		_slat(Vector3(3.94, 2.9, 0.34 + 0.62 * j), Vector3(0.055, 0.093, 0.093), BRASS, 0, PI/4)
	for x in [4.23, 6.4, 8.53]:
		_slat(Vector3(x, 2.86, 2.5), Vector3(0.34, 0.49, 5.12), PATINA)
		_slat(Vector3(x, 2.87, 2.5), Vector3(0.13, 0.14, 5.15), BRASS, PI / 4)
	_lantern(Vector3(6.4, 2.08, 4.59))


func _hoist() -> void:
	# Narrow-gauge sleepers lie flush under the crates.
	for j in 20:
		_slat(Vector3(-6.27, 0, -3.6 + j * 0.8), Vector3(2.03, 0.014, 0.21), OAK)
	for x in [-6.9, -5.64]:
		_slat(Vector3(x, 0, 4), Vector3(0.095, 0.047, 16), IRON)
		_slat(Vector3(x, 0.025, 4), Vector3(0.05, 0.008, 16), BRASS)
	# Suspended ore skip. Large silhouette, well to the left of the climb.
	var centre := Vector3(-6.9, 5.2, 0.27)
	_slat(Vector3(-7.3, 11.12, 0.27), Vector3(3.4, 0.51, 0.47), PATINA)
	for x in [-0.81, 0.81]:
		_ring(centre + Vector3(x, 3.2, 0), 0.077, 6.4, OIL)
	_slat(centre, Vector3(1.94, 0.96, 1.66), PATINA)
	for y in [-0.47, 0.39, 0.5]:
		_slat(centre + Vector3.UP * y, Vector3(2.02, 0.08, 1.75), BRASS)
	for x in [-0.79, 0, 0.79]:
		_slat(centre + EAST * x, Vector3(0.13, 0.99, 1.72), IRON)
	for j in 5:
		var p := centre + Vector3(0.34 * (j - 2), 0.57, 0.33 * cos(j * 3.0))
		_slat(p, Vector3(0.67, 0.52, 0.68), CHALK, j * 0.59, j * 0.37)
