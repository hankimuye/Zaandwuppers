extends "res://levels/kiln_masonry.gd"
## Two compact castle courts. Set variant before entering the tree.
## Positions describe feet. The match owns every pickup, timer and player.
const Palms := preload("res://levels/bazaar_palms.gd")
const Vat := preload("res://levels/refill.gd")
const SEA := Color("0d8592")
const EMBER := Color("c74829")
const SUN := Color("ffb034")
# Reserved pickup keys shared by maps, the server and views.
const SHIELD_ID := 200
const POWER_ID := 201

var variant := 0
var starts: Array[Vector3] = []
var pickups: Dictionary = {}
var auto_recharge := false
var vats: Array = []
var drops: Array[Vector3] = []
var bonuses: Dictionary = {}


func _ready() -> void:
	level_id = &"tideworks" if variant == 0 else &"breakwater"
	revision = 5
	_light()
	_paving()
	_materials[FLOOR].set_shader_parameter("court_half_extent", Vector2(25, 22))
	_court()
	_ramparts()
	if DisplayServer.get_name() != "headless":
		_island_view()
	if variant == 0:
		_wheel_house()
	else:
		_breakwater()
	_places()
	_batch(BoxMesh.new(), _trim)
	_batch(_drum(0.5), _bands)
	_batch(_drum(0.42), _buckets)
	if variant == 0:
		_wheel()


func _light() -> void:
	var sky := ProceduralSkyMaterial.new()
	sky.sky_top_color = Color("0069bb")
	sky.sky_horizon_color = Color("caedfa")
	sky.sky_curve = 0.26
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("accbfc")
	env.ambient_light_energy = 0.69
	var world := WorldEnvironment.new()
	world.environment = env
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32 if variant == 0 else 51, 0)
	sun.light_color = Color("ffefd4")
	sun.light_energy = 0.55
	sun.shadow_enabled = true
	sun.shadow_bias = 0.035
	sun.shadow_normal_bias = 0.7
	sun.directional_shadow_max_distance = 50
	add_child(sun)


func spawn_yaw(at: Vector3) -> float:
	# Face down the open side lane when starting behind a corner screen.
	if absf(at.x) == 24:
		return 0.0 if at.z > 0 else PI
	return atan2(at.x, at.z)


func _places() -> void:
	starts = [Vector3(0, 0.01, 19), Vector3(0, 0.01, -19)]
	for s in [1, -1]:
		starts.append(Vector3(22 * s, 0.01, 0))
		for t in [1, -1]:
			starts.append(Vector3(24 * s, 0.01, 19 * t))
			starts.append(Vector3(8 * s, 0.01, 5 * t))
	pickups = {2: Vector3(0, 0, 11), 3: Vector3(0, 0, -11), 5: Vector3(0, 3 * variant, 0)}
	# Fight over the side galleries or break away from the bridge to rearm.
	pickups[4] = Vector3(-13, 3, 3) if variant == 0 else Vector3(-11, 0, 11)
	pickups[6] = Vector3(13, 3, -3) if variant == 0 else Vector3(11, 0, -11)
	pickups[7] = Vector3(8.25, 0, -12.25) if variant == 0 else Vector3(-10, 3, 0)
	# Both crossovers meet beneath the central bridge or wheel.
	bonuses = {SHIELD_ID if variant == 0 else POWER_ID: Vector3(0, -4, 0)}
	_weapon_marks()
	for at in [Vector3(3, 0, 12), Vector3(-3, 0, -12), Vector3(23, 0, -4), Vector3(-23, 0, 4)]:
		_station(at)


func _weapon_marks() -> void:
	for at: Vector3 in pickups.values():
		# Inlaid compass roses remain visible when the weapon is gone.
		for i in 4:
			_ring(at + Vector3.UP * (0.002 + 0.002*i), 2.85 - [0, 0.11, 0.34, 0.4][i],
					0.004, [CHAR, GLAZE, SUN, LAPIS][i])
		for i in 8:
			var a := i * TAU / 8
			_slat(at + Vector3(sin(a) * 0.6, 0.012, cos(a) * 0.6),
					Vector3(0.35, 0.007, 0.35), GLAZE if i % 2 else BRASS, 0, 0, a + PI/4)


func _station(at: Vector3) -> void:
	if auto_recharge:
		drops.append(at)
	else:
		var vat := Vat.new()
		vat.position = at
		add_child(vat)
		vats.append(vat)


func _court() -> void:
	_court_passage()
	var beds := Palms.new()
	for s in [-1, 1]:
		var enamel := SEA if s < 0 else EMBER
		_wall(0, s * 22.5, 52, 1, 6, enamel)
		_wall(s * 25.5, 0, 1, 44, 6, LAPIS)
		for j in range(-7, 8):
			_slat(Vector3(3*j, 6.46, 22.5*s), Vector3(1.47, 0.92, 0.98), SALT)
			_slat(Vector3(25.5*s, 6.46, 3*j), Vector3(0.98, 0.92, 1.47), SALT)
		_stall(s, 7*s, enamel, s*25)
		_stall(s, -9*s, LAPIS, s*25)
		_tower_top(Vector3(-10*s, 0, 27*s), 3.9, 10.1, enamel)
		for t in [-1, 1]:
			_tower_top(Vector3(28*t, 0, 26*s), 4.7, 13.0, enamel)
			# Short, staggered screens protect the spawn alcoves without trapping a player.
			_wall(6*t, 15*s, 5, 2, 3.0, enamel)
			_wall(18.5*t, 18.5*s, 1.4, 5, 3.3, enamel)
			_wall(21*t, 16.7*s, 4.1, 1.4, 3.3, enamel)
			beds.build(self, Vector3(6*t, 0, 8.6*s), 0.59*t*s)
			_chest(3.2*t, 5.3*s)
			_slat(Vector3(2.1*t, 0.003, 11*s), Vector3(0.16, 0.008, 22), enamel)
			_slat(Vector3(2.31*t, 0.003, 11*s), Vector3(0.08, 0.008, 22), GLAZE)
		_banner(Vector3(0, 5.3, 21.88*s), 2.4, enamel, -s)


# Above ground, give players a rim to run against and a pair of tall
# coloured posts at the shallow end. The stairs themselves remain open.
func _well(top: Vector3, down: Vector3, paint: Color) -> void:
	var across := down.cross(Vector3.UP)
	for side: int in [-1, 1]:
		var mouth := top + across * (1.66 * side)
		var edge := mouth + down*3
		var size := across.abs()*0.32 + down.abs()*6
		_block(edge + Vector3.UP*0.52, size + Vector3.UP*1.04, BRICK, true)
		_slat(edge + Vector3.UP, size + Vector3(0.06, 0.12, 0.06), GLAZE)
		_slat(edge + Vector3.UP*0.81, size + Vector3(0.03, 0.23, 0.03), paint)
		_block(mouth + Vector3.UP*1.03, Vector3(0.46, 2.06, 0.46), paint, true)
		for y in [0.19, 1.52, 1.95]:
			_slat(mouth + Vector3.UP*y, Vector3(0.52, 0.13, 0.52), BRASS)
		_ring(mouth + Vector3.UP*2.19, 0.33, 0.28, GLAZE)
		_ring(mouth + Vector3.UP*2.37, 0.57, 0.09, OIL)
	var back := top + down*6.16
	var width := down.abs()*0.32 + across.abs()*3.64
	_block(back + Vector3.UP*0.52, width + Vector3.UP*1.04, BRICK, true)
	_slat(back + Vector3.UP, width + Vector3(0.06, 0.12, 0.06), GLAZE)
	_slat(back + Vector3.UP*0.81, width + Vector3(0.03, 0.23, 0.03), paint)


func _court_passage() -> void:
	var path := [
			Vector2(15.5, -18.75), Vector2(7.5, -18.75), Vector2(4, -18.75), Vector2(4, 0),
			Vector2(-4, 0), Vector2(-4, 18.75), Vector2(-7.5, 18.75), Vector2(-15.5, 18.75)]
	if variant == 1:
		path = [
				Vector2(-20, -12.5), Vector2(-20, -4.5), Vector2(-20, -3), Vector2(0, -3),
				Vector2(0, 3), Vector2(20, 3), Vector2(20, 4.5), Vector2(20, 12.5)]
	var gallery := preload("res://levels/underpass.gd").new(path, SEA, EMBER, 3)
	gallery.slab(self, Vector3(0, -0.25, 0), Vector3(50, 0.5, 44), FLOOR)
	if variant == 0:
		gallery.build(self, Rect2(-7, -7, 14, 14))
		for s: int in [-1, 1]:
			_well(Vector3(15.5*s, 0, -18.75*s), -EAST*s, SEA if s > 0 else EMBER)
			_mill_gear(s)
	else:
		gallery.build(self, Rect2(-8, -6, 16, 12))
		for s: int in [-1, 1]:
			_well(Vector3(s*20, 0, s*12.5), NORTH*s, SEA if s < 0 else EMBER)
			_sluice_screen(s)


# Tideworks. Two banks of gearing mask a runner changing sides under the axle.
func _mill_gear(s: int) -> void:
	var hub := Vector3(0, -2.37, 3*s)
	_block(hub, Vector3(3.43, 3.26, 1.1), OIL, true)
	for face: int in [-1, 1]:
		var drum := hub + Vector3.BACK*0.62*face
		for i in 16:
			var a := i*TAU/16
			var out := Vector3.UP.rotated(Vector3.BACK, a)
			_slat(drum + out*1.14, Vector3(0.51, 0.26, 0.22), BRASS, a)
			_slat(drum + out*1.36, Vector3(0.32, 0.24, 0.16), COPPER, a)
			if i%2 == 0:
				_slat(drum + out*0.61, Vector3(0.19, 1.02, 0.15), SALT, a)
		_slat(drum, Vector3(0.56, 0.56, 0.45), IRON, PI/4)
		_slat(drum, Vector3(0.3, 0.3, 0.52), SUN)
		_slat(hub + EAST*1.66*face, Vector3(0.24, 3.44, 1.2), LAPIS)


# Breakwater. The offset screens leave a fast crossover in the middle
# and a narrow outside lane behind each set of boards.
func _sluice_screen(s: int) -> void:
	var centre := Vector3(s*4, -2.41, -s*1.55)
	_block(centre, Vector3(0.73, 3.18, 4.9), OIL, true)
	for j in 9:
		var step := centre + Vector3.UP*(j-4)*0.35
		_slat(step, Vector3(0.81, 0.32, 4.86), OAK.lightened(0.04*(j%3)))
	for t: int in [-1, 1]:
		var post := centre + Vector3.BACK*2.26*t
		_slat(post + Vector3.UP*0.15, Vector3(0.92, 3.47, 0.4), SEA if s > 0 else EMBER)
		for y in [-1.23, 0, 1.28]:
			_slat(post + Vector3.UP*y, Vector3(1, 0.17, 0.46), BRASS)
		_slat(centre + EAST*t*0.44, Vector3(0.11, 0.21, 4.98), SALT, 0, t*0.59)


# Extend just the movement boundary above the six-metre walls for blast jumps.
func _ramparts() -> void:
	var rim := StaticBody3D.new()
	rim.collision_layer = 32
	rim.collision_mask = 0
	add_child(rim)
	for outward: Vector3 in [Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]:
		var box := BoxShape3D.new()
		box.size = Vector3(1, 26, 46) if outward.x else Vector3(52, 26, 1)
		var shape := CollisionShape3D.new()
		shape.shape = box
		shape.position = outward * (25.5 if outward.x else 22.5) + Vector3.UP * 19
		rim.add_child(shape)


# The castle looks across to Urk's raised western shore. Background only.
func _island_view() -> void:
	var bank := preload("res://deathmatch/urk_quarter.gd").new()
	bank.position = Vector3(-42, 5.5, -8 if variant == 0 else 8)
	bank.rotation.y = PI/2
	add_child(bank)
	bank.add_child(preload("res://deathmatch/urk_lighthouse.gd").new())
	for i in 4:
		bank.home(-14 - i*6.2, -0.5*(i%2), 5-i, false, true)
		bank.home(12 + i*6.2, 0.5*(i%2), 9+i, false, true)
	bank.finish()
	_slat(bank.position - Vector3.UP * 3, Vector3(18, 6, 74), Color("8ba551"))


# Round-topped water towers behind the perimeter mark the two ends of the court.
func _tower_top(at: Vector3, r: float, h: float, enamel: Color) -> void:
	_ring(at + Vector3.UP * h/2, 2*r, h, SALT)
	for band in [[-2.7, 2.02, 0.36, COPPER], [-1.4, 2.04, 0.56, LAPIS],
			[-0.6, 2.13, 0.27, BRASS], [-0.26, 2.24, 0.49, GLAZE]]:
		_ring(at + Vector3.UP * (h + band[0]), r * band[1], band[2], band[3])
	for i in 12:
		var a := TAU*i/12
		var forward := Vector3.BACK.rotated(Vector3.UP, a)
		_slat(at + r * forward + Vector3.UP * (h-4.1), Vector3(0.48, 1.74, 0.12), CHAR, 0, 0, a)
		_slat(at + 0.9*r * forward + Vector3.UP * (h+0.38), Vector3(1, 0.76, 0.8), COPPER, 0, 0, a)
	var dome := SphereMesh.new()
	dome.radius = r * 0.79
	dome.height = r
	dome.is_hemisphere = true
	dome.material = _material(enamel)
	var roof := MeshInstance3D.new()
	roof.mesh = dome
	roof.position = at + Vector3.UP*h
	add_child(roof)
	_ring(at + Vector3.UP * (h+r), 0.25, 2.6, SUN)
	_ring(at + Vector3.UP * (h+r+0.64), 0.65, 0.76, SUN)


# Two galleries climb in opposite directions. The open lower lanes meet at the wheel.
func _wheel_house() -> void:
	for s in [-1, 1]:
		var trim := SEA if s > 0 else EMBER
		_flight(Vector3(14*s, 0, -14*s), Vector3.BACK*s, 3, trim)
		_terrace(14*s-4, 14*s+4, -7, 7, 3, trim)
		for t in [-1, 1]:
			_pier(11*s, 6*t, 3)
			_pier(17*s, 6*t, 3)
		_wall(15*s, 3*s, 2, 5, 2.45, trim, 3)
		_wall(12*s, 11*s, 4, 2, 3.25, trim)
		_wall(s * 5.8, 0, 2, 4, 10.6, trim)
		_ring(Vector3(5.8*s, 10.75, 0), 2.11, 0.34, BRASS)
		_ring(Vector3(5.8*s, 11.18, 0), 1.26, 0.72, LAPIS)
		for face in [-1, 1]:
			_banner(Vector3(5.8*s, 9.5, 2.12*face), 1.51, trim, face)
	_block(Vector3(0, 7.4, -1.37), Vector3(11.6, 0.57, 0.54), OIL, true)


# Raised paddles are beyond the jumping envelope. Only the axle and piers carry collision.
func _wheel() -> void:
	var wheel := Node3D.new()
	wheel.position = Vector3(0, 7.4, 0)
	add_child(wheel)
	for i in 24:
		var a := TAU*i/24
		var radial := Vector3.UP.rotated(Vector3.BACK, a)
		for face in [-1, 1]:
			var edge: Vector3 = Vector3.BACK * face * 0.73
			_slat(edge + radial * 3.7, Vector3(1.05, 0.51, 0.29), OIL, a)
			_slat(edge + radial * 3.7 + Vector3.BACK * face * 0.16,
					Vector3(1, 0.23, 0.061), SUN if i % 3 == 0 else BRASS, a)
			if i % 2 == 0:
				_slat(edge + radial * 1.99, Vector3(0.23, 3.7, 0.22), OAK, a)
				_slat(edge + radial * 1.06, Vector3(0.62, 0.4, 0.32), LAPIS, a)
		_slat(radial * 3.92, Vector3(0.19, 0.85, 1.88), SEA, a-0.24)
	for row in [[1.87, 1.99, OAK], [1.6, 2.18, SUN], [1.36, 2.31, LAPIS], [0.61, 2.43, BRASS]]:
		var size := Vector3(row[0], row[1], row[0])
		_bands.append([Transform3D(Basis(Vector3.RIGHT, PI/2).scaled_local(size), Vector3.ZERO), row[2]])
	# Keep both batches local to the same spindle. Rotation has no gameplay state.
	var first := get_child_count()
	_batch(BoxMesh.new(), _trim)
	_batch(_drum(0.5), _bands)
	for part in get_children().slice(first):
		part.reparent(wheel, false)
	if DisplayServer.get_name() != "headless":
		wheel.create_tween().set_loops().tween_property(wheel, "rotation:z", TAU, 38.0).from(0.0)


# Four approaches to the rotary gun. The vaulted middle stays open underneath.
func _breakwater() -> void:
	_terrace(-18, 18, -3, 3, 3, LAPIS)
	for s in [-1, 1]:
		_wall(6*s, 0, 2, 5, 2.32, SEA)
		_wall(10*s, 0, 1.5, 4.9, 2.32, LAPIS)
		_chest(14*s, 13*s)
		for t in [-1, 1]:
			var trim := SEA if t < 0 else EMBER
			_flight(Vector3(14*s, 0, 10*t), NORTH*t, 3, trim)
			_pier(17*s, 2*t, 3)
			_wall(6*s, 2*t, 1.75, 1.4, 7, trim, 3)
			_block(Vector3(9.4*s, 3.47, 2.75*t), Vector3(4.9, 0.94, 0.44), BRICK, true)
			_slat(Vector3(9.4*s, 3.97, 2.75*t), Vector3(5, 0.12, 0.49), GLAZE)
			_banner(Vector3(6*s, 9, 2.8*t), 1.33, trim, t)
		_block(Vector3(0, 9.92, 2*s), Vector3(14.1, 0.61, 1.71), LAPIS, true)
		_slat(Vector3(0, 10.27, 2*s), Vector3(14.5, 0.18, 1.91), GLAZE)
		_arch(Vector3(0, 4.8, 2*s), 5.13, 1.04)
		_pennants(Vector3(-6, 10.36, 2.7*s), Vector3(6, 10.36, 2.7*s))
