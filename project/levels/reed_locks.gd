@tool
extends "res://levels/lock_fittings.gd"
## Two outer paths and a central dry chamber. The raised crosswalk connects
## both banks above the return path without giving access to it from below.
const Volume := preload("res://levels/swim_volume.gd")
const Sluice := preload("res://levels/sluice.gd")
const Marsh := preload("res://levels/lock_marsh.gd")
const VERMILION := Color("bd4625")
const TIDE := Color("1cb6ab")
const HONEY := Color("edac46")
const PALE := Color("ffe6af")
var _marsh := Marsh.new()
var _limits := StaticBody3D.new()


func _ready() -> void:
	_paving()
	_materials[FLOOR].set_shader_parameter("tint", Color("c9b394"))
	_materials[FLOOR].set_shader_parameter("court_half_extent", Vector2(56, 78))
	_materials[SAND].set_shader_parameter("tint", Color("d3b98f"))
	_limits.collision_layer = 32
	_limits.collision_mask = 0
	add_child(_limits)
	add_child(_marsh)
	_banks()
	_flooded_vault()
	_chamber()
	_arrival()
	_upper_walk()
	_maintenance()
	_east_cut()
	_dial_court()
	_side_exit(Vector3(-46, 0, 42.75), PI, VERMILION)
	_stripe(Vector3(-26, 0, 45), Vector3(-37, 0, 45), VERMILION)
	_batch(BoxMesh.new(), _trim)
	_batch(_drum(0.5), _bands)


func _bank(x1: int, x2: int, z1: int, z2: int) -> void:
	_rock_block(x1, x2, z1, z2, 1, FLOOR, -1)


# Short coping catches ground attacks. The high boundary keeps boosted jumps
# over open water on the same side as the player without intercepting jets.
func _edge(a: Vector3, b: Vector3, height := 34.0) -> void:
	var size := (b - a).abs() + Vector3(0.26, 0, 0.26)
	var mid := (a + b) / 2
	_block(mid + Vector3.UP * 0.25, size + Vector3.UP * 0.5, SAND, true)
	_slat(mid + Vector3.UP * 0.52, size + Vector3(0.12, 0.12, 0.12), TAR)
	_jump_limit(_limits, mid + Vector3.UP * (height / 2), size + Vector3.UP * height)
	var n := maxi(1, roundi(a.distance_to(b) / 5.0))
	for i in n:
		var post := a.lerp(b, (i + 0.5) / n)
		_slat(post + Vector3.UP * 0.5, Vector3(0.38, 1.0, 0.38), OAK)
		_slat(post + Vector3.UP, Vector3(0.46, 0.16, 0.46), BRASS)
		if i > 0:
			_hawser(post + Vector3.UP * 0.89, post + (a - b) / n + Vector3.UP * 0.89, 0.19)


func _banks() -> void:
	_bank(-11, 11, 58, 78)
	_bank(-56, 56, 34, 58)
	_bank(-8, 8, -42, 34)
	_lower_floor(Rect2(-56, 0, 40, 34), [
			Vector2(-53, 10), Vector2(-45, 10), Vector2(-37, 10), Vector2(-37, 12),
			Vector2(-29, 12), Vector2(-21, 12)],
			Rect2(-43, 5, 12, 12), Gallery.Style.REEF, 1, _marsh.tide)
	_bank(-32, -16, -42, 0)
	_bank(16, 56, 26, 34)
	_bank(16, 34, 4, 26)
	_bank(16, 56, -11, 4)
	_bank(39, 56, -28, -11)
	_bank(16, 56, -42, -28)
	_bank(20, 56, -62, -42)
	# Lock head, west abutment and return ramp.
	_rock_block(-32, 20, -62, -42, 7, SAND, -1)
	_rock_block(-56, -32, -62, -42, 7, SAND, -1)
	for side in [-1, 1]:
		_edge(Vector3(11 * side, 0, 58), Vector3(11 * side, 0, 78))
		_edge(Vector3(11 * side, 0, 58), Vector3(56 * side, 0, 58))
	_edge(Vector3(-56, 0, 58), Vector3(-56, 0, 0))
	_edge(Vector3(-56, 0, 0), Vector3(-32, 0, 0), 5.0)
	_edge(Vector3(-32, 0, 0), Vector3(-32, 0, -16), 5.0)
	_edge(Vector3(-32, 0, -22), Vector3(-32, 0, -42))
	_edge(Vector3(-56, 6, -42), Vector3(-32, 6, -42), 4.0)
	_edge(Vector3(-56, 6, -62), Vector3(-56, 6, -42))
	_edge(Vector3(-56, 6, -62), Vector3(20, 6, -62))
	_edge(Vector3(20, 0, -62), Vector3(56, 0, -62))
	_edge(Vector3(56, 0, -62), Vector3(56, 0, 4))
	for z in [4, 26]:
		_edge(Vector3(34, 0, z), Vector3(37, 0, z))
		_edge(Vector3(43, 0, z), Vector3(56, 0, z))
	_edge(Vector3(34, 0, 4), Vector3(34, 0, 26))
	_edge(Vector3(54, 0, 4), Vector3(54, 0, 26))
	_edge(Vector3(56, 0, 26), Vector3(56, 0, 58))
	_edge(Vector3(16, 0, -11), Vector3(39, 0, -11))
	_edge(Vector3(39, 0, -11), Vector3(39, 0, -28))
	_edge(Vector3(16, 0, -28), Vector3(39, 0, -28))


func _chamber() -> void:
	for side in [-1, 1]:
		var x: int = 12 * side
		_wall(x, 22, 8, 24, 8, ROOF)
		_wall(x, -20, 8, 44, 8, ROOF)
		_wall(x, 6, 8, 8, 5, ROOF)
		for z in [-38, -26, -14, -2, 14, 26]:
			_slat(Vector3(x, 4, z), Vector3(8.36, 8, 0.56), TAR)
			_slat(Vector3(x, 4, z), Vector3(8.45, 7.64, 0.21), OAK)
			_slat(Vector3(x, 8, z), Vector3(8.6, 0.28, 1.06), PALE)
			_lantern(Vector3(side * 7.63, 3.2, z))
		for y in [0.86, 2.45, 4.2]:
			_slat(Vector3(x, y, -4), Vector3(8.3, 0.15, 75.8), GREEN)
		for z in range(-23, 31, 4):
			_slat(Vector3(4.6 * side, 0.008, z), Vector3(0.16, 0.025, 3.98), HONEY)
	_steps(Vector3(0, 0, -28), NORTH, TIDE)
	var door := Sluice.new()
	door.position = Vector3(0, 0, 33)
	door.name = "Sluice"
	add_child(door)
	$ExitGate.unlocked_tick.connect(door.advance)
	# Offset mooring islands break the long shot down the dry chamber.
	_capstan(Vector3(-3.7, 0, -16))
	_capstan(Vector3(4.1, 0, -5))
	_capstan(Vector3(-4.3, 0, 15))
	_capstan(Vector3(3.9, 0, 24))
	_crate(&"Drain", Vector3(-6, 0, -4), 1.68)
	_crate(&"Chain", Vector3(5, 0, 11), 1.68)


func _stripe(a: Vector3, b: Vector3, paint: Color) -> void:
	var across := a.direction_to(b).cross(Vector3.UP)
	for side in [-1, 1]:
		var shift: Vector3 = across * side * 2.7 + Vector3.UP * 0.016
		_beam(a + shift, b + shift, 0.31, 0.024, paint)
		shift += across * side * 0.27
		_beam(a + shift, b + shift, 0.077, 0.025, HONEY)


func _arrival() -> void:
	$ExitGate.position = Vector3(0, 0, 78)
	_bank(-2, 2, 78, 80)
	_rock_block(-2, 2, 80, 81, 5, TAR)
	_rock_block(-11, 11, 78, 79, 10, SAND, 3)
	_arch(Vector3(0, 3.4, 78), 2.48, 0.7)
	for side in [-1, 1]:
		var paint := VERMILION if side < 0 else TIDE
		_block(Vector3(side * 6.2, 1.5, 78.5), Vector3(9.6, 3, 1), SAND, true)
		_block(Vector3(side * 1.7, 1.5, 79.5), Vector3(0.6, 3, 1), TAR, true)
		_beacon(Vector3(side * 11.6, 11, 80.9), 3.4)
		_banner(Vector3(5.5 * side, 8.8, 77.74), 2.4, paint, -1)
		_capstan(Vector3(side * 7.7, 0, 61))
		_capstan(Vector3(side * 11.8, 0, 51))
		_slat(Vector3(side * 7.4, 0.008, 66), Vector3(0.17, 0.025, 18), TIDE)
		# Two differently roofed tollhouses mark the fork and screen the wings.
		_wall(side * 16, 55, 7, 6, 6, paint)
		_beacon(Vector3(side * 16, 8.1, 55), 2.24)
		_stripe(Vector3(0, 0, 45), Vector3(26 * side, 0, 45), paint)
		_stripe(Vector3(26 * side, 0, 45), Vector3(26 * side, 0, 29), paint)
		_gantry(26 * side, 34, 0, 5, paint)
		_crate(&"Port" if side < 0 else &"Starboard", Vector3(side * 19, 0, 40), 1.6)
		_chest(side * 6, 38)
		_chest(side * 30, 50)
		_wall(side * 46, 49, 12, 8, 8, paint)
		_banner(Vector3(side * 46, 6, 44.78), 2.7, paint, -1)
		_capstan(Vector3(side * 37, 0, 37))
		_crate(&"WestWharf" if side < 0 else &"EastWharf", Vector3(side * 43, 0, 34), 1.7)
		_market_roof(side * 34, 55, paint)
	_slat(Vector3(0, 10.1, 78), Vector3(22.5, 0.54, 2.4), ROOF)
	for i in range(-4, 5):
		_slat(Vector3(1.92 * i, 11, 78), Vector3(1.09, 1.63, 1.2), SAND)
		_slat(Vector3(1.92 * i, 11.8, 78), Vector3(1.22, 0.24, 1.5), BRASS)


func _market_roof(x: float, z: float, paint: Color) -> void:
	for side in [-1, 1]:
		for end in [-1, 1]:
			_prop(Vector3(x + side * 4.7, 0, z + end * 2.1), 4.1)
		_slat(Vector3(x, 4.4, z + side * 1.44), Vector3(11.9, 0.32, 3.32), paint, 0, side * 0.31)
		for j in 9:
			_slat(Vector3(x + 1.32 * (j - 4), 3.71, z + side * 2.95),
					Vector3(1.29, 0.62, 0.14), PALE if j % 2 else paint)
	_slat(Vector3(x, 4.99, z), Vector3(12, 0.21, 0.48), BRASS)
	_block(Vector3(x, 4.2, z), Vector3(11.7, 0.58, 5.9), OAK, true)


func _upper_walk() -> void:
	_steps(Vector3(-26, 0, 29), NORTH, VERMILION)
	_deck(-32, -16, -4, 15, 6, VERMILION)
	_steps(Vector3(-22, 0, -18), Vector3.BACK, TIDE)
	_steps(Vector3(-32, 6, 6), Vector3.LEFT, VERMILION)
	_deck(-56, -46, -56, 14, 12, VERMILION)
	_steps(Vector3(-32, 6, -50), Vector3.LEFT, VERMILION)
	_guardrail(Vector3(-32, 6, -4), Vector3(-26, 6, -4), VERMILION)
	_guardrail(Vector3(-56, 12, 14), Vector3(-46, 12, 14), VERMILION)
	_guardrail(Vector3(-56, 12, -56), Vector3(-46, 12, -56), VERMILION)
	_guardrail(Vector3(-56, 12, -56), Vector3(-56, 12, 14), VERMILION)
	_jump_limit(_limits, Vector3(-56, 22, -21), Vector3(0.24, 20, 70))
	_guardrail(Vector3(-46, 12, -46), Vector3(-46, 12, 2), VERMILION)
	_jump_limit(_limits, Vector3(-46, 22, -22), Vector3(0.24, 20, 48))
	_stripe(Vector3(-51, 12, 6), Vector3(-51, 12, -50), VERMILION)
	for z in [-47, -29, -11, 7]:
		_gantry(-51, z, 12, 4.45, VERMILION)
		for x in [-55.45, -46.55]:
			_slat(Vector3(x, 6, z), Vector3(0.78, 12, 0.78), OAK)
			_slat(Vector3(x, 10.5, z), Vector3(1.02, 0.72, 1.02), TAR)
			_banner(Vector3(x, 16.8, z + 0.35), 1.16, VERMILION)
		_beam(Vector3(-55.45, 0, z), Vector3(-46.55, 10.6, z), 0.46, 0.41, OAK)
		_beam(Vector3(-46.55, 0, z), Vector3(-55.45, 10.6, z), 0.46, 0.41, OAK)
		_lantern(Vector3(-51, 16.8, z))
	_capstan(Vector3(-54, 12, -19))
	_crate(&"Counterweight", Vector3(-48.4, 12, -38), 1.46)
	# A second crossing runs east-west, above the way home.
	_deck(-16, 16, 2, 10, 6, TIDE)
	_deck(16, 32, 0, 10, 6, TIDE)
	_steps(Vector3(24, 0, 24), NORTH, TIDE)
	for z in [2, 10]:
		_guardrail(Vector3(-16, 6, z), Vector3(16, 6, z), TIDE)
		_jump_limit(_limits, Vector3(0, 15, z), Vector3(32, 18, 0.25))
	_guardrail(Vector3(16, 6, 0), Vector3(32, 6, 0), TIDE)
	_guardrail(Vector3(32, 6, 0), Vector3(32, 6, 10), TIDE)
	_stripe(Vector3(-24, 6, 6), Vector3(25, 6, 6), TIDE)
	for side in [-1, 1]:
		for z in [-1, 13]:
			_beacon(Vector3(side * 12.0, 12.1, z), 2.18)
		for z in [3, 9]:
			_prop(Vector3(31 * side, 0, z), 5.5)


func _maintenance() -> void:
	_wall(-41, 22, 10, 16, 7, VERMILION)
	_beacon(Vector3(-41, 10, 22), 3.6)
	_chest(-36, 9)
	_capstan(Vector3(-52, 0, 24))
	_crate(&"Rigging", Vector3(-49, 0, 17), 1.64)
	# A low arch beyond the ramp hides a narrow service spur from the high route.
	_deck(-48, -32, -22, -16, 0, TAR)
	_edge(Vector3(-48, 0, -16), Vector3(-32, 0, -16), 6.0)
	_edge(Vector3(-48, 0, -22), Vector3(-32, 0, -22), 6.0)
	_edge(Vector3(-48, 0, -22), Vector3(-48, 0, -16), 6.0)
	for x in [-41, -46]:
		for z in [-21.5, -16.5]:
			_prop(Vector3(x, 0, z), 4.15)
		_lantern(Vector3(x, 3.35, -19))
	_rock_block(-48, -40, -22, -16, 0.52, ROOF, 4)
	_rock_block(-48, -47, -22, -16, 4, OAK)
	_rock_block(-47, -40, -22, -21, 4, OAK)
	_rock_block(-47, -40, -17, -16, 4, OAK)
	_capstan(Vector3(-29, 0, -30))
	_crate(&"Locker", Vector3(-19, 0, -38), 1.56)


func _east_cut() -> void:
	# Two inlets alternate sides. The squat chain house splits the far bend.
	_wall(47, 0, 10, 7, 7, ROOF)
	_helm(Vector3(47, 2.8, 3.78))
	_wall(33, -32, 8, 6, 6.3, ROOF)
	_wall(51, -42, 10, 5, 6.4, ROOF)
	_market_roof(34, -58, ROOF)
	_market_roof(50, -7, TIDE)
	for at in [Vector3(32, 0, 30), Vector3(20, 0, 15), Vector3(29, 0, -8),
			Vector3(42, 0, -17), Vector3(53, 0, -25), Vector3(23, 0, -38), Vector3(44, 0, -48)]:
		_capstan(at)
	_gantry(47, -30, 0, 6, TIDE)
	_gantry(47, -12, 0, 6, TIDE)
	_chest(53, -56)
	_crate(&"Clasp", Vector3(45, 0, -9), 1.65)
	_crate(&"Bulrush", Vector3(54, 0, -33), 1.56)
	_crate(&"Cork", Vector3(38, 0, -48), 1.7)
	_stripe(Vector3(31, 0, 25), Vector3(31, 0, -3), TIDE)
	_stripe(Vector3(31, 0, -4), Vector3(47, 0, -4), TIDE)
	_stripe(Vector3(47, 0, -4), Vector3(47, 0, -37), TIDE)
	_steps(Vector3(34, 0, -52), Vector3.LEFT, TIDE)


func _dial_court() -> void:
	_wall(0, -60, 17, 4, 12, ROOF, 6)
	_helm(Vector3(0, 11.6, -57.58))
	for side in [-1, 1]:
		var paint := VERMILION if side < 0 else TIDE
		_beacon(Vector3(side * 10, 15.6, -61.7), 3.0)
		_banner(Vector3(6 * side, 14.5, -57.7), 2.24, paint)
		_capstan(Vector3(side * 8, 6, -49))
		_lantern(Vector3(side * 3.3, 9.2, -57.55))
		_guardrail(Vector3(side * 4.3, 6, -42), Vector3(side * 18, 6, -42), paint)
		_stripe(Vector3(16 * side, 6, -53), Vector3(3 * side, 6, -53), paint)
	_wall(-41, -59, 20, 6, 7.3, VERMILION, 6)
	_capstan(Vector3(-25, 6, -46))
	_crate(&"Dial", Vector3(-16, 6, -59), 1.64)
	_crate(&"Quay", Vector3(15, 6, -46), 1.62)


# Two opposed slipways into the east lock. A low culvert continues under
# the beacon. Its roof and the outer sea are inaccessible from the basin.
func _flooded_vault() -> void:
	add_child(Volume.new().setup(Vector3(34, -6.1, 4), Vector3(54, Marsh.TIDE, 26)))
	add_child(Volume.new().setup(Vector3(54, -6.1, 10), Vector3(65, Marsh.TIDE, 20), false))
	_rock_block(34, 65, 4, 26, 0.5, FLOOR, -6.5)
	_rock_block(33, 34, 4, 26, 5, SHALE, -6)
	_rock_block(34, 54, 3, 4, 5, SHALE, -6)
	_rock_block(34, 54, 26, 27, 5, SHALE, -6)
	_rock_block(54, 57, 4, 12, 6, SHALE, -6)
	_rock_block(54, 57, 18, 26, 6, SHALE, -6)
	_rock_block(54, 57, 12, 18, 3, SHALE, -3)
	_rock_block(57, 65, 9, 10, 4, INK, -6)
	_rock_block(57, 65, 20, 21, 4, INK, -6)
	_rock_block(65, 66, 10, 20, 4, INK, -6)
	_rock_block(57, 66, 9, 21, 1, SHALE, -2)
	_beacon(Vector3(55.5, 4, 15), 1.0)
	_slipway(-1)
	_slipway(1)
	# Planting shelves support the reeds along the rim.
	_rock_block(34, 36, 4, 26, 5.55, ROOF, -6)
	_rock_block(44, 54, 4, 6, 5.55, ROOF, -6)
	_rock_block(44, 54, 24, 26, 5.55, ROOF, -6)
	_vault_trim()


func _slipway(side: int) -> void:
	var foot := Vector3(40, -6, 15 + side)
	var run := Vector3.BACK * (10 * side)
	var incline := run + Vector3.UP * 6
	var hull := ConvexPolygonShape3D.new()
	var points := PackedVector3Array()
	for x in [-3, 3]:
		var start := Vector3(x, 0, 0)
		points.append(start)
		points.append(start + run)
		points.append(start + incline)
	hull.points = points
	_collision(foot, hull)
	for i in 25:
		var step := foot + incline * ((i + 0.5) / 25)
		var depth := 0.24 * (i + 1)
		_slat(step + Vector3.UP * (0.12 - depth / 2), Vector3(6, depth, 0.4), PINE if i % 2 else OAK)
		for edge in [-1, 1]:
			_slat(step + Vector3(edge * 2.62, 0.124, 0), Vector3(0.23, 0.015, 0.395), AZURE)
	for edge in [-1, 1]:
		var post := foot + incline + Vector3(edge * 3, 0, 0)
		_ring(post + Vector3.UP * 0.8, 0.45, 1.6, TAR)
		_ring(post + Vector3.UP * 1.45, 0.55, 0.32, GILT)
		_ring(post + Vector3.UP * 1.76, 0.45, 0.3, AZURE)


func _vault_trim() -> void:
	# Diverging brass ribs on the end wall echo a scallop shell. The same
	# alternating stonework frames the culvert on the way in and out.
	for i in 19:
		var a := PI * (i - 9) / 19
		var ray := Vector3(0, cos(a), sin(a))
		for x in [53.94, 57.06]:
			_slat(Vector3(x, -5.8, 15) + ray * 3.18, Vector3(0.19, 0.66, 0.48),
					PALE if i % 2 else GILT, 0, a)
		_slat(Vector3(64.93, -5.95, 15) + ray * 1.94, Vector3(0.16, 3.2, 0.13),
				AZURE if i % 2 else GILT, 0, a)
		_slat(Vector3(64.9, -5.95, 15) + ray * 3.56, Vector3(0.22, 0.38, 0.54), PALE, 0, a)
	for side in [-1, 1]:
		_slat(Vector3(51, -5.985, 15 + side * 1.6), Vector3(19, 0.04, 0.1), GILT)
		for x in [58, 61, 64]:
			var base := Vector3(x, -6, 15 + 4.65 * side)
			_ring(base + Vector3.UP * 2, 0.62, 4, ROOF)
			for y in [0.34, 3.66]:
				_ring(base + Vector3.UP * y, 0.81, 0.42, GILT)
	for x in [40, 61]:
		var hub := Vector3(x, -6, 15)
		_ring(hub, 1.9, 0.08, GILT)
		_ring(hub, 1.7, 0.1, TAR)
		for i in 12:
			var a := TAU * i / 12
			_slat(hub + Vector3(0, 0.06, 0.56).rotated(Vector3.UP, a), Vector3(0.095, 0.04, 0.45), AZURE, 0, 0, a)
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(61, -3.2, 15)
	lamp.light_color = PALE
	lamp.omni_range = 8.5
	lamp.light_energy = 1.4
	add_child(lamp)
