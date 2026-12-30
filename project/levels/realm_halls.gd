extends "res://levels/courtyard.gd"
## Four walkable passages. The route owns progress and the session handles crossing.
const Route := preload("res://campaign/world_route.gd")
const CENTRES := [-16.5, -5.5, 5.5, 16.5]
const DOOR_Z := -78.0
const FLAGS := [Color("da481f"), Color("008162"), Color("0a79ca"), Color("7940b8")]
const INK := Color("163247")
const IVORY := Color("fff3c8")
const SUN := Color("ffce42")
const AQUA := Color("4cf8da")

var _vortex := Shader.new()
var _route := Route.new()
var _gates: Array[StaticBody3D] = []
var _portals: Array[Node3D] = []
var _arches: Array[Trim] = []
var _checks: Array[Trim] = []


# Group non-colliding inlays by visibility. All the static trim shares one draw.
class Trim extends MultiMeshInstance3D:
	var pieces: Array[Transform3D] = []
	var paints: Array[Color] = []

	func piece(at: Vector3, size: Vector3, paint: Color, roll := 0.0, yaw := 0.0) -> void:
		var axes := Basis.from_euler(Vector3(0, yaw, roll)) * Basis.from_scale(size)
		pieces.append(Transform3D(axes, at))
		paints.append(paint)

	func build(parent: Node3D) -> void:
		var material := StandardMaterial3D.new()
		material.vertex_color_use_as_albedo = true
		material.roughness = 1.0
		var box := BoxMesh.new()
		box.size = Vector3.ONE
		box.material = material
		multimesh = MultiMesh.new()
		multimesh.mesh = box
		multimesh.transform_format = MultiMesh.TRANSFORM_3D
		multimesh.use_colors = true
		multimesh.instance_count = pieces.size()
		for i in pieces.size():
			multimesh.set_instance_transform(i, pieces[i])
			multimesh.set_instance_color(i, paints[i])
		pieces.clear()
		paints.clear()
		parent.add_child(self)


func _ready() -> void:
	# A bright spiral beyond the threshold, visible even in the shade of the hall.
	_vortex.code = """
shader_type spatial;
render_mode unshaded;
uniform vec3 coat : source_color;
varying vec2 offset;
void vertex() {
	offset = VERTEX.xy;
}
void fragment() {
	float r = length(offset);
	float turn = atan(offset.y, offset.x + 0.0001) + r * 1.7;
	float curl = sin(turn * 5.0) + 0.25 * cos(turn * 10.0);
	float band = floor(4.0 * clamp(1.0 - r * 0.4 + 0.22 * curl, 0.0, 1.0)) * 0.25;
	vec3 glow = mix(coat, vec3(1.0, 0.93, 0.58), band);
	ALBEDO = mix(glow, vec3(1.0), 1.0 - smoothstep(0.3, 0.95, r));
}
"""
	var trim := Trim.new()
	_perimeter(trim)
	for i in CENTRES.size():
		_passage(trim, CENTRES[i], i)
		_door(CENTRES[i], FLAGS[i])
	trim.build(self)
	set_progress(_route.completed)


func set_progress(completed: int) -> void:
	_route.completed = completed
	for i in _gates.size():
		var unlocked := _route.unlocked(i + 1)
		_gates[i].visible = not unlocked
		_gates[i].collision_layer = 0 if unlocked else 1
		_portals[i].visible = unlocked
		var cleared := completed >= (i + 1) * Route.PER_WORLD
		_arches[i].visible = not cleared
		_checks[i].visible = cleared


func _perimeter(t: Trim) -> void:
	_block(Vector3(0, 4, -80), Vector3(48, 8, 1), SAND, true)
	for s in [-1, 1]:
		var x: float = 24.0 * s
		_block(Vector3(x, 3.5, -61), Vector3(1, 7, 38), SAND, true)
		t.piece(Vector3(x, 6.6, -61), Vector3(1.1, 0.38, 38), TEAL)
		t.piece(Vector3(x, 7, -61), Vector3(1.42, 0.35, 38), CREAM)
		t.piece(Vector3(x, 0.33, -61), Vector3(1.16, 0.66, 38), CLAY)
		for j in 17:
			t.piece(Vector3(x, 7.56, -44 - j * 2), Vector3(1, 0.8, 1.15), SAND)
	# The side of each passage meets the next one without a walkable seam.
	for i in 5:
		var outside := i == 0 or i == 4
		var x := (i - 2) * (11.1 if outside else 11.0)
		_block(Vector3(x, 4, -74), Vector3(2.6 if outside else 2.2, 8, 12), SAND, true)
		t.piece(Vector3(x, 7.98, -68.45), Vector3(1.15, 0.38, 1.6), CREAM)
		t.piece(Vector3(x, 8.6, -68.45), Vector3(0.9, 0.95, 1.1), SAND)
		t.piece(Vector3(x, 9.15, -68.45), Vector3(1.06, 0.22, 1.33), GOLD)


func _passage(t: Trim, x: float, i: int) -> void:
	var paint: Color = FLAGS[i]
	_block(Vector3(x, 7.15, -74), Vector3(8.8, 1.7, 12), SAND, true)
	_block(Vector3(x, 5.25, DOOR_Z), Vector3(4, 2.1, 0.8), SAND, true)
	t.piece(Vector3(x, 0.012, -71.5), Vector3(4, 0.02, 15.9), paint)
	t.piece(Vector3(x, 4.3, -77.47), Vector3(4.7, 0.38, 0.35), GOLD)
	for s in [-1, 1]:
		_block(Vector3(x + s * 3.2, 3.15, DOOR_Z), Vector3(2.4, 6.3, 0.8), SAND, true)
		_block(Vector3(x + s * 4.05, 3.15, -68.4), Vector3(0.7, 6.3, 1.2), SAND, true)
		t.piece(Vector3(x + s * 2.2, 2.1, -77.47), Vector3(0.4, 4.2, 0.35), GOLD)
		t.piece(Vector3(x + s * 1.86, 0.027, -71.5), Vector3(0.082, 0.012, 15.9), SUN)
		var post: float = x + 4.2 * s
		t.piece(Vector3(post, 2.4, -67.76), Vector3(0.97, 4.8, 0.62), paint)
		for y in [0.38, 3.56]:
			t.piece(Vector3(post, y, -67.7), Vector3(1.29, 0.41, 0.85), CREAM)
			t.piece(Vector3(post, y + 0.28, -67.7), Vector3(1.22, 0.15, 0.76), GOLD)
		for z in [-71.0, -75.4]:
			t.piece(Vector3(post, 3.1, z), Vector3(0.61, 6.2, 0.7), paint)
			t.piece(Vector3(post, 2.3, z), Vector3(0.93, 0.68, 0.48), SUN, PI/4)
		# Chamfer the upper corners of the entry arch above jumping height.
		for j in 5:
			var h := (5 - j) * 0.47
			t.piece(Vector3(x + s * (3.5 - j * 0.43), 6.32 - h * 0.5, -68.46),
					Vector3(0.44, h, 1.24), CREAM)
		t.piece(Vector3(x + s * 2.75, 5.0, -68.02), Vector3(0.44, 3.45, 1.47), paint, s * 0.74)
		t.piece(Vector3(x + s * 4.4, 5.33, -67.72), Vector3(0.62, 0.62, 0.32), GOLD, PI/4)
	t.piece(Vector3(x, 6.15, -68.04), Vector3(3.47, 0.35, 1.5), paint)
	t.piece(Vector3(x, 7.2, -67.8), Vector3(9.96, 1.66, 0.85), paint)
	for y in [6.42, 7.96]:
		t.piece(Vector3(x, y, -67.8), Vector3(10.12, 0.12, 1.08), SUN)
	var label := Label3D.new()
	label.text = Route.WORLDS[i]
	label.font_size = 112
	var width := ThemeDB.fallback_font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 112).x
	label.pixel_size = minf(0.009, 9.23 / width)
	label.outline_size = 10
	label.outline_modulate = INK
	label.modulate = IVORY
	label.position = Vector3(x, 7.19, -67.25)
	add_child(label)
	_crest(t, Vector3(x, 9.17, -67.81), i)


func _disc(parent: Node3D, at: Vector3, radius: float, paint: Color) -> void:
	var face := CylinderMesh.new()
	face.top_radius = radius
	face.bottom_radius = radius
	face.height = 0.15
	face.radial_segments = 24
	face.material = _material(paint)
	var plate := MeshInstance3D.new()
	plate.mesh = face
	plate.rotation.x = PI/2
	plate.position = at
	parent.add_child(plate)


# Four distinct silhouettes above the portals, readable even without the labels.
func _crest(t: Trim, at: Vector3, i: int) -> void:
	_disc(self, at, 1.47, SUN)
	_disc(self, at + Vector3.BACK * 0.11, 1.33, FLAGS[i])
	var p := at + Vector3.BACK * 0.25
	match i:
		0: # Sun
			_disc(self, p, 0.54, SUN)
			for j in 12:
				var a := j * TAU / 12
				t.piece(p + Vector3(sin(a), cos(a), 0) * 0.9, Vector3(0.16, 0.44, 0.12), IVORY, -a)
		1: # Labyrinth
			var path := [Vector2(0, 0), Vector2(0, 0.4), Vector2(0.4, 0.4), Vector2(0.4, -0.4),
					Vector2(-0.4, -0.4), Vector2(-0.4, 0.8), Vector2(0.8, 0.8), Vector2(0.8, -0.8),
					Vector2(-0.8, -0.8), Vector2(-0.8, 0.42)]
			for k in range(1, path.size()):
				var mid: Vector2 = (path[k] + path[k-1]) / 2
				var size: Vector2 = (path[k] - path[k-1]).abs() + Vector2.ONE * 0.18
				t.piece(p + Vector3(mid.x, mid.y, 0), Vector3(size.x, size.y, 0.12), IVORY)
		2: # Breakers
			for row in [-1, 0, 1]:
				for j in 4:
					t.piece(p + Vector3((j - 1.5) * 0.46, row * 0.52, 0),
							Vector3(0.64, 0.21, 0.12), IVORY if row == 1 else AQUA, 0.57 if j % 2 else -0.57)
		3: # Crescent and star
			_disc(self, p + Vector3.LEFT * 0.15, 0.88, IVORY)
			_disc(self, p + Vector3(0.18, 0.26, 0.13), 0.77, FLAGS[i])
			t.piece(p + Vector3(0.52, 0.21, 0.27), Vector3(0.54, 0.54, 0.11), SUN, PI/4)


func _door(x: float, paint: Color) -> void:
	var gate := StaticBody3D.new()
	var portal := Node3D.new()
	add_child(gate)
	add_child(portal)
	_gates.append(gate)
	_portals.append(portal)
	var shape := BoxShape3D.new()
	shape.size = Vector3(4, 4.2, 0.4)
	var body := CollisionShape3D.new()
	body.shape = shape
	body.position = Vector3(x, 2.1, DOOR_Z)
	gate.add_child(body)
	var shut := Trim.new()
	shut.piece(body.position, shape.size, INK)
	for j in 10:
		shut.piece(Vector3(x + (j - 4.5) * 0.4, 2.1, -77.76), Vector3(0.36, 4.18, 0.12), paint)
	for y in [0.57, 3.63]:
		shut.piece(Vector3(x, y, -77.63), Vector3(4, 0.23, 0.14), INK)
	# Repeat the lock at the arch where the rear door is hidden from oblique views.
	var sign_at := Vector3(x, 4.73, -67.62)
	for at in [sign_at, Vector3(x, 2.1, -77.44)]:
		_disc(gate, at, 1.07, INK)
		var p: Vector3 = at + Vector3.BACK * 0.17
		_disc(gate, p + Vector3.UP * 0.29, 0.46, IVORY)
		_disc(gate, p + Vector3(0, 0.29, 0.07), 0.24, INK)
		shut.piece(p + Vector3(0, -0.22, 0.19), Vector3(1.15, 0.83, 0.19), SUN)
		shut.piece(p + Vector3(0, -0.28, 0.3), Vector3(0.14, 0.29, 0.09), INK)
		_disc(gate, p + Vector3(0, -0.12, 0.31), 0.145, INK)
	for s in [-1, 1]:
		_block(sign_at + Vector3(s * 0.43, 1.01, 0), Vector3(0.11, 0.84, 0.14), GOLD)
	_disc(portal, sign_at, 1.07, INK)
	# Keep checked portals passable but lead the player to the current realm.
	var check := Trim.new()
	check.piece(sign_at + Vector3(-0.36, -0.15, 0.18), Vector3(0.75, 0.24, 0.11), AQUA, -0.76)
	check.piece(sign_at + Vector3(0.22, 0.02, 0.19), Vector3(1.23, 0.24, 0.11), AQUA, 0.91)
	check.build(portal)
	_checks.append(check)
	# The open arch replaces the lock until the realm is complete.
	var arch := Trim.new()
	for s in [-1, 1]:
		arch.piece(sign_at + Vector3(s * 0.52, -0.32, 0.18), Vector3(0.22, 0.76, 0.11), IVORY)
	for j in 7:
		var angle := (j - 3) * PI / 7
		var stone := Vector3(sin(angle) * 0.52, 0.06 + cos(angle) * 0.52, 0.18)
		arch.piece(sign_at + stone, Vector3(0.26, 0.22, 0.11), SUN if j == 3 else IVORY, -angle)
	arch.build(portal)
	_arches.append(arch)
	shut.build(gate)
	var backdrop := _block(Vector3(x, 2.1, -79.4), Vector3(7.4, 5.4, 0.08), paint)
	var glow := ShaderMaterial.new()
	glow.shader = _vortex
	glow.set_shader_parameter("coat", paint)
	backdrop.material_override = glow
	backdrop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	backdrop.reparent(portal)
