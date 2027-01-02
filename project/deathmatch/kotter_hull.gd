extends "res://deathmatch/trawler_mesh.gd"
## Playable version of the UK-46. Keep the beam-trawler's curved ends,
## but leave a rectangular midship opening for the machinery and fish hold.
## Rails, wires, the ladder and the running lights are fine enough to shoot past.
const LINE := -4.65
const AFT := -33.0
const FORE := 24.0
const BEAM := 10.0
# X, half-width, deck level, bow overhang from the waterline.
const FRAMES := [
	Vector4(-37, 6, 0, -0.8), Vector4(-36.5, 8, 0, -0.5),
	Vector4(-35.3, 9.4, 0, -0.25), Vector4(AFT, BEAM, 0, 0),
	Vector4(FORE, BEAM, 0, 0), Vector4(FORE, BEAM, 2, 0),
	Vector4(27, 9.6, 2, 0.6), Vector4(31, 8.6, 2, 1.4),
	Vector4(35, 6.7, 2, 2.4), Vector4(38, 4.1, 2, 3.2),
	Vector4(40, 1.5, 2, 4.0), Vector4(40.5, 0.15, 2, 4.1)]
var _wood := SurfaceTool.new()


# Bring one starboard brow closer to the botter for a faster return to battle.
static func brows(side: int) -> Array:
	return [-4, 12] if side == 1 else [-12, 12]


func fit(level) -> void:
	var visible := DisplayServer.get_name() != "headless"
	if visible:
		_wood.begin(Mesh.PRIMITIVE_TRIANGLES)
		_wood.set_material(level._materials[level.DECK])
		_wood.set_normal(Vector3.UP)
		_mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
		var enamel := StandardMaterial3D.new()
		enamel.vertex_color_use_as_albedo = true
		enamel.vertex_color_is_srgb = true
		enamel.cull_mode = BaseMaterial3D.CULL_DISABLED
		enamel.roughness = 0.58
		_mesh.set_material(enamel)
	for f: Vector4 in FRAMES:
		var x := f.x - f.w
		var frame := [Vector3(x*0.973,-8.25,f.y*0.66), Vector3(x,-6.8,f.y*0.92),
				Vector3(x,LINE,f.y), Vector3(f.x,f.z,f.y)]
		if not _stations.is_empty() and _stations[-1][3].x != f.x:
			_span(level, _stations[-1], frame, f.x == FORE, visible)
		_stations.append(frame)
	# Solid feet and sloping uprights stop shots. The outriggers clear both decks.
	for s: int in [-1,1]:
		var points := PackedVector3Array()
		for p in [Vector3(8,0,s*4.4),Vector3(5,20,s*2.7)]:
			for u in [-0.5,0.5]:
				for v in [-0.5,0.5]:
					points.append(p+Vector3(u,0,v))
		var shape := ConvexPolygonShape3D.new()
		shape.points = points
		level._collision(Vector3.ZERO, shape)
	if not visible:
		return
	var mirror := Vector3(1,1,-1)
	for end: Array in [_stations[0],_stations[-1]]:
		for i in 3:
			_plate(end[i], end[i+1], end[i+1]*mirror, end[i]*mirror, BLUE if i==2 else BOOT)
		_rail(end[3],end[3]*mirror,0.84)
	for s: int in [-1,1]:
		_registration(s,"UK-46")
		var gaps := brows(s)
		for pair in [[AFT,gaps[0]-1.95],[gaps[0]+1.95,gaps[1]-1.95],[gaps[1]+1.95,FORE]]:
			_rail(Vector3(pair[0],0,s*BEAM),Vector3(pair[1],0,s*BEAM),0.84)
		_tackle(s)
	_box(Vector3(5,20,0),Vector3(2.3,0.95,8.2),YELLOW)
	_spar(Vector3(5,20,0),Vector3(4,25,0),0.22,WHITE,0.1)
	_spar(Vector3(4.5,22.5,-4),Vector3(4.5,22.5,4),0.14,WHITE)
	_mesh.index()
	var shell := MeshInstance3D.new()
	shell.mesh = _wood.commit(_mesh.commit())
	level.add_child(shell)


func _span(level, a: Array, b: Array, open: bool, visible: bool) -> void:
	var hull := ConvexPolygonShape3D.new()
	var points := PackedVector3Array()
	var mirror := Vector3(1,1,-1)
	for line: Array in [a,b]:
		for i in (3 if open else 4):
			points.append(line[i])
			points.append(line[i]*mirror)
	hull.points = points
	level._collision(Vector3.ZERO,hull)
	if not visible:
		return
	_plate(a[0],b[0],b[0]*mirror,a[0]*mirror,BOOT)
	if not open:
		for vertex: Vector3 in [a[3],a[3]*mirror,b[3]*mirror,a[3],b[3]*mirror,b[3]]:
			_wood.add_vertex(vertex)
	for s: int in [-1,1]:
		var flip := Vector3(1,1,s)
		for j in 3:
			_plate(a[j]*flip,a[j+1]*flip,b[j+1]*flip,b[j]*flip,BLUE if j==2 else Color("8a3833"))
		for stripe in [[0.02,0.14,BOOT],[0.23,0.058,WHITE],[0.96,0.105,WHITE]]:
			var d := Vector3(0,0,s*0.022)
			_spar(a[2].lerp(a[3],stripe[0])*flip+d, b[2].lerp(b[3],stripe[0])*flip+d, stripe[1],stripe[2])
		if not open:
			_rail(a[3]*flip,b[3]*flip,0.84)


# Map the same registration strokes onto the enlarged bow plates.
func _skin(x: float, y: float, side: int) -> Vector3:
	return super(27.65 + (x-11.74)*1.02, y-0.045, side) + Vector3.BACK*side*0.055


func _tackle(s: int) -> void:
	var heel := Vector3(8,0,4.4*s)
	var head := Vector3(5,20,2.7*s)
	var pivot := Vector3(8,1.64,5.25*s)
	var tip := Vector3(15,24,13.4*s)
	_spar(heel, head,0.68,YELLOW,0.44)
	_spar(pivot,tip,0.46,YELLOW,0.28)
	_spar(pivot.lerp(tip,0.955),tip,0.34,RED)
	_spar(pivot-Vector3.UP*1.6,pivot,0.72,RED)
	_spar(head,tip,0.073,BOOT)
	_spar(head,Vector3(-10,5.1,s*5.5),0.057,STEEL)
	_spar(tip,Vector3(-11,5.2,s*5.6),0.061,BOOT)
	_spar(tip,Vector3(33,2,s*5.7),0.056,STEEL)
	_spar(head,Vector3(26,2,s*8),0.058,BOOT)
	_spar(pivot,head+Vector3.DOWN,0.072,STEEL)
	_spar(heel+Vector3.RIGHT,head+Vector3.RIGHT,0.065,YELLOW)
	for i in range(1,39):
		var p := heel.lerp(head,i/39.0)
		_spar(p,p+Vector3.RIGHT,0.058,YELLOW)
	_box(head + Vector3(0,-1.15,1.12*s),Vector3(0.94,1.35,0.88),BLUE)
	_rail(Vector3(4,20.44,s*3.94),Vector3(6,20.44,s*3.94),1.2)
	_rail(Vector3(5+s,20.44,3.94),Vector3(5+s,20.44,-3.94),1.2)
