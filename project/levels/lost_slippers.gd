@tool
extends "res://levels/moon_court.gd"
## A moonlit workshop with a measuring table, a spool bridge, and a return
## through the dye cellar. All three circuits work before matching the shoes.
const DAMASK := Color("bd375d")
const LAGOON := Color("14979f")
const MAUVE := Color("73468e")
const CHERRY := Color("632b3a")
const IVORY := Color("fff0cb")
const SILVER := Color("c2d2ef")
const VELVET := Color("362146")
const CLOTH := preload("res://levels/slipper_floor.gdshader")


func _ready() -> void:
	_paving()
	_night()
	var runner := ShaderMaterial.new()
	runner.shader = CLOTH
	_materials[FLOOR] = runner
	_limits.collision_layer = 32
	_limits.collision_mask = 0
	add_child(_limits)
	_foundations()
	_workbench()
	_buttons()
	_supplies()
	if DisplayServer.get_name() != "headless":
		_loft()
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


func _foundations() -> void:
	_lower_floor(Rect2(-48,-52,96,104), [
			Vector2(42,36), Vector2(42,28), Vector2(42,14), Vector2(31,14),
			Vector2(31,-14), Vector2(42,-14), Vector2(42,-28), Vector2(42,-36)],
			Rect2(24,-9,16,18), Gallery.Style.DREAM)
	_rim(Vector3(-48,0,52), Vector3(48,0,52))
	# Keep the railing under the door but leave a clear way out upstairs.
	_guardrail(Vector3(-48,0,-52), Vector3(48,0,-52), SLATE)
	_jump_limit(_limits, Vector3(0,2.7,-52), Vector3(96,5.4,0.2))
	_rock_block(-39,39,-52,-34,1,FLOOR,5)
	_rock_block(-20,20,-3,5,1,FLOOR,5)
	_guardrail(Vector3(-20,6,-34), Vector3(20,6,-34), MAUVE)
	for z in [-3,5]:
		_guardrail(Vector3(-20,6,z), Vector3(20,6,z), MAUVE)
		for s in [-1,1]:
			_column(18*s,z)
	for s: int in [-1,1]:
		var inner := 20*s
		var outer := 39*s
		var accent := LAGOON if s < 0 else DAMASK
		_rim(Vector3(48*s,0,52), Vector3(48*s,0,-52))
		_rim(Vector3(48*s,0,-52), Vector3(4*s,0,-52))
		_column(21*s,-34)
		_rock_block(mini(inner,outer),maxi(inner,outer),-34,15,1,FLOOR,5)
		_steps(Vector3(26*s,0,29),NORTH,accent)
		_steps(Vector3(6*s,0,-23),EAST*s,accent)
		_guardrail(Vector3(outer,6,15), Vector3(outer,6,-52), accent)
		_guardrail(Vector3(outer,6,-52), Vector3(4*s,6,-52), MAUVE)
		_guardrail(Vector3(outer,6,15), Vector3(30*s,6,15), accent)
		_guardrail(Vector3(inner,6,15), Vector3(22*s,6,15), accent)
		for span in [[-34,-27],[-19,-3],[5,15]]:
			_guardrail(Vector3(inner,6,span[0]), Vector3(inner,6,span[1]), accent)
		_fascia(Vector3(inner,5.5,15), Vector3(outer,5.5,15),accent)
		for z in [-34,-3,5]:
			_fascia(Vector3(0,5.5,z), Vector3(inner,5.5,z),MAUVE)
		for x in [inner,outer]:
			_fascia(Vector3(x,5.5,-34), Vector3(x,5.5,15),accent)
		for z in [-15,8]:
			_lantern(Vector3(22*s,4.32,z))
		_block(Vector3(2.7*s,7.5,-52.6), Vector3(2.6,3,1.2), VELVET,true)
		_block(Vector3(1.72*s,7.5,-53.5), Vector3(0.6,3,1), VELVET,true)
		_lantern(Vector3(1.97*s,8.48,-51.7))
	$ExitGate.position = Vector3(0,6,-52)
	$ExitGate.rotation.y = 0
	_rock_block(-4,4,-54,-52,1,FLOOR,5)
	_rock_block(-4,4,-55,-54,5,MAUVE,5)
	_rock_block(-4,4,-53,-52,1.2,VELVET,9)
	_jump_limit(_limits, Vector3(0,25,-52.5), Vector3(8,30,1))


func _column(x: int, z: int) -> void:
	var core := CylinderShape3D.new()
	core.height = 5
	core.radius = 0.88
	var base := Vector3(x,0,z)
	_collision(base+Vector3.UP*2.5,core)
	_ring(base+Vector3.UP*2.5,1.48,5,CHERRY)
	for end in [0.0,3.8]:
		_ring(base+Vector3.UP*(end+0.6),1.75,1.2,MAUVE)
		for line in [0.1,0.33,1.1]:
			_ring(base+Vector3.UP*(end+line),1.82,0.11,HONEY)


func _fascia(start: Vector3, finish: Vector3, paint: Color) -> void:
	for band in [[0,0.88,CHERRY],[0,0.49,paint],[-0.3,0.08,HONEY],[0.3,0.08,HONEY]]:
		var lift: Vector3 = Vector3.UP*band[0]
		_beam(start+lift,finish+lift,0.06+0.01*(1.0-band[1]),band[1],band[2])
	var count := roundi(start.distance_to(finish)*0.5)
	for i in count:
		var dot := start.lerp(finish,(i+0.5)/count)
		_slat(dot,Vector3(0.25,0.25,0.25),GILT,PI/4)


func _buttons() -> void:
	# Two low drawers in a button cabinet leave a single crawl slot between them.
	_rock_block(-48,-47,-2,2,4.7,VELVET)
	_rock_block(-47,-38,-2,2,3.56,CHERRY,1.14)
	for z in [-4.5,4.5]:
		_block(Vector3(-43,2.35,z),Vector3(10,4.7,5),CHERRY,true)
		for y in [0.57,1.74,2.92,4.07]:
			_slat(Vector3(-37.96,y,z),Vector3(0.12,1.05,4.72),MAUVE)
			_slat(Vector3(-37.88,y,z),Vector3(0.09,0.84,4.43),VELVET)
			_slat(Vector3(-37.8,y,z),Vector3(0.12,0.68,4.20),DAMASK)
			_slat(Vector3(-37.7,y,z),Vector3(0.31,0.24,0.99),HONEY)
	for z in [-6.91,-2.02,2.02,6.91]:
		_slat(Vector3(-37.91,2.35,z),Vector3(0.21,4.7,0.14),GILT)
	for y in [1.32,4.5]:
		_slat(Vector3(-37.91,y,0),Vector3(0.18,0.19,14.18),HONEY)
	_jewel(Vector3(-37.91,2.81,0),1.91,PI/2)
	_halo(Vector3(-37.83,0.58,0),PI/2,4.7,1.62,Color(0,1.0,1.0,0.59))
	_lantern(Vector3(-45,0.51,-1.69))


func _supplies() -> void:
	for s in [-1,1]:
		_crate(&"Silk" if s < 0 else &"Lace", Vector3(s*9,0,39),1.6)
		_crate(&"Satin" if s < 0 else &"Velvet", Vector3(s*36,0,25),1.6)
		_crate(&"Shears" if s < 0 else &"Thread", Vector3(s*27,0,-9),1.6)
		_crate(&"Buckle" if s < 0 else &"Sole", Vector3(s*22,0,-46),1.6)
		_crate(&"Needle" if s < 0 else &"Pin", Vector3(s*35,6,-4),1.6)


func _workbench() -> void:
	_spool(Vector3(0,0,25),4.0,4.2,DAMASK)
	for s in [-1,1]:
		var warm := DAMASK if s>0 else LAGOON
		var cool := LAGOON if s>0 else DAMASK
		_spool(Vector3(14*s,0,16),2.5,2.75,cool)
		_spool(Vector3(14*s,0,-9),2.5,2.2,warm)
		_spool(Vector3(34*s,0,10),2.5,5,cool)
		_spool(Vector3(34*s,0,-18),2.5,5,warm)
		_spool(Vector3(34*s,0,-44),2.5,3.2,cool)
		_spool(Vector3(11*s,0,-40),2.5,5,MAUVE)
		_spool(Vector3(34*s,6,9),2.5,2.1,warm)
		_spool(Vector3(34*s,6,-14),2.5,3.9,cool)
		_spool(Vector3(32*s,6,-31),2.5,2.4,warm)
		_spool(Vector3(15*s,6,-46),2.5,2.9,MAUVE)


func _spool(base: Vector3, radius: float, height: float, colour: Color) -> void:
	var hull := CylinderShape3D.new()
	hull.radius = radius
	hull.height = height
	_collision(base+Vector3.UP*height/2,hull)
	var diameter := radius*2
	var end := minf(0.32,height*0.1)
	for y in [end/2,height-end/2]:
		_ring(base+Vector3.UP*y,diameter,end,PINE)
		_ring(base+Vector3.UP*y,diameter+0.06,end*0.32,GILT)
	var n := ceili((height-2*end)*6)
	var pitch := (height-2*end)/n
	for i in n:
		var thread := colour.lightened(0.15 if i%4 == 2 else 0.04*(i%3))
		_ring(base+Vector3.UP*(end+pitch*(i+0.5)),diameter*(0.92+0.004*(i%3)),pitch,thread)
	for s in [1,-1]:
		var tilt: float = s*(height-2*end)*0.7/diameter
		var basis := Basis(Vector3.BACK,tilt).scaled_local(Vector3(diameter*0.97,0.12,diameter*0.97))
		_bands.append([Transform3D(basis,base+Vector3.UP*height/2),colour.lightened(0.26)])
	var top := base+Vector3.UP*height
	_ring(top,diameter*0.77,0.022,IVORY)
	_ring(top,diameter*0.68,0.025,colour)
	_ring(top,diameter*0.39,0.038,BRASS)
	_ring(top,diameter*0.28,0.046,OIL)


func _loft() -> void:
	_crescent(Vector3(-32,30,-72),11.5,0.68)
	# Tilt a sewing needle into the central bobbin. Its eye catches the
	# ribbon strung between the red and turquoise galleries.
	var root := Vector3(0,4.2,25)
	var tilt := 0.29
	var up := Vector3.UP.rotated(Vector3.BACK,tilt)
	var across := EAST.rotated(Vector3.BACK,tilt)
	var eye := root+up*8.6
	_slat(root+up*3.59, Vector3(0.52,7.58,0.53),SILVER,tilt)
	_slat(root+up*3.59+Vector3.BACK*0.27, Vector3(0.21,7.58,0.05),IVORY,tilt)
	for i in 36:
		var theta := TAU*i/36
		var point := eye + up*cos(theta)*1.53 + across*sin(theta)*0.82
		var edge := point - across*sin(theta)*0.205
		_slat(point,Vector3(0.49,0.34,0.54),GILT,tilt-atan2(1.53*sin(theta),0.82*cos(theta)))
		if i<14 or i>22:
			_slat(edge+Vector3.BACK*0.264,Vector3(0.33,0.11,0.053),HONEY,tilt-theta)
	for s: int in [-1,1]:
		var color := DAMASK if s>0 else LAGOON
		_silk(eye, s, color)
		# Distinctive skyline from either floor. The nearest windows
		# frame the catwalks, with taller domes beyond them.
		for i in 4:
			_pavilion(Vector3(57*s,7.5+3*cos(i*3.2),-46+29*i),5.2,color)
		for z in [-62,62]:
			_pavilion(Vector3(22*s,11,z),5.8,MAUVE)
			_pavilion(Vector3(47*s,4,z),3.7,color)
			_pavilion(Vector3(37*s,15,z*1.21),6.4,VELVET)
	_roofline()


func _roofline() -> void:
	# A second, more distant circle of copper spires closes the horizon
	# beneath the floating workshop. One instanced mesh for all roof slopes.
	var slopes := []
	for i in 34:
		var yaw := TAU*i/34
		var p := Vector3.BACK.rotated(Vector3.UP,yaw)*(111+22*cos(i*5.7))
		var h := 10+9*cos(i*4.73)
		var top := p+Vector3.UP*h
		var radius := 7.6+2.7*sin(i*7.9)
		var point := 11+7*sin(i*4.91)
		var indigo := DUSK.lightened(0.08+0.07*sin(i*3.1))
		_ring(top-Vector3.UP*24,radius*2,48,indigo)
		_ring(top,radius*2.15,1.15,VELVET)
		_ring(top+Vector3.DOWN*0.68,radius*2.16,0.22,BRASS)
		_ring(top+Vector3.DOWN*5.67,radius*2.04,0.26,MAUVE)
		for j in range(-4,5):
			var angle := yaw+PI+j*PI/10
			var axis := Vector3.BACK.rotated(Vector3.UP,angle)
			var window := top+axis*radius-Vector3.UP*3.2
			var frame := Basis(Vector3.UP,angle).scaled_local(Vector3(0.8,2.52,0.19))
			_slat(window,Vector3(1.47,3.98,0.34),VELVET,0,0,angle)
			if (i+j)%3:
				_glass.append([Transform3D(frame,window+axis*0.19),HONEY])
				_halo(window+axis*0.37,angle,4.87,6.6,Color(1.0,0.53,0.17,0.56))
		var dome := Basis.from_scale(Vector3(radius*2.22,point,radius*2.22))
		var tint := Color("244165") if i%2 else Color("50366d")
		slopes.append([Transform3D(dome,top+Vector3.UP*(point/2+0.57)),tint])
		_ring(top+Vector3.UP*point,0.55,3.77,GILT)
		_jewel(top+Vector3.UP*(point+2.0),1.08,yaw+PI)
	var roof := _drum(0.5)
	roof.top_radius = 0.01
	_batch(roof,slopes)


func _pavilion(at: Vector3, radius: float, color: Color) -> void:
	var diameter := radius*2
	_ring(at-Vector3.UP*18,diameter,36,VELVET)
	_ring(at-Vector3.UP*2,diameter+0.12,3.8,color.darkened(0.37))
	for y in [-7.8,-4.1,-0.36]:
		_ring(at+Vector3.UP*y,diameter+0.3,0.58,CHERRY)
		_ring(at+Vector3.UP*(y+0.19),diameter+0.4,0.10,HONEY)
	for i in 12:
		var angle := TAU*i/12
		var p := at+Vector3.BACK.rotated(Vector3.UP,angle)*radius
		_window(p+Vector3.DOWN*2.18,angle)
	_dome(at,radius)


# A single two-sided mesh with narrow gold piping down both edges. Each
# thread starts in the same eye and billows out over its half of the hall.
func _silk(eye: Vector3, side: int, colour: Color) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var seams := [-1.0,-0.88,-0.77,-0.69,0.0,0.69,0.77,0.88,1.0]
	var tints := [GILT,IVORY,colour,GILT,colour.lightened(0.46),GILT,colour,IVORY,GILT]
	for i in 161:
		var t := i/160.0
		var p := eye.lerp(Vector3(57*side,9.0,-17),t)
		p.z += side*8.4*sin(2*TAU*t)*(1-t)
		p.y += 15*sin(PI*t)+3.6*sin(3*TAU*t)
		var arc := 0.4 + 0.9*sin(2.2*TAU*t)
		var radial := Vector3(0,sin(arc),cos(arc))
		var span := 0.36+1.55*sin(t*PI)
		for j in seams.size():
			tool.set_color(tints[j])
			tool.add_vertex(p+radial*span*seams[j])
			if i and j:
				var n := i*seams.size()+j
				for corner in [n-10,n-9,n,n-10,n,n-1]:
					tool.add_index(corner)
		if i%10 == 5:
			var star := p-Vector3.UP*(2.5+2.2*sin(31.3*t))
			_slat((p+star)/2,Vector3(0.038,p.y-star.y,0.038),BRASS)
			_jewel(star,1.3+0.47*sin(t*33))
	tool.generate_normals()
	var satin := StandardMaterial3D.new()
	satin.cull_mode = BaseMaterial3D.CULL_DISABLED
	satin.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	satin.vertex_color_use_as_albedo = true
	satin.vertex_color_is_srgb = true
	tool.set_material(satin)
	var ribbon := MeshInstance3D.new()
	ribbon.mesh = tool.commit()
	ribbon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ribbon)
