@tool
extends "res://levels/moon_court.gd"
## Two separate palace courts. Nothing in the permanent architecture spans
## the drop. The central lanes meet the clock at the open edges of the stone.
const INDIGO := Color("24245b")
const TWILIGHT := Color("171940")
const VELVET := Color("762056")
const EMBROIDERY := Color("ffd288")
const MOONSTONE := Color("9cf3f6")
const TERRAZZO := preload("res://levels/throne_inlay.gdshader")
const COVER := [Vector2(9,-47), Vector2(22,-59), Vector2(31,-39), Vector2(35,-69)]
const SEAT := Vector3(0,0,-66)
var _silk := []


func _ready() -> void:
	_paving()
	_night()
	var mosaic := ShaderMaterial.new()
	mosaic.shader = TERRAZZO
	_materials[FLOOR] = mosaic
	_limits.collision_layer = 32
	_limits.collision_mask = 0
	add_child(_limits)
	_floors()
	for s: int in [-1, 1]:
		_loft(s)
		for point: Vector2 in COVER:
			_column(Vector3(s*point.x, 0, point.y), 2.2, 14)
	_throne()
	_exit_door()
	var cases := [Vector3(-12,0,60), Vector3(12,0,60), Vector3(-32,6,38), Vector3(32,6,38),
			Vector3(-16,0,-36), Vector3(16,0,-36), Vector3(-29,0,-68), Vector3(29,0,-68)]
	for i in cases.size():
		_crate("Crate%02d" % (i+1), cases[i], 1.6)
	if DisplayServer.get_name() == "headless":
		return
	_palace()
	_batch(BoxMesh.new(), _trim)
	_batch(_drum(0.5), _bands)
	var cloth := SphereMesh.new()
	cloth.radial_segments = 24
	cloth.rings = 12
	_batch(cloth, _silk)
	var lights := BoxMesh.new()
	_batch(lights, _glass)
	lights.material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var veil := QuadMesh.new()
	_batch(veil, _halos)
	var bloom := ShaderMaterial.new()
	bloom.shader = preload("res://levels/dream_glow.gdshader")
	veil.material = bloom


func _floors() -> void:
	_lower_floor(Rect2(-48,28,96,52), [Vector2(-39,74), Vector2(-31,74), Vector2(-15,74),
			Vector2(-15,63), Vector2(15,63), Vector2(15,74), Vector2(31,74), Vector2(39,74)],
			Rect2(-11,54,22,14), Gallery.Style.DREAM)
	_rock_block(-48, 48, -80, -28, 1, FLOOR, -1.0)
	for s: int in [-1, 1]:
		_rim(Vector3(-48,0,80*s), Vector3(48,0,80*s))
		for t: int in [-1, 1]:
			_rim(Vector3(t*48,0,28*s), Vector3(t*48,0,80*s))
		# The open faces and the lip of the boarding stone are flush with the paving.
		_slat(Vector3(0,-2.5,s*28.5), Vector3(96,4,1), TWILIGHT)
		for y in [-0.2, -0.5, -2.6, -3.4]:
			_slat(Vector3(0,y,s*28.08), Vector3(96,0.12,0.2), GILT)
		for i in range(-11,12):
			_jewel(Vector3(4*i,-1.7,s*28), 1.28, 0.0 if s < 0 else PI)


func _loft(s: int) -> void:
	var dye := VELVET if s < 0 else BLUE_TILE
	_rock_block(mini(24*s,42*s), maxi(24*s,42*s), 36, 56, 1, FLOOR, 5)
	_steps(Vector3(10*s,0,44), s*EAST, dye)
	_steps(Vector3(32*s,0,70), NORTH, dye)
	for run in [[24,36,42,36],[42,36,42,56],[42,56,36,56],
			[28,56,24,56],[24,56,24,48],[24,40,24,36]]:
		var a := Vector3(s*run[0],6,run[1])
		var b := Vector3(s*run[2],6,run[3])
		_guardrail(a, b, dye)
		_beam(a - Vector3.UP*0.49, b - Vector3.UP*0.49, 0.22, 0.86, INDIGO)
		for h in [0.12,0.78]:
			_beam(a - Vector3.UP*h, b - Vector3.UP*h, 0.24, 0.12, GILT)
	for x in [27,40]:
		for z in [38,54]:
			_column(Vector3(s*x,0,z), 1.4, 5)
	var sack := Vector3(s*39,6,49)
	_cylinder_body(sack, 2, 4)
	_sack(sack, 1.0, dye)
	_jewel(Vector3(32*s,8.3,36), 1.9)
	_slat(Vector3(32*s,7.22,36), Vector3(0.2,2.44,0.2), GILT)


func _cylinder_body(at: Vector3, radius: float, height: float) -> void:
	var solid := CylinderShape3D.new()
	solid.radius = radius
	solid.height = height
	_collision(at + Vector3.UP * (height / 2), solid)


func _column(at: Vector3, r: float, height: float) -> void:
	_cylinder_body(at, r, height)
	_ring(at + Vector3.UP * (height/2), 1.94*r, height, INDIGO)
	for side: int in [-1,1]:
		var edge := at if side == 1 else at + Vector3.UP*height
		for band in [[0.24,0.48,2.06,TWILIGHT],[0.52,0.12,2.08,EMBROIDERY],
				[0.75,0.34,2.0,VELVET],[1.0,0.16,2.02,GILT],[1.25,0.12,1.98,GILT]]:
			_ring(edge + Vector3.UP * (side * band[0]), band[2]*r, band[1], band[3])
	for i in 12:
		var yaw := TAU*i/12
		var point := at + Vector3.BACK.rotated(Vector3.UP,yaw) * r*0.964
		_slat(point + Vector3.UP*(height/2), Vector3(0.10,height-2.6,0.12), GILT, 0,0,yaw)
		if height > 6 and i%3 == 0:
			_jewel(point + Vector3.UP*3.1, 1.44, yaw)
			_jewel(point + Vector3.UP*10.9, 1.44, yaw)
	if height > 6:
		_dome(at + Vector3.UP*height, 2.29)


func _exit_door() -> void:
	$ExitGate.position = Vector3(0,0,-77)
	$ExitGate.rotation.y = 0
	for s: int in [-1,1]:
		_block(Vector3(s*3,2.7,-77.5), Vector3(3.2,5.4,2), INDIGO, true)
		_block(Vector3(s*1.78,1.5,-78.75), Vector3(0.74,3,1.5), TWILIGHT, true)
		_jewel(Vector3(s*2.8,2.8,-76.38), 1.54)
		_jewel(Vector3(s*4.62,2.8,-77.5), 1.54, s*PI/2)
	_block(Vector3(0,4.2,-77.5), Vector3(2.8,2.4,2), INDIGO, true)
	_block(Vector3(0,1.55,-79.48), Vector3(4.4,3.1,0.5), TWILIGHT, true)
	_jump_limit(_limits, Vector3(0,17,-77.5), Vector3(9,24,2))
	for y in [3.23,4.9,5.5]:
		_slat(Vector3(0,y,-77.5), Vector3(9.3,0.19,2.3), GILT)


func _throne() -> void:
	_block(SEAT + Vector3.UP, Vector3(9,2,6), TWILIGHT, true)
	_block(SEAT + Vector3(0,6,-2.3), Vector3(9,8,1.4), INDIGO, true)
	for s: int in [-1,1]:
		_block(SEAT + Vector3(s*3.7,3,0.55), Vector3(1.6,2,4.9), INDIGO, true)


func _pillow(at: Vector3, size: Vector3, dye: Color, rotation := Basis.IDENTITY) -> void:
	_silk.append([Transform3D(rotation.scaled_local(size),at), dye])


func _sack(at: Vector3, size: float, dye: Color) -> void:
	# Round cloth body, gathered collar, gold cord and a folded mouth.
	_pillow(at + Vector3.UP*1.50*size, Vector3(3.96,4.35,3.98)*size, CREAM)
	for i in 10:
		var yaw := TAU*i/10
		var point := at + Vector3.BACK.rotated(Vector3.UP,yaw)*size
		var axis := Basis(Vector3.UP,yaw)
		_pillow(point + Vector3.UP*2.35*size, Vector3(0.81,2.95,0.81)*size,
				CREAM.darkened(0.10), axis * Basis(Vector3.RIGHT,-0.56))
		_pillow(point + Vector3.UP*4.04*size, Vector3(0.86,1.58,0.96)*size, CREAM,
				axis * Basis(Vector3.RIGHT,0.92))
	_ring(at + Vector3.UP * 1.58*size, 4.01*size, 0.51*size, dye)
	for h in [1.32,1.81]:
		_ring(at + Vector3.UP*h*size, 4.03*size, 0.06*size, GILT)
	_ring(at + Vector3.UP*3.51*size, 1.95*size, 0.42*size, dye)
	_ring(at + Vector3.UP*3.54*size, 2.0*size, 0.10*size, HONEY)
	for s: int in [-1,1]:
		_jewel(at + Vector3(0,1.6,s*2.03)*size, 1.24*size, 0.0 if s > 0 else PI)
		_jewel(at + Vector3(s*2.03,1.6,0)*size, 1.24*size, s*PI/2)


func _regalia() -> void:
	# A high fluted shell and quilted velvet back behind the sleeping king.
	var centre := SEAT + Vector3(0,9.9,-2.36)
	for i in range(-10,11):
		var angle := i*0.15
		var spoke := Vector3.UP.rotated(Vector3.BACK,angle)
		var length := 5.85-absf(i)*0.16 + (0.32 if i%2 == 0 else -0.15)
		_slat(centre + spoke * length*0.5, Vector3(0.84,length,0.9), INDIGO, angle)
		_slat(centre + spoke * (length-0.1), Vector3(0.84,0.43,1.04), GILT, angle)
		_slat(centre + spoke * length*0.52 + Vector3.BACK*0.52,
				Vector3(0.08,length,0.14), EMBROIDERY, angle)
		if i%2 == 0:
			_jewel(centre + spoke * (length+0.24), 0.92)
	_pillow(centre + Vector3.BACK*0.63, Vector3(8.18,7.88,1.4), GILT)
	_pillow(centre + Vector3.BACK*0.73, Vector3(7.81,7.51,1.32), VELVET)
	_slat(SEAT + Vector3(0,5.97,-1.23), Vector3(7.5,8,0.92), VELVET)
	for row in 9:
		for col in range(-3,4):
			if row >= 7 and abs(col)>1:
				continue
			var x := col*0.99 + (0.28 if row%2 else -0.28)
			var point := SEAT + Vector3(x,3.73+row*0.99,-0.78)
			_pillow(point, Vector3(1.11,1.17,0.53), VELVET.lightened(0.05))
			_slat(point + Vector3.BACK*0.27,Vector3(0.15,0.15,0.1), EMBROIDERY, PI/4)
	_jewel(SEAT + Vector3(0,11.86,-0.2), 3.08)
	_pillow(SEAT + Vector3(0,2.13,0.59), Vector3(7.36,1.56,5.36), VELVET)
	for y in [0.27,0.59,1.73,2.08]:
		_slat(SEAT + Vector3.UP*y, Vector3(9.16,0.16,6.14), GILT)
	for i in range(-4,5):
		_slat(SEAT + Vector3(i*0.96,1.12,3.05), Vector3(0.52,0.52,0.25), HONEY, PI/4)
	for s: int in [-1,1]:
		var arm := SEAT + Vector3(3.72*s,0,0.57)
		_slat(arm + Vector3.UP*3.97, Vector3(1.84,0.26,5.14), GILT)
		_pillow(arm + Vector3.UP*4.16, Vector3(1.68,0.92,5.21), VELVET)
		_jewel(arm + Vector3(0,3.05,2.54),1.53)
		var post := SEAT + Vector3(4.14*s,0,-1.83)
		_ring(post + Vector3.UP*6, 0.86, 8, BRASS)
		for h in [4.1,4.6,9.7,10.05]:
			_ring(post + Vector3.UP*h, 1.08, 0.2, HONEY)
		_pillow(post + Vector3.UP*10.64, Vector3.ONE*1.14, EMBROIDERY)


func _palace() -> void:
	_regalia()
	var moon := Vector3(-3,32,-99)
	_crescent(moon, 10.2, 0.53)
	_jewel(moon + Vector3(3.75,0.9,0), 4.15)
	for s: int in [-1,1]:
		_palace_wing(s)
		_balcony(s)
		_sky_palace(s)


# Beyond the rail, paired rows of embroidered swags trace the shape of the throne.
func _palace_wing(s: int) -> void:
	var tower := Vector3(s*14,0,-88)
	_ring(tower + Vector3.UP*7, 11.6, 30, INDIGO)
	_dome(tower + Vector3.UP*22, 6.1)
	for y in [0.26,1.15,7.4,14.4,20.86,21.67]:
		_ring(tower + Vector3.UP*y, 12.41, 0.59, VELVET)
		_ring(tower + Vector3.UP*(y + 0.34), 12.48, 0.11, GILT)
	for i in range(-4,5):
		var yaw := i*0.42
		var point := tower + Vector3.BACK.rotated(Vector3.UP,yaw)*5.90
		for h in [4.1,10.8,17.4]:
			_window(point + Vector3.UP*h, yaw)
		_slat(point + Vector3.UP*11 + EAST.rotated(Vector3.UP,yaw)*1.13,
				Vector3(0.18,22,0.19), HONEY, 0,0,yaw)
	# The tall wall stops at the foot of the towers. The moon stays in open sky.
	_slat(Vector3(29*s,3,-92), Vector3(40,23,5), TWILIGHT)
	for h in [0.5, 6.6,13.8]:
		_slat(Vector3(29*s,h,-89.4), Vector3(40,0.87,1.2), INDIGO)
		_slat(Vector3(29*s,h+0.38,-88.8), Vector3(40,0.18,0.33), GILT)
	for i in 12:
		var x := (21.5 + 2.15*i)*s
		_window(Vector3(x,9.96,-89.48), 0)
		_window(Vector3(x,3.8,-89.48), 0)
	# Folded outer drapes and braided tiebacks forming two scallops.
	for i in 19:
		var t := i/18.0
		var axis := Vector3((1.0+t*11.4)*s,14.28+6.32*t-3.1*sin(t*PI),-86.5)
		var dip := 1.94 + sin(t*PI)*2.77
		var tint := VELVET.lightened(0.1) if i%2 else VELVET
		_slat(axis + Vector3.DOWN*dip*0.5, Vector3(0.76,dip,0.32 if i%2 else 0.68), tint)
		_slat(axis + Vector3.DOWN*dip, Vector3(0.76,0.23,0.77), GILT)
		if i%3 == 0:
			_jewel(axis + Vector3.DOWN*(dip+0.56), 0.81)
	_slat(Vector3(0,5,-87), Vector3(26,12,2), INDIGO)
	for row in [2.4,6.7]:
		for i in range(1,5):
			_window(Vector3(i*2.7*s,row,-85.98),0)


func _balcony(s: int) -> void:
	# Sacks of sleep sand on the hoist. None of the hanging cloth is in reach.
	var dye := VELVET if s < 0 else BLUE_TILE
	var base := Vector3(39*s,0,49)
	_ring(base + Vector3.UP*12.18, 0.06, 3.9, GILT)
	_slat(Vector3(37.8*s,14,46), Vector3(0.49,0.41,18.3), GILT)
	_slat(Vector3(39*s,14,49), Vector3(3.8,0.52,0.7), TWILIGHT)
	for z in [38,54]:
		var post := Vector3(40*s,0,z)
		_ring(post + Vector3.UP*10.34, 0.83, 8.67, INDIGO)
		_beam(post + Vector3.UP*14.10, Vector3(23*s,14.10,z), 0.59,0.34,GILT)
		for y in [6.8,13.5,14.13]:
			_ring(post + Vector3.UP*y, 1.16, 0.24, EMBROIDERY)
		_jewel(post + Vector3.UP*15,1.66)
		for i in 16:
			var arc := i/15.0
			var h := 1.23 + 1.07*sin(arc*PI)
			var p := Vector3((23.67+i*1.03)*s,14.07,z)
			_slat(p + Vector3.DOWN*h/2, Vector3(1.05,h,0.19 if i%2 else 0.36),
					dye.lightened(0.06) if i%2 else dye)
			_slat(p + Vector3.DOWN*h, Vector3(1.06,0.16,0.45), GILT)
			if i in [3,7,11]:
				_jewel(p + Vector3.DOWN*(h+0.46), 0.83)
	for i in 3:
		var line := Vector3((26.28+i*4.44)*s,0,46)
		_slat(line + Vector3.UP*13.9, Vector3(0.26,0.36,16.3), TWILIGHT)
		_ring(line + Vector3.UP*12.8,0.066,2.1,BRASS)
		_sack(line + Vector3.UP*9.36, 0.61, dye)
	for i in range(-2,3):
		_sack(Vector3(51*s,-0.5,47.0+i*5.7), 1.24, dye)


func _sky_palace(s: int) -> void:
	# Varied distant silhouettes on the two sides. Floating palaces outside
	# the abyss share no collisions with the player or with sand in flight.
	for p: Vector3 in [Vector3(45,19,-89), Vector3(60,12,-60), Vector3(68,23,-25),
			Vector3(81,8,-2), Vector3(54,17,31), Vector3(66,12,62), Vector3(30,18,91)]:
		var at := Vector3(p.x*s,p.y,p.z)
		var wide := 5.2 + sin(p.z)*1.62
		_ring(at + Vector3.DOWN*32, wide*2, 64, INDIGO)
		for h in [0.42, 4.12, 9.79]:
			_ring(at + Vector3.DOWN*h, wide*2.17, 0.51, VELVET)
			_ring(at + Vector3.DOWN*(h-0.31), wide*2.19, 0.11, GILT)
		_ring(at + Vector3.UP*3.48, wide*1.73, 6.98, TWILIGHT)
		_ring(at + Vector3.UP*7, wide*1.89, 0.53, GILT)
		for i in 9:
			var yaw := -s*PI/2 + i*0.41 - 1.64
			var ray := Vector3.BACK.rotated(Vector3.UP,yaw)
			_window(at + ray*wide*0.87 + Vector3.UP*3.49, yaw)
			_window(at + ray*wide + Vector3.DOWN*2.08, yaw)
		_pillow(at + Vector3.UP*7, Vector3(wide*1.76,wide*2.27,wide*1.76), BLUE_TILE)
		_ring(at + Vector3.UP*(8.4+wide), 0.13, 4.2, GILT)
		_jewel(at + Vector3.UP*(10.52+wide), 1.15)
