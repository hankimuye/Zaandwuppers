extends "res://deathmatch/urk_arena.gd"
## Kotter. Oversized, moored beam trawler with a round trip to a second boat.
## The host and guests instantiate identical hulls, stairs and boarding ramps.
const Hull := preload("kotter_hull.gd")
const Hold := preload("kotter_hold.gd")
const Bridge := preload("kotter_bridge.gd")
const BoardingBotter := preload("boarding_botter.gd")
const Pool := preload("res://levels/swim_volume.gd")
const LINE := Hull.LINE
const SEABED := -14.5
const DECK := Color("ac7346")
const BLUE := Color("144ba2")


func _ready() -> void:
	level_id = &"kotter"
	revision = 2
	_light()
	_paving()
	var planks := ShaderMaterial.new()
	planks.shader = preload("kotter_deck.gdshader")
	_materials[DECK] = planks
	_edge.collision_layer = 32
	_edge.collision_mask = 0
	add_child(_edge)
	add_child(_quarter)
	_sea_room()
	Hull.new().fit(self)
	Hold.new().fit(self)
	Bridge.new().build(self)
	_working_deck()
	BoardingBotter.new().build(self)
	_places()
	if DisplayServer.get_name() != "headless":
		_shoreline()
		_batch(BoxMesh.new(), _trim)
		_batch(_drum(0.5), _bands)


func _places() -> void:
	starts = [Vector3(30,2.01,0), Vector3(-29,0.01,7), Vector3(-29,0.01,-7),
			Vector3(-23,4.01,-2.8), Vector3(-23,0.01,2.8), Vector3(-4,0.01,0),
			Vector3(12,0.01,7), Vector3(19,0.01,-8), Vector3(-26,-3.99,-5.7),
			Vector3(-15,-3.99,6.6), Vector3(-3,-3.99,-6.5), Vector3(11,-3.99,0)]
	pickups = {2: Vector3(4,0,-1), 3: Vector3(6,-4,0), 4: Vector3(-3,0,4),
			5: Vector3(26.5,2,4.6), 6: Vector3(-19,4,0),
			7: Vector3(-15.75,4,6.5)}
	_weapon_marks()
	bonuses = {SHIELD_ID: Vector3(-9,-4,0), POWER_ID: BoardingBotter.POWER}
	for at in [Vector3(-16.5,0,3.4), Vector3(-33,0,3.8), Vector3(-1,0,-7.2),
			Vector3(28.5,2,-7.3), Vector3(-22,-4,-6), Vector3(10,-4,6.75)]:
		_station(at)


func spawn_yaw(at: Vector3) -> float:
	if at == starts[6]:
		return PI*0.43
	if at == starts[7]:
		return -PI*0.72
	if at == starts[1] or at == starts[2]:
		return -PI/2
	return PI/2 if at.x > 0 else -PI/2


func _sea_room() -> void:
	add_child(Pool.new().setup(Vector3(-56,SEABED-0.1,-28), Vector3(56,LINE,49),false))
	var bottom := BoxShape3D.new()
	bottom.size = Vector3(220, 1, 210)
	_collision(Vector3(0, SEABED-0.5, 10.5), bottom)
	# The buoy line encloses both the dive under the keel and the highest boost.
	for s: int in [-1,1]:
		_limit(Vector3(s*56,0,10.5), Vector3(0.25,74,77.25))
		_limit(Vector3(0,0,10.5+s*38.5),Vector3(112,74,0.25))
		for x in Hull.brows(s):
			_boarding_ramp(x,s)
		_slat(Vector3(0, LINE+0.12, 10.5+s*38.5), Vector3(112, 0.1, 0.1), SUN)
		_slat(Vector3(s*56, LINE+0.12, 10.5), Vector3(0.1, 0.1, 77), SUN)
		for j in range(-56,57,8):
			_buoy(Vector3(j,LINE,10.5+s*38.5))
		for j in range(-4,5):
			_buoy(Vector3(s*56,LINE,10.5+8*j))


func _limit(at: Vector3, size: Vector3) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position = at+Vector3.UP*20
	_edge.add_child(collider)


func _buoy(at: Vector3) -> void:
	# Mark the same limit for divers with mooring lines and sinkers.
	var drop := LINE - SEABED
	_ring(at + Vector3.DOWN*drop*0.5, 0.088, drop, Color("cda46b"))
	_ring(at + Vector3.DOWN*(drop-0.21), 0.82, 0.42, TAR)
	_ring(at,0.86,0.72,EMBER)
	_ring(at+Vector3.UP*0.4,0.78,0.22,WHITEWASH)
	_ring(at+Vector3.UP*0.64,0.32,0.4,EMBER)


func _boarding_ramp(x: float, side: int) -> void:
	var top := Vector3(x,0,side*10)
	var run := Vector3(0,-7.35,side*10.4)
	var points := PackedVector3Array()
	for s: int in [-1,1]:
		for offset: Vector3 in [Vector3.ZERO,run]:
			var p := offset + Vector3.RIGHT*s*1.85
			points.append(p)
			points.append(p+Vector3.DOWN*0.33)
		var pin := top + Vector3.RIGHT*s*1.95
		_ring(pin,0.26,2.5,TAR)
		_ring(pin+Vector3.UP*1.3,0.32,0.48,SUN)
		_lifebuoy(pin+Vector3(0,0.74,side*0.17),0.49)
	var ramp := ConvexPolygonShape3D.new()
	ramp.points = points
	_collision(top,ramp)
	for i in 32:
		var step := top + run*(i+0.5)/32
		_slat(step+Vector3.DOWN*0.165, Vector3(3.7,0.33,0.325), OAK.lightened(0.05*(i%2)))
		for s: int in [-1,1]:
			_slat(step+Vector3(s*1.64,0.01,0),Vector3(0.33,0.045,0.325), SUN if i%4 else TAR)


func _working_deck() -> void:
	# Leave the centre open to cross from the cabin to the forward hatch.
	_slat(Vector3(24,1,0),Vector3(0.16,2,19.98),BLUE)
	_slat(Vector3(24,1.9,0),Vector3(0.21,0.2,20),WHITEWASH)
	for s: int in [-1,1]:
		_fore_stair(5.8*s)
		_block(Vector3(8,0.82,s*4.86),Vector3(1.86,1.64,2.54),BLUE,true)
		_slat(Vector3(8,1.56,s*4.86),Vector3(1.91,0.18,2.59),SUN)
		_reel(Vector3(31,2,4.1*s),TEAL)
		_reel(Vector3(-34.2,0,s*6),BLUE)
		_reel(Vector3(4.5,0,5.4*s),EMBER)
		var bollard := CylinderShape3D.new()
		bollard.radius = 0.47
		bollard.height = 1.12
		_collision(Vector3(36,2.56,s*2.6),bollard)
		_ring(Vector3(36,2.5,s*2.6),0.88,1,TAR)
		_ring(Vector3(36,3.05,s*2.6),1.2,0.14,WHITEWASH)
	_cargo(0.5,4.5,true)
	_cargo(1.5,-4.4,false)
	_cargo(18.9,0,true)
	_reel(Vector3(-10,0,-1.85),BLUE)
	_reel(Vector3(-9,0,1.85),TEAL)


func _fore_stair(z: float) -> void:
	var foot := Vector3(20,0,z)
	var rise := Vector3(4,2,0)
	var points := PackedVector3Array()
	for s: int in [-1,1]:
		var edge := Vector3.BACK*s*1.7
		points.append(edge)
		points.append(edge+rise)
		points.append(edge+Vector3.RIGHT*4)
	var ramp := ConvexPolygonShape3D.new()
	ramp.points = points
	_collision(foot,ramp)
	_stairway(foot,rise)
	for i in 10:
		var height := (i+1)*0.2
		var p := foot+Vector3.RIGHT*(i+0.5)*0.4
		_tread(p, Vector3.RIGHT, Vector3(0.4,0,3.4), height, BLUE, WHITEWASH)
		for s in [-1,1]:
			_slat(p+Vector3(0,height+0.012,s*1.53),Vector3(0.4,0.04,0.31),SUN)


func _seabed() -> void:
	# Continue the bed into a distant underwater background behind the buoys.
	# The whole enclosure stays within camera range from either swim limit.
	var sand := ShaderMaterial.new()
	sand.shader = preload("kotter_seabed.gdshader")
	sand.set_shader_parameter("seabed", SEABED)
	sand.set_shader_parameter("waterline", LINE)
	var bed := _block(Vector3(0, SEABED-0.5, 0), Vector3(180, 1, 164), TAR)
	bed.material_override = sand
	var centre := 0.5 * (LINE + SEABED)
	for side in [-1, 1]:
		var north := _block(Vector3(0, centre, side * 72), Vector3(162, LINE-SEABED, 1), TAR)
		var east := _block(Vector3(side * 80, centre, 0), Vector3(1, LINE-SEABED, 146), TAR)
		north.material_override = sand
		east.material_override = sand


func _shoreline() -> void:
	_seabed()
	var water := ShaderMaterial.new()
	water.shader = preload("kotter_sea.gdshader")
	var sea := PlaneMesh.new()
	sea.size = Vector2(1800,1800)
	sea.material = water
	var surface := MeshInstance3D.new()
	surface.name = "SeaSurface"
	surface.mesh = sea
	surface.position.y = LINE
	surface.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(surface)
	Botter.fit_water(surface, [$Botter])
	_quarter.position.y = -2.95
	# Carry the quay down to the sand. The houses used to float above the bottom.
	var height := -2.925 - SEABED
	_slat(Vector3(0, SEABED + height/2, -85), Vector3(195, height, 30), Color("284b54"))
	for x in range(-96, 97, 6):
		_slat(Vector3(x, SEABED + height/2, -69.85), Vector3(0.52, height, 0.66), TAR)
		_slat(Vector3(x, -3.4, -69.85), Vector3(0.54, 0.38, 0.68), WHITEWASH)
	_slat(Vector3(0,-3.16,-85),Vector3(195,0.53,30),JADE)
	for j in range(-15,16):
		if j in [5,6,7]:
			continue
		_quarter.home(j*6,-80,16+j,false,true)
		if j%4==0:
			_quarter.linden(Vector3(j*6,0,-73))
	var tower := Lighthouse.new()
	tower.position = Vector3(36,-2.95,-77)
	add_child(tower)
	_quarter.cutter(-40,-53,45,-0.2,29,true)
	_quarter.cutter(78,15,45,1.75,33,true)
	_quarter.finish()
