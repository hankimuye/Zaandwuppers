extends "res://deathmatch/urk_arena.gd"
## Four moorings around the stone. The middle shortcut is a pair of jumps.
## A swimmer can instead dive under the boulder and emerge on the far side.
const LINE := -0.86
const SKY_BLUE := Color("206b9e")
const Pool := preload("res://levels/swim_volume.gd")
const SLIPS := [-34, -20, -5, 5, 16, 29]


func _ready() -> void:
	level_id = &"ommelebommelestien"
	revision = 4
	_light()
	_paving()
	_materials[FLOOR].set_shader_parameter("court_half_extent", Vector2(44, 32))
	add_child(_quarter)
	_edge.collision_layer = 32
	add_child(_edge)
	_coast()
	_fleet()
	_crossings()
	_landings()
	_stone()
	_places()
	_quarter.finish()
	_batch(BoxMesh.new(), _trim)
	_batch(_drum(0.5), _bands)


func spawn_yaw(at: Vector3) -> float:
	if at == starts[0]:
		return -PI/2
	# From the crate, face the stair mouth along the north quay.
	if at == starts[4]:
		return 1.15
	return atan2(at.x, at.z)


func _places() -> void:
	starts = [Vector3(-11, 3.01, 0), Vector3(38, 6.01, 2),
			Vector3(-41, 0.01, -22), Vector3(-41, 0.01, 13),
			Vector3(40, 0.01, -26), Vector3(35, 0.01, 29),
			Vector3(-13, 0.01, -21), Vector3(-14, 0.01, 22),
			Vector3(0, 0.01, 17), Vector3(0, 0.01, -20),
			Vector3(10, 0.01, -11), Vector3(10, 0.01, 13)]
	pickups = {2: Vector3(-41, 0, 0), 3: Vector3(24, 0, 0), 4: Vector3(-3, 0, 28),
			5: Vector3(-13, 3, -3), 6: Vector3(0, 0, -6),
			7: Vector3(-28, 0, 0)}
	_weapon_marks()
	bonuses = {SHIELD_ID: Vector3(0, -5.68, 0), POWER_ID: Vector3(38, 6, -2)}
	for at in [Vector3(-42, 0, -15), Vector3(14, 0, -30), Vector3(-15, 0, -30),
			Vector3(42, 0, 1), Vector3(-28, 0, 30), Vector3(15, 0, 28)]:
		_station(at)


func _coast() -> void:
	# Land on the east. Deep retaining walls run from boardwalk to sand.
	_bank(Vector3(53.5, 1, -6), -PI/2)
	for side: int in [-1, 1]:
		for i in 4:
			_quarter.home(48.34, side * (19 + 6*i), 6 + side*i, true, true)
		_slat(Vector3(49.5, -0.9, side*27), Vector3(11, 1.8, 24), OIL)
		_boundary(Vector3(44*side, 0, 0), Vector3.BACK*64)
		_boundary(Vector3(0, 0, 32*side), EAST*88)
		_block(Vector3(-3, -3, 28.5*side), Vector3(70, 5, 7), LAPIS, true)
		_dock(-3, 28.5*side, 70, 7)
		_rail(Vector3(-6, 0, 32*side), EAST*76)
		_quarter.linden(Vector3(42.4, 0, side*23))
		for x in SLIPS:
			_slipway(x, side*25, -side)
	_dock(-41, 0, 6, 64)
	_block(Vector3(-41, -3, 0), Vector3(6, 5, 64), LAPIS, true)
	_beacon_cellar()
	_rail(Vector3(-44, 0, 0), Vector3.BACK*64)
	_rail(Vector3(44, 0, 0), Vector3.BACK*32)
	var sea := ShaderMaterial.new()
	sea.shader = Water
	sea.set_shader_parameter("sea_cut", Vector4(-38, -32, 44, 32))
	var sheet := _block(Vector3(0, LINE-0.05, 0), Vector3(600, 0.1, 600), TEAL)
	sheet.material_override = sea
	sheet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(Pool.new().setup(Vector3(-38, -6, -25), Vector3(32, LINE, 25)))
	_block(Vector3(-3, -6, 0), Vector3(70, 0.6, 50), SAND, true)


# One dry bypass along the eastern shore. The deep stone retaining wall
# keeps the new stairwells separate from the water right up to the boardwalk.
func _beacon_cellar() -> void:
	var passage := preload("res://levels/underpass.gd").new([
			Vector2(35.5, -27), Vector2(35.5, -19), Vector2(35.5, -13),
			Vector2(40.5, -13), Vector2(40.5, 0), Vector2(35.5, 0),
			Vector2(35.5, 19), Vector2(35.5, 27)], JADE, CORAL, 3)
	passage.slab(self, Vector3(38, -0.25, 0), Vector3(12, 0.5, 64), FLOOR)
	_block(Vector3(32.25, -3.25, 0), Vector3(0.5, 5.5, 64), FLOOR, true)
	passage.build(self, Rect2(33.25, -9, 9.5, 18))
	# Echo the striped lights along the breakwater. Their matching colours
	# show which direction leads back to each end of the quay.
	for s: int in [-1, 1]:
		var paint := CORAL if s > 0 else JADE
		_well(Vector3(35.5, 0, s*27), NORTH*s, paint)
		var foot := Vector3(38, -4, 4*s)
		var drum := CylinderShape3D.new()
		drum.radius = 1.27
		drum.height = 3.5
		_collision(foot + Vector3.UP*1.75, drum)
		_ring(foot + Vector3.UP*1.75, 2.54, 3.5, paint)
		for y in [0.87, 2.18]:
			_ring(foot + Vector3.UP*y, 2.58, 0.64, WHITEWASH)
		for y in [0.18, 3.26]:
			_ring(foot + Vector3.UP*y, 2.74, 0.36, IRON)
		var light := Vector3(38, -0.96, 7.64*s)
		_yard_lamp(light, Color("ffa267") if s > 0 else Color("8bddcf"))


func _fleet() -> void:
	_botter(Vector3(-27, LINE, -8), 0)
	_botter(Vector3(22.5, LINE, 8), PI)
	_quarter.cutter(-27, 8, 45, PI)
	_quarter.cutter(22.5, -8, 46, 0.0)
	for side: int in [-1, 1]:
		# Four mooring bollards and a white-and-orange lifebuoy on each quay.
		var x := 22.5 if side == 1 else -27.0
		for z in [-2.7, 2.7]:
			for offset in [-5, 5]:
				var p := Vector3(x+offset, 0, z)
				_ring(p, 0.42, 0.9, TAR)
				_ring(p + Vector3.UP*0.43, 0.56, 0.14, WHITEWASH)
			_buoy(Vector3(x+side*7.9, 0, z))
		# Small navigation lights at the offshore ends of the breakwater.
		var mast := Vector3(-43, 0, 31*side)
		var signal_light := Color("df351e") if side > 0 else Color("158359")
		_ring(mast + Vector3.UP*2.35, 1.02, 4.7, signal_light)
		for y in [1.25, 3.25]:
			_ring(mast + Vector3.UP*y, 1.05, 0.88, WHITEWASH)
		_ring(mast + Vector3.UP*4.85, 1.53, 0.31, TAR)
		_ring(mast + Vector3.UP*5.45, 0.82, 0.94, GLAZE)
		_ring(mast + Vector3.UP*5.98, 1.16, 0.15, TAR)
		_block(mast + Vector3.UP*2.35, Vector3(0.72, 4.7, 0.72), signal_light, true)


func _buoy(at: Vector3) -> void:
	_slat(at + Vector3.UP, Vector3(1.48, 1.46, 0.14), LAPIS)
	_block(at + Vector3.UP, Vector3(1.46, 1.44, 0.13), LAPIS, true)
	for x in [-0.51, 0.51]:
		_slat(at + Vector3(x, 0.87, 0), Vector3(0.15, 1.74, 0.23), OAK)
	for i in 24:
		var theta := TAU*i/24
		var point := Vector3(sin(theta)*0.51, 1 + cos(theta)*0.51, 0)
		_slat(at + point, Vector3(0.17, 0.24, 0.49), CORAL if i%6 < 4 else WHITEWASH, -theta)


func _crossings() -> void:
	_dock(-13, 0, 8, 50)
	_dock(10, 0, 6, 50)
	_dock(-27.5, 0, 21, 6)
	_dock(22.5, 0, 19, 6)
	_terrace(-16, -10, -6, 6, 3, JADE)
	_terrace(34, 42, -6, 6, 6, SKY_BLUE)
	for side: int in [-1, 1]:
		_dock(0, 14.5*side, 5, 21)
		_steps(Vector3(-13, 0, 13*side), NORTH*side)
		_flight(Vector3(38, 0, 20*side), NORTH*side, 6, SKY_BLUE)
		for offset in [-1, 1]:
			_pier(-13+2*offset, 5*side, 3)
			_pier(38+3*offset, 5*side, 6)
		for x in [-15, -11, 8, 12, -2, 2]:
			for z in [5, 13, 22]:
				_block(Vector3(x, -2.94, z*side), Vector3(0.35, 5.45, 0.35), OIL, true)
		for x in [34.3, 41.7]:
			var edge := Vector3(x, 6.43, 3*side)
			_block(edge, Vector3(0.6, 0.86, 4.9), BRICK, true)
			_slat(edge + Vector3.UP*0.45, Vector3(0.68, 0.11, 4.98), WHITEWASH)
	# Offset the net boxes so the long outside loops have sheltered corners.
	for p in [Vector2(-39.8, -8), Vector2(-42, 18), Vector2(-31, -29.8),
			Vector2(-8, -27), Vector2(21, -28), Vector2(39.9, -24),
			Vector2(24, 26.6), Vector2(3.2, 30), Vector2(-24, 27),
			Vector2(-23, -1.3), Vector2(28, -1.3), Vector2(11, 5),
			Vector2(9, -17), Vector2(-11, 17)]:
		_cargo(p.x, p.y, true)
	for p in [Vector2(3, -27), Vector2(29, -30), Vector2(39.9, 23.5), Vector2(-36, 27)]:
		_cargo(p.x, p.y, false)


# Capped piles outline each diving stage. The striped line on the high
# crossing makes its firing edge visible from the open water below.
func _landings() -> void:
	for side: int in [-1, 1]:
		for z in [-22, -13, -5, 5, 13, 22]:
			var cap := Vector3(2.27*side, 0, z)
			_ring(cap, 0.34, 1.65, OIL)
			_ring(cap + Vector3.UP*0.73, 0.36, 0.2, WHITEWASH)
			_ring(cap + Vector3.UP*0.47, 0.35, 0.13, CORAL)
		for edge in [-1, 1]:
			var foot := Vector3(38+3.1*side, 0, 5*edge)
			for height in [2.4, 3.4, 4.4]:
				_slat(foot + Vector3.UP*height, Vector3(1.38, 0.13, 1.38), WHITEWASH)
			var marker := Vector3(38+4.13*side, 5.37, 4.94*edge)
			_slat(marker, Vector3(0.25, 0.88, 2.08), SKY_BLUE)
			for i in 8:
				var a := PI*i/4
				_slat(marker+Vector3(0, 0.33*sin(a), 0.33*cos(a)),
						Vector3(0.31, 0.31, 0.15), WHITEWASH, 0, -a)
			for i in 16:
				_slat(Vector3(38+4.11*side, 5.52, (i+0.5)*0.25*edge),
						Vector3(0.12, 0.26, 0.22), WHITEWASH if i%2 else SKY_BLUE)
		for x in [-32, -20, 17, 29]:
			var p := Vector3(x, -2.35, 2.7*side)
			_ring(p, 0.39, 6.42, OIL)
			_ring(p+Vector3.UP*3.12, 0.43, 0.23, WHITEWASH)
		# Reed clusters flank the submerged granite arch.
		for i in 18:
			var root := Vector3(side*(2.5+0.83*sin(i*2.7)), -5.7, (2.12+0.63*cos(i))*signf(i-8.5))
			var height := 1.12 + 0.54*sin(3.21*i)
			for j in [-1, 0, 1]:
				var tone := Color("548447") if i%2 else Color("7ea448")
				_slat(root + Vector3(0.14*j, height*0.47, 0),
						Vector3(0.18, height, 0.05), tone, -j*0.29, 0.23*sin(i), i)


func _stone() -> void:
	# A glacial boulder with a low, weathered crown. The two submerged
	# shoulders support the span, leaving a swimmable cleft below.
	var granite := ShaderMaterial.new()
	granite.shader = Shader.new()
	granite.shader.code = """
shader_type spatial;
varying vec3 world;
void vertex() { world = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; }
float grain(vec3 p) {
	return fract(sin(dot(floor(p), vec3(21.241, 97.425, 42.55))) * 31951.32);
}
void fragment() {
	float speck = grain(world * 13.) + grain(world * 43.) * 0.42;
	float bed = 0.5 + 0.5*sin(3.*world.x + 4.*world.z + 1.75*cos(4.5*world.z));
	float vein = sin(world.x * 2.7 + world.y * 11. + 2. * sin(world.z * 2. + world.x));
	vec3 base = mix(vec3(0.21, 0.17, 0.17), vec3(0.53, 0.44, 0.4), speck * .51 + .25*vein + .13*bed);
	base += vec3(.18, .16, .15) * smoothstep(.91, 1.21, speck);
	float moss = bed * .35 + speck*.13 - world.y;
	base = mix(base,vec3(.39,.43,.21), smoothstep(.78,.89,moss)*.67);
	float dry = smoothstep(-.75, -.58, world.y + speck*.1);
	ALBEDO = base * mix(vec3(.4,.6,.51),vec3(1.), dry);
	ROUGHNESS = mix(.66, .83, dry);
}
"""
	_erratic(Vector3(0, -1.02, 0), Vector3(4.5, 1.48, 3.55), granite)
	for side: int in [-1, 1]:
		_erratic(Vector3(0, -4.1, 2.9*side), Vector3(3.1, 3.2, 1.55), granite)
		_erratic(Vector3(2*side, -5.42, 3.5*side), Vector3(2.4, 1.25, 1.65), granite)
		if DisplayServer.get_name() != "headless":
			var lamp := OmniLight3D.new()
			lamp.position = Vector3(1.75*side, -3.2, 0)
			lamp.light_color = Color("57e3ef")
			lamp.omni_range = 5
			lamp.light_energy = 2.4
			add_child(lamp)


func _erratic(at: Vector3, radii: Vector3, granite: Material) -> void:
	var shape := ConvexPolygonShape3D.new()
	var points := PackedVector3Array()
	for band in range(-4, 5):
		var latitude := band * PI/8
		for i in 16:
			var a := i*TAU/16 + 0.14 * band
			var r := cos(latitude) * (1 + 0.10*sin(3*a + latitude) + 0.035*cos(7*a))
			var p := Vector3(r*cos(a), sin(latitude) + 0.08*r*cos(a-1), r*sin(a))
			points.append(p*radii)
	shape.points = points
	_collision(at, shape)
	if DisplayServer.get_name() == "headless":
		return
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in 8:
		for i in 16:
			var a := row*16+i
			var b := row*16+(i+1)%16
			if row > 0:
				for index in [a, b, a+16]:
					surface.add_vertex(points[index])
			if row < 7:
				for index in [a+16, b, b+16]:
					surface.add_vertex(points[index])
	surface.generate_normals()
	surface.set_material(granite)
	var body := MeshInstance3D.new()
	body.position = at
	body.mesh = surface.commit()
	add_child(body)
