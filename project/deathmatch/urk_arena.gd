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
	revision = 4 if variant == 2 else 6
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


# The end houses meet at right angles. Back both rows with stone and
# finish the narrow opening at the movement limit with a timber gate.
func _close_alley_ends(east: float, half_depth: float, last_house: float) -> void:
	var gap := half_depth - last_house
	_slat(Vector3(east + 4.5, -1.03, 0), Vector3(9, 2, 2*half_depth), TAR)
	for side: int in [-1, 1]:
		_slat(Vector3(0, -1.03, (half_depth+4.5)*side), Vector3(2*east+18, 2, 9), TAR)
		var centre := Vector3(east, 0, (last_house+gap/2)*side)
		var count := ceili(gap / 0.16)
		for j in count:
			var offset := gap*((j+0.5)/count-0.5)
			var wood := OAK.lightened(0.04*(j%3))
			_slat(centre + Vector3(0, 0.94, offset), Vector3(0.13, 1.94, gap/count-0.006), wood)
		for sign_z: int in [-1, 1]:
			var post := centre + Vector3(-0.02, 1, sign_z*gap/2)
			_slat(post, Vector3(0.24, 2, 0.19), TAR)
			_slat(post + Vector3.UP, Vector3(0.27, 0.12, 0.23), WHITEWASH)
		for y in [0.26, 1.63]:
			_slat(centre + Vector3(-0.1, y, 0), Vector3(0.1, 0.15, gap), TAR)
		_slat(centre + Vector3(-0.1, 0.95, 0), Vector3(0.095, 0.12, Vector2(gap, 1.28).length()),
				TAR, 0, side*atan2(1.28, gap))


func _ginkies() -> void:
	_bank(Vector3(-29.5, 0.65, 0), PI/2)
	_materials[FLOOR].set_shader_parameter("tint", Color("ba8162"))
	# A crooked, narrow cellar under the high street. Its double bend lets
	# players lose a pursuer without a clear shot between the two stairs.
	var passage := preload("res://levels/underpass.gd").new([
			Vector2(-10, -9), Vector2(-10, -1), Vector2(-10, 2.7), Vector2(0, 2.7),
			Vector2(0, -2.7), Vector2(9.5, -2.7), Vector2(9.5, 1), Vector2(9.5, 9)],
			Color("217867"), Color("bc462b"), 3.2)
	passage.slab(self, Vector3(0, -0.25, 0), Vector3(40, 0.5, 34), FLOOR)
	passage.build(self)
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
	_close_alley_ends(20, 17, 15)
	# Offset the houses, leaving a continuous back lane and four cut-throughs.
	_quarter.home(-10, -7, 0, false, false, 0.0, true)
	_quarter.home(0, -7.5, 1, false, false, 0.09)
	_quarter.home(9.5, -9, 4, true, false, 0.13)
	_quarter.home(-10, 9, 2, true)
	_quarter.home(-0.5, 7.5, 6)
	_quarter.home(9.5, 7, 8, false, false, PI, true)
	for side: int in [-1, 1]:
		var x := -10.0 if side < 0 else 9.5
		var perch := Vector3(x, 1.4, 3.38 * side)
		_lifebuoy(perch, 0.82)
		_yard_lamp(Vector3(x, 2.45, 7*side), Color("ffd699"))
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
			5: Vector3(18.25, 3, -3.25), 6: Vector3(-16.5, 0, 0),
			7: Vector3(-5, 0, 0)}
	bonuses = {SHIELD_ID: Vector3(0, -4, 0)}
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
		_tread(at, heading, EAST * 4 + run.abs() / 16, h, BRICK, WHITEWASH)


func _botter(at: Vector3, yaw: float) -> void:
	const SwimVolume := preload("res://levels/swim_volume.gd")
	var boat := Botter.new()
	boat.name = "Botter"
	boat.position = at
	boat.rotation.y = yaw
	add_child(boat)
	var vessels := get_children().filter(func(node): return node is Botter)
	for child in get_children():
		if child is SwimVolume and child.surface:
			Botter.fit_water(child.surface, vessels)


func _westhaven() -> void:
	_bank(Vector3(-49.5, 0.8, -9), 1.16)
	var water := ShaderMaterial.new()
	water.shader = Water
	# Keep the distant decorative sea out of both stairwells as well as the basin.
	water.set_shader_parameter("sea_cut", Vector4(-28, -24, 28, 20))
	var surface := _block(Vector3(0, -0.91, 0), Vector3(600, 0.1, 600), TEAL)
	surface.material_override = water
	surface.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_slat(Vector3(0, -1, -30), Vector3(85, 2, 12), OIL)
	# Open both shipyard doors onto the old rope store beneath the gantry.
	var passage := preload("res://levels/underpass.gd").new([
			Vector2(-24, -15), Vector2(-24, -7), Vector2(-24, -4), Vector2(-7, -4),
			Vector2(-7, -14), Vector2(25, -14), Vector2(25, -11), Vector2(25, -3)],
			Color("177b62"), Color("b63b2e"))
	passage.slab(self, Vector3(0, -0.25, -7), Vector3(80, 0.5, 34), FLOOR)
	passage.build(self, Rect2(-11, -17, 22, 16))
	_rope_store()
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
	_boatshed(-24, -13, Color("22544c"), -1)
	_boatshed(25, -5, Color("713127"), 1)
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
	pickups = {2: Vector3(0, 0, -19), 3: Vector3(0, -4, -4), 4: Vector3(26, 0, 2),
			5: Vector3(0, 3, -2), 6: Vector3(0, 0, 14),
			7: Vector3(-28, 0, 23)}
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


func _boatshed(x: float, z: float, color: Color, entrance := 0) -> void:
	var base := Vector3(x, 0, z)
	var sill := 4.0 if entrance else 0.0
	_block(base + Vector3.UP * (2.36+sill/2), Vector3(10, 4.72-sill, 8), color)
	_quarter.gabled_hull(Transform3D(Basis.IDENTITY, base + Vector3.UP*sill), 5, 4.8-sill, 2.6)
	if entrance:
		_open_shed(base, color, entrance)
	for j in range(-17, 18):
		if entrance and absi(j) < 8:
			continue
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
		# Slide the two doors apart on their track at the open sheds.
		var leaf: float = s * (3.49 if entrance else 1.61)
		var face := entrance if entrance else 1
		var width := 2.75 if entrance else 3.14
		_slat(base + Vector3(leaf, 2.07, 4.09*face), Vector3(width, 4.14, 0.12), OAK)
		_slat(base + Vector3(leaf, 2.07, 4.16*face), Vector3(4.61 if entrance else 4.83, 0.21, 0.12),
				OIL, s * (0.97 if entrance else 0.91))
		for y in [0.19, 3.92]:
			_slat(base + Vector3(leaf, y, 4.16*face), Vector3(width, 0.24, 0.14), OIL)
	_slat(base + Vector3(0, 4.3, 4.09*(entrance if entrance else 1)),
			Vector3(10 if entrance else 8.3, 0.14, 0.25), WHITEWASH)


func _open_shed(base: Vector3, color: Color, face: int) -> void:
	_block(base + Vector3(0, 2, -3.87*face), Vector3(10, 4, 0.26), color, true)
	for side: int in [-1, 1]:
		_block(base + Vector3(4.79*side, 2, 0), Vector3(0.39, 4, 7.68), color, true)
		_block(base + Vector3(3.55*side, 2, 3.87*face), Vector3(2.9, 4, 0.26), color, true)
		_slat(base + Vector3(2.08*side, 2, 4.12*face), Vector3(0.19, 4, 0.46), WHITEWASH)
		for j in 8:
			var plank := base + Vector3((2.17 + 0.32*j)*side, 0, 0)
			_slat(plank, Vector3(0.306, 0.06, 7.68), OAK.lightened((j%3)*0.036))
		# Coils inside each shed echo the stock in the store below.
		_reel(base + Vector3(3.49*side, 0, -1.84*face), color)
	for j in [-3, 0, 3]:
		_slat(base + Vector3(0, 3.83, j), Vector3(9.4, 0.4, 0.33), OAK)
	_lifebuoy(base + Vector3(0, 5.39, 4.21*face), 0.77)
	_lifebuoy(base + Vector3(0, 1.94, -3.59*face), 1.08)
	_yard_lamp(base + Vector3.UP*3.23, Color("ffce93"))


func _lifebuoy(at: Vector3, radius: float) -> void:
	for i in 24:
		var a := i*TAU/24
		var p := at + Vector3.UP.rotated(Vector3.BACK, a)*radius
		_slat(p, Vector3(0.29, 0.34, 0.32)*radius, WHITEWASH if i%6 < 2 else EMBER, a)


func _yard_lamp(at: Vector3, tint: Color) -> void:
	_ring(at + Vector3.UP*0.25, 0.16, 0.44, OIL)
	_ring(at + Vector3.UP*0.11, 0.49, 0.16, IRON)
	_ring(at, 0.34, 0.22, tint)
	_ring(at + Vector3.DOWN*0.12, 0.46, 0.05, BRASS)
	if DisplayServer.get_name() != "headless":
		var lamp := OmniLight3D.new()
		lamp.position = at + Vector3.DOWN*0.2
		lamp.light_color = tint
		lamp.light_energy = 3.4
		lamp.omni_range = 6.3
		add_child(lamp)


# Heavy spools give low cover while the painted supports stop a standing shot.
func _reel(base: Vector3, color: Color) -> void:
	var shape := CylinderShape3D.new()
	shape.radius = 0.98
	shape.height = 1.27
	_collision(base + Vector3.UP*0.635, shape)
	for y in [0.09, 1.18]:
		_ring(base + Vector3.UP*y, 1.97, 0.18, color)
		_ring(base + Vector3.UP*(y + 0.03), 1.99, 0.048, BRASS)
	for i in 9:
		_ring(base + Vector3.UP*(0.232 + 0.11*i), 1.61 - 0.045*(i%2), 0.112,
				SALT.darkened(0.14*(i%2)))
	_ring(base + Vector3.UP*1.29, 0.38, 0.06, IRON)


func _rope_store() -> void:
	var centre := Vector3(0, -4, -9)
	_block(centre + Vector3.UP*1.75, Vector3(3, 3.5, 1.8), LAPIS, true)
	for s: int in [-1, 1]:
		# Ship's wheel on both faces of the central pier.
		var hub := centre + Vector3(0, 1.78, s*1.03)
		for i in 32:
			var angle := TAU*i/32
			var spoke := Vector3.UP.rotated(Vector3.BACK, angle)
			_slat(hub + spoke, Vector3(0.22, 0.18, 0.17), BRASS, angle)
			if i%4 == 0:
				_slat(hub + spoke*0.63, Vector3(0.095, 1.26, 0.13), SALT, angle)
				_slat(hub + spoke*1.26, Vector3(0.14, 0.29, 0.15), SUN, angle)
		_slat(hub, Vector3(0.51, 0.51, 0.23), BRASS, PI/4)
		_slat(hub, Vector3(0.28, 0.28, 0.29), SUN, PI/4)
		# Offset the cover so neither end can watch all four crossings.
		var tint := Color("177b62") if s < 0 else Color("b63b2e")
		_reel(centre + Vector3(9.5*s, 0, 2.76*s), tint)
		_reel(centre + Vector3(9.05*s, 0, 5.19*s), tint)
		var post := centre + Vector3(4*s, 0, 0)
		_block(post + Vector3.UP*1.75, Vector3(1.34, 3.5, 1.34), OAK, true)
		_slat(post + Vector3.UP*3.3, Vector3(0.83, 0.39, 16), OAK)
		for y in [0.2, 0.51, 2.47, 2.78]:
			_slat(post + Vector3.UP*y, Vector3(1.45, 0.13, 1.45), BRASS)
		for side: int in [-1, 1]:
			var cap := post + Vector3(0, 1.75, side*7.9)
			_slat(cap, Vector3(0.76, 3.5, 0.24), tint)
			for edge: int in [-1, 1]:
				var foot := post if edge < 0 else cap - Vector3.UP*1.75
				var offset := 1.12*side*(-edge)
				_slat(foot + Vector3(0, 2.66, offset), Vector3(0.57, 0.36, 2.22),
						OAK, 0, edge*side*0.6)
			_yard_lamp(post + Vector3(0, 2.76, side*4.3), Color("ffdd92"))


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
