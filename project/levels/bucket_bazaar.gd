@tool
extends "res://levels/market.gd"
## Fixed market shell. All encounter, objective and supply placement lives outside it.
const Tower := preload("res://levels/bazaar_tower.gd")
const Palms := preload("res://levels/bazaar_palms.gd")
const RUST := Color("a54e31")
const SEA := Color("246168")


func _ready() -> void:
	$ExitGate.position.z = 55
	for tint in [SAND, FLOOR]:
		var material := _material(tint) as ShaderMaterial
		material.shader = MASONRY
		material.set_shader_parameter("court_half_extent", Vector2(56, 55))
		material.set_shader_parameter("tint", Color("cd9960") if tint == SAND else Color("b8aa94"))
	_fort()
	_upper_bounds()
	_market()
	_gallery()
	_walkway()
	_block(Vector3(0, 10.5, -47), Vector3(16, 9, 8), SAND, true)
	Tower.new().build(self)
	var palms := Palms.new()
	palms.build(self, Vector3(-8, 0, 26), 0.38)
	palms.build(self, Vector3(9, 0, 17), -0.6)
	palms.build(self, Vector3(-45, 0, -22), 1.28)
	palms.build(self, Vector3(30, 0, 26), -1.4)
	_side_exit(Vector3(11.75, 0, 13), -PI/2, SEA)
	_pail(Vector3(12.8, 4.22, 13), 2.0, VERDIGRIS, -PI/2)
	_batch(BoxMesh.new(), _trim)
	_batch(_drum(0.41), _buckets)
	_batch(_drum(0.5), _bands)


# Keep explosive jumps inside the level even from the shop roofs.
func _upper_bounds() -> void:
	var bounds := StaticBody3D.new()
	bounds.collision_layer = 32
	bounds.collision_mask = 0
	add_child(bounds)
	for side in [-1, 1]:
		for axis: Vector3 in [Vector3.RIGHT, Vector3.BACK]:
			var box := BoxShape3D.new()
			box.size = Vector3(1, 32, 112) if axis.x else Vector3(114, 32, 1)
			var shape := CollisionShape3D.new()
			shape.shape = box
			shape.position = Vector3.UP * 27 + side * axis * (56.5 if axis.x else 55.5)
			bounds.add_child(shape)


func _fort() -> void:
	_lower_floor(Rect2(-56, -55, 112, 110), [
			Vector2(-38, 25), Vector2(-38, 17), Vector2(-38, 3), Vector2(-26, 3),
			Vector2(-26, -13), Vector2(-40, -13), Vector2(-40, -25), Vector2(-40, -33)],
			Rect2(-33, -12, 14, 14), Gallery.Style.SUN)
	_block(Vector3(0, 6, -55.5), Vector3(114, 12, 1), SAND, true)
	_block(Vector3(0, 7.5, 55.5), Vector3(2.8, 9, 1), SAND, true)
	_block(Vector3(0, -0.25, 55.8), Vector3(3.6, 0.5, 1.6), FLOOR, true)
	_block(Vector3(0, 1.5, 56.7), Vector3(3.6, 3, 0.2), SAND, true)
	for side in [-1, 1]:
		_block(Vector3(side * 56.5, 6, 0), Vector3(1, 12, 110), SAND, true)
		_block(Vector3(side * 28.7, 6, 55.5), Vector3(54.6, 12, 1), SAND, true)
		_block(Vector3(side * 1.6, 1.5, 56), Vector3(0.4, 3, 1.2), SAND, true)
		for angle in [0.0, PI / 2]:
			var along := Vector3.RIGHT.rotated(Vector3.UP, angle)
			var out: Vector3 = Vector3.BACK.rotated(Vector3.UP, angle) * side
			var rim := out * (55.5 if angle == 0 else 56.5) + Vector3.UP * 12
			_slat(rim, Vector3(114, 0.4, 1.43), SALT, 0, 0, angle)
			_slat(rim + Vector3.DOWN * 0.43, Vector3(114, 0.4, 1.2), OAK, 0, 0, angle)
			for i in range(-18, 19):
				var at := rim + along * (i * 3)
				_slat(at + Vector3.UP * 0.7, Vector3(1.8, 1.18, 1.01), Color("ba8052"), 0, 0, angle)
				_slat(at + Vector3.UP * 1.35, Vector3(2, 0.19, 1.22), SALT, 0, 0, angle)
				_slat(at + Vector3.DOWN * 0.86, Vector3(0.61, 1, 1.32), SALT, 0, 0, angle)
				if i % 4 == 0:
					continue
				_slat(at - out * 0.51 + Vector3.DOWN * 3.5, Vector3(0.37, 2.2, 0.08), OIL, 0, 0, angle)
				_slat(at - out * 0.54 + Vector3.DOWN * 4.6, Vector3(0.67, 0.16, 0.23), SALT, 0, 0, angle)
		for i in range(-4, 5):
			var pier := Vector3(side * 55, 6.6, i * 12)
			_block(pier, Vector3(2, 13.2, 2.6), SAND, true)
			_slat(pier + Vector3.UP * 6.6, Vector3(2.48, 0.32, 2.98), SALT)
		# A matched pair of green standards marks the arrival court.
		_block(Vector3(side * 4, 7, 54), Vector3(2.1, 14, 2), SAND, true)
		_slat(Vector3(side * 4, 14, 54), Vector3(2.5, 0.46, 2.4), SALT)
		_slat(Vector3(side * 4, 8.6, 52.96), Vector3(1.78, 8, 0.12), SEA)
		for h in [4.9, 5.15, 12.4]:
			_slat(Vector3(side * 4, h, 52.88), Vector3(1.78, 0.14, 0.08), BRASS)
	for i in range(-6, 7):
		var a := i * PI / 13
		_slat(Vector3(sin(a) * 2.2, 3 + cos(a) * 2.2, 54.8),
				Vector3(0.52, 0.84 if i == 0 else 0.56, 0.51), SALT, -a)
	_slat(Vector3(0, 6.3, 54), Vector3(6.2, 0.42, 2.3), OIL)
	_pail(Vector3(0, 6.5, 53.2), 3.7, VERDIGRIS, PI)


# Shop footprints leave rear alleys between the stalls and the castle perimeter.
func _shop(x: float, z: float, width: float, depth: float, h: float, paint: Color) -> void:
	var at := Vector3(x, 0, z)
	_block(at + Vector3.UP * h/2, Vector3(width, h, depth), SAND, true)
	_slat(at + Vector3.UP * (h - 0.19), Vector3(width + 0.31, 0.42, depth + 0.31), OIL)
	_slat(at + Vector3.UP * h, Vector3(width + 0.6, 0.24, depth + 0.6), SALT)
	# Recessed roof tiles, coping and timber drain spouts seen from the gallery.
	var roof := at + Vector3.UP * (h + 0.12)
	_slat(roof, Vector3(width - 0.36, 0.07, depth - 0.36), paint.darkened(0.22))
	for i in range(1, ceili(depth / 0.63)):
		_slat(roof + Vector3.BACK * (i * 0.63 - depth/2), Vector3(width - 0.4, 0.11, 0.087), paint)
	for side in [-1, 1]:
		_slat(roof + Vector3.RIGHT * side * width/2, Vector3(0.38, 0.66, depth + 0.4), SALT)
		_slat(roof + Vector3.BACK * side * depth/2, Vector3(width, 0.66, 0.38), SALT)
		for i in [-1, 1]:
			_slat(roof + Vector3(width * 0.33 * i, -0.16, depth/2 * side), Vector3(0.24, 0.27, 1.62), OAK)
	_slat(at + Vector3.UP * 0.27, Vector3(width + 0.08, 0.54, depth + 0.08), OAK)
	for side in [-1, 1]:
		for angle in [0.0, PI / 2]:
			var along := Vector3.RIGHT.rotated(Vector3.UP, angle)
			var out: Vector3 = Vector3.BACK.rotated(Vector3.UP, angle) * side
			var edge := at + out * (depth if angle == 0 else width) / 2
			var span := width if angle == 0 else depth
			var count := maxi(1, floori(span / 3.3))
			_slat(edge + Vector3.UP * (h - 0.63), Vector3(span, 0.46, 0.15), paint, 0, 0, angle)
			for i in count:
				var p := edge + along * span * ((i + 0.5) / count - 0.5) + Vector3.UP * (h - 2.2)
				_slat(p, Vector3(1.55, 1.83, 0.13), OIL, 0, 0, angle)
				for s in [-1, 1]:
					_slat(p + along * s * 0.59, Vector3(0.38, 1.84, 0.26), paint, 0, 0, angle)
				_slat(p + Vector3.DOWN * 0.92, Vector3(1.98, 0.2, 0.42), SALT, 0, 0, angle)
				_slat(p + Vector3.UP * 0.94, Vector3(1.8, 0.18, 0.26), OAK, 0, 0, angle)
		var post := at + Vector3(side * width/2, h/2, 0)
		for end in [-1, 1]:
			_slat(post + Vector3.BACK * depth/2 * end, Vector3(0.25, h, 0.25), OAK)


func _market() -> void:
	for side in [-1, 1]:
		var colour: Color = RUST if side < 0 else SEA
		_shop(side * 16, 42, 8, 18, 7.8 if side < 0 else 9, colour)
		_stall(side, 46, colour)
		_stall(side, 38, CANVAS[1])
		_stall(side, 17, colour, side * 51)
		_stall(side, 9, CANVAS[1], side * 51)
		_shop(side * 52.5, 13, 3, 16, 7.75, colour)
		_slat(Vector3(side * 7, 0.002, 42), Vector3(0.2, 0.008, 18), OAK)
		_slat(Vector3(side * 6.8, 0.003, 42), Vector3(0.05, 0.009, 18), SALT)
	_chest(-5.3, 40)
	_chest(5.3, 34)
	_crate(&"Tall", Vector3(-5, 0, 35), 1.72)
	_crate(&"Short", Vector3(-3.55, 0, 35), 1.05)
	# Potters' row faces the long western flight.
	_shop(-43, 4, 6, 24, 8.5, RUST)
	_shop(-19, 12, 8, 19, 10, RUST)
	_shop(-20, -9, 7, 10, 6.7, RUST)
	_shop(-36, 46, 13, 8, 7.2, RUST)
	for z in [-4, 4, 12]:
		_stall(-1, z, RUST if z != 4 else CANVAS[1], -40)
	for z in [8, 16]:
		_stall(1, z, CANVAS[1] if z == 8 else RUST, -23)
	_chest(-25, -8)
	_chest(-41, -17)
	_crate(&"Pottery", Vector3(-46, 0, -11), 1.68)
	_crate(&"Cloth", Vector3(-25, 0, 25), 1.5)
	# Salt quay has a dogleg around the storehouse and a screened pearl.
	_shop(20, 13, 12, 18, 8.1, SEA)
	_shop(28, -3, 12, 16, 9.7, SEA)
	_shop(50, -5, 8, 11, 6.9, SEA)
	_shop(16, -14, 6, 11, 6.8, SEA)
	for z in [-7, 1]:
		_stall(-1, z, SEA, 34)
	_stall(-1, 15, CANVAS[1], 26)
	_shop(33, 41, 5, 12, 7.5, SEA)
	_shop(45, 44, 6, 7, 5.8, SEA)
	_chest(37, 38)
	_chest(45, 31)
	_chest(38, 3)
	_crate(&"Salt", Vector3(39.2, 0, 38), 1.71)
	_crate(&"Canvas", Vector3(40.9, 0, 38), 1.41)
	_crate(&"Freight", Vector3(26, 0, -17), 1.78)
	_chest(17, -32)
	_chest(-15, -29)
	# Ring of a low public cistern, close to the renewable street barrel.
	var center := Vector3(0, 0, 7)
	var shape := CylinderShape3D.new()
	shape.radius = 3.17
	shape.height = 4.28
	_collision(center + Vector3.UP * 2.14, shape)
	_pail(center, 6.2, VERDIGRIS)
	_bands.append([Transform3D(Basis.from_scale(Vector3(6.2, 0.07, 6.2)),
			center + Vector3.UP * 4.23), SEA])


func _gallery() -> void:
	_block(Vector3(0, 5.7, -43.5), Vector3(92, 0.6, 19), FLOOR, true)
	_block(Vector3(31, 5.7, -28), Vector3(8, 0.6, 12), FLOOR, true)
	for x in range(-44, 45, 11):
		for z in [-51, -35]:
			_block(Vector3(x, 2.7, z), Vector3(1.34, 5.4, 1.34), SAND, true)
			for y in [0.36, 5.03]:
				_slat(Vector3(x, y, z), Vector3(1.61, 0.65, 1.61), OAK)
			for side in [-1, 1]:
				_slat(Vector3(x + side * 1.36, 4.48, z), Vector3(3.04, 0.35, 0.4), OIL, side * 0.62)
	_slat(Vector3(0, 5.54, -34), Vector3(92, 0.32, 0.21), OIL)
	# Vault entered from the side beneath the west landing.
	_block(Vector3(-38, 2.7, -42), Vector3(1, 5.4, 12), SAND, true)
	for side in [-1, 1]:
		_block(Vector3(-32, 2.7, -42 + side * 6), Vector3(13, 5.4, 1), SAND, true)
		_block(Vector3(-26, 2.7, -42 + side * 4), Vector3(1, 5.4, 4), SAND, true)
		_slat(Vector3(-25.45, 2.25, -42 + side * 2), Vector3(0.27, 4.5, 0.34), OAK)
	_slat(Vector3(-25.45, 4.4, -42), Vector3(0.3, 0.38, 5), OAK)
	_crate(&"Stored", Vector3(-25, 0, -43.04), 1.8)
	_chest(-31, -45)
	_chest(12, -48)
	_flight(Vector3(-34, 0, -20), Vector3.FORWARD, RUST)
	_flight(Vector3(49, 0, -27), Vector3.LEFT, SEA)
	for i in 3:
		var d := 4.8 - i * 0.32
		_bands.append([Transform3D(Basis.from_scale(Vector3(d, 0.012, d)),
				Vector3(0, 6.001 + i * 0.004, -39)), BRASS if i != 1 else SEA])


func _flight(foot: Vector3, heading: Vector3, paint: Color) -> void:
	var across := heading.cross(Vector3.UP)
	var wedge := ConvexPolygonShape3D.new()
	var points := PackedVector3Array()
	for side in [-1, 1]:
		var edge: Vector3 = across * 3 * side
		points.append(edge)
		points.append(edge + heading * 14)
		points.append(edge + heading * 14 + Vector3.UP * 6)
	wedge.points = points
	_collision(foot, wedge)
	_stairway(foot, heading * 14 + Vector3.UP * 6)
	for step in 32:
		var h := (step + 1) * 6.0 / 32
		var at := foot + heading * (step + 0.5) * 14.0 / 32
		_slat(at + Vector3.UP * h/2, across.abs() * 6 + Vector3.UP * h + heading.abs() * 0.438,
				Color("b2814b") if step % 2 else Color("c69862"))
		_slat(at + Vector3.UP * (h - 0.03), across.abs() * 6.08 + Vector3.UP * 0.064 + heading.abs() * 0.46, SALT)
		_slat(at + Vector3.UP * (h - 0.08), across.abs() * 2.26 + Vector3.UP * 0.19 + heading.abs() * 0.47, paint)


func _walkway() -> void:
	_deck(Vector3(9, 6, -34), Vector3.BACK, 19)
	_deck(Vector3(12, 6, -12), Vector3.LEFT, 27)
	_deck(Vector3(-12, 6, -9), Vector3.BACK, 28)
	_deck(Vector3(-15, 6, 22), Vector3.RIGHT, 18)
	# Keep intersections and the last drop open. Low rails allow fire over the top.
	_rail(Vector3(11.9, 6, -34), Vector3.BACK, 24)
	_rail(Vector3(6.1, 6, -33), Vector3.BACK, 16)
	_rail(Vector3(-14, 6, -14.9), Vector3.RIGHT, 20)
	_rail(Vector3(-8, 6, -9.1), Vector3.RIGHT, 12)
	_rail(Vector3(-14.9, 6, -14), Vector3.BACK, 38)
	_rail(Vector3(-9.1, 6, -8), Vector3.BACK, 26)
	_rail(Vector3(-14, 6, 24.9), Vector3.RIGHT, 10)
	_rail(Vector3(-8, 6, 19.1), Vector3.RIGHT, 10)


func _rail(start: Vector3, dir: Vector3, length: int) -> void:
	var across := dir.cross(Vector3.UP).abs()
	var mid := start + dir * length/2
	_block(mid + Vector3.UP * 0.46, dir * length + Vector3.UP * 0.92 + across * 0.13, OAK, true)
	_slat(mid + Vector3.UP * 0.91, dir * length + Vector3.UP * 0.13 + across * 0.22, SALT)
	_slat(mid + Vector3.UP * 0.33, dir * length + Vector3.UP * 0.46 + across * 0.16, SEA)
	for i in range(0, length + 1, 2):
		var at := start + dir * i
		_slat(at + Vector3.UP * 0.46, Vector3(0.22, 1.12, 0.22), OIL)
		_slat(at + Vector3.UP * 1.02, Vector3(0.27, 0.13, 0.27), BRASS)


func _deck(start: Vector3, dir: Vector3, length: int) -> void:
	var across := dir.cross(Vector3.UP)
	var center := start + dir * length/2
	_block(center + Vector3.DOWN * 0.25, dir.abs() * length + across.abs() * 6 + Vector3.UP * 0.5, OIL, true)
	for i in length * 2:
		_slat(start + dir * (i + 0.5) * 0.5, dir.abs() * 0.483 + across.abs() * 6 + Vector3.UP * 0.05,
				OAK.lightened(0.032 * posmod(i * 7, 5)))
	for side in [-1, 1]:
		_slat(center + across * side * 3 + Vector3.DOWN * 0.24, dir.abs() * length
				+ across.abs() * 0.17 + Vector3.UP * 0.33, VERDIGRIS)
		for i in range(4, length, 9):
			var post: Vector3 = start + dir * i + across * side * 2.64
			_block(post + Vector3.DOWN * 3.25, Vector3(0.45, 5.5, 0.45), OIL, true)
			for y in [0.82, 5.42]:
				_slat(post + Vector3.DOWN * y, Vector3(0.54, 0.24, 0.54), BRASS)
