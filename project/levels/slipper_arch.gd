@tool
extends Node3D
## A pair has the same inlay and opposite toes. Both faces are finished so a
## player returning by the other stair can recognise an arch from behind.
enum Mark { SUN, MOON, STAR }
@export var motif := 0
@export var right_foot := false
const CLOTH := [Color("de3742"), Color("05a1aa"), Color("8650cf")]
const LINING := [Color("76223f"), Color("0d425e"), Color("492761")]
const LAMP := [Color("ffbf43"), Color("62fff2"), Color("f5acff")]
const INK := Color("201a40")
const GOLD := Color("ffbe52")
const PALE := Color("fff3c9")
const COPPER := Color("bd672f")
const UP := Vector3.UP
const FACE := Vector3.BACK
var _cloth: Color
var _lining: Color
var _lamp: Color
var _lobes := []
var _turned := []
var _glows := []
var _wood := SurfaceTool.new()
var _glass := SurfaceTool.new()
var _lights := SurfaceTool.new()
var _wick := StandardMaterial3D.new()
var _sparkles := []
var _aura: MultiMeshInstance3D


func _ready() -> void:
	_cloth = CLOTH[motif]
	_lining = LINING[motif]
	_lamp = LAMP[motif]
	for tool: SurfaceTool in [_wood, _glass, _lights]:
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		tool.set_smooth_group(-1)
	_frame()
	_slipper()
	_pad()
	var paint := StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo = true
	paint.vertex_color_is_srgb = true
	paint.roughness = 0.62
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	var enamel := paint.duplicate() as StandardMaterial3D
	enamel.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_wick.cull_mode = BaseMaterial3D.CULL_DISABLED
	_wick.albedo_color = _lining
	_finish(_wood, paint)
	_finish(_glass, enamel)
	_finish(_lights, _wick)
	var orb := SphereMesh.new()
	orb.rings = 7
	orb.radial_segments = 12
	_batch(orb, _lobes, paint)
	var drum := CylinderMesh.new()
	drum.height = 1.0
	drum.radial_segments = 24
	_batch(drum, _turned, paint)
	var veil := ShaderMaterial.new()
	veil.shader = preload("res://levels/dream_glow.gdshader")
	_batch(QuadMesh.new(), _glows, veil)
	_aura = _batch(QuadMesh.new(), _sparkles, veil)
	_aura.hide()


func beckon(time: float) -> void:
	_wick.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_wick.albedo_color = _lining.lerp(_lamp, 0.54 + 0.46 * sin(time * 4.0))


func light_up() -> void:
	_aura.show()
	_wick.albedo_color = _lamp.lerp(PALE,0.42)
	_wick.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED


func _finish(tool: SurfaceTool, material: Material) -> void:
	var mesh := MeshInstance3D.new()
	tool.generate_normals()
	mesh.mesh = tool.commit()
	tool.clear()
	mesh.material_override = material
	if tool != _wood:
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mesh)


func _batch(mesh: PrimitiveMesh, parts: Array, material: Material) -> MultiMeshInstance3D:
	mesh.material = material
	var data := MultiMesh.new()
	data.mesh = mesh
	data.transform_format = MultiMesh.TRANSFORM_3D
	data.use_colors = true
	data.instance_count = parts.size()
	for i in parts.size():
		data.set_instance_transform(i, parts[i][0])
		data.set_instance_color(i, parts[i][1])
	var row := MultiMeshInstance3D.new()
	row.multimesh = data
	if mesh is QuadMesh:
		row.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(row)
	parts.clear()
	return row


func _part(parts: Array, at: Vector3, size: Vector3, color: Color, basis := Basis.IDENTITY) -> void:
	parts.append([Transform3D(basis.scaled_local(size), at), color])


func _triangle(tool: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, tint: Color) -> void:
	tool.set_color(tint)
	tool.add_vertex(a)
	tool.add_vertex(b)
	tool.add_vertex(c)


func _strip(tool: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, tint: Color) -> void:
	_triangle(tool, a,b,c,tint)
	_triangle(tool, c,d,a,tint)


func _collision(center: Vector3, size: Vector3, roll := 0.0) -> void:
	if motif == Mark.STAR:
		return
	var shape := BoxShape3D.new()
	shape.size = size
	var solid := CollisionShape3D.new()
	solid.shape = shape
	var body := StaticBody3D.new()
	body.position = center
	body.rotation.z = roll
	body.add_child(solid)
	add_child(body)


func _frame() -> void:
	for s: int in [-1, 1]:
		var base := Vector3(2.75*s, 0, 0)
		_collision(base + UP*2.1, Vector3(1.3,4.2,1.3))
		_part(_turned, base+UP*2.1, Vector3(1.19,4.2,1.19), _cloth)
		for y in [0.24, 3.96]:
			_part(_turned, base+UP*y, Vector3(1.42,0.48,1.42), _lining)
			for offset in [-0.16,0.16]:
				_part(_turned, base+UP*(y+offset), Vector3(1.47,0.11,1.47), GOLD)
		# Channels run up the pillars as the player completes a footprint.
		for i in 12:
			var side := FACE.rotated(UP, TAU*i/12)
			var rim := side.cross(UP)
			var a := base + side*0.598 + UP*0.48
			var b := a + UP*3.24
			_strip(_lights,a-rim*0.076,a+rim*0.076,b+rim*0.076,b-rim*0.076,PALE)
			for y in [0.72,3.48]:
				_part(_lobes,base+side*0.61+UP*y,Vector3.ONE*0.14,GOLD)
		for face: int in [-1,1]:
			var p := base+FACE*face*0.59+UP*2.1
			var axis := Basis(Vector3.RIGHT, PI/2)
			_part(_turned,p,Vector3(1.07,0.15,1.07),GOLD,axis)
			_part(_turned,p+FACE*face*0.05,Vector3(0.94,0.16,0.94),INK,axis)
			_mark(p+FACE*face*0.14, 0.40, axis)
			var bearing := Basis(UP, PI if face == -1 else 0.0)
			_part(_sparkles,p+FACE*face*0.19,Vector3(2.4,6.0,1.0),Color(_lamp,0.58),bearing)
		_collision(Vector3(s*2.35,4.79,0),Vector3(1.8,1.12,1.16), -s*0.65)
	_collision(Vector3(0,5.61,0),Vector3(3.55,0.96,1.16))
	_collision(Vector3(0,5.25,0),Vector3(1.38,1.98,1.74))
	_collision(Vector3(0,6.95,0),Vector3(5.42,1.47,1.54))
	# A shallow elliptical lintel above the clear opening.
	var depth := FACE*0.58
	var offsets := [-0.61,-0.51,-0.32,0.32,0.47,0.61]
	for i in 32:
		var a := PI * i / 32
		var b := PI * (i+1) / 32
		var left := Vector3(-2.75*cos(a),4.2+1.50*sin(a),0)
		var right := Vector3(-2.75*cos(b),4.2+1.50*sin(b),0)
		var l := Vector3(-cos(a),sin(a),0)
		var r := Vector3(-cos(b),sin(b),0)
		_strip(_wood,left+l*0.61+depth,right+r*0.61+depth,right+r*0.61-depth,left+l*0.61-depth,GOLD)
		_strip(_wood,left-l*0.61+depth,left-l*0.61-depth,right-r*0.61-depth,right-r*0.61+depth,_lining)
		var colors := [GOLD,_lining,_cloth if i%2 else _lining,_lining,GOLD]
		for near: Vector3 in [depth,-depth]:
			for j in colors.size():
				var start: float = offsets[j]
				var end: float = offsets[j+1]
				_strip(_wood,left+l*start+near,left+l*end+near,right+r*end+near,right+r*start+near,colors[j])
			_strip(_lights,left+l*0.34+near*1.01,left+l*0.45+near*1.01,
					right+r*0.45+near*1.01,right+r*0.34+near*1.01,PALE)
			_part(_lobes,(left+right)*0.5+near,Vector3.ONE*0.15,PALE if i%2 else GOLD)
	var dial := Basis(Vector3.RIGHT, PI/2)
	_part(_turned,UP*5.25,Vector3(2.02,1.55,2.02),GOLD,dial)
	_part(_turned,UP*5.25,Vector3(2.04,1.04,2.04),_lining,dial)
	for face: int in [-1,1]:
		var at := Vector3(0,5.25,face*0.65)
		_part(_turned,at+FACE*face*0.10,Vector3(1.87,0.25,1.87),INK,dial)
		_mark(at+FACE*face*0.24,0.84,dial)
		var bearing := Basis(UP, PI if face == -1 else 0.0)
		_part(_glows,at+FACE*face*0.29,Vector3(3.5,3.5,1.0),Color(_lamp,0.50),bearing)
		for s: int in [-1,1]:
			var high := Vector3(2.41*s,4.91,0.7*face)
			_part(_sparkles, high,Vector3(4.0,3.4,1.0),Color(_lamp,0.56),bearing)
			_part(_sparkles, high,Vector3(2.8,0.15,1.0),Color(PALE,0.94),bearing)
			_part(_sparkles, high,Vector3(0.15,2.8,1.0),Color(PALE,0.94),bearing)


func _mark(at: Vector3, radius: float, axes: Basis) -> void:
	var x := axes.x*radius
	var y := -axes.z*radius
	if motif == Mark.MOON:
		# Outer and inner arcs share endpoints at both horns.
		for i in 24:
			var a := i*4.44/24.0-2.22
			var b := (i+1)*4.44/24.0-2.22
			var p := at-x*cos(a)+y*sin(a)
			var q := at-x*cos(b)+y*sin(b)
			_strip(_glass,p,q,q+x*0.38*(1+cos(b*PI/2.22)),p+x*0.38*(1+cos(a*PI/2.22)),_lamp)
		_star(at+x*0.52+y*0.04, x*0.33, y*0.33, 4)
	elif motif == Mark.SUN:
		for i in 24:
			var a := TAU*i/24
			var b := TAU*(i+1)/24
			_triangle(_glass,at,at+0.54*(x*cos(a)+y*sin(a)),at+0.54*(x*cos(b)+y*sin(b)),_lamp)
			if i%2:
				var p := at+0.66*(x*cos(a)+y*sin(a))
				var q := at+0.66*(x*cos(b)+y*sin(b))
				_triangle(_glass,p,q,at+x*cos((a+b)/2)+y*sin((a+b)/2),_lamp)
	else:
		_star(at,x,y,5)


func _star(at: Vector3, x: Vector3, y: Vector3, points: int) -> void:
	var previous := at+y
	for j in range(1,2*points+1):
		var angle := j*PI/points
		var tip := at + (x*sin(angle)+y*cos(angle))*(0.43 if j%2 else 1.0)
		_triangle(_glass,previous,tip,at,_lamp)
		previous = tip


func _pad() -> void:
	var p := Vector3(0,0.03,1.8 if motif == Mark.STAR else 0.0)
	var radii := [0.0,1.11,1.19,1.59,1.69,1.88,1.98]
	for i in 64:
		var a := FACE.rotated(UP, i*TAU/64)
		var b := FACE.rotated(UP, (i+1)*TAU/64)
		_triangle(_wood,p,p+1.11*a,p+1.11*b,INK)
		for j in range(1,6):
			var inner: float = radii[j]
			var outer: float = radii[j+1]
			var tint := GOLD if j%2 else _cloth if i%2 else _lining
			_strip(_lights if j==4 else _wood,p+a*inner,p+a*outer,p+b*outer,p+b*inner,tint)
	_mark(p+UP*0.008,0.94,Basis.IDENTITY)
	_part(_sparkles,p+UP*0.01,Vector3(5.7,5.7,1),Color(_lamp,0.45),Basis(Vector3.RIGHT,-PI/2))


func _slipper() -> void:
	# Cross sections of the sole and vamp. The last three sweep back into a
	# curled toe. Flip the entire profile for the other foot of the pair.
	var hand := 1.0 if right_foot else -1.0
	var rows := [
		Vector4(-2.78,0.22,0.85,0.04),Vector4(-2.63,0.12,1.08,0.55),
		Vector4(-2.3,0.06,1.14,0.79),Vector4(-1.9,0.04,1.10,0.91),
		Vector4(-1.4,0.09,1.02,0.91),Vector4(-0.9,0.14,1.0,0.86),
		Vector4(-0.54,0.11,1.42,0.85),Vector4(-0.17,0.06,1.66,0.93),
		Vector4(0.28,0.03,1.64,1.0),Vector4(0.75,0.01,1.52,1.02),
		Vector4(1.13,0.02,1.34,1.0),Vector4(1.58,0.1,1.14,0.88),
		Vector4(2.07,0.25,1.00,0.75),Vector4(2.43,0.48,0.88,0.56),
		Vector4(2.76,0.84,0.77,0.36),Vector4(2.88,1.30,0.67,0.22),
		Vector4(2.77,1.81,0.40,0.13),Vector4(2.52,2.14,0.02,0.02)]
	var origin := UP*6.10
	var previous := PackedVector3Array()
	for row: Vector4 in rows:
		var foot := origin + Vector3(hand*row.x,row.y,0)
		var ring := PackedVector3Array()
		for coord: Vector2 in [Vector2(0,-0.83),Vector2(0.14,-1),Vector2(0.21,-1),
				Vector2(0.53,-0.99), Vector2(0.81,-0.81),Vector2(0.96,-0.48),
				Vector2(1,0),Vector2(0.96,0.48),Vector2(0.81,0.81),Vector2(0.53,0.99),
				Vector2(0.21,1),Vector2(0.14,1),Vector2(0,0.83)]:
			ring.append(foot+Vector3(0,coord.x*row.z,coord.y*row.w))
		if not previous.is_empty():
			for j in ring.size():
				var tint := _cloth
				if j in [0,1,12]:
					tint = COPPER
				elif j in [2,11] or row.x > 2.7:
					tint = GOLD
				_strip(_wood,previous[j-1],previous[j],ring[j],ring[j-1],tint)
			for j: int in [2,10]:
				var a := previous[j].lerp(previous[j+1 if j==2 else j-1],0.3)
				var b := ring[j].lerp(ring[j+1 if j==2 else j-1],0.3)
				_part(_lobes,(a+b)*0.5,Vector3(0.16,0.045,0.06), PALE, Basis(FACE,0.33*hand))
		else:
			var end := foot + UP*row.z*0.5
			for i in ring.size():
				_triangle(_wood, end, ring[i-1], ring[i], _lining)
		previous = ring
	# Rolled lining, a dark opening and a tassel on the turned toe.
	var center := origin + Vector3(-1.66*hand,1.13,0)
	_part(_lobes, center, Vector3(1.97,0.37,1.55), INK)
	for i in 22:
		var a := TAU*i/22
		var point := center + Vector3(hand*cos(a)*1.12,0.1*cos(a)+0.13,sin(a)*0.78)
		_part(_lobes,point,Vector3(0.53,0.52,0.49),PALE)
	for s: int in [-1,1]:
		var p := origin + Vector3(0.71*hand,0.93,s*0.92)
		var dial := Basis(Vector3.RIGHT, PI/2)
		_part(_turned,p,Vector3(0.88,0.23,0.88),GOLD,dial)
		_part(_turned,p+FACE*s*0.11,Vector3(0.78,0.086,0.78),_lining,dial)
		_mark(p+FACE*s*0.16,0.34,dial)
	var tip := origin + Vector3(hand*2.50,2.12,0)
	_part(_lobes,tip, Vector3.ONE*0.38, GOLD)
	_part(_lobes,tip-UP*0.25, Vector3.ONE*0.38, PALE)
