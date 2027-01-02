@tool
extends Node3D
## The case is centred on the axle, with the dial facing local +Z.
## All moving parts are visual. The campaign owns winding and release.
@export var face_only := false
const INK := Color("111435")
const SLATE := Color("222655")
const BLUE := Color("1f4782")
const CYAN := Color("6cf6ea")
const TEAL := Color("087681")
const BRASS := Color("f5ae45")
const GOLD := Color("ffdd83")
const CREAM := Color("fff3b6")
const BRONZE := Color("ab4e26")
const WINE := Color("771b42")
const RUBY := Color("df3455")
const NUMERALS := ["XII", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI"]
const O := Vector2.ZERO
const NOON := Vector2(0, 1)
var _tool := SurfaceTool.new()
var _enamel := StandardMaterial3D.new()
var _light := StandardMaterial3D.new()
var _minute: MeshInstance3D
var _hour: MeshInstance3D
var _aura: MeshInstance3D
var _gears: Array[MeshInstance3D] = []
var _teeth: Array[int] = []
var _minutes := 665.0
var _phase := 0.0


func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		return
	# Stained glass and baked bevel highlights stay legible in the shade.
	_enamel.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_enamel.vertex_color_use_as_albedo = true
	_enamel.vertex_color_is_srgb = true
	_enamel.cull_mode = BaseMaterial3D.CULL_DISABLED
	_light = _enamel.duplicate()
	_begin()
	_case()
	_sky()
	_finish()
	_begin()
	_band(O, 8.29, 8.48, 0.34, 0.04, Color.WHITE)
	_band(O, 5.34, 5.43, 0.21, 0.03, Color.WHITE)
	for i in 12:
		var ray := NOON.rotated(-i*TAU/12)
		_diamond(ray*7.95, ray, 0.12, 0.18, 0.55, Color.WHITE)
	_finish().material_override = _light
	if not face_only:
		_hour = _pointer(4.02, RUBY, 0.63)
		_minute = _pointer(5.33, CYAN, 0.83)
	# Opposite signs mesh adjacent wheels. The pitch stays constant in each train.
	_wheel(Vector3(0, -3.02, 0.18), 24, 0.086)
	for s in [-1, 1]:
		_wheel(Vector3(2.68*s, -1.47, 0.18), -12, 0.086)
	if face_only:
		_light.albedo_color = CYAN
		return
	_wheel(Vector3(0, -1.24, -0.46), -32, 0.105)
	for s in [-1, 1]:
		_wheel(Vector3(4.656*s, -3.169, -0.46), 16, 0.105)
		_wheel(Vector3(4.158*s, 2.918, -0.46), 24, 0.105)
	var veil := ShaderMaterial.new()
	veil.shader = preload("res://levels/dream_glow.gdshader")
	_begin()
	_halo(Vector3(-2.5, 1.71, 0.15), 2.24, Color(BRASS, 0.58))
	_halo(Vector3(2.5, 1.71, 0.15), 2.24, Color(CYAN, 0.37))
	for wheel in _gears:
		var pos := wheel.position
		_halo(pos + Vector3.BACK*signf(pos.z)*0.18, 1.25, Color(CYAN,0.44))
	_finish().material_override = veil
	_begin()
	for i in 12:
		var dir := NOON.rotated(TAU*i/12)
		_halo(_at(dir*7.95, 0.57), 1.86, Color(CYAN,0.64))
	_halo(Vector3(0,0,1.12), 1.89, Color(CREAM,0.48))
	_aura = _finish()
	_aura.material_override = veil
	advance(0, false, false)


func advance(delta: float, wound: bool, released: bool) -> void:
	if not _minute:
		return
	# Wind from five past eleven to five to twelve. The last strike sets both hands upright.
	_minutes = move_toward(_minutes, 720.0 if released else (715.0 if wound else 665.0), delta*16.0)
	_minute.rotation.z = -TAU*_minutes/60.0
	_hour.rotation.z = -TAU*_minutes/720.0
	spin(delta*(13.0 if wound and not released else 3.2))
	var lamp := CYAN if released else (CREAM if wound else TEAL)
	_aura.visible = released
	_light.albedo_color = _light.albedo_color.lerp(lamp, 1.0 if delta == 0 else minf(1, delta*7))


func spin(amount: float) -> void:
	_phase += amount
	for i in _gears.size():
		_gears[i].rotation.z = (_phase + (PI if _teeth[i] < 0 else 0.0)) / _teeth[i]


func _begin() -> void:
	_tool.begin(Mesh.PRIMITIVE_TRIANGLES)


func _finish() -> MeshInstance3D:
	var piece := MeshInstance3D.new()
	piece.mesh = _tool.commit()
	_tool.clear()
	piece.material_override = _enamel
	piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(piece)
	return piece


func _halo(at: Vector3, radius: float, tint: Color) -> void:
	_tool.set_color(tint)
	for uv: Vector2 in [O, Vector2.RIGHT, Vector2.ONE, O, Vector2.ONE, Vector2.DOWN]:
		_tool.set_uv(uv)
		var offset := (uv*2.0 - Vector2.ONE) * radius
		_tool.add_vertex(at + Vector3(offset.x*signf(at.z), -offset.y, 0))


func _tri(a: Vector3, b: Vector3, c: Vector3, paint: Color) -> void:
	_tool.set_color(paint)
	_tool.add_vertex(a)
	_tool.add_vertex(b)
	_tool.add_vertex(c)


func _quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, paint: Color) -> void:
	_tri(a, b, c, paint)
	_tri(a, c, d, paint)


func _at(p: Vector2, z: float) -> Vector3:
	return Vector3(p.x, p.y, z)


# Closed brass flanges and enamel inlays. Depth is measured back from the face.
func _band(at: Vector2, inner: float, outer: float, z: float, depth: float, paint: Color) -> void:
	var count := clampi(ceili(outer*14), 12 if outer < 0.3 else 32, 96)
	var lift := Vector3.BACK*depth
	var dark := paint.darkened(0.52)
	for i in count:
		var u := Vector2.from_angle(i*TAU/count)
		var v := Vector2.from_angle((i+1)*TAU/count)
		var a := _at(at+inner*u,z)
		var b := _at(at+outer*u,z)
		var c := _at(at+outer*v,z)
		var d := _at(at+inner*v,z)
		var tint := paint
		if inner > 0 and paint.r > paint.b:
			tint = paint.darkened(0.22*absf(u.x + u.y*0.52))
		_tri(a,b,c,tint)
		if inner > 0:
			_tri(a,c,d,tint)
		if depth > 0:
			_quad(b,c,c-lift,b-lift,dark)
			if inner > 0:
				_quad(a,d,d-lift,a-lift,dark)


func _line(a: Vector2, b: Vector2, width: float, z: float, paint: Color) -> void:
	var side := a.direction_to(b).orthogonal()*width*0.5
	_quad(_at(a-side,z), _at(b-side,z), _at(b+side,z), _at(a+side,z), paint)


func _diamond(p: Vector2, up: Vector2, w: float, h: float, z: float, paint: Color) -> void:
	var side := up.orthogonal()*w
	_tri(_at(p-side,z), _at(p+up*h,z), _at(p-up*h,z), paint)
	_tri(_at(p+side,z), _at(p+up*h,z), _at(p-up*h,z), paint.darkened(0.17))


func _case() -> void:
	_band(O,0,9,-0.05,0.28,INK)
	_band(O,8.48,9,0.38,0.53,BRONZE)
	_band(O,8.55,8.94,0.47,0.11,BRASS)
	_band(O,8.72,8.82,0.49,0.03,CREAM)
	_band(O,7.66,8.30,0.35,0.51,WINE)
	_band(O,7.51,7.67,0.41,0.47,GOLD)
	_band(O,5.51,7.50,0.14,0.22,SLATE)
	_band(O,5.46,5.63,0.25,0.15,GOLD)
	_band(O,5.18,5.32,0.22,0.32,BRONZE)
	for i in 60:
		var a := -TAU*i/60
		var ray := NOON.rotated(a)
		if i % 5 == 0:
			_diamond(ray*7.95, ray, 0.31, 0.41, 0.49, BRASS)
			_numeral(NUMERALS[i/5], ray*6.37, a + (PI if ray.y < -0.1 else 0))
		else:
			_line(ray*7.12,ray*7.45,0.10,0.17,GOLD)
			_diamond(ray*7.97, ray, 0.095, 0.13, 0.38, CREAM)
	# Rivets, web and window lights behind the clock.
	_band(O,0,8.99,-0.331,0,SLATE)
	_band(O,7.30,8.55,-0.345,0,TEAL)
	_band(O,7.18,7.35,-0.36,0,GOLD)
	for i in 16:
		var ray := NOON.rotated(-TAU*i/16)
		_line(O,ray*8.6,0.30,-0.35,INK)
		_line(ray*0.30,ray*8.6,0.062,-0.365,BRASS)
		_diamond(ray*7.9, ray, 0.33, 0.48,-0.37,CREAM)


func _numeral(word: String, point: Vector2, angle: float) -> void:
	var up := NOON.rotated(angle)*0.51
	var right := Vector2.RIGHT.rotated(angle)
	var length := -0.14
	for ch in word:
		length += 0.40 if ch == "I" else 0.81
	var left := point - right*length*0.5
	for ch in word:
		var width := 0.26 if ch == "I" else 0.67
		var mid := left + right*width*0.5
		var far := left + right*width
		if ch == "I":
			_line(mid-up,mid+up,0.145,0.20,CREAM)
		else:
			_line(left+up,mid-up if ch == "V" else far-up,0.15,0.20,CREAM)
			_line(far+up,mid-up if ch == "V" else left-up,0.105,0.20,CREAM)
		for s in [-1,1]:
			var span := 0.16 if ch == "I" or (ch=="V" and s==-1) else 0.40
			_line(mid+up*s-right*span,mid+up*s+right*span,0.074,0.20,CREAM)
		left = far + right*0.14


func _sky() -> void:
	# Two lacquered halves of the night sky, cut open over the movement.
	_band(O,0,5.27,0.015,0,BLUE)
	for i in 48:
		var a := i*TAU/48
		var b := (i+1)*TAU/48
		var u := Vector2.from_angle(a)
		var v := Vector2.from_angle(b)
		var night := Color("162860") if i%2 == 0 else Color("1d3471")
		if i >= 24:
			night = INK
		_tri(_at(O,0.027),_at(u*5.2,0.027),_at(v*5.2,0.027),night)
		if i < 24 and i != 3 and i != 5 and i != 19 and i != 21:
			var size := 0.21 if i%3==0 else 0.09
			var base := u*(4.71 if i%2==0 else 4.12)
			_diamond(base,NOON,0.16*size,1.3*size,0.05,CREAM)
			_diamond(base,Vector2.RIGHT,0.24*size,size,0.05,CREAM)
	_line(Vector2(-5.18,0),Vector2(5.18,0),0.12,0.045,GOLD)
	var sun := Vector2(-2.5,1.71)
	var moon := Vector2(2.5,1.71)
	for i in 16:
		var ray := NOON.rotated(i*TAU/16)
		_diamond(sun+ray*1.04,ray,0.14,0.47 if i%2==0 else 0.24,0.08,BRASS)
	_band(sun,0,0.90,0.11,0,BRONZE)
	_band(sun,0,0.78,0.12,0,GOLD)
	_band(sun,0,0.63,0.13,0,CREAM)
	_band(moon,0,1.19,0.09,0,CREAM)
	_band(moon+Vector2(0.39,0.29),0,1.00,0.11,0,Color("162860"))
	_diamond(moon+Vector2(0.48,0.39), NOON, 0.10, 0.59, 0.12,CYAN)
	_diamond(moon+Vector2(0.48,0.39), Vector2.RIGHT, 0.11, 0.45, 0.12,CYAN)
	# The common pivot sits over both hands.
	_band(O,0,0.77,0.96,0.08,BRONZE)
	_band(O,0,0.69,0.99,0.04,GOLD)
	_band(O,0,0.53,1.02,0.045,INK)
	_band(O,0,0.41,1.07,0.05,RUBY)
	_diamond(O,NOON,0.18,0.33,1.09,CREAM)


func _pointer(length: float, jewel: Color, z: float) -> MeshInstance3D:
	_begin()
	var ray := NOON
	var head := ray*(length-0.64)
	var tail := -ray*1.26
	for i in 3:
		var inset := i * 0.082
		var colour: Color = [INK, GOLD, jewel][i]
		var depth := z + i*0.042
		_line(tail,head,0.54-2.0*inset,depth,colour)
		_diamond(head,ray,0.57-inset,0.98-1.6*inset,depth,colour)
		_band(tail,0,0.51-inset,depth,0,colour)
	_band(head,0,0.15,z+0.096,0,CREAM)
	_band(tail,0,0.24,z+0.096,0,INK)
	return _finish()


func _wheel(at: Vector3, teeth: int, pitch: float) -> void:
	var count := absi(teeth)
	var radius := count*pitch
	var paint := BRASS if teeth > 0 else Color("de783b")
	_begin()
	_band(O,radius*0.73,radius-pitch,0.08,0.16,paint)
	_band(O,radius*0.76,radius*0.79,0.085,0,GOLD)
	for i in count:
		var ray := NOON.rotated(TAU*i/count)
		var w := ray.orthogonal()*pitch*1.5
		var base := ray*(radius-pitch*1.13)
		var tip := ray*(radius+pitch*0.84)
		var a := _at(base-w,0.08)
		var b := _at(tip-w*0.67,0.08)
		var c := _at(tip+w*0.67,0.08)
		var d := _at(base+w,0.08)
		var lower := Vector3.FORWARD*0.16
		_quad(a,b,c,d,paint)
		_quad(a,b,b+lower,a+lower,BRONZE)
		_quad(b,c,c+lower,b+lower,GOLD)
		_quad(c,d,d+lower,c+lower,WINE)
		if i%4==0:
			_line(O,ray*radius*0.80,radius*0.17,0.057,paint)
			_line(O,ray*radius*0.80,radius*0.04,0.06,GOLD)
			_band(ray*radius*0.63,0,0.075,0.07,0,INK)
	_band(O,0,radius*0.34,0.09,0.17,BRONZE)
	_band(O,0,radius*0.29,0.12,0.03,GOLD)
	_band(O,0,radius*0.22,0.136,0.02,INK)
	_band(O,0,radius*0.13,0.158,0.02,CYAN)
	# Build the rear train with the same geometry, facing outwards.
	var wheel := _finish()
	wheel.position = at
	if at.z < 0:
		wheel.rotation.y = PI
	_gears.append(wheel)
	_teeth.append(teeth)
