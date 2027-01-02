extends "res://deathmatch/urk_arena.gd"
## A compressed harbour below the village. From the lookout, a player can
## cross the drawbridge, drop to the towpath or dive beneath the quay.
const Pool := preload("res://levels/swim_volume.gd")
const LINE := -0.72
const BLUE := Color("255181")
const SIGNAL := Color("e6422c")


func _ready() -> void:
	level_id = &"havenkom"
	revision = 3
	_light()
	_paving()
	_materials[FLOOR].set_shader_parameter("court_half_extent", Vector2(38, 29))
	add_child(_quarter)
	_edge.collision_layer = 32
	add_child(_edge)
	_harbour()
	_vaults()
	_lookout()
	_drawbridge()
	_village()
	_places()
	_quarter.finish()
	_batch(BoxMesh.new(), _trim)
	_batch(_drum(0.5), _bands)


func spawn_yaw(at: Vector3) -> float:
	if at == starts[0]:
		return 0.79
	if absf(at.x) > 30 or absf(at.z) > 24:
		return signf(at.x) * PI/2
	return atan2(at.x, at.z)


func _places() -> void:
	starts = [Vector3(7, 5.01, 22.5), Vector3(19, 5.01, -10),
			Vector3(-19, 5.01, -14), Vector3(-35, 0.01, -23),
			Vector3(32, 0.01, -25), Vector3(-35, 0.01, 22),
			Vector3(35, 0.01, 25), Vector3(25.5, 0.01, 6),
			Vector3(-28, 0.01, -6), Vector3(13.5, 0.01, -12),
			Vector3(-13.5, 0.01, -12), Vector3(-7, 0.01, -25)]
	pickups = {2: Vector3(-27, 0, 5), 3: Vector3(0, 0, -12),
			4: Vector3(-19, 0, 24), 5: Vector3(26, 0, -10), 6: Vector3(9, 5, 11),
			7: Vector3(4, 5, -8.25)}
	_weapon_marks()
	# The bonus above the tunnel advertises itself to both approaches.
	# Its counterpart lies in the submerged bypass below the landing.
	bonuses = {SHIELD_ID: Vector3(0, -6, -4.5), POWER_ID: Vector3(-6, 8.5, -12)}
	for at in [Vector3(-33, 0, -9), Vector3(26, 0, 18), Vector3(-22, 0, 27),
			Vector3(4, 0, -22), Vector3(-13, 5, -8), Vector3(14, 5, 24)]:
		_station(at)


func _harbour() -> void:
	# Cut the backdrop sea out of the swim volume. Quay walls extend down
	# to the seabed on all sides, even below the slipway wedges.
	var sea := ShaderMaterial.new()
	sea.shader = Water
	sea.set_shader_parameter("sea_cut", Vector4(-38, -29, 38, 21.1))
	var surface := _block(Vector3(0, LINE-0.05, 0), Vector3(600, 0.1, 600), TEAL)
	surface.material_override = sea
	surface.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(Pool.new().setup(Vector3(-24, -6.1, -6), Vector3(24, LINE, 21)))
	_block(Vector3(0, -6.3, 7.5), Vector3(48, 0.6, 27), SAND, true)
	var passage := preload("res://levels/underpass.gd").new([
			Vector2(-30, 1), Vector2(-30, -7), Vector2(-30, -11.5), Vector2(-18, -11.5),
			Vector2(-18, -15.5), Vector2(0, -15.5), Vector2(0, -9.5), Vector2(18, -9.5),
			Vector2(18, -11.5), Vector2(30, -11.5), Vector2(30, -7), Vector2(30, 1)],
			BLUE, SIGNAL, 3.5)
	passage.slab(self, Vector3(0, -0.25, -17.5), Vector3(76, 0.5, 23), FLOOR)
	_block(Vector3(0, -3.25, -6.25), Vector3(49, 5.5, 0.5), FLOOR, true)
	_block(Vector3(0, -3, 25), Vector3(76, 6, 8), FLOOR, true)
	for side: int in [-1, 1]:
		passage.slab(self, Vector3(31*side, -0.25, 7.5), Vector3(14, 0.5, 27), FLOOR)
		_block(Vector3(24.25*side, -3.25, 7.5), Vector3(0.5, 5.5, 27), FLOOR, true)
		_boundary(Vector3(38*side, 0, 0), Vector3.BACK*58)
		_boundary(Vector3(0, 0, 29*side), EAST*76)
		_rail(Vector3(38*side, 0, 8), Vector3.BACK*42)
	_rail(Vector3(0, 0, 29), EAST*76)
	_ice_house(passage)
	_culvert()
	_botter(Vector3(-10, LINE, 6.5), 0.0)
	_dock(3, 10, 4, 22)
	for z in [0, 8, 16, 20]:
		for x in [1.2, 4.8]:
			_block(Vector3(x, -2.75, z), Vector3(0.34, 6.5, 0.34), OIL, true)
			_slat(Vector3(x, 0.45, z), Vector3(0.38, 0.22, 0.38), WHITEWASH)
	for x in [-21.5, 21.5]:
		_slope(Vector3(x, -6, 11), NORTH, 12, 6, 5)
	_slope(Vector3(-13, -6, 9), -NORTH, 12, 6, 5)
	# Keep this slip clear of both bridge piers and the southern staircase.
	_slope(Vector3(13.35, -6, 9), -NORTH, 12, 6, 2.55)


# Behind the two double doors the stairwells drop beneath the old vaults.
# The underwater shield culvert has its own wall on the basin side.
func _ice_house(passage) -> void:
	passage.build(self, Rect2(-10, -18, 20, 11))
	for s: int in [-1, 1]:
		var enamel := BLUE if s < 0 else SIGNAL
		_quarter.home(30*s, -1, 4+s, false, false, PI, true)
		_lifebuoy(Vector3(30*s, 1.53, -4.53), 0.8)
		_yard_lamp(Vector3(30*s, 2.37, -1), Color("bee7ff"))
		_lamp(Vector3(7*s, -0.91, -12.5 + 2.5*s), Color("b6edff"), 7)
		# Two courses of white and blue glazed tile between the old iron piers.
		for y in [-3.24, -1.32]:
			for i in range(-9, 10):
				_slat(Vector3(i, y, -12.5 + s*5.45), Vector3(0.98, 0.35, 0.11),
						WHITEWASH if i%2 else BLUE)
		var post := Vector3(s*4.5, -2.25, -12.5)
		_block(post, Vector3(1.7, 3.5, 1.7), enamel, true)
		for y in [-1.53, 1.53]:
			_slat(post + Vector3.UP*y, Vector3(1.94, 0.31, 1.94), IRON)
		for side in [-1, 1]:
			_lifebuoy(post + Vector3.BACK*0.91*side, 0.66)
		# The ice chests screen a crouching player on the short diagonal.
		var chest := Vector3(7.5*s, -3.4, -12.5 - s*2.85)
		_block(chest, Vector3(2.8, 1.2, 1.45), OAK, true)
		for y in [-0.46, 0.09]:
			_slat(chest + Vector3.UP*y, Vector3(2.91, 0.12, 1.52), enamel)
		_slat(chest + Vector3.UP*0.51, Vector3(2.96, 0.19, 1.57), WHITEWASH)


func _culvert() -> void:
	# A solid lintel forces a dive. Follow the copper hoops either way.
	_block(Vector3(0, -1, -3.5), Vector3(20, 2, 5), FLOOR, true)
	_block(Vector3(0, -4, -2), Vector3(12, 4, 2), BRICK, true)
	for side: int in [-1, 1]:
		_block(Vector3(17*side, -3, -3.5), Vector3(14, 6, 5), FLOOR, true)
		for edge in [6, 10]:
			_slat(Vector3(edge*side, -2.78, -0.91), Vector3(0.28, 6.1, 0.25), OIL)
			_slat(Vector3(edge*side, 0.28, -0.91), Vector3(0.31, 0.18, 0.28), BRASS)
		_slat(Vector3(8*side, -1.94, -0.94), Vector3(4.21, 0.3, 0.23), BRASS)
		_lamp(Vector3(8*side, -2.35, -3.8), Color("57eeff"), 5)
	for i in range(-2, 3):
		_slat(Vector3(i*3, -2.11, -4.5), Vector3(0.34, 0.24, 3.04), BRASS)
		for z in [-5.91, -3.09]:
			_slat(Vector3(i*3, -4, z), Vector3(0.35, 4, 0.23), COPPER)
	_lamp(Vector3(0, -2.35, -4.5), Color("fff3af"), 7)


func _lamp(at: Vector3, tint: Color, reach: float) -> void:
	_ring(at + Vector3.UP*0.19, 0.6, 0.14, TAR)
	_ring(at, 0.39, 0.29, tint)
	if DisplayServer.get_name() != "headless":
		var lamp := OmniLight3D.new()
		lamp.position = at + Vector3.DOWN*0.15
		lamp.light_color = tint
		lamp.light_energy = 2.4
		lamp.omni_range = reach
		add_child(lamp)


func _vaults() -> void:
	# Six gates open into a transverse tunnel under the raised village.
	_terrace(-22, 22, -18, -6, 5, BLUE)
	for s: int in [-1, 1]:
		for row: int in [-1, 1]:
			var z := -12 + row*4
			for width in [Vector2(6.75, 9.5), Vector2(18.75, 6.5)]:
				var p := Vector3(s*width.x, 2.16, z)
				_block(p, Vector3(width.y, 4.32, 4), BRICK, true)
				for h in [0.27, 1.94, 3.99]:
					_slat(Vector3(p.x, h, z), Vector3(width.y+0.12, 0.18, 4.13), SALT)
			var mouth := Vector3(13.5*s, 2.04, -12+row*6)
			_arch(mouth, 2.08, 0.45)
			if s == 1:
				_arch(Vector3(0, mouth.y, mouth.z), 2.08, 0.45)
		_arch(Vector3(22*s, 2.04, -12), 2.08, 0.45, PI/2)
		_lamp(Vector3(13.5*s, 3.95, -12), Color("ffc772"), 8)
		_slope(Vector3(33*s, 0, -16), -EAST*s, 11, 5, 4)
	_lamp(Vector3(0, 3.95, -12), Color("ffe6bc"), 8)
	_slope(Vector3(18, 0, -28), -NORTH, 10, 5, 4)
	_slope(Vector3(-18, 0, -28), -NORTH, 10, 5, 4)
	# Firing steps flank the exposed front. Leave gaps to drop to the kade.
	for x in [-17, -8, 1, 17]:
		_parapet(Vector3(x, 5, -6.34), EAST*5)


func _lookout() -> void:
	_block(Vector3(-6, 6.75, -12), Vector3(8, 3.5, 8), BRICK, true)
	for side: int in [-1, 1]:
		_slope(Vector3(-6+12*side, 5, -12), -EAST*side, 8, 3.5, 4)
		var wall := Vector3(-6, 6.8, -12+4*side)
		_slat(wall + Vector3.UP*1.52, Vector3(8.15, 0.22, 0.23), SALT)
		_slat(wall + Vector3.DOWN*1.38, Vector3(8.15, 0.19, 0.22), SALT)
		# Painted anchor on each face identifies the lookout from either lane.
		_slat(wall, Vector3(2.94, 2.85, 0.1), BLUE)
		var badge := wall + Vector3.BACK*0.06*side
		_slat(badge, Vector3(0.17, 1.87, 0.06), WHITEWASH)
		_slat(badge + Vector3.UP*0.52, Vector3(1.36, 0.17, 0.06), WHITEWASH)
		_slat(badge + Vector3.UP*0.98, Vector3(0.4, 0.4, 0.06), SUN, PI/4)
		for hand: int in [-1, 1]:
			_slat(badge + Vector3(0.48*hand, -0.65, 0), Vector3(1.22, 0.18, 0.06), WHITEWASH, 0.52*hand)
			_slat(badge + Vector3(0.95*hand, -0.23, 0), Vector3(0.21, 0.55, 0.06), WHITEWASH, -0.16*hand)
		var at := Vector3(-6, 8.5, -12 + 3.76*side)
		_parapet(at, EAST*3.1)
		for x in [-9.55, -2.45]:
			var post := Vector3(x, 8.5, at.z)
			_ring(post + Vector3.UP*0.87, 0.32, 1.74, SIGNAL)
			_ring(post + Vector3.UP*1.52, 0.34, 0.37, WHITEWASH)
			_ring(post + Vector3.UP*1.81, 0.41, 0.18, TAR)


func _parapet(at: Vector3, run: Vector3) -> void:
	_block(at + Vector3.UP*0.45, run + Vector3(0.48, 0.9, 0.48), BRICK, true)
	_slat(at + Vector3.UP*0.92, run + Vector3(0.56, 0.12, 0.56), WHITEWASH)


# A solid wedge follows each flight of steps, including submerged slipways.
func _slope(at: Vector3, heading: Vector3, run: float, rise: float, width: float) -> void:
	var across := heading.cross(Vector3.UP)
	var cross_section := across.abs()*width
	var path := heading*run
	var wedge := ConvexPolygonShape3D.new()
	var points := PackedVector3Array()
	for side: int in [-1, 1]:
		var edge := across * (side*width*0.5)
		points.append(edge)
		points.append(edge + path)
		points.append(edge + path + Vector3.UP*rise)
	wedge.points = points
	_collision(at, wedge)
	_stairway(at, path + Vector3.UP*rise)
	var count := ceili(rise / 0.2)
	for i in count:
		var h := rise*(i+1)/count
		var p := at + path*((i+0.5)/count)
		var span := cross_section + path.abs()/count
		_slat(p + Vector3.UP*h/2, span + Vector3.UP*h, OAK if at.y < 0 else BRICK)
		_slat(p + Vector3.UP*(h-0.04), span + Vector3.ONE*0.08, WHITEWASH if at.y < 0 else SALT)
		for side: int in [-1, 1]:
			var last := p + across*(side*(width/2-0.23)) + Vector3.UP*(h-0.025)
			_slat(last, across.abs()*0.32 + path.abs()/count + Vector3.ONE*0.07, SUN if at.y < 0 else BLUE)


func _drawbridge() -> void:
	# Locked in place. The counterweights and beams frame the high crossing.
	_terrace(6, 12, -6, 21, 5, TAR)
	_terrace(1, 16, 21, 26, 5, BLUE)
	for s: int in [-1, 1]:
		var x := 9 + s*2.7
		for z in [-1, 19.3]:
			_block(Vector3(x, -0.5, z), Vector3(0.72, 10.1, 0.84), OIL, true)
			_slat(Vector3(x, 3.93, z), Vector3(1.13, 0.45, 1.37), WHITEWASH)
		for z in [1, 8, 15]:
			_parapet(Vector3(x, 5, z), Vector3.BACK*3.3)
		_block(Vector3(x, 8.06, 3), Vector3(0.49, 6.12, 0.55), WHITEWASH, true)
		_slat(Vector3(x, 11.31, 5.1), Vector3(0.34, 0.44, 13.4), WHITEWASH, 0, 0.11)
		_slat(Vector3(x, 7.92, 11.67), Vector3(0.105, 5.77, 0.105), TAR)
		_slat(Vector3(x, 10.9, 3), Vector3(0.67, 0.21, 0.74), SIGNAL)
		_slat(Vector3(x, 11.84, -1.32), Vector3(0.47, 1.35, 1.49), BLUE)
		for z in [-2, 5, 12, 19]:
			_slat(Vector3(x, 4.65, z), Vector3(0.85, 0.61, 0.33), WHITEWASH)
		_slat(Vector3(x-s*0.55, 5.005, 7.5), Vector3(0.14, 0.012, 27), BLUE)
		for z in [21.75, 25.25]:
			_pier(8.5 + s*6.8, z, 5)
	_slat(Vector3(9, 11.12, 3), Vector3(6.74, 0.43, 0.68), BLUE)
	_slat(Vector3(9, 12, -1.32), Vector3(6.1, 0.94, 1.24), SIGNAL)
	_slope(Vector3(-10, 0, 23.5), EAST, 11, 5, 5)
	_slope(Vector3(27, 0, 23.5), -EAST, 11, 5, 5)
	_chest(11, 23.5)


func _village() -> void:
	_bank(Vector3(-47.5, 1.65, -9), 1.23)
	_slat(Vector3(0, -1, -34), Vector3(78, 2, 10), OAK)
	for i in range(-7, 7):
		_quarter.home(i*6+3, -33.2, 12+i, false, true)
	for side: int in [-1, 1]:
		_quarter.linden(Vector3(34.5*side, 0, 5.5))
		_quarter.linden(Vector3(32*side, 0, -20))
		_cargo(9*side, -23, side < 0)
		_cargo(35*side, -12, side > 0)
		_cargo(30*side, 23, side > 0)
		_chest(25.5*side, 1.4)
	_boatshed(-30.8, 13.5, Color("266451"))
	_quarter.home(32.75, 14, 1, true)
	_quarter.linden(Vector3(-5, 0, -21.5))
	_cargo(-3, -3, false)
	_cargo(18, -4, true)
	_cargo(-26, 23, false)
	_chest(-27, -21)
	_chest(25, -19)
	_quarter.cutter(-23, 41, 46, 0.0, 16.8, true)
	_quarter.cutter(33, 46, 45, PI, 16.8, true)
