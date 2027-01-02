@tool
extends "res://levels/kiln_masonry.gd"
## Only the five curtains and the south gate bound the deck. The outlying
## towers and palm islands are scenery, beyond the player's collision fence.
const SEA_SURFACE := preload("res://levels/ijsselmeer.gdshader")
const ISLAND_PALMS := preload("res://levels/bazaar_palms.gd")
const COBALT := Color("15559a")
const AZURE := Color("2586bf")
const GATE_X := -20.0


func _ramparts() -> void:
	_lower_floor(Rect2(-50, -52, 100, 104), [
			Vector2(24, 19), Vector2(24, 11), Vector2(24, 1), Vector2(16, 1),
			Vector2(16, -9), Vector2(16, -17)],
			Rect2(12, -5, 16, 12), Gallery.Style.SUN)
	var bounds := StaticBody3D.new()
	bounds.collision_layer = 32
	bounds.collision_mask = 0
	add_child(bounds)
	_curtain(bounds, Vector3(0, 0, -52.5), 102)
	for side in [-1, 1]:
		_curtain(bounds, Vector3(side * 50.5, 0, 0), 104, PI/2)
		var edge: float = side * 51.0
		var jamb: float = GATE_X + side * 6.5
		_curtain(bounds, Vector3((edge + jamb)/2, 0, 52.5), absf(edge - jamb))
	_high_fence(bounds, Vector3(GATE_X, 8.9, 52.5), 13, 0.0)
	_south_gate()
	_islets()


# The high fence stops boosted jumps. Water and sand pass through the gaps.
func _high_fence(bounds: StaticBody3D, foot: Vector3, span: float, yaw: float) -> void:
	var fence := CollisionShape3D.new()
	var wall := BoxShape3D.new()
	wall.size = Vector3(span, 40, 1)
	fence.shape = wall
	fence.position = foot + Vector3.UP * 20
	fence.rotation.y = yaw
	bounds.add_child(fence)


func _curtain(bounds: StaticBody3D, origin: Vector3, span: float, yaw := 0.0) -> void:
	var along := EAST.rotated(Vector3.UP, yaw)
	_block(origin + Vector3.UP * 0.62, Vector3(1, 1.24, span) if yaw else
			Vector3(span, 1.24, 1), SAND, true)
	_high_fence(bounds, origin + Vector3.UP * 1.2, span, yaw)
	for row in [[0.14, 0.28, BRICK], [1.02, 0.14, LAPIS], [1.19, 0.2, GLAZE]]:
		_slat(origin + Vector3.UP * row[0], Vector3(span, row[1], 1.12), row[2], 0, 0, yaw)
	var count := roundi(span / 3.15)
	var merlon := BoxShape3D.new()
	merlon.size = Vector3(1, 0.9, 1.5) if yaw else Vector3(1.5, 0.9, 1)
	for i in count:
		var p := origin + along * span * ((i + 0.5) / count - 0.5)
		_collision(p + Vector3.UP * 1.69, merlon)
		_slat(p + Vector3.UP * 1.64, Vector3(1.5, 0.72, 1), CLAY, 0, 0, yaw)
		_slat(p + Vector3.UP * 2.06, Vector3(1.69, 0.16, 1.12), GLAZE, 0, 0, yaw)


func _south_gate() -> void:
	$ExitGate.position = Vector3(GATE_X, 0, 52)
	var gate := $ExitGate.position as Vector3
	_block(gate + Vector3(0, -0.25, 0.8), Vector3(3.6, 0.5, 1.6), FLOOR, true)
	# Let the gate's lit passage fill the opening when its leaves slide apart.
	var stop := BoxShape3D.new()
	stop.size = Vector3(3.6, 3, 0.2)
	_collision(gate + Vector3(0, 1.5, 1.7), stop)
	_block(gate + Vector3(0, 6, 1.2), Vector3(13, 6, 2.4), SAND, true)
	_arch(gate + Vector3(0, 3.15, -0.12), 2.52, 0.52)
	for row in [[7.8, 0.42, COBALT], [8.23, 0.44, GLAZE], [8.84, 0.32, GOLD]]:
		_slat(gate + Vector3(0, row[0], 0.75), Vector3(10.4, row[1], 2.18), row[2])
	for i in range(-2, 3):
		_slat(gate + Vector3(i * 1.3, 9.54, 0.52), Vector3(0.78, 1.08, 0.88), BRICK)
		_slat(gate + Vector3(i * 1.3, 10.08, 0.52), Vector3(0.94, 0.16, 1.03), SALT)
	var cap := SphereMesh.new()
	cap.radius = 2.48
	cap.height = 3.75
	cap.is_hemisphere = true
	cap.material = _material(COBALT)
	for side in [-1, 1]:
		_block(gate + Vector3(side * 3.95, 1.5, 1), Vector3(5.1, 3, 2), SAND, true)
		var foot := gate + Vector3(side * 4.4, 0, 2.55)
		_ring(foot + Vector3.UP * 7, 4.74, 14, SALT)
		for row in [[8.53, 5.0, 0.28, COBALT], [9.14, 5.37, 0.68, GLAZE],
				[11.47, 4.95, 3.98, BRICK], [13.64, 5.26, 0.4, LAPIS],
				[14.03, 5.64, 0.42, GOLD], [14.3, 5.37, 0.16, CREAM],
				[17.9, 0.72, 0.85, GOLD], [18.65, 0.16, 1.25, BRASS]]:
			_ring(foot + Vector3.UP * row[0], row[1], row[2], row[3])
		var dome := MeshInstance3D.new()
		dome.mesh = cap
		dome.position = foot + Vector3.UP * 14.3
		add_child(dome)
		for i in 10:
			var a := i * TAU/10
			var window := foot + NORTH.rotated(Vector3.UP, a) * 2.44
			_slat(window + Vector3.UP * 11.46, Vector3(0.69, 2.33, 0.19), DEEP, 0, 0, a)
			_slat(window + Vector3.UP * 10.24, Vector3(1.05, 0.22, 0.43), GLAZE, 0, 0, a)
		var banner := gate + Vector3(side * 4.4, 4.55, -0.14)
		_slat(banner, Vector3(2.52, 7.1, 0.16), COBALT)
		for edge in [-1, 1]:
			_slat(banner + Vector3(edge * 1.05, 0, -0.1), Vector3(0.1, 7.1, 0.08), GOLD)
		for j in range(-1, 2):
			var diamond := banner + Vector3(0, j * 1.89, -0.14)
			_slat(diamond, Vector3(1.15, 1.15, 0.11), GLAZE, PI/4)
			_slat(diamond + NORTH * 0.08, Vector3(0.74, 0.74, 0.09), AZURE, PI/4)


# The shared courtyard sky has sand below the horizon. Extend the sea haze
# behind the islands without replacing that environment or adding a texture.
func _sea_haze() -> void:
	var paint := StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	paint.vertex_color_use_as_albedo = true
	paint.vertex_color_is_srgb = true
	var edge := ImmediateMesh.new()
	var levels := [-6.0, 1.0, 12.0, 18.0]
	var tones := [Color("377fb5"), Color("83cfe4"), Color("bbdfed"), Color("bbdfed00")]
	for row in 3:
		edge.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP, paint)
		for step in 33:
			var p := NORTH.rotated(Vector3.UP, step * TAU/32) * 104
			for i in [row, row+1]:
				edge.surface_set_color(tones[i])
				edge.surface_add_vertex(p + Vector3.UP * levels[i])
		edge.surface_end()
	var haze := MeshInstance3D.new()
	haze.mesh = edge
	haze.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(haze)


func _islets() -> void:
	_sea_haze()
	var sea := _block(Vector3(0, -5.9, 0), Vector3(224, 0.12, 224), TEAL)
	var ripples := ShaderMaterial.new()
	ripples.shader = SEA_SURFACE
	sea.material_override = ripples
	sea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var palms := ISLAND_PALMS.new()
	for p: Vector3 in [Vector3(-68, 14, -55), Vector3(-20, 8, -82), Vector3(38, 15, -66),
			Vector3(78, 11, -35), Vector3(68, 7, 29), Vector3(44, 16, 67),
			Vector3(-47, 10, 69), Vector3(-74, 12, 12)]:
		var foot := Vector3(p.x, -4.3, p.z)
		_ring(foot + Vector3.DOWN * 1.36, 20, 2.72, SALT)
		_ring(foot, 16.3, 0.52, GLAZE)
		_ring(foot + Vector3.UP * p.y/2, 7.26, p.y, SAND)
		var rim := foot + Vector3.UP * p.y
		_ring(rim + Vector3.DOWN * 0.66, 7.52, 0.55, LAPIS)
		_ring(rim + Vector3.DOWN * 0.18, 7.94, 0.41, GLAZE)
		for i in 12:
			var a := i * TAU/12
			var block := rim + NORTH.rotated(Vector3.UP, a) * 3.38
			_slat(block + Vector3.UP * 0.6, Vector3(1.13, 1.2, 0.91), CLAY, 0, 0, a)
			_slat(block + Vector3.UP * 1.25, Vector3(1.24, 0.19, 1.03), CREAM, 0, 0, a)
			if i % 2:
				_slat(block + Vector3.DOWN * 2.93, Vector3(0.39, 1.93, 0.63), DEEP, 0, 0, a)
		var toward := -Vector3(p.x, 0, p.z).normalized()
		palms.build(self, foot + toward * 5.73 + Vector3.UP * 0.26, p.y * 0.66)
