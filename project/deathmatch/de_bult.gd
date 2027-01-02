extends "res://deathmatch/urk_arena.gd"
## Four steep lanes meet at the hilltop market. Cross via the cellars,
## emerge behind the houses or make a run for the sun on the tiled roof.
const INDIGO := Color("24475c")
const VERMILION := Color("bb392d")
const GREEN := Color("1b5747")


func _ready() -> void:
	level_id = &"de_bult"
	revision = 1
	_light()
	_paving()
	_materials[FLOOR].set_shader_parameter("court_half_extent", Vector2(27, 22))
	_materials[FLOOR].set_shader_parameter("tint", Color("bf8567"))
	add_child(_quarter)
	_edge.collision_layer = 32
	add_child(_edge)
	_lanes()
	_cellars()
	_market()
	_net_loft()
	_places()
	_quarter.finish()
	_batch(BoxMesh.new(), _trim)
	_batch(_drum(0.5), _bands)
	_batch(_drum(0.42), _buckets)


func _places() -> void:
	starts = [Vector3(1, 7.01, 2.25), Vector3(-22.5, 0.01, -19.75),
			Vector3(-25, 0.01, 17), Vector3(24.5, 0.01, 17), Vector3(25, 0.01, -17),
			Vector3(14, 0.01, -19), Vector3(-8.5, 0.01, 19.5), Vector3(0, 0.01, -18.5),
			Vector3(-19, 0.01, 2.5), Vector3(19, 0.01, -1), Vector3(-9, 4.01, 7),
			Vector3(10, 4.01, -7)]
	pickups = {2: Vector3(-7, 0, -13), 3: Vector3(6, 0, 3), 4: Vector3(-11, 0, 14),
			5: Vector3(11, 4, -2), 6: Vector3(1, 7, 0)}
	bonuses = {SHIELD_ID: Vector3(-6.5, 0, 2.25), POWER_ID: Vector3(-19, 6, -5)}
	_weapon_marks()
	for at in [Vector3(-25, 0, -9), Vector3(10, 0, -12), Vector3(23, 0, 6),
			Vector3(-5, 0, 18), Vector3(-0.5, 4, -7.5)]:
		_station(at)


func spawn_yaw(at: Vector3) -> float:
	if at == starts[0]:
		return 1.7
	if absf(at.x) > 24:
		return PI if at.z < 0 else 0.0
	if at.z < -18:
		return -PI/2 if at.x <= 0 else PI/2
	if at.y > 3 or at.z > 18:
		return signf(at.x)*PI/2
	return atan2(at.x, at.z)


func _lanes() -> void:
	_bank(Vector3(-36.5, 0.5, 9), 1.1)
	_block(Vector3(0, -0.5, 0), Vector3(54, 1, 44), FLOOR, true)
	for side: int in [-1, 1]:
		_boundary(Vector3(27*side, 0, 0), Vector3.BACK*44)
		_boundary(Vector3(0, 0, 22*side), EAST*54)
		for j in range(-4, 5):
			_quarter.home(j*6, side*26.2, 8+j*side, false, true)
	for j in range(-3, 4):
		_quarter.home(31.2, j*6, 10+j, true, true)
	_block(Vector3(-26.8, 0.5, 0), Vector3(0.4, 1, 44), BRICK, true)
	_slat(Vector3(-26.8, 1, 0), Vector3(0.54, 0.14, 44), WHITEWASH)
	_quarter.home(-18.5, 13.85, 2, true, false, -0.07)
	_quarter.home(-2, -13.1, 5, true, false, 0.05)
	_quarter.home(18.45, -13.9, 4, true, false, 0.12)
	_quarter.home(18, 8.6, 6, false, false, -0.07)
	_quarter.home(5, 15, 1, true, false, 0.1)
	for at in [Vector3(-24.6, 0, 9), Vector3(-9.8, 0, 11), Vector3(12, 0, -16),
			Vector3(23.6, 0, -8), Vector3(12, 0, 16), Vector3(-17, 0, -17.5)]:
		_quarter.linden(at)
	_stall(1, 4, GREEN, 27)
	_stall(-1, -14, VERMILION, -27)
	_chest(18, 17)
	_chest(-21, -13)
	_chest(8.7, -19)
	_chest(-13, 17.75)
	_chest(22.7, 1)
	_chest(-22, 4)
	_lane_stair(Vector3(-19, 0, 6.5), EAST)
	_lane_stair(Vector3(21, 0, -5), -EAST)
	_lane_stair(Vector3(5, 0, -17), -NORTH)
	_lane_stair(Vector3(-3, 0, 17), NORTH)


func _lane_stair(at: Vector3, heading: Vector3, upper := false) -> void:
	var rise := 3.0 if upper else 4.0
	var width := 2.8 if upper else 4.0
	var path := heading * (6 if upper else 8)
	var across := heading.cross(Vector3.UP)
	var wedge := ConvexPolygonShape3D.new()
	var points := PackedVector3Array()
	for signum: int in [-1, 1]:
		var edge := across * (signum*width/2)
		points.append(edge)
		points.append(edge + path)
		points.append(edge + path + Vector3.UP*rise)
	wedge.points = points
	_collision(at, wedge)
	_stairway(at, path + Vector3.UP*rise)
	var count := roundi(rise*5)
	var size := across.abs()*width + path.abs()/count
	for i in count:
		var step := at + path*((i+0.5)/count)
		var h := (i+1)*0.2
		_slat(step + Vector3.UP*h/2, size + Vector3.UP*h, OAK if upper else BRICK)
		_slat(step + Vector3.UP*(h-0.045), size + Vector3(0.05, 0.085, 0.05),
				SALT if upper else WHITEWASH)
		for s: int in [-1, 1]:
			var p := step + across * s * (width/2-0.17) + Vector3.UP * h
			_slat(p, across.abs()*0.32 + path.abs()/count + Vector3.UP*0.042, GREEN)


func _cellars() -> void:
	_terrace(-11, 13, -9, 9, 4, GREEN)
	# Offset entrances force one turn from either street. Four outside
	# corners of the hill are solid, with a second low route to the west.
	_foundation(-11, -9, -9, -5)
	_foundation(-5, 13, -9, -5)
	_foundation(2, 13, -5, 1)
	_foundation(2, 6, 5, 9)
	_foundation(10, 13, 5, 9)
	_foundation(-11, 2, 5, 9)
	_foundation(-11, -2, -1, 0.75)
	_foundation(-11, -2, 3.75, 5)
	for x in [-10.45, -2.55]:
		_block(Vector3(x, 2.22, 2.25), Vector3(1.1, 2.2, 3), GREEN, true)
		for j in 9:
			_slat(Vector3(x, 1.24+j*0.24, 2.25), Vector3(1.15, 0.212, 3), OAK)
		_slat(Vector3(x, 1.16, 2.25), Vector3(1.21, 0.1, 3), BRASS)
	_arch(Vector3(-7, 1.42, -9), 2.04, 0.42)
	_arch(Vector3(8, 1.42, 9), 2.04, 0.42)
	_arch(Vector3(13, 1.42, 3), 2.04, 0.42, PI/2)
	_arch(Vector3(-11, 1.42, -3), 2.04, 0.42, PI/2)
	for at in [Vector3(-7, 3, -3), Vector3(0, 3, -2), Vector3(1, 3, 3), Vector3(8, 3, 3),
			Vector3(-6.5, 3, 2.25)]:
		_lantern(at, Color("7cd8ff") if at.z == 2.25 else Color("ffd686"))


func _foundation(x1: float, x2: float, z1: float, z2: float) -> void:
	var base := Vector3((x1+x2)/2, 0, (z1+z2)/2)
	var size := Vector3(x2-x1, 0, z2-z1)
	_block(base + Vector3.UP*1.66, size + Vector3.UP*3.32, BRICK, true)
	_slat(base + Vector3.UP*0.16, size + Vector3(0.08, 0.32, 0.08), INDIGO)
	_slat(base + Vector3.UP*2.9, size + Vector3(0.06, 0.13, 0.06), SALT)


func _lantern(at: Vector3, tint: Color) -> void:
	_ring(at + Vector3.UP*0.21, 0.51, 0.21, OIL)
	_ring(at, 0.34, 0.29, tint)
	_ring(at + Vector3.DOWN*0.17, 0.48, 0.08, BRASS)
	if DisplayServer.get_name() != "headless":
		var lamp := OmniLight3D.new()
		lamp.position = at + Vector3.DOWN*0.23
		lamp.light_color = tint
		lamp.light_energy = 2.9
		lamp.omni_range = 6.8
		add_child(lamp)


func _market() -> void:
	var upper := Quarter.new()
	upper.position.y = 4
	add_child(upper)
	upper.home(-6, -3.7, 1)
	upper.home(8, 3.7, 0)
	upper.finish()
	_lane_stair(Vector3(-8, 4, 2), EAST, true)
	_lane_stair(Vector3(10, 4, -2), -EAST, true)
	_terrace(-2, 4, -4, 4, 7, INDIGO)
	for row in [-1, 1]:
		for x in [-1.73, 3.73]:
			_block(Vector3(x, 5.16, row*3.73), Vector3(0.52, 2.32, 0.52), OAK, true)
		# Scalloped cloth marks the high market from both sides of the hill.
		for i in 15:
			var stripe := VERMILION if i % 2 == 0 else WHITEWASH
			_slat(Vector3(-1.8+i*0.4, 6.62, row*4.15), Vector3(0.4, 0.17, 0.92), stripe, 0, row*0.31)
			_slat(Vector3(-1.8+i*0.4, 6.32, row*4.57), Vector3(0.4, 0.4, 0.08), stripe)
		_block(Vector3(1, 7.43, row*3.78), Vector3(2.7, 0.86, 0.4), BRICK, true)
		_slat(Vector3(1, 7.87, row*3.78), Vector3(2.85, 0.12, 0.5), WHITEWASH)
		# A line of harbour flags hangs high over the two approaches.
		var pole := Vector3(1 + row*2.7, 7, row*3.74)
		_ring(pole + Vector3.UP*2.35, 0.14, 4.7, OAK)
		_ring(pole + Vector3.UP*4.7, 0.25, 0.24, BRASS)
		_bunting(pole + Vector3.UP*4.54, Vector3(1 - row*6.8, 9.91, row*0.49), 0.54)
	_lantern(Vector3(1, 6, 0), Color("ffdd88"))
	_bunting(Vector3(-18.9, 5.85, -0.83), Vector3(-18.75, 4.1, 10.77), 0.62)
	_bunting(Vector3(18, 3.8, 4.37), Vector3(18.5, 3.9, -10.8), 0.63)
	# Fluted stone caps break up the paved edge above the cellar entries.
	for edge in [Vector3(-7, 4, -8.78), Vector3(8, 4, 8.78)]:
		_block(edge + Vector3.UP*0.42, Vector3(4.2, 0.84, 0.42), BRICK, true)
		_slat(edge + Vector3.UP*0.85, Vector3(4.35, 0.13, 0.53), WHITEWASH)


func _bunting(a: Vector3, b: Vector3, dip: float) -> void:
	var colours := [VERMILION, WHITEWASH, INDIGO, SUN, GREEN]
	var count := roundi(a.distance_to(b)/0.88)
	var last := a
	for i in count:
		var t := float(i+1)/count
		var point := a.lerp(b, t) + Vector3.DOWN*4*t*(1-t)*dip
		var middle := (point+last)/2
		var frame := Basis.looking_at(point-last)
		var cord := Vector3(0.034, 0.034, last.distance_to(point)+0.01)
		_trim.append([Transform3D(frame.scaled_local(cord), middle), TAR])
		for j in 6:
			var size := Vector3(0.05, 0.116, 0.56-j*0.091)
			var pos := middle + frame*Vector3(0.014*j, -0.055-0.11*j, 0)
			_trim.append([Transform3D(frame.scaled_local(size), pos), colours[i%5]])
		last = point


func _net_loft() -> void:
	# Two approaches to the tiled roof. Players can cross from the market
	# above the cellar mouth, or climb the outside alley to the eaves.
	_terrace(-15, -11, -9, -2, 4, GREEN)
	_lane_stair(Vector3(-13, 0, -17), -NORTH)
	var centre := Vector3(-19, 0, -5)
	_quarter.gabled_hull(Transform3D(Basis.IDENTITY, centre), 4, 4, 2)
	_block(centre + Vector3.UP*2, Vector3(8, 4, 8), INDIGO)
	for side: int in [-1, 1]:
		var slope := -side*atan(0.5)
		var middle := centre + Vector3(2*side, 4.94, 0)
		_slat(middle, Vector3(4.53, 0.12, 8.4), VERMILION, slope)
		for i in 15:
			_slat(middle + Vector3((i-7)*0.27, 0.07-(i-7)*0.135*side, 0),
					Vector3(0.046, 0.05, 8.42), BRICK, slope)
		for end in [-1, 1]:
			_slat(middle + Vector3(0, 0, end*4.19), Vector3(4.55, 0.19, 0.14), WHITEWASH, slope)
		for i in 10:
			_slat(centre + Vector3(0, 4.09+i*0.2, 4*side), Vector3(7.6-i*0.8, 0.2, 0.14), INDIGO)
		for x in [-2.7, 0, 2.7]:
			var door := centre + Vector3(x, 1.61, side*4.07)
			_slat(door, Vector3(2.31, 3.21, 0.18), WHITEWASH)
			_slat(door, Vector3(2.11, 3, 0.26), GREEN)
			for tilt in [-0.87, 0.87]:
				_slat(door, Vector3(3.21, 0.09, 0.32), SALT, tilt)
