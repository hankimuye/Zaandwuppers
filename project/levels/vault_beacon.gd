@tool
extends RefCounted
## A suspended Fresnel lantern. The shutters, two brass dials and light run
## from the same clock as the door. Nothing on the lens is a gameplay target.
const GOLD := Color("f3ad3d")
const LIP := Color("ffe192")
const COPPER := Color("a44924")
const BLUE := Color("103549")
const TEAL := Color("08747b")
const JADE := Color("37c7be")
const FLAME := Color("ffe7a6")
const METAL := """
shader_type spatial;
void fragment() {
	vec3 paint = COLOR.rgb;
	float edge = 1.0 - abs(dot(NORMAL,VIEW));
	bool glass = paint.b > 0.61 && paint.r > 0.96;
	ALBEDO = OUTPUT_IS_SRGB ? paint : pow(paint,vec3(2.2));
	EMISSION = ALBEDO * (glass ? 1.0 : 0.27 + 0.21 * edge * edge);
	ROUGHNESS = 0.40;
}
"""
const LENS := """
shader_type spatial;
render_mode unshaded;
uniform float aperture;
uniform float angle;
void fragment() {
	float theta = UV.x * 6.2831853;
	float y = 2.0 * abs(UV.y-0.5);
	float seam = fract(UV.y*12.0);
	float groove = 1.0 - smoothstep(0.0, 0.15, seam);
	float flute = cos(32.0*theta);
	float face = abs(dot(NORMAL, VIEW));
	float fan = pow(abs(cos(theta*2.0+angle)),12.0);
	float wick = (1.0-y*y) * (0.57 + 0.26*face + 0.15*fan + 0.06*flute);
	vec3 amber = mix(vec3(0.95,0.21,0.02),vec3(1.0,0.71,0.11),face);
	vec3 flare = mix(amber,vec3(1.0,1.0,0.87),smoothstep(0.28,0.93,wick));
	flare += vec3(0.05,0.17,0.19) * smoothstep(0.91,1.0,flute);
	vec3 glass = mix(flare,vec3(1.0,0.39,0.04),0.51*groove);
	glass *= mix(vec3(0.95,0.69,0.33),vec3(1.0),aperture);
	ALBEDO = OUTPUT_IS_SRGB ? glass : pow(glass,vec3(2.2));
}
"""


class Beacon extends Node3D:
	var time := 0.0
	var open_amount := 0.0
	var shutters: Array[Node3D] = []
	var meridian: Node3D
	var ecliptic: Node3D
	var lens: ShaderMaterial
	var light := OmniLight3D.new()

	func advance(delta: float) -> void:
		time += delta
		open_amount = smoothstep(0.0, 1.75, time)
		for i in shutters.size():
			var side := i % 2 * 2 - 1
			shutters[i].rotation.y = PI * floori(i / 2.0) + side * (0.62 + 0.44 * open_amount)
		var travel := (time + 0.9 * open_amount) * smoothstep(0.0, 1.75, time)
		meridian.basis = Basis(Vector3.RIGHT, PI/2) * Basis(Vector3.UP, travel * 0.22)
		ecliptic.basis = Basis(Vector3.UP, travel * -0.46) * Basis(Vector3.RIGHT, 0.53)
		lens.set_shader_parameter("aperture", open_amount)
		lens.set_shader_parameter("angle", travel * 0.83)
		light.light_energy = 2.4 + open_amount * (5.8 + 0.8 * sin(travel * 2.0))


var _sheet := SurfaceTool.new()


func build(host: Node3D, at: Vector3) -> void:
	var lamp := Beacon.new()
	lamp.name = &"Beacon"
	lamp.position = at
	host.add_child(lamp)
	var brass := _material(METAL)
	_fixture()
	_mount(lamp, _finish(brass))
	_shutter()
	var leaf := _finish(brass)
	for i in 4:
		lamp.shutters.append(_mount(lamp, leaf))
	_dial(6.65, 0.27, 24)
	lamp.meridian = _mount(lamp, _finish(brass))
	_dial(5.55, 0.20, 12)
	lamp.ecliptic = _mount(lamp, _finish(brass))
	lamp.lens = _material(LENS)
	_prisms()
	_mount(lamp, _finish(lamp.lens)).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lamp.light.position = Vector3.DOWN * 6.45
	lamp.light.light_color = Color("ffbc54")
	lamp.light.omni_range = 12.0
	lamp.add_child(lamp.light)
	lamp.advance(0.0)
	host.get_node("ExitGate").unlocked_tick.connect(lamp.advance)


func _material(code: String) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = Shader.new()
	material.shader.code = code
	return material


func _mount(lamp: Node3D, mesh: Mesh) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	lamp.add_child(part)
	return part


func _finish(paint: Material) -> ArrayMesh:
	_sheet.set_material(paint)
	_sheet.index()
	return _sheet.commit()


func _panel(a: Vector3, b: Vector3, c: Vector3, d: Vector3, tint: Color) -> void:
	_sheet.set_normal((c-a).cross(b-a).normalized())
	_sheet.set_color(tint)
	for p in [a,b,c,a,c,d]:
		_sheet.add_vertex(p)


# Revolve the section between two radii. The last colour of a point
# belongs to the facet that begins there.
func _turn(profile: Array, arc := TAU, count := 48) -> void:
	for j in count:
		var left := Vector3.BACK.rotated(Vector3.UP, arc * (j / float(count) - 0.5))
		var right := left.rotated(Vector3.UP, arc / count)
		for i in profile.size() - 1:
			var a: Array = profile[i]
			var b: Array = profile[i + 1]
			_panel(left*a[0] + Vector3.UP*a[1], left*b[0] + Vector3.UP*b[1],
					right*b[0] + Vector3.UP*b[1], right*a[0] + Vector3.UP*a[1], a[2])


func _brace(at: Vector3, axis: Basis, size: Vector3, paint: Color) -> void:
	var basis := axis.scaled_local(size * 0.5)
	for i in 3:
		var x := basis[(i+1)%3]
		var y := basis[(i+2)%3]
		for side in [-1, 1]:
			var p: Vector3 = at + basis[i]*side
			_panel(p-x-y*side,p-x+y*side,p+x+y*side,p+x-y*side,paint)


func _fixture() -> void:
	_sheet.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Bell-shaped foot, roof and hanger.
	_turn([[0.01,-6.1,GOLD],[0.83,-5.71,TEAL],[1.06,-5.28,LIP],[1.25,-5.17,FLAME],
			[2.21,-4.70,GOLD],[2.35,-4.62,TEAL],[3.27,-3.96,BLUE],[3.72,-3.84,COPPER],
			[4.11,-3.79,LIP],[4.19,-3.57,BLUE],[4.19,-3.17,GOLD],[4.24,-3.08,LIP],
			[4.21,-2.97,COPPER],[0.01,-2.97]])
	_turn([[0.01,2.97,COPPER],[4.19,2.97,GOLD],[4.23,3.13,TEAL],[4.12,3.41,LIP],
			[4.44,3.51,COPPER],[4.46,3.67,GOLD],[4.02,3.83,BLUE],[3.01,4.07,TEAL],
			[1.96,4.79,BLUE],[1.28,5.68,GOLD],[1.33,5.90,LIP],[0.58,6.1,TEAL],
			[0.48,7.37,GOLD],[0.80,7.51,BLUE],[0.80,8.62,GOLD],[1.31,8.79,COPPER],[1.31,9.0]])
	for i in 16:
		var axis := Basis(Vector3.UP, TAU*(i+0.5)/16)
		_brace(axis.z*2.90, axis, Vector3(0.11,6,0.17),GOLD)
		_brace(axis.z*4.18 - Vector3.UP*3.37,axis*Basis(Vector3.BACK,PI/4),Vector3(0.30,0.30,0.13),GOLD)
		_brace(axis*Vector3(0,-4.34,2.79),axis*Basis(Vector3.RIGHT,-0.62),Vector3(0.12,0.14,1.34),GOLD)
		_brace(axis*Vector3(0,4.46,2.58),axis*Basis(Vector3.RIGHT,0.65),Vector3(0.14,0.14,2.29),GOLD)
	for side in [-1,1]:
		_brace(Vector3(side*4.1,0,0),Basis.IDENTITY,Vector3(0.28,6.3,0.55),GOLD)
		# Guide blocks sit on either side of the rotating ring. The
		# spindle and shoulder brace engage the upper collar of the drum.
		var axis := Basis(Vector3.BACK, side * -PI/4)
		var hub := axis.y * 6.65
		_brace(axis.y*5.58,axis,Vector3(0.34,1.23,0.48),COPPER)
		_brace(axis.y*7.27,axis,Vector3(0.81,0.24,1.48),GOLD)
		for face: int in [-1,1]:
			var centre := hub + Vector3.BACK*face*0.68
			_brace(centre,axis,Vector3(0.84,1.42,0.17),GOLD)
			_brace(centre+Vector3.BACK*face*0.13,axis,Vector3(0.67,0.67,0.13),BLUE)
			_brace(centre+Vector3.BACK*face*0.24,axis,Vector3(0.38,0.38,0.16),JADE)
		var rod := Vector3(side*5.14,0,0)
		_brace(rod+Vector3.UP*7.05,Basis.IDENTITY,Vector3(0.21,3.90,0.21),COPPER)
		for y in [5.58,8.52,8.85]:
			_brace(rod+Vector3.UP*y,Basis.IDENTITY,Vector3(0.46,0.21,0.46),GOLD)
	# The ring passes through a fixed collar at the top of the lantern.
	_turn([[0.46,6.04,GOLD],[0.82,6.16,BLUE],[0.82,7.12,GOLD],[0.46,7.23]])


func _shutter() -> void:
	_sheet.begin(Mesh.PRIMITIVE_TRIANGLES)
	_turn([[3.26,-2.94,COPPER],[3.51,-2.94,GOLD],[3.51,-2.71,BLUE],[3.51,-2.28,TEAL],
			[3.51,2.28,BLUE],[3.51,2.71,GOLD],[3.51,2.94,COPPER],[3.26,2.94,BLUE],[3.26,-2.94]],0.94,12)
	for j in range(-3,4):
		var axis := Basis(Vector3.UP,0.152*j)
		var length := 4.84 - absf(j)*0.77
		_brace(axis.z*3.57,axis,Vector3(0.34,length,0.14),BLUE)
		_brace(axis.z*3.65,axis,Vector3(0.074,length-0.16,0.06),COPPER)
		for side in [-1,1]:
			_brace(axis * Vector3(0,side*length/2,3.66),axis*Basis(Vector3.BACK,PI/4),
					Vector3(0.28,0.28,0.10),GOLD)
	for side in [-1,1]:
		var rail := Basis(Vector3.UP,side*0.46)
		_brace(rail.z*3.56,rail,Vector3(0.15,5.89,0.27),GOLD)
	_brace(Vector3.BACK*3.72,Basis(Vector3.BACK,PI/4),Vector3(1.20,1.20,0.19),GOLD)
	_brace(Vector3.BACK*3.84,Basis(Vector3.BACK,PI/4),Vector3(0.85,0.85,0.08),BLUE)
	_brace(Vector3.BACK*3.93,Basis(Vector3.BACK,PI/4),Vector3(0.55,0.55,0.14),JADE)


func _dial(radius: float, width: float, marks: int) -> void:
	_sheet.begin(Mesh.PRIMITIVE_TRIANGLES)
	var a := radius - width
	var b := radius + width
	_turn([[a,-0.21,GOLD],[a+0.11,-0.21,BLUE],[b-0.11,-0.21,LIP],[b,-0.21,GOLD],
			[b,0.21,LIP],[b-0.11,0.21,TEAL],[a+0.11,0.21,GOLD],[a,0.21,COPPER],[a,-0.21]],TAU,80)
	for i in marks:
		var axis := Basis(Vector3.UP, TAU*i/marks)
		var pin := axis.z * radius
		var long := i % 3 == 0
		_brace(pin,axis,Vector3(0.16,0.50,0.75 if long else 0.43),GOLD)
		if long:
			for side in [-1,1]:
				_brace(pin+Vector3.UP*0.30*side,axis*Basis(Vector3.UP,PI/4),Vector3(0.64,0.18,0.64),GOLD)
				_brace(pin+Vector3.UP*0.44*side,axis*Basis(Vector3.UP,PI/4),Vector3(0.39,0.14,0.39),JADE)


func _prisms() -> void:
	_sheet.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 12:
		var y := i*0.5 - 3.0
		var r := 2.63 - y*y*0.041
		for j in 64:
			var left := Vector3.BACK.rotated(Vector3.UP,TAU*j/64)
			var right := left.rotated(Vector3.UP,TAU/64)
			for facet in 2:
				var bottom := y + 0.39*facet
				var top := y + 0.39 + 0.11*facet
				var a := r + 0.20*facet
				var b := r + 0.20 if facet == 0 else 2.63 - top*top*0.041
				var normal := (left + right).normalized()
				_sheet.set_normal(normal)
				for p: int in [0,1,2,0,2,3]:
					var high := p == 1 or p == 2
					var second := p >= 2
					var h := top if high else bottom
					_sheet.set_uv(Vector2((j+int(second))/64.0,0.5+h/6.0))
					_sheet.add_vertex((right if second else left)*(b if high else a) + Vector3.UP*h)
