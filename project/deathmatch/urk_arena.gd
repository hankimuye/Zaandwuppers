extends "res://deathmatch/arena.gd"
## Compressed, fictional layouts inspired by the current village and Westhaven.
## West is -X, north is -Z. Sand drifts stand in for sensitive sites.
const Botter := preload("moored_botter.gd")
const Quarter := preload("res://deathmatch/urk_quarter.gd")
const Lighthouse := preload("res://deathmatch/urk_lighthouse.gd")
const Water := preload("res://levels/lock_water.gdshader")
const WHITEWASH := Color("fbefd3")
const TAR := Color("232c31")
var _quarter := Quarter.new()
var _edge := StaticBody3D.new()


func _ready() -> void:
	level_id = &"ginkies" if variant == 2 else &"westhaven"
	revision = 1 if variant == 2 else 3
	_light()
	_paving()
	var extent := Vector2(20, 17) if variant == 2 else Vector2(40, 26)
	_materials[FLOOR].set_shader_parameter("court_half_extent", extent)
	add_child(_quarter)
	# Movement only. Shots can pass over low railings between the jetties.
	_edge.collision_layer = 32
	add_child(_edge)
	if variant == 2:
		_ginkies()
	else:
		_westhaven()
	_weapon_marks()
	_quarter.finish()
	_batch(BoxMesh.new(), _trim)
	_batch(_drum(0.5), _bands)


func _light() -> void:
	super._light()
	# Keep detail on white plaster and window trim in the open sun.
	for node in get_children():
		if node is DirectionalLight3D:
			node.light_energy = 0.41
			node.directional_shadow_max_distance = 66
		if node is WorldEnvironment:
			var sky: ProceduralSkyMaterial = node.environment.sky.sky_material
			sky.ground_horizon_color = sky.sky_horizon_color
			sky.ground_bottom_color = Color("7cbbd0")
			node.environment.ambient_light_energy = 0.59


func spawn_yaw(at: Vector3) -> float:
	if at == starts[0]:
		return PI/2 if variant == 2 else 1.21
	if variant == 2:
		if absf(at.z) > 12:
			return signf(at.x) * PI/2
		if at.x < -15:
			return -PI/2
		return 0.0 if at.z > 0 else PI
	if at.z >= 20 or at.z < -17:
		return signf(at.x) * PI/2
	return atan2(at.x, at.z)


func _bank(tower: Vector3, yaw: float) -> void:
	var light := Lighthouse.new()
	light.position = tower
	light.rotation.y = yaw
	add_child(light)
	_slat(tower - Vector3.UP * 1.48, Vector3(19, 2.96, 43), Color("8ba551"))
	_slat(tower - Vector3.UP * 1.57, Vector3(19.2, 2.96, 43.2), Color("87694d"))
	_quarter.heap(tower.x + 5.2, tower.z + 10, 2.58)
	_quarter.heap(tower.x + 3.3, tower.z - 13, 3.25)
	_quarter.heap(tower.x - 3.0, tower.z - 9, 2.18)


# Keep even a boosted jump inside the outside perimeter.
func _boundary(at: Vector3, span: Vector3) -> void:
	var shape := BoxShape3D.new()
	shape.size = span + Vector3(0.16, 32, 0.16)
	var collider := CollisionShape3D.new()
	collider.position = at + Vector3.UP * 15
	collider.shape = shape
	_edge.add_child(collider)


func _ginkies() -> void:
	_bank(Vector3(-29.5, 0.65, 0), PI/2)
	_materials[FLOOR].set_shader_parameter("tint", Color("ba8162"))
	_block(Vector3(0, -0.5, 0), Vector3(40, 1, 34), FLOOR, true)
	for side in [-1, 1]:
		_boundary(Vector3(20 * side, 0, 0), Vector3.BACK * 34)
		_boundary(Vector3(0, 0, 17 * side), EAST * 40)
		for j in range(-4, 4):
			_quarter.home(j * 6 + 3, 21.12 * side, 8 + j * side, false, true)
		# Two stone gutters pick out the high street without wayfinding signs.
		for band in [2.22, 2.53]:
			_slat(Vector3(0, 0.002, band * side), Vector3(40, 0.008, 0.12), TAR)
		for j in range(-20, 20):
			_slat(Vector3(j + 0.5, 0.003, 2.37 * side), Vector3(0.97, 0.01, 0.24), SALT)
	for j in range(-2, 3):
		_quarter.home(24.12, j * 6, 12 + j, true, true)
	# Offset the houses, leaving a continuous back lane and four cut-throughs.
	_quarter.home(-10, -7, 0, false, false, -0.13)
	_quarter.home(0, -7.5, 1, false, false, 0.09)
	_quarter.home(9.5, -9, 4, true, false, 0.13)
	_quarter.home(-10, 9, 2, true)
	_quarter.home(-0.5, 7.5, 6)
	_quarter.home(9.5, 7, 8)
	_quarter.linden(Vector3(-16.5, 0, -5))
	_quarter.linden(Vector3(10, 0, -4.5))
	_quarter.linden(Vector3(-11, 0, 4.6))
	_quarter.linden(Vector3(3.2, 0, 15.9))
	_block(Vector3(-19.83, 0.47, 0), Vector3(0.34, 0.94, 34), BRICK, true)
	_slat(Vector3(-19.83, 0.95, 0), Vector3(0.46, 0.12, 34), WHITEWASH)
	# The raised east stoop links both alleys above street level.
	_block(Vector3(18, 1.5, 0), Vector3(4, 3, 10), BRICK, true)
	_slat(Vector3(18, 2.92, 0), Vector3(4.09, 0.15, 10.02), WHITEWASH)
	for side in [-1, 1]:
		_steps(Vector3(18, 0, 12 * side), NORTH * side)
		_block(Vector3(16.2, 3.42, 3.32 * side), Vector3(0.4, 0.84, 3.34), BRICK, true)
		_slat(Vector3(16.2, 3.85, 3.32 * side), Vector3(0.48, 0.11, 3.38), WHITEWASH)
	_chest(-8, -2.05)
	_chest(6, 1.98)
	_chest(-13, -13.1)
	_chest(11.5, 13.1)
	starts = [Vector3(18, 3.01, 0), Vector3(-18, 0.01, -8), Vector3(-18, 0.01, 9),
			Vector3(14.5, 0.01, -14.5), Vector3(-16, 0.01, 14.5), Vector3(-5, 0.01, -8),
			Vector3(4.25, 0.01, -10), Vector3(4.5, 0.01, 8), Vector3(-5, 0.01, 9),
			Vector3(14.5, 0.01, 10), Vector3(-17, 0.01, -15.25), Vector3(1, 0.01, 14)]
	pickups = {2: Vector3(9, 0, 0), 3: Vector3(0, 0, -14), 4: Vector3(-8, 0, 14.5),
			5: Vector3(18.25, 3, -3.25), 6: Vector3(-16.5, 0, 0)}
	for at in [Vector3(16, 0, -15), Vector3(-3.8, 0, 13.5),
			Vector3(-10, 0, -15), Vector3(14.5, 0, 4.5)]:
		_station(at)


func _steps(foot: Vector3, heading: Vector3) -> void:
	var run := heading * 7
	var wedge := ConvexPolygonShape3D.new()
	var points := PackedVector3Array()
	for x in [-2, 2]:
		var edge := EAST * float(x)
		points.append(edge)
		points.append(edge + run)
		points.append(edge + run + Vector3.UP * 3)
	wedge.points = points
	_collision(foot, wedge)
	_stairway(foot, run + Vector3.UP * 3)
	for step in 16:
		var h := (step + 1) * 0.1875
		var at := foot + run * ((step + 0.5) / 16)
		_slat(at + Vector3.UP * h/2, Vector3(4, h, 0.438), BRICK)
		_slat(at + Vector3.UP * (h - 0.035), Vector3(4.05, 0.07, 0.45), WHITEWASH)


func _botter(at: Vector3, yaw: float) -> void:
	var boat := Botter.new()
	boat.name = "Botter"
	boat.position = at
	boat.rotation.y = yaw
	add_child(boat)


func _westhaven() -> void:
	_bank(Vector3(-49.5, 0.8, -9), 1.16)
	var water := ShaderMaterial.new()
	water.shader = Water
	water.set_shader_parameter("sea_cut", Vector4(-28, 10, 28, 20))
	var surface := _block(Vector3(0, -0.91, 0), Vector3(600, 0.1, 600), TEAL)
	surface.material_override = water
	surface.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_slat(Vector3(0, -1, -30), Vector3(85, 2, 12), OIL)
	_block(Vector3(0, -0.75, -7), Vector3(80, 1.5, 34), FLOOR, true)
	for j in range(-7, 7):
		_quarter.home(j * 6 + 3, -28.15, 9 + j, false, true)
	for side in [-1, 1]:
		_boundary(Vector3(40 * side, 0, 1), Vector3.BACK * 50)
		_boundary(Vector3(0, 0, 1 + side * 25), EAST * 80)
		_rail(Vector3(40 * side, 0, 1), Vector3.BACK * 50)
		_quarter.linden(Vector3(36 * side, 0, -19))
		_quarter.linden(Vector3(4 * side, 0, -22.5))
	# Three short piers from the straight kade. Wrap the outside pontoon
	# around the moorings so neither long flank becomes a dead end.
	_dock(0, 23, 80, 6)
	_dock(0, 15, 8, 10)
	_rail(Vector3(0, 0, 26), EAST * 80)
	for side in [-1, 1]:
		_dock(34 * side, 15, 12, 10)
	_slips()
	_botter(Vector3(-17.25, -0.86, 15), 0.0)
	_quarter.cutter(16, 15, 46, PI, 15.2)
	_quarter.cutter(-33, 39, 45, 0.0, 16.8, true)
	_quarter.cutter(27, 55, 46, PI, 16.8, true)
	# Shipyard to the northwest. Shortcuts via the gantry or under it.
	_boatshed(-24, -13, Color("22544c"))
	_boatshed(25, -5, Color("713127"))
	_quarter.home(-8, -15.75, 4)
	_quarter.home(8.5, -14.5, 2, true)
	_terrace(-12, 12, -6, 2, 3, LAPIS)
	for side in [-1, 1]:
		_flight(Vector3(19 * side, 0, -2), -EAST * side, 3, LAPIS)
		for x in [5, 11]:
			for z in [-5.2, 1.2]:
				_pier(x * side, z, 3)
		_block(Vector3(5 * side, 3.48, -2 + side * 3.68), Vector3(6, 0.96, 0.56), BRICK, true)
		_slat(Vector3(5 * side, 3.97, -2 + side * 3.68), Vector3(6.11, 0.1, 0.65), WHITEWASH)
		# Pallet stacks divide long lanes and break up the spawn sightlines.
		_cargo(31 * side, -16, side < 0)
		_cargo(33 * side, 8 * side, side > 0)
		_cargo(24 * side, 6, side < 0)
		_cargo(7 * side, 6, side > 0)
		_cargo(15 * side, 23, side < 0)
		_cargo(19 * side, 21.75, side > 0)
		_chest(30 * side, 17)
		_chest(13 * side, -20.5)
		_chest(0.5 * side, -15 * side + 6.5)
	_cargo(-34, 13, true)
	_cargo(24, -18, true)
	_cargo(-22, -1, false)
	_cargo(36, 0, false)
	_chest(28, 4.25)
	_chest(3.2, -13)
	starts = [Vector3(-8, 3.01, 1), Vector3(9, 3.01, -4.5), Vector3(-37, 0.01, 20),
			Vector3(36, 0.01, 16), Vector3(38, 0.01, -21), Vector3(-37, 0.01, -22),
			Vector3(17, 0.01, -18), Vector3(-14.5, 0.01, -14), Vector3(-3.25, 0.01, -15),
			Vector3(-31, 0.01, -3), Vector3(32, 0.01, 3), Vector3(6, 0.01, 22)]
	pickups = {2: Vector3(0, 0, -19), 3: Vector3(-26, 0, -4), 4: Vector3(26, 0, 2),
			5: Vector3(0, 3, -2), 6: Vector3(0, 0, 14)}
	for at in [Vector3(-32, 0, -21), Vector3(31, 0, -13), Vector3(-36, 0, 17),
			Vector3(33, 0, 23), Vector3(1, 0, 6), Vector3(-12, 0, -9)]:
		_station(at)


func _dock(x: float, z: float, width: int, depth: int) -> void:
	_block(Vector3(x, -0.28, z), Vector3(width, 0.56, depth), OIL, true)
	for j in depth * 3:
		var centre := Vector3(x, -0.03, z - depth * 0.5 + (j + 0.5)/3)
		_slat(centre, Vector3(width, 0.08, 0.325), OAK.lightened(0.17 + 0.03 * (j % 4)))
	for j in range(0, width + 1, 4):
		_slat(Vector3(x - width * 0.5 + j, -0.29, z), Vector3(0.19, 0.62, depth), OIL)


func _rail(at: Vector3, along: Vector3) -> void:
	var count := ceili(along.length() / 4.0)
	for j in count + 1:
		var base := at + along * (float(j) / count - 0.5)
		_ring(base, 0.32, 2.26, OIL)
		_ring(base + Vector3.UP, 0.35, 0.23, WHITEWASH)
	for h in [0.49, 0.92]:
		_slat(at + Vector3.UP * h, along + Vector3.ONE * 0.071, GLAZE)


func _cargo(x: float, z: float, tall: bool) -> void:
	var h := 2.44 if tall else 1.22
	_block(Vector3(x, h/2, z), Vector3(3.2, h, 2.5), OIL, true)
	for j in (8 if tall else 4):
		_slat(Vector3(x, 0.16 + j * 0.305, z), Vector3(3.24, 0.288, 2.54), OAK.lightened(0.07 * (j % 3)))
	for s in [-1, 1]:
		_slat(Vector3(x + s * 1.13, h/2, z), Vector3(0.19, h + 0.07, 2.59), TAR)
		_slat(Vector3(x, h/2, z + s * 0.89), Vector3(3.3, h + 0.085, 0.13), GOLD)


func _boatshed(x: float, z: float, color: Color) -> void:
	var base := Vector3(x, 0, z)
	_block(base + Vector3.UP * 2.36, Vector3(10, 4.72, 8), color)
	_quarter.gabled_hull(Transform3D(Basis.IDENTITY, base), 5, 4.8, 2.6)
	for j in range(-17, 18):
		_slat(base + Vector3(j * 0.28, 2.4, 0), Vector3(0.25, 4.8, 8.07), color.lightened(0.023 * (j % 2)))
	for j in 11:
		_slat(base + Vector3(0, 4.79 + j * 0.24, 0), Vector3(10 - j * 0.9, 0.25, 8.09), color)
	for s in [-1, 1]:
		var tilt: float = -s * atan(0.52)
		var ridge := base + Vector3(s * 2.5, 6, 0)
		_slat(ridge, Vector3(5.96, 0.24, 8.79), TAR, tilt)
		for end in [-1, 1]:
			_slat(ridge + Vector3(0, 0, 4.39 * end), Vector3(6, 0.37, 0.16), WHITEWASH, tilt)
		_slat(base + Vector3(s * 4.88, 2.38, 0), Vector3(0.27, 4.76, 8.23), WHITEWASH)
		_slat(base + Vector3(s * 5, 3.3, 0), Vector3(0.13, 1.62, 6.61), WHITEWASH)
		for j in 8:
			_slat(base + Vector3(s * 5, 3.3, j * 0.8 - 2.8), Vector3(0.18, 1.35, 0.72), LAPIS)
		_slat(base + Vector3(s * 1.61, 2.07, 4.09), Vector3(3.14, 4.14, 0.12), OAK)
		_slat(base + Vector3(s * 1.61, 2.07, 4.16), Vector3(4.83, 0.21, 0.12), OIL, s * 0.91)
		for y in [0.19, 3.92]:
			_slat(base + Vector3(s * 1.61, y, 4.16), Vector3(3.15, 0.24, 0.14), OIL)
	_slat(base + Vector3(0, 4.3, 4.09), Vector3(8.3, 0.14, 0.25), WHITEWASH)


func _slips() -> void:
	# Two open basins share one swim volume below the rocket pier.
	var pool := preload("res://levels/swim_volume.gd").new()
	add_child(pool.setup(Vector3(-28, -6.2, 10), Vector3(28, -0.86, 20)))
	_block(Vector3(0, -5.95, 15), Vector3(56, 0.5, 10), SAND, true)
	for z in [9.78, 20.22]:
		_block(Vector3(0, -3.1, z), Vector3(56, 5.2, 0.44), LAPIS, true)
		for y in [-1.52, -3.85]:
			_slat(Vector3(0, y, z), Vector3(56, 0.2, 0.47), JADE)
	# A low opening on either side invites a dive. The shield is invisible
	# from the rocket pad above, with enough clearance to swim either way.
	_block(Vector3(0, -1.02, 15), Vector3(8, 1, 10), OIL, true)
	for z in [11.4, 18.6]:
		_block(Vector3(0, -3.58, z), Vector3(8, 4.24, 2.8), FLOOR, true)
	for x in [-4, -2, 0, 2, 4]:
		for z in [12.94, 17.06]:
			_slat(Vector3(x, -3.59, z), Vector3(0.27, 4.22, 0.25), OAK)
		_slat(Vector3(x, -1.62, 15), Vector3(0.28, 0.22, 4.4), OAK)
		_slat(Vector3(x, -1.76, 15), Vector3(0.16, 0.07, 2.9), SUN)
		if x % 4 == 0 and DisplayServer.get_name() != "headless":
			var lantern := OmniLight3D.new()
			lantern.position = Vector3(x, -2.02, 15)
			lantern.light_color = Color("ffce81") if x == 0 else Color("70f2ff")
			lantern.omni_range = 5.3
			lantern.light_energy = 2.6
			add_child(lantern)
	for side in [-1, 1]:
		_block(Vector3(28.21 * side, -3.08, 15), Vector3(0.42, 5.24, 10), OIL, true)
		# Short runs of rail leave a wide entry at each end. The two
		# yellow-tipped slipways return to different sides of each basin.
		for z in [10, 20]:
			var rail := Vector3(16 * side, 0, z)
			_rail(rail, EAST*12)
			var stop := CollisionShape3D.new()
			stop.position = rail + Vector3.UP*0.49
			var shape := BoxShape3D.new()
			shape.size = Vector3(12.12, 0.98, 0.12)
			stop.shape = shape
			_edge.add_child(stop)
		_slipway(25.8 * side, 10, 1)
		_slipway(6.1 * side, 20, -1)
	bonuses = {SHIELD_ID: Vector3(0, -5.68, 15), POWER_ID: Vector3(-6, 0, 23)}


func _slipway(x: float, z: float, direction: int) -> void:
	var base := Vector3(x, 0, z)
	var points := PackedVector3Array()
	for edge in [-1.55, 1.55]:
		for far in [0, 1]:
			var end := Vector3(edge, -2.95 * far, 4.15 * direction * far)
			points.append(end)
			points.append(Vector3(end.x, -5.7, end.z))
	var wedge := ConvexPolygonShape3D.new()
	wedge.points = points
	_collision(base, wedge)
	for j in 18:
		var middle := (j + 0.5) / 18.0
		var h := 5.7 - 2.95 * middle
		var at := base + Vector3(0, h/2 - 5.7, 4.15 * direction * middle)
		_slat(at, Vector3(3.1, h, 0.235), OAK)
		for side in [-1, 1]:
			_slat(at + Vector3(1.38 * side, h/2, 0), Vector3(0.26, 0.07, 0.235), SUN)
	for side in [-1, 1]:
		var post := base + Vector3(1.68 * side, 0, -0.15 * direction)
		_ring(post, 0.31, 1.1, OIL)
		_ring(post + Vector3.UP*0.5, 0.33, 0.19, SUN)
