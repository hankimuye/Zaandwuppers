@tool
extends "res://levels/moon_court.gd"
## Last Chime. Two staircases share the tower at the winding floor, the
## clockwork floor and the open belfry. All walkways are available at entry.
const INDIGO_STONE := Color("244276")
const NAVY := Color("17204a")
const COPING := Color("ecd49e")
const TURQUOISE_COPPER := Color("15958f")
const LACQUER := Color("b13545")
const INLAY := preload("res://levels/chime_floor.gdshader")


func _ready() -> void:
	_paving()
	_night()
	var mosaic := ShaderMaterial.new()
	mosaic.shader = INLAY
	_materials[FLOOR] = mosaic
	_limits.collision_layer = 32
	_limits.collision_mask = 0
	add_child(_limits)
	_square()
	_tower()
	_landings()
	_belfry()
	_cases()
	if DisplayServer.get_name() != "headless":
		_ornaments()
	_batch(BoxMesh.new(), _trim)
	_batch(_drum(0.5), _bands)
	var glass := BoxMesh.new()
	_batch(glass, _glass)
	glass.material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var veil := QuadMesh.new()
	_batch(veil, _halos)
	var glow := ShaderMaterial.new()
	glow.shader = preload("res://levels/dream_glow.gdshader")
	veil.material = glow


func _square() -> void:
	_lower_floor(Rect2(-48, -52, 96, 104), [
			Vector2(-42, 33), Vector2(-42, 25), Vector2(-42, 13), Vector2(-36, 13),
			Vector2(-36, -13), Vector2(-42, -13), Vector2(-42, -25), Vector2(-42, -33)],
			Rect2(-45, -8, 11, 16), Gallery.Style.DREAM)
	_rim(Vector3(-48, 0, 52), Vector3(48, 0, 52))
	_rim(Vector3(-48, 0, -52), Vector3(48, 0, -52))
	for s: int in [-1, 1]:
		_rim(Vector3(48*s, 0, 52), Vector3(48*s, 0, -52))
		_plinth(Vector3(16*s, 0, 29), 2.5, 3.2)
		_plinth(Vector3(31*s, 0, -8), 2.5, 3.2)
		_plinth(Vector3(18*s, 0, -42), 2.5, 3.2)
		_plinth(Vector3(11*s, 0, -24), 2.4, 5)
	_plinth(Vector3(0, 0, 25), 2.5, 2.25)
	_plinth(Vector3(0, 0, -15), 2.4, 5)


func _tower() -> void:
	# Leave the back of the dial exposed at the secret. The wall around it
	# closes the front of the clock room while the two doorways stay open.
	_rock_block(-5, 5, 14, 15, 5, INDIGO_STONE)
	_rock_block(-10, 10, 14, 15, 1, NAVY, 5)
	for s: int in [-1, 1]:
		_rock_block(mini(s*15, s*22), maxi(s*15, s*22), 14, 15, 5, INDIGO_STONE)
		_rock_block(mini(s*10, s*22), maxi(s*10, s*22), 14, 15, 20, INDIGO_STONE, 5)
		_rock_block(mini(s*5, s*21), maxi(s*5, s*21), -32, -31, 5, INDIGO_STONE)
		var left := mini(s*21, s*22)
		var right := maxi(s*21, s*22)
		_rock_block(left, right, -32, -17, 5, INDIGO_STONE)
		_rock_block(left, right, -7, 14, 5, INDIGO_STONE)
	_rock_block(-21, 21, -32, -31, 12, INDIGO_STONE, 5)
	_rock_block(-22, -21, -32, 14, 13, INDIGO_STONE, 5)
	# Two openings in the east wall for the outer stair landings.
	_rock_block(21, 22, -32, -2, 7, INDIGO_STONE, 5)
	_rock_block(21, 22, 5, 14, 13, INDIGO_STONE, 5)
	_rock_block(21, 22, -22, 5, 6, INDIGO_STONE, 12)
	_rock_block(21, 22, -32, -30, 6, INDIGO_STONE, 12)
	var dial := BoxShape3D.new()
	dial.size = Vector3(20, 19, 0.6)
	_collision(Vector3(0, 15.5, 14.4), dial)
	_slat(Vector3(0, 15.5, 14.22), Vector3(20, 19, 0.09), INDIGO_STONE)


func _edge_runs(y: float, runs: Array, tint: Color) -> void:
	for run in runs:
		var a := Vector3(run[0], y, run[1])
		var b := Vector3(run[2], y, run[3])
		_guardrail(a, b, tint)
		_beam(a + Vector3.DOWN*0.35, b + Vector3.DOWN*0.35, 0.22, 0.54, tint)
		_beam(a + Vector3.DOWN*0.73, b + Vector3.DOWN*0.73, 0.25, 0.1, GILT)


func _landings() -> void:
	# Six-metre lifts, fourteen-metre runs. The first pair meet by the
	# winding handles. The second cross at the back of the mechanism.
	_lit_steps(Vector3(-10, 0, 10), LACQUER)
	_lit_steps(Vector3(31, 0, 24), TURQUOISE_COPPER)
	_rock_block(-21, 22, -28, -4, 1, FLOOR, 5)
	_rock_block(14, 22, -4, 5, 1, FLOOR, 5)
	_rock_block(22, 40, -2, 10, 1, FLOOR, 5)
	_edge_runs(6, [[-21,-4,-14,-4],[-6,-4,14,-4],[14,-4,14,5],[14,5,21,5],
			[-21,-28,21,-28]], LACQUER)
	_edge_runs(6, [[22,5,22,10],[22,10,27,10],[35,10,40,10],[40,-2,40,10],
			[22,-2,27,-2],[35,-2,40,-2]], TURQUOISE_COPPER)
	_lit_steps(Vector3(8, 6, -8), LACQUER)
	_lit_steps(Vector3(31, 6, -2), TURQUOISE_COPPER)
	_rock_block(-21, 22, -30, -22, 1, FLOOR, 11)
	_rock_block(-21, 0, -22, 14, 1, FLOOR, 11)
	_rock_block(0, 12, 6, 14, 1, FLOOR, 11)
	_rock_block(22, 40, -22, -16, 1, FLOOR, 11)
	_rock_block(22, 27, -30, -22, 1, FLOOR, 11)
	_rock_block(35, 40, -30, -22, 1, FLOOR, 11)
	_edge_runs(12, [[-21,-30,27,-30],[0,-22,4,-22],[12,-22,21,-22],[0,-22,0,6],
			[0,6,12,6],[12,6,12,14],[-10,14,10,14]], LACQUER)
	_edge_runs(12, [[22,-22,22,-16],[22,-16,27,-16],[35,-16,40,-16],
			[40,-30,40,-16],[35,-30,40,-30],[35,-30,35,-22],[27,-30,27,-22]], TURQUOISE_COPPER)
	_lit_steps(Vector3(-10, 12, 4), LACQUER)
	_lit_steps(Vector3(31, 12, -22), TURQUOISE_COPPER)


func _lit_steps(foot: Vector3, paint: Color) -> void:
	_steps(foot, NORTH, paint)
	if DisplayServer.get_name() == "headless":
		return
	var amber := paint == LACQUER
	var light := LAMP if amber else Color("98fffc")
	var rise := Vector3(0, 6, -14)
	var stud := Basis.from_scale(Vector3(0.24, 0.17, 0.24))
	var border := Basis.from_scale(Vector3(0.15, 0.03, 0.429))
	for s: int in [-1, 1]:
		var rail := foot + EAST * (3.86*s)
		for i in 9:
			var top := rail + rise * (i/8.0) + Vector3.UP*1.22
			_glass.append([Transform3D(stud, top), light])
			_halo(top+Vector3.BACK*0.14, 0, 1.65, 1.65, Color(light, 0.55))
		for i in 32:
			var p := foot + rise * ((i+0.5)/32.0) + Vector3(3.35*s, 0.115, 0)
			_glass.append([Transform3D(border, p), light])
		_jewel(rail+Vector3.UP*1.64, 0.66)
		_jewel(rail+Vector3.UP*1.64+rise, 0.66, PI)


func _belfry() -> void:
	_rock_block(-21, 21, -42, -10, 1, FLOOR, 17)
	_rock_block(21, 40, -42, -36, 1, FLOOR, 17)
	_edge_runs(18, [[-21,-42,-21,-10],[-21,-10,-14,-10],[-6,-10,21,-10],
			[21,-10,21,-36],[-21,-42,-4,-42],[4,-42,40,-42],[40,-42,40,-36],
			[21,-36,27,-36],[35,-36,40,-36]], TURQUOISE_COPPER)
	for s: int in [-1, 1]:
		_plinth(Vector3(11*s, 18, -22), 2, 14)
		_block(Vector3(2.7*s, 19.5, -42.6), Vector3(2.6, 3, 1.2), NAVY, true)
		_block(Vector3(1.72*s, 19.5, -43.5), Vector3(0.6, 3, 1), NAVY, true)
	$ExitGate.position = Vector3(0, 18, -42)
	$ExitGate.rotation.y = 0
	_rock_block(-4, 4, -44, -42, 1, FLOOR, 17)
	_rock_block(-4, 4, -45, -44, 5, NAVY, 17)
	_rock_block(-4, 4, -43, -42, 1.2, NAVY, 21)
	_jump_limit(_limits, Vector3(0, 37, -42.5), Vector3(8, 30, 1))


func _cases() -> void:
	var positions := [Vector3(-10,0,45),Vector3(11,0,45),Vector3(-26,0,25),Vector3(25,0,28),
			Vector3(-25,0,-23),Vector3(25,0,-23),Vector3(-9,0,-46),Vector3(15,6,-18),
			Vector3(-4,12,-16),Vector3(18,18,-16)]
	for i in positions.size():
		_crate("Crate%02d" % (i+1), positions[i], 1.6)


func _plinth(base: Vector3, radius: float, height: float) -> void:
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = height
	var centre := base + Vector3.UP*height/2
	_collision(centre, shape)
	_ring(centre, 2*radius, height, NAVY)
	for y in [0.2, height-0.2]:
		_ring(base + Vector3.UP*y, 2*radius+0.12, 0.33, GILT)
	if base.y > 0 or DisplayServer.get_name() == "headless":
		return
	# Submerged clock barrels: alternating brass teeth and enamel lozenges.
	var accent := TURQUOISE_COPPER if base.x > 0 else LACQUER
	_ring(base + Vector3.UP*0.56, 2*radius+0.09, 0.36, accent)
	_ring(base + Vector3.UP*(height-0.57), 2*radius+0.1, 0.14, COPING)
	for i in 32:
		var a := TAU*i/32.0
		var p := centre + Vector3.BACK.rotated(Vector3.UP, a)*radius
		_slat(p + Vector3.UP*(height/2-0.22), Vector3(0.28, 0.46, 0.39), BRASS, 0, 0, a)
		if i % 4 == 0:
			_jewel(p, height*0.28, a)
		elif i % 2 == 0:
			_slat(p, Vector3(0.27, height-1.42, 0.17), GILT, 0, 0, a)


func _ornaments() -> void:
	_crescent(Vector3(-48, 34, -56), 11, 0.53)
	_facade()
	_canopy()
	_walls_and_dials()
	_ceiling_lamps()
	_skyline()
	_exit_frame()


func _ceiling_lamps() -> void:
	# Shallow pendants. The stone and silk below catch a pool of warm
	# light in chime_floor, keeping the tower free of per-pixel lamps.
	var pane := Basis.from_scale(Vector3(0.34, 0.27, 0.15))
	for p: Vector3 in [Vector3(-10,11,0), Vector3(-17,11,-14), Vector3(8,17,-24),
			Vector3(-10,17,-17), Vector3(10,5,-11), Vector3(-10,5,-11)]:
		var centre := p+Vector3.DOWN*0.29
		for y in [-0.19, 0.19]:
			_ring(centre+Vector3.UP*y, 2.64, 0.11, GILT)
		for i in 20:
			var a := TAU*i/20
			var at := centre+Vector3.BACK.rotated(Vector3.UP,a)*1.24
			_glass.append([Transform3D(Basis(Vector3.UP,a)*pane, at), LAMP])
		_jewel(centre+Vector3.DOWN*0.38, 0.94)
		for i in 2:
			_halo(centre+Vector3.DOWN*0.21, i*PI/2, 6.7, 4.7, Color(HONEY, 0.53))


# A band of voussoirs, with a bright keystone. The doorways are recognisable
# from inside the winding room as well as from the plaza.
func _horseshoe(at: Vector3, yaw: float, accent: Color, radius := 5.0) -> void:
	var along := EAST.rotated(Vector3.UP, yaw)
	var up := Vector3.UP
	var out := Vector3.BACK.rotated(up, yaw)
	for s in [-1, 1]:
		var edge: Vector3 = at + along*(radius+0.20)*s
		_slat(edge + up*1.52, Vector3(0.52, 3.04, 0.38), accent, 0, 0, yaw)
		for height in [0.26, 2.85]:
			_slat(edge + up*height, Vector3(0.80, 0.26, 0.67), GILT, 0, 0, yaw)
	for i in range(-14, 15):
		var angle := PI*i/29.0
		var point := at + up*(3.0+cos(angle)*2.12) + along*(sin(angle)*(radius+0.2))
		var tangent := along*cos(angle)*(radius+0.2) - up*sin(angle)*2.12
		var turn := atan2(tangent.y, tangent.dot(along))
		var tint := COPING if i%2 else accent
		_slat(point, Vector3(0.11*tangent.length(), 0.58, 0.42), tint, turn, 0, yaw)
		_slat(point+out*0.23, Vector3(0.12*tangent.length(), 0.07, 0.04), HONEY, turn, 0, yaw)
	_jewel(at + up*5.12 + out*0.32, 1.24, yaw)


func _facade() -> void:
	# Splayed pilasters and two cap towers flank the astronomical dial.
	for s: int in [-1, 1]:
		var tint := LACQUER if s < 0 else TURQUOISE_COPPER
		var dx := 16.0*s
		_horseshoe(Vector3(10*s, 0, 15.18), 0, tint)
		_horseshoe(Vector3(10*s, 0, 13.82), PI, tint)
		_horseshoe(Vector3(22.13*s, 0, -12), s*PI/2, LACQUER)
		_horseshoe(Vector3(20.87*s, 0, -12), -s*PI/2, LACQUER)
		_slat(Vector3(dx, 15, 15.05), Vector3(10.4, 17.4, 0.15), NAVY)
		for x in [10.64, 13.42, 18.58, 21.36]:
			_slat(Vector3(x*s, 15, 15.21), Vector3(0.8, 18.82, 0.66), INDIGO_STONE)
			_slat(Vector3(x*s, 15, 15.55), Vector3(0.17, 18.47, 0.08), GILT)
			for y in [6.82, 18.78, 23.45]:
				_slat(Vector3(x*s, y, 15.32), Vector3(1.24, 0.44, 0.83), COPING)
		for y in [8.98, 13.30, 17.1, 21.26]:
			for offset in [-4.02, -0.75, 0.75, 4.02]:
				_window(Vector3(dx + offset, y, 15.19), 0)
		for y in [5.98, 11.31, 15.21, 19.15, 24.7]:
			_slat(Vector3(dx, y, 15.26), Vector3(12.1, 0.51, 0.77), tint)
			_slat(Vector3(dx, y+0.22, 15.33), Vector3(12.18, 0.12, 0.81), HONEY)
		_slat(Vector3(18.5*s, 2.71, 15.15), Vector3(5, 4.8, 0.39), NAVY)
		for j in [-1, 0, 1]:
			_window(Vector3(18.5*s + j*1.32, 2.80, 15.38), 0)
		_dome(Vector3(dx, 25.11, 14), 4.64)
		_slat(Vector3(dx, 24.85, 14), Vector3(11.9, 0.52, 4.42), NAVY)
		for i in 12:
			_slat(Vector3(dx - 5.5+i, 24.21, 15.38), Vector3(0.51, 0.65, 0.65), GILT)
		_jewel(Vector3(3.21*s, 2.52, 15.26), 1.32)
	# A peaked pediment rises above the dial. Open space behind the clock
	# keeps the brass movement visible from the hidden balcony.
	for i in 2:
		var s := -1 if i == 0 else 1
		var a := Vector3(10.1*s, 24.87, 14.52)
		var b := Vector3(0, 29.65, 14.52)
		_beam(a, b, 2.94, 1.22, NAVY)
		_beam(a+Vector3.UP*0.47, b+Vector3.UP*0.47, 3.05, 0.23, HONEY)
		for j in range(10):
			var h := 4.86 - j*0.47
			_slat(Vector3(s*(j+0.5), 24.5+h/2, 14.5), Vector3(1, h, 0.8), INDIGO_STONE)
	_slat(Vector3(0, 24.59, 14.5), Vector3(20, 0.36, 1.1), GILT)
	_jewel(Vector3(0, 26.45, 15.22), 2.37)
	_jewel(Vector3(0, 30.46, 14.55), 1.79)
	for j in range(-4, 5):
		_window(Vector3(j*0.99, 2.7, 15.04), 0)


func _canopy() -> void:
	# The bell's axle rests in these two pillars. An octagonal lantern
	# crowns the tower above an open arch.
	var centre := Vector3(0, 32, -22)
	for s: int in [-1, 1]:
		var top := centre + EAST*(s*11.0)
		_dome(top, 2.66)
		for i in range(12):
			var phi := TAU*i/12.0
			var axis := Vector3.BACK.rotated(Vector3.UP, phi)
			_slat(top+axis*1.99+Vector3.DOWN*7, Vector3(0.28, 12.52, 0.07), GILT, 0, 0, phi)
		for y in [19.25, 27.1, 29.88, 31.32]:
			var p := Vector3(11*s, y, -22)
			_ring(p, 4.36, 0.60, TURQUOISE_COPPER)
			_ring(p+Vector3.UP*0.29, 4.38, 0.11, HONEY)
	for i in range(-16, 17):
		var a := PI*i/33.0
		var p := centre + Vector3(11*sin(a), 5.8*cos(a)-1, 0)
		var twist := -atan2(5.8*sin(a), 11*cos(a))
		_slat(p, Vector3(1.12, 1.48, 2.61), INDIGO_STONE, twist)
		for s in [-1, 1]:
			_slat(p + Vector3(0,0,1.34*s), Vector3(1.09, 0.9, 0.19), COPING if i%2 else NAVY, twist)
	_ring(centre+Vector3.UP*5.36, 15.45, 0.62, NAVY)
	_ring(centre+Vector3.UP*5.66, 15.7, 0.18, HONEY)
	_ring(centre+Vector3.UP*7.7, 13.9, 4.02, INDIGO_STONE)
	for i in 24:
		var angle := TAU*i/24
		var at := centre + Vector3.BACK.rotated(Vector3.UP, angle)*6.97
		_window(at + Vector3.UP*7.73, angle)
	_dome(centre+Vector3.UP*9.72, 7.4)


func _walls_and_dials() -> void:
	# Reveals of coloured tiles continue inside. Glowing edges frame the
	# openings rather than putting invisible lights in the player's path.
	_horseshoe(Vector3(0, 0, -32.14), PI, TURQUOISE_COPPER)
	_horseshoe(Vector3(0, 0, -30.86), 0, TURQUOISE_COPPER)
	for s: int in [-1, 1]:
		for i in range(-4, 5):
			var z := i*4.74 - 9
			for y in [2.41, 8.59, 14.58]:
				if (y < 3 and absf(z+12) < 6.0) or (s > 0 and
						((y > 8 and y < 10 and absf(z-1.5) < 4.5) or (y>12 and z < -21))):
					continue
				_window(Vector3(22.02*s, y, z), s*PI/2)
				_window(Vector3(20.98*s, y, z), -s*PI/2)
		for height in [0.28, 4.66, 6.33, 10.77, 12.31, 16.63]:
			var h: float = height
			var pieces := [[-32,14]]
			if h < 5:
				pieces = [[-32,-17],[-7,14]]
			elif s > 0:
				pieces = [[-32,-2],[5,14]] if h < 12 else [[-32,-30],[-22,14]]
			for ends in pieces:
				var p := Vector3(21.5*s, h, (ends[0]+ends[1])*0.5)
				var span: float = ends[1]-ends[0]
				_slat(p, Vector3(1.2, 0.43, span), NAVY)
				_slat(p+Vector3.UP*0.16, Vector3(1.24, 0.09, span), HONEY)
			if h >= 5:
				_slat(Vector3(0, h, -31.5), Vector3(42, 0.4, 1.23), NAVY)
				_slat(Vector3(0, h+0.18, -31.5), Vector3(42, 0.09, 1.3), GILT)
		for y in [2.48, 8.65, 14.5]:
			for x in [7,10,13,16,19]:
				_window(Vector3(x*s, y, -30.97), 0)
				_window(Vector3(x*s, y, -32.03), PI)
		for level in [6, 12]:
			_jewel(Vector3(-20.81, level+2.6, -12+s*6), 1.5, PI/2)
	for x in [-31,31]:
		_rose(Vector3(x, 0, -8), 3.12, GILT)
	_rose(Vector3(0, 0, 25), 5.28, BRASS)


func _exit_frame() -> void:
	var centre := Vector3(0, 21.12, -42.57)
	for s: int in [-1, 1]:
		var side := centre+EAST*(3.3*s)
		_ring(side, 1.66, 7.52, INDIGO_STONE)
		_dome(side+Vector3.UP*3.76, 1.17)
		_jewel(side+Vector3.BACK*0.86, 0.97)
		for h in [-2.74, -1.27, 1.6, 3.25]:
			_ring(side+Vector3.UP*h, 1.92, 0.26, GILT)
	for i in range(-12,13):
		var a := PI*i/25
		var p := centre+Vector3(sin(a),cos(a),0)*3.3
		_slat(p, Vector3(0.49,0.82,1.4), COPING if i%2 else TURQUOISE_COPPER, -a)
	_jewel(centre+Vector3(0,3.35,0.82),1.98)
	for i in range(-3,4):
		_window(centre+Vector3(i*0.65,1.18,0.34),0)


func _skyline() -> void:
	var spires := []
	for i in 42:
		var angle := TAU*i/42
		var dir := Vector3.BACK.rotated(Vector3.UP,angle)
		var r := 4.7+2.4*sin(i*7.68)
		var top := dir*(92+21*cos(i*2.7))+Vector3.UP*(13+10*sin(i*3.37))
		_ring(top+Vector3.DOWN*21,2*r,42,INDIGO_STONE if i%3 else NAVY)
		_ring(top,2*r+0.6,0.71,TURQUOISE_COPPER)
		for h in [-5.37,0.41]:
			_ring(top+Vector3.UP*h,2*r+0.68,0.15,HONEY)
		for j in range(-3,4):
			var phi := angle + PI + j*PI/9.0
			var p := top+Vector3.BACK.rotated(Vector3.UP,phi)*r
			_window(p+Vector3.DOWN*2.61,phi)
		var size := Vector3(r*2.26,8+4.0*sin(i*1.89),r*2.26)
		spires.append([Transform3D(Basis.from_scale(size), top+Vector3.UP*(0.6+size.y/2)),
				TURQUOISE_COPPER if i%3 else LACQUER])
		_ring(top+Vector3.UP*(size.y+1),0.15,3.71,GILT)
		_jewel(top+Vector3.UP*(size.y+2.4),0.84,angle+PI)
	var cone := _drum(0.5)
	cone.top_radius = 0.015
	_batch(cone,spires)
