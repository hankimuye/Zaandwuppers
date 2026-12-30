@tool
extends "res://levels/bucket_lane.gd"
## A high curtain wall. The two side galleries flank the gate at the north end.
const Palms := preload("res://levels/bazaar_palms.gd")
const WATER := preload("res://levels/ijsselmeer.gdshader")
const RUST := Color("a63920")
const MALACHITE := Color("116567")
const GILT := Color("ffc95b")
var _cloth := SurfaceTool.new()


func _ready() -> void:
	$ExitGate.position = Vector3(0, 0, -13)
	$ExitGate.rotation.y = 0
	_cloth.begin(Mesh.PRIMITIVE_TRIANGLES)
	_deck()
	_gatehouse()
	_horizon()
	_batch(BoxMesh.new(), _trim)
	_batch(_drum(0.5), _bands)
	var fabric := StandardMaterial3D.new()
	fabric.vertex_color_use_as_albedo = true
	fabric.cull_mode = BaseMaterial3D.CULL_DISABLED
	_cloth.set_material(fabric)
	_cloth.generate_normals()
	var banners := MeshInstance3D.new()
	banners.mesh = _cloth.commit()
	add_child(banners)


func _deck() -> void:
	for tint in [FLOOR, SAND]:
		var stone := _material(tint) as ShaderMaterial
		stone.shader = MASONRY
		stone.set_shader_parameter("tint", Color("a49d8d") if tint == FLOOR else Color("d59a56"))
		stone.set_shader_parameter("court_half_extent", Vector2(7, 14))
	_block(Vector3(0, -0.4, -0.5), Vector3(15.6, 0.8, 29), FLOOR, true)
	_block(Vector3(0, 1.65, 14.42), Vector3(15.6, 3.3, 0.84), SAND, true)
	_gate(13.97, -1)
	_slat(Vector3(0, 3.36, 14.42), Vector3(16, 0.28, 1.14), CREAM)
	for i in range(-3, 4):
		_slat(Vector3(i*2.3, 3.91, 14.42), Vector3(1.31, 0.88, 0.81), CLAY)
		_slat(Vector3(i*2.3, 4.37, 14.42), Vector3(1.52, 0.14, 1.04), SALT)
	# Match the courtyard's player-only boundary. Raised props must never
	# provide a route over the parapet, but jets can pass between the merlons.
	var sides := StaticBody3D.new()
	sides.collision_layer = 32
	sides.collision_mask = 0
	add_child(sides)
	for side in [-1, 1]:
		var x: float = side * 7.4
		var boundary := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(0.8, 8, 28)
		boundary.shape = box
		boundary.position = Vector3(x, 5, 0)
		sides.add_child(boundary)
		_block(Vector3(x, 0.51, 0), Vector3(0.8, 1.02, 28), SAND, true)
		_slat(Vector3(x, 0.14, 0), Vector3(0.94, 0.28, 28), COPPER)
		_slat(Vector3(x, 0.91, 0), Vector3(0.95, 0.17, 28), CREAM)
		for i in range(-6, 7):
			_slat(Vector3(x, 1.32, i*2.12), Vector3(0.78, 0.66, 1.17), Color("c28d55"))
			_slat(Vector3(x, 1.68, i*2.12), Vector3(0.92, 0.16, 1.29), SALT)
		# Keep the coloured tiles at the sides to frame the landing.
		_slat(Vector3(side*6.2, 0.002, 0), Vector3(0.26, 0.008, 28), VERDIGRIS)
		for i in range(-9, 10):
			_slat(Vector3(side*6.2, 0.009, i*1.45), Vector3(0.15, 0.01, 0.15), SALT, 0, 0, PI/4)
		var pole := Vector3(x, 6.61, 2.12)
		_slat(pole + Vector3.DOWN*2.38, Vector3(0.13, 5.53, 0.13), OIL)
		_slat(pole + Vector3.UP*0.49, Vector3(0.26, 0.26, 0.26), GILT, PI/4)
		_line(pole, Vector3(side*3.08, 7.36, -11.08), side)


func _gatehouse() -> void:
	_block(Vector3(0, 5.32, -13.94), Vector3(2.8, 4.64, 2), SAND, true)
	_block(Vector3(0, 1.5, -14.97), Vector3(3.2, 3, 0.14), SAND, true)
	_slat(Vector3(0, 7.28, -13.94), Vector3(7.75, 0.16, 2.2), MALACHITE)
	_slat(Vector3(0, 7.63, -13.94), Vector3(8, 0.42, 2.55), CREAM)
	for i in range(-2, 3):
		_slat(Vector3(i*1.68, 8.21, -13.53), Vector3(0.99, 0.79, 0.89), CLAY)
		_slat(Vector3(i*1.68, 8.68, -13.53), Vector3(1.12, 0.18, 1.04), SALT)
	_sunburst(Vector3(0, 5.38, -12.88))
	for side in [-1, 1]:
		var x: float = side * 3.08
		_block(Vector3(side*2.57, 3.82, -13.94), Vector3(2.34, 7.64, 2), SAND, true)
		_block(Vector3(side*5.64, 2.76, -14.5), Vector3(3.8, 5.52, 1), SAND, true)
		_block(Vector3(side*5.64, 4.81, -12.55), Vector3(4.2, 1.42, 2.9), SAND, true)
		_block(Vector3(x, 3.82, -12.01), Vector3(1.04, 7.64, 1.86), SAND, true)
		for y in [0.36, 3.86, 7.48]:
			_slat(Vector3(x, y, -12), Vector3(1.26, 0.42, 2.1), SALT)
			_slat(Vector3(x, y-0.24, -12), Vector3(1.21, 0.1, 2.03), COPPER)
		_slat(Vector3(x, 6.97, -10.86), Vector3(2.23, 0.12, 0.13), OIL)
		_fork(Vector3(x, 6.97, -10.86), Vector3.RIGHT*1.76, 4.21, RUST if side < 0 else MALACHITE)
		_block(Vector3(side*7.24, 2.05, -11.55), Vector3(0.72, 4.1, 0.84), SAND, true)
		for y in [0.24, 2.42]:
			_slat(Vector3(side*7.18, y, -11.42), Vector3(0.91, 0.32, 1.04), SALT)
		_arcade(side*5.34)
		_slat(Vector3(side*5.68, 5.49, -12.45), Vector3(4.41, 0.29, 3.1), CREAM)
		for i in range(-6, 7):
			var a := PI*i/13
			_slat(Vector3(side*5.37 + 1.69*sin(a), 2.41 + 1.69*cos(a), -11.18),
					Vector3(0.41, 0.43, 0.48), CREAM if i%2 else COPPER, -a)
	# A framed supply cache conceals the west recess but leaves its inner end open.
	_chest(-5.84, -10.96)


func _sunburst(at: Vector3) -> void:
	for row in [[3.32, 0.0, COPPER], [3.14, 0.1, GILT], [2.98, 0.19, DEEP],
			[1.37, 0.32, OIL], [1.20, 0.4, GOLD], [0.91, 0.48, GILT]]:
		var frame := Basis(Vector3.RIGHT, PI/2).scaled_local(Vector3(row[0], 0.14, row[0]))
		_bands.append([Transform3D(frame, at + Vector3.BACK*row[1]), row[2]])
	for i in 16:
		var a := TAU*i/16
		var ray := at + Vector3(sin(a), cos(a), 0.28)
		_slat(ray, Vector3(0.14, 0.86 if i%2 else 0.61, 0.12), GILT, -a)


func _line(a: Vector3, b: Vector3, side: int) -> void:
	var prev := a
	for i in 7:
		var t := (i+1)/7.0
		var end := a.lerp(b, t) + Vector3.DOWN*4*t*(1-t)
		var frame := Basis.looking_at(end-prev).scaled_local(Vector3(0.045, 0.045, prev.distance_to(end)))
		_trim.append([Transform3D(frame, (prev+end)/2), OIL])
		var tint: Color = [RUST, MALACHITE, COPPER][posmod(i+side, 3)]
		_fork((prev+end)/2, (end-prev)*0.65, 1.85 if i%2 else 1.35, tint)
		prev = end


# All cloth shares one mesh. A gathering fold and a breeze pull each free end
# away from the supporting wall. Gold stitching runs right to the two points.
func _fork(top: Vector3, span: Vector3, length: float, tint: Color) -> void:
	var above: Array[Vector3] = []
	for j in 11:
		var v := j/10.0
		var row: Array[Vector3] = []
		for i in 17:
			var u := i/16.0
			# Pinch the middle six cloth panels to a point at either end of the lozenge.
			if i >= 5 and i <= 11 and j >= 2 and j <= 6:
				u = 0.5 + (i-8)*lerpf(0.001, 0.0625, 1.0-absf(j-4)/2.0)
			var hem := 1.0 - 0.28*(1-absf(2*u-1))
			var sag := v * lerpf(1.0, hem, smoothstep(0.58, 1, v))
			var ripple := v * (0.19 + 0.13*sin(u*10 + v*4) + 0.045*cos(v*12))
			var point := top + span*(u-0.5) + Vector3(0.18*v*v, -sag*length, ripple)
			row.append(point)
			if i > 0 and j > 0:
				var trim := i == 2 or i == 15 or j == 9
				var diamond := i > 5 and i <= 11 and j > 2 and j <= 6
				_cloth.set_color(GILT if trim or diamond else tint)
				for p in [above[i-1], above[i], row[i-1], row[i-1], above[i], point]:
					_cloth.add_vertex(p)
		above = row


func _horizon() -> void:
	var sea := _block(Vector3(0, -7, 0), Vector3(206, 0.1, 206), TEAL)
	var waves := ShaderMaterial.new()
	waves.shader = WATER
	sea.material_override = waves
	sea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var palms := Palms.new()
	for side in [-1, 1]:
		_slat(Vector3(side*11.0, -5.8, 0), Vector3(7.5, 4.3, 30), CLAY)
		for z in [-8.1, 8.4]:
			palms.build(self, Vector3(side*11.4, -3.65, z), side*z)
	for p: Vector3 in [Vector3(-14, 8.7, -18), Vector3(15, 6.4, -15),
			Vector3(-19, 5.1, 17), Vector3(13, 7.7, 20), Vector3(7, 13, -32),
			Vector3(-32, 4, -8), Vector3(37, 6, 4)]:
		var height := p.y + 8.0
		var wall := CylinderMesh.new()
		wall.height = height
		wall.top_radius = 2.42
		wall.bottom_radius = 3.28
		wall.material = _material(SAND)
		var tower := MeshInstance3D.new()
		tower.mesh = wall
		tower.position = p - Vector3.UP*height/2
		add_child(tower)
		for ring in [[5.2, -1.06, MALACHITE], [5.64, -0.58, COPPER], [5.87, -0.25, CREAM]]:
			var band := Basis.from_scale(Vector3(ring[0], 0.36, ring[0]))
			_bands.append([Transform3D(band, p + Vector3.UP*ring[1]), ring[2]])
		for i in 12:
			var a := i*TAU/12
			var radial := Vector3.BACK.rotated(Vector3.UP, a)
			_slat(p + radial*2.46 + Vector3.UP*0.46, Vector3(0.91, 1.04, 0.68), CLAY, 0, 0, a)
			_slat(p + radial*2.46 + Vector3.UP*1.01, Vector3(1.03, 0.18, 0.78), SALT, 0, 0, a)
			if i%2:
				_slat(p + radial*2.54 + Vector3.DOWN*2.64, Vector3(0.39, 1.72, 0.33), OIL, 0, 0, a)
		_slat(p + Vector3.UP*2, Vector3(0.11, 5, 0.11), OIL)
		_fork(p + Vector3(1.26, 4.27, 0), Vector3.RIGHT*2.5, 1.41, RUST)
