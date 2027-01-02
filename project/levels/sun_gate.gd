@tool
extends "res://levels/courtyard.gd"
## Sun Gate, Sand Kingdom 1-1. The placement scenes own the opponents and rewards.
const Mill := preload("res://levels/gate_mill.gd")
const LAPIS := Color("125065")
const AZURE := Color("0d9aab")


func _ready() -> void:
	$ExitGate.position.z = 54
	var mill := Mill.new()
	mill.position = Vector3(0, 10, 55)
	add_child(mill)
	$ExitGate.unlocked_tick.connect(mill.advance)
	$Sun.directional_shadow_max_distance = 76
	_lower_floor(Rect2(-54.5, -54.5, 109, 109), [
			Vector2(-39, 32), Vector2(-31, 32), Vector2(-14, 32), Vector2(-14, 23),
			Vector2(14, 23), Vector2(14, 30), Vector2(31, 30), Vector2(39, 30)],
			Rect2(-10, 16, 20, 14), Gallery.Style.SUN)
	_enclosure()
	_market()
	_arcade()
	_pearl_store()
	_high_walk()
	_wayfinding()
	add_child(preload("res://levels/sun_gate_detail.gd").new())


# Dimension the footprint from ground level. Bands identify districts from a distance.
func _wall(x: float, z: float, width: float, depth: float, height: float, band: Color) -> void:
	_block(Vector3(x, height/2, z), Vector3(width, height, depth), SAND, true)
	_block(Vector3(x, 0.38, z), Vector3(width + 0.06, 0.76, depth + 0.06), CLAY)
	_block(Vector3(x, height - 0.48, z), Vector3(width + 0.12, 0.4, depth + 0.12), band)
	_block(Vector3(x, height - 0.07, z), Vector3(width + 0.4, 0.38, depth + 0.4), CREAM)


func _enclosure() -> void:
	_wall(0, -55, 112, 2, 12, TEAL)
	for side in [-1, 1]:
		_wall(side * 55, 0, 2, 108, 10, TEAL)
		_wall(side * 28.7, 55, 54.6, 2, 10, CORAL)
		for z in [-48, -15, 13, 49]:
			_watchtower(side * 52, z, 14, TEAL)
		for z in [-54, 54]:
			_watchtower(side * 26, z, 14, CORAL)
		for i in range(-12, 13):
			_block(Vector3(side * 54.9, 10.6, 4 * i), Vector3(1.7, 1.25, 2.2), SAND)
		# A sheltered entry with a sightline to the golden sun.
		if side < 0:
			_pearl_cellar()
		else:
			_wall(11, 43, 10, 18, 7.8, TEAL)
		_banner(Vector3(side * 8, 7, 52.12), 2.3, TEAL)
		_banner(Vector3(side * 8, 7, 33.88), 2.3, TEAL, -1)
		_banner(Vector3(side * 3, 6.85, 53.86), 1.65, CORAL, -1)
		_wall(side * 21, 29, 18, 4, 5.4, CORAL)
		_wall(side * 34, 44, 5, 13, 6, TEAL)
		_wall(side * 44, 41, 15, 1.5, 4, CORAL)
	_block(Vector3(0, 6.5, 55), Vector3(2.8, 7, 2), SAND, true)
	_block(Vector3(0, -0.25, 55), Vector3(3, 0.5, 2), FLOOR, true)
	_block(Vector3(0, 1.5, 56), Vector3(3, 3, 0.2), SAND, true)
	_banner(Vector3(0, 7.95, 53.86), 2.25, CORAL, -1)
	_pennants(Vector3(-6, 6, 40), Vector3(6, 6, 40))
	_pennants(Vector3(-12, 6, 30), Vector3(12, 6, 30))
	_crate(&"YardTall", Vector3(4.35, 0, 36), 1.5)
	_crate(&"YardLow", Vector3(3.14, 0, 35.7), 0.8)


# Two low passages through the west entry house reward circling the market.
func _pearl_cellar() -> void:
	_block(Vector3(-11, 5.4, 43), Vector3(10, 4.8, 18), SAND, true)
	_block(Vector3(-11, 7.32, 43), Vector3(10.12, 0.4, 18.12), TEAL)
	_block(Vector3(-11, 7.73, 43), Vector3(10.4, 0.38, 18.4), CREAM)
	# Walls, with the original clay plinth around each jamb.
	for box: Rect2 in [Rect2(-16, 42, 10, 10), Rect2(-8.5, 34, 2.5, 8),
			Rect2(-16, 34, 3.8, 2.5), Rect2(-9.8, 34, 1.3, 2.5),
			Rect2(-16, 36.5, 2.5, 1.8), Rect2(-16, 40.7, 2.5, 1.3)]:
		var mid := box.get_center()
		_block(Vector3(mid.x, 1.5, mid.y), Vector3(box.size.x, 3, box.size.y), SAND, true)
		_block(Vector3(mid.x, 0.38, mid.y), Vector3(box.size.x + 0.06, 0.76, box.size.y + 0.06), CLAY)
	_cellar_arch(Vector3(-11, 0, 34), Vector3.RIGHT, Vector3.BACK)
	_cellar_arch(Vector3(-16, 0, 39.5), Vector3.BACK, Vector3.RIGHT)
	_block(Vector3(-11, 1.5, 41.96), Vector3(3.2, 3, 0.1), LAPIS)
	_sun(Vector3(-11, 1.58, 41.88), 0.65, -1)


func _cellar_arch(at: Vector3, across: Vector3, inward: Vector3) -> void:
	var up := Vector3.UP
	var head := at + up * 1.18
	_block(head + inward * 1.25 + up * 0.91, across * 2.4 + inward * 2.5 + up * 1.82, SAND, true)
	_block(head + up * 0.19, across * 3.2 + inward * 0.33 + up * 0.38, LAPIS)
	_block(head + up * 0.41, across * 3.35 + inward * 0.4 + up * 0.08, GOLD)
	for side in [-1, 1]:
		_block(at + up * 0.59 + across * side * 1.35, across * 0.3 + inward * 0.3 + up * 1.18, TEAL)
		_block(at + up * 0.012 + across * side * 0.91 + inward * 1.35,
				across * 0.14 + up * 0.024 + inward * 3.9, AZURE)
	for i in range(-2, 3):
		_block(head + up * 0.19 + across * i * 0.52 - inward * 0.18,
				across * 0.22 + inward * 0.06 + up * 0.22, CREAM).rotate(inward, PI / 4)


func _watchtower(x: float, z: float, h: float, tint: Color) -> void:
	_wall(x, z, 6, 6, h, tint)
	for i in [-2, 0, 2]:
		_block(Vector3(x + i, h + 0.62, z + 2.4), Vector3(1.23, 1.2, 1.3), SAND)
		_block(Vector3(x + i, h + 0.62, z - 2.4), Vector3(1.23, 1.2, 1.3), SAND)
	_banner(Vector3(x, h - 1, z + 3.09), 2.3, tint)
	_banner(Vector3(x, h - 1, z - 3.09), 2.3, tint, -1)
	_block(Vector3(x, h + 2.1, z), Vector3(0.14, 4.2, 0.14), TIMBER)
	_triangle(Vector3(x, h + 4.2, z), Vector3(x + 3.8, h + 3.2, z + 0.3),
			Vector3(x, h + 2.48, z), CORAL if tint == TEAL else TEAL)


func _market() -> void:
	# The gold arcade is visible above the divider. The two side lanes play differently.
	for side in [-1, 1]:
		var paint := CORAL if side < 0 else TEAL
		_watchtower(side * 10, 18, 12, paint)
		_wall(side * 11, 7, 4, 16, 6, paint)
		_wall(side * 14, -10, 13, 4, 7, paint)
		_wall(side * 22, -20, 3, 11, 4, paint)
		_wall(side * 38, -10, 3, 26, 7, paint)
		_wall(side * 44, 9, 12, 4, 5, paint)
		_wall(side * 36, -46, 5, 12, 6, paint)
		_wall(side * 19, -47, 12, 3, 4.5, paint)
		_banner(Vector3(side * 13, 6.2, -7.91), 2.1, paint)
		_banner(Vector3(side * 22, 5.1, 26.9), 1.75, paint, -1)
		_pennants(Vector3(side * 10, 8, 15), Vector3(side * 15, 6, -8))
	# A vault inside the existing sun wall. Its door belongs to the solo encounter.
	for side in [-1, 1]:
		_wall(side * 3.2, 9, 3.6, 3, 4.44, TEAL)
		_sun(Vector3(side * 3.45, 2.17, 10.63), 0.71)
		_block(Vector3(side * 2.24, 2.2, 6.24), Vector3(1.12, 4.4, 2.56), SAND, true)
	_block(Vector3(0, 3.7, 9), Vector3(2.8, 1.4, 3), SAND, true)
	_block(Vector3(0, 2.2, 5), Vector3(3.36, 4.4, 0.55), LAPIS, true)
	_sun(Vector3(0, 1.66, 5.34), 0.88)
	# West awnings and east firing lanes.
	for z in [20, 0]:
		_awning(-31, z, CORAL)
		_awning(-19, z, GOLD)
		_counter(-28.5, z, CORAL)
		_counter(-21.5, z, TEAL)
	_awning(42, -40, TEAL)
	_awning(43, -17, AZURE)
	_wall(21, 18, 3, 12, 4, TEAL)
	_wall(36, 20, 2, 15, 5, TEAL)
	_wall(27, 3, 10, 3, 4.8, TEAL)
	_wall(-41, 22, 4, 13, 4.4, CORAL)
	# Break up the rear passage without closing the loop behind either staircase.
	_awning(-23, -45, GOLD)
	_crate(&"Rear", Vector3(-18, 0, -44), 1.32)
	_crate(&"Quay", Vector3(45, 0, -36), 1.47)
	_crate(&"Lane", Vector3(17, 0, 16), 1.2)
	_crate(&"Market", Vector3(-31, 0, 19), 1.34)
	_crate(&"East", Vector3(23.6, 0, 17), 1.5)
	_crate(&"Sundial", Vector3(-3.8, 0, 2), 1.5)
	_crate(&"Well", Vector3(5, 0, -15), 1.45)


# Low counters give the market stalls cover on the outer flanks.
func _counter(x: float, z: float, tint: Color) -> void:
	_block(Vector3(x, 0.46, z), Vector3(1.25, 0.92, 4), TIMBER, true)
	_block(Vector3(x, 0.70, z), Vector3(1.26, 0.41, 4.02), tint)
	_block(Vector3(x, 0.93, z), Vector3(1.32, 0.09, 4.08), CREAM)
	var fruit := MultiMesh.new()
	var melon := SphereMesh.new()
	melon.radial_segments = 8
	melon.rings = 4
	melon.radius = 0.21
	melon.height = 0.38
	melon.material = _material(Color("50ad65") if tint == CORAL else Color("ff851b"))
	fruit.mesh = melon
	fruit.transform_format = MultiMesh.TRANSFORM_3D
	fruit.instance_count = 20
	for i in 20:
		var offset := Vector3(0.41 * (i % 3 - 1), 1.16, 0.43 * (floori(i / 3.0) - 2))
		if i >= 15:
			offset = Vector3(0.19, 1.47, 0.43 * (i - 17) + 0.17)
		fruit.set_instance_transform(i, Transform3D(Basis.IDENTITY, offset))
	var pile := MultiMeshInstance3D.new()
	pile.multimesh = fruit
	pile.position = Vector3(x, 0, z)
	add_child(pile)


func _awning(x: float, z: float, tint: Color) -> void:
	for dx in [-3.8, 3.8]:
		for dz in [-2.8, 2.8]:
			_block(Vector3(x + dx, 1.9, z + dz), Vector3(0.28, 3.8, 0.28), TIMBER, true)
	_block(Vector3(x, 3.8, z), Vector3(8.4, 0.12, 6.6), CREAM, true)
	for i in range(-3, 4):
		var paint := CREAM if i % 2 == 0 else tint
		var xp := x + i * 1.2
		if paint == tint:
			_block(Vector3(xp, 3.88, z), Vector3(1.2, 0.05, 6.6), paint)
		_triangle(Vector3(xp - 0.6, 3.85, z + 3.3), Vector3(xp + 0.6, 3.85, z + 3.3),
				Vector3(xp, 3.15, z + 3.32), paint)


func _arcade() -> void:
	# The gallery is also the ceiling of a passable lower arcade.
	_block(Vector3(0, 4.7, -34), Vector3(68, 0.6, 12), FLOOR, true)
	_block(Vector3(0, 4.59, -27.96), Vector3(68.2, 0.34, 0.16), TEAL)
	for x in range(-32, 33, 8):
		for z in [-29, -39]:
			if x == 0:
				continue
			_block(Vector3(x, 2.2, z), Vector3(1.35, 4.4, 1.35), SAND, true)
			for y in [0.35, 4.05]:
				_block(Vector3(x, y, z), Vector3(1.56, 0.66, 1.56), CREAM)
	for side in [-1, 1]:
		_rise(side * 29)
		_watchtower(side * 9, -42, 18, TEAL)
		_banner(Vector3(side * 8, 4.3, -28.1), 1.55, CORAL)
		_block(Vector3(side * 16, 5.53, -28.4), Vector3(16, 1.06, 0.8), SAND, true)
		_block(Vector3(side * 16, 6.08, -28.4), Vector3(16, 0.14, 0.95), CREAM)
		_crate(&"GalleryWest" if side < 0 else &"GalleryEast",
				Vector3(side * 19, 5, -36), 1.46)
		_pennants(Vector3(side * 9, 14, -38.9), Vector3(side * 31, 9, -28))
	_wall(0, -42, 12, 4, 20, LAPIS)
	_block(Vector3(0, 13.3, -39.92), Vector3(11, 11, 0.2), LAPIS)
	_sun(Vector3(0, 13.4, -39.7), 2.8)
	# A tiered crown above the skyline.
	for i in 4:
		var size := 11.5 - i * 2.5
		_block(Vector3(0, 20.8 + i * 1.56, -42), Vector3(size, 1.6, size),
				AZURE if i % 2 else TEAL)
		_block(Vector3(0, 20.1 + i * 1.56, -42), Vector3(size + 0.4, 0.22, size + 0.4), GOLD)
	_block(Vector3(0, 27.7, -42), Vector3(2, 2, 2), GOLD).rotation.z = PI / 4


func _rise(x: float) -> void:
	var wedge := ConvexPolygonShape3D.new()
	var points := PackedVector3Array()
	for edge in [x - 3.2, x + 3.2]:
		points.append(Vector3(edge, 0, -17))
		points.append(Vector3(edge, 0, -28))
		points.append(Vector3(edge, 5, -28))
	wedge.points = points
	_collision(Vector3.ZERO, wedge)
	_stairway(Vector3(x, 0, -17), Vector3(0, 5, -11))
	for i in 25:
		var h := (i + 1) * 0.20
		var z := -17 - (i + 0.5) * 0.44
		var riser := h - 0.07
		_block(Vector3(x, riser/2, z), Vector3(6.4, riser, 0.44), SAND)
		_block(Vector3(x, h - 0.035, z + 0.01), Vector3(6.42, 0.07, 0.46), CREAM)
		_block(Vector3(x, h - 0.023, z), Vector3(1.85, 0.064, 0.47), CORAL if x < 0 else TEAL)


func _sun(at: Vector3, radius: float, facing := 1) -> void:
	var disc := CylinderMesh.new()
	disc.top_radius = radius
	disc.bottom_radius = radius
	disc.height = 0.16
	disc.material = _material(GOLD)
	var visual := MeshInstance3D.new()
	visual.mesh = disc
	visual.rotation.x = PI / 2
	visual.position = at
	add_child(visual)
	for i in 16:
		var a := TAU * i / 16.0
		var r := radius * (1.8 if i % 2 == 0 else 1.48)
		var ray := Vector3(cos(a), sin(a), 0)
		var wing := Vector3(-ray.y, ray.x, 0) * radius * 0.18
		var base := at + ray * radius * 1.06 + Vector3.BACK * facing * 0.02
		_triangle(base + wing, base - wing, at + ray * r, CREAM if i % 2 else GOLD)


func _pearl_store() -> void:
	# Behind the west arcade, the dog-leg entrance faces away from the stairs.
	_wall(-50, -32, 1.8, 7, 4.5, TEAL)
	_wall(-45, -35, 8.4, 1, 4.5, TEAL)
	_wall(-45, -29, 8.4, 1, 4.5, TEAL)
	_wall(-40.5, -30.5, 1, 4, 4.5, TEAL)
	_block(Vector3(-45, 4.65, -32), Vector3(10, 0.3, 7), SAND, true)
	_crate(&"StoreroomWest", Vector3(-43, 0, -30.5), 1.25)


# Walk straight off the gallery, over the compass court. The far end is a drop.
# Gaps in the low parapets allow an early descent to the well or either market.
func _high_walk() -> void:
	_block(Vector3(0, 4.7, -8), Vector3(5.6, 0.6, 40), FLOOR, true)
	_block(Vector3(0, 5.006, -8), Vector3(1.9, 0.012, 40), LAPIS)
	for side in [-1, 1]:
		_block(Vector3(side * 0.97, 5.01, -8), Vector3(0.09, 0.012, 40), GOLD)
		_block(Vector3(side * 2.8, 4.64, -8), Vector3(0.14, 0.38, 40), TEAL)
		for z in [-19, -7, 5]:
			_block(Vector3(side * 2.24, 2.2, z), Vector3(1.12, 4.4, 1.12), SAND, true)
			_block(Vector3(side * 2.24, 4.04, z), Vector3(1.36, 0.72, 1.36), CREAM)
			_block(Vector3(side * 2.24, 0.34, z), Vector3(1.25, 0.68, 1.25), CLAY)
		for z in [-23, -8, 6]:
			_block(Vector3(side * 2.54, 5.33, z), Vector3(0.52, 0.66, 9), SAND, true)
			_block(Vector3(side * 2.54, 5.68, z), Vector3(0.66, 0.1, 9), CREAM)


func _wayfinding() -> void:
	for side in [-1, 1]:
		var paint := CORAL if side < 0 else TEAL
		# Mirror the stair silhouette and match the cloth on the actual steps.
		for start in [Vector3(10 * side, 3.3, 21.1), Vector3(22 * side, 3.3, -14.4)]:
			_block(start, Vector3(4.9, 2.95, 0.16), paint)
			for i in 5:
				var height := (i + 1) * 0.38
				var step := Vector3(side * (i - 2) * 0.68, -0.95 + height / 2, 0.12)
				_block(start + step, Vector3(0.68, height, 0.09), CREAM)
		# Three turquoise diamonds hint at the pearl alcoves.
		var marker := Vector3(-39.96, 1.35, -31.2) if side < 0 else Vector3(40, 1.35, 40.21)
		for i in 3:
			var gem := _block(marker + Vector3.UP * 0.4 * i, Vector3(0.23, 0.23, 0.23),
					Color("6afce3") if i == 1 else AZURE)
			gem.rotation_degrees = Vector3(0, 45, 45)
