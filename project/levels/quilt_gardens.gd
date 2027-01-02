@tool
extends "res://levels/moon_court.gd"
## Quilt Gardens. The west walk rises above a loose fold in the terrace.
## The two wings meet at the loom, then open into a separate garden.
const ROSE := Color("bd416d")
const VIOLET := Color("664886")
const THREAD := Color("ffcd77")
const INLAY := Color("3ec1be")
var _flowers := SurfaceTool.new()


func _ready() -> void:
	_paving()
	_night()
	_materials[FLOOR].shader = preload("res://levels/quilt_paths.gdshader")
	_materials[BRICK].set_shader_parameter("tint", Color("69608a"))
	_materials[SAND].set_shader_parameter("tint", Color("c49485"))
	for paint in [SAND, BRICK]:
		_materials[paint].set_shader_parameter("court_half_extent", Vector2(56, 58))
	_limits.collision_layer = 32
	_limits.collision_mask = 0
	add_child(_limits)
	_flowers.begin(Mesh.PRIMITIVE_TRIANGLES)
	_perimeter()
	_west_walk()
	_lantern_gate(0, -36)
	_lantern_gate(38, -58)
	_garden_courts()
	_loom()
	_sky_garden()
	_finish()


func _perimeter() -> void:
	_lower_floor(Rect2(-56, -58, 112, 116), [
			Vector2(-51, 32), Vector2(-43, 32), Vector2(-28, 32), Vector2(-28, 21),
			Vector2(8, 21), Vector2(8, 40), Vector2(27, 40), Vector2(35, 40)],
			Rect2(-20, 13, 20, 16), Gallery.Style.DREAM, 2)
	_rim(Vector3(-56, 0, 58), Vector3(56, 0, 58))
	_rim(Vector3(56, 0, 58), Vector3(56, 0, -58))
	_rim(Vector3(-56, 0, 58), Vector3(-56, 0, 16))
	_rim(Vector3(-56, 6, 16), Vector3(-56, 6, -16))
	_rim(Vector3(-56, 0, -16), Vector3(-56, 0, -58))
	$ExitGate.position = Vector3(38, 0, -58)
	$ExitGate.rotation.y = 0.0
	# Solid receiving bay beyond the crossing plane, away from the boundary stops.
	_rock_block(36, 40, -60, -58, 2, FLOOR, -2)
	_rock_block(36, 40, -61, -60, 5, DUSK)
	for side in [-1, 1]:
		_block(Vector3(38+1.7*side, 1.5, -59), Vector3(0.6, 3, 2), DUSK, true)


func _west_walk() -> void:
	# Leave a low seam through the eastern face, tall enough for a crawl.
	_rock_block(-56, -30, -16, 16, 5, BRICK)
	_rock_block(-30, -20, -16, -12, 5, BRICK)
	_rock_block(-30, -20, -8, 16, 5, BRICK)
	_rock_block(-30, -20, -12, -8, 3.86, BRICK, 1.14)
	_rock_block(-56, -20, -16, 16, 1, FLOOR, 5)
	_rock_block(-20, 0, -4, 4, 1, FLOOR, 5)
	_steps(Vector3(-34, 0, 30), NORTH, ROSE)
	_steps(Vector3(-34, 0, -30), -NORTH, ROSE)
	_steps(Vector3(14, 0, 0), -EAST, INLAY)
	for s in [-1, 1]:
		_guardrail(Vector3(-56, 6, 16*s), Vector3(-38, 6, 16*s), VIOLET)
		_guardrail(Vector3(-30, 6, 16*s), Vector3(-20, 6, 16*s), VIOLET)
		_guardrail(Vector3(-20, 6, 16*s), Vector3(-20, 6, 4*s), VIOLET)
		_guardrail(Vector3(-20, 6, 4*s), Vector3(0, 6, 4*s), VIOLET)
		for y in [4.95, 5.84]:
			_slat(Vector3(-38, y, 16*s), Vector3(36.2, 0.26, 0.4), DUSK)
			_slat(Vector3(-10, y, 4*s), Vector3(20.1, 0.26, 0.4), BLUE_TILE)
			_slat(Vector3(-20, y, 10*s), Vector3(0.4, 0.26, 12.2), DUSK)
		for i in 12:
			_window(Vector3(-54.5 + 3*i, 2.64, 16.02*s), 0.0 if s > 0 else PI)
		for i in 17:
			var hang := Vector3(-19.6 + 1.2*i, 4.9, 4.08*s)
			_slat(hang, Vector3(1.18, 1.18, 0.12), ROSE if i < 9 else INLAY, PI/4)
			if i % 2 == 0:
				_jewel(hang - Vector3.UP*0.61, 0.61, 0.0 if s > 0 else PI)
	for i in 9:
		var z := -14.1 + 3.6*i
		_slat(Vector3(-19.96, 3.1, z), Vector3(0.19, 3.79, 0.26), VIOLET)
		_jewel(Vector3(-19.85, 3.56, z), 0.91, PI/2)
	# A broken line of stitches lifts to reveal the low passage.
	for i in 31:
		var z := -15.0 + i
		var height := 1.26 if absf(z+10.0) < 2.5 else 0.32
		_slat(Vector3(-19.97, height, z), Vector3(0.09, 0.083, 0.64), THREAD)
	_halo(Vector3(-20.5, 0.53, -10), PI/2, 5.2, 1.4, Color(0.25, 0.77, 1, 0.5))
	_lantern(Vector3(-29.6, 0.48, -11.4))


# Each aperture is part of the shared geometry. The solo encounter supplies
# the sliding door at the loom and the condition for opening the far gate.
func _lantern_gate(x: int, z: int) -> void:
	var side_depth := 0.8
	for s in [-1, 1]:
		var length: float = 56 - s*x - 1.4
		var cx: float = x + s*(1.4 + length/2)
		_block(Vector3(cx, 4.5, z-0.4), Vector3(length, 9.0, side_depth), BRICK, true)
		for row in [0.56, 3.6, 8.67]:
			_slat(Vector3(cx, row, z-0.4), Vector3(length, 0.29, 1.16), BLUE_TILE)
			_slat(Vector3(cx, row+0.18, z-0.4), Vector3(length, 0.083, 1.21), THREAD)
		for j in floori(length/4.0):
			var at := Vector3(x+s*(4 + 4*j), 0, z)
			_window(at + Vector3.UP*5.52, 0)
			_window(at + Vector3(0, 5.52, -0.8), PI)
			_jewel(at + Vector3.UP*2.15, 1.35)
			_slat(at + Vector3(s*1.74, 4.5, -0.4), Vector3(0.39, 9.3, 1.18), DUSK)
	_block(Vector3(x, 6.0, z-0.4), Vector3(2.8, 6, side_depth), BRICK, true)
	_arch(Vector3(x, 3.34, z+0.22), 2.68, 0.64)
	_jump_limit(_limits, Vector3(0, 24, z-0.4), Vector3(112, 30, 0.8))
	for s in [-1, 1]:
		_lantern(Vector3(x+2.6*s, 2.4, z+0.4))
	if z == -58:
		_jewel(Vector3(38, 6.13, -57.7), 2.48)
		_crescent(Vector3(38, 13.1, -58.2), 3.51, 0.5)


func _garden_courts() -> void:
	for s in [-1, 1]:
		_bed(s*10, 42, 3, 5, 1.3)
		_spool(Vector3(s*26, 0, 46), 2.83, 6.4, VIOLET)
		_atelier(Vector3(s*43, 0, 42), 4, 11)
	_bed(-49, 24, 3, 4, 2.2)
	_bed(-16, 20, 3, 6, 1.5)
	_bed(9, 21, 4, 4, 1.5)
	_bed(24, 23, 3, 6, 2.2)
	_bed(47, 25, 4, 3, 1.3)
	_bed(46, 10, 2, 7, 3.2)
	_bed(52, 5, 4, 2, 3.2)
	_spool(Vector3(25, 0, 9), 2.84, 5.5, INLAY)
	_atelier(Vector3(24, 0, -12), 4, 10)
	_bed(49, -10, 3, 6, 2.2)
	_spool(Vector3(-49, 0, -24), 2.84, 4.5, VIOLET)
	_atelier(Vector3(-16, 0, -23), 3, 12)
	_bed(10, -14, 3, 5, 2.4)
	_bed(-46, -43, 3, 3, 2.4)
	_bed(-23, -48, 3, 6, 2.4)
	_atelier(Vector3(20, 0, -45), 4, 9)
	_spool(Vector3(50, 0, -51), 2.84, 6.0, ROSE)
	_bed(32, -39, 3, 2, 1.45)
	_atelier(Vector3(-48, 6, -5), 3, 11)
	_spool(Vector3(-24, 6, 8), 1.92, 3.7, ROSE)
	_emblem(Vector3(-34, 6, -6), true)
	_emblem(Vector3(37, 0, -6), false)
	_crate(&"Silk", Vector3(-5, 0, 44), 1.58)
	_crate(&"Satin", Vector3(6, 0, 36), 1.62)
	_crate(&"Thread", Vector3(-45, 0, 36), 1.48)
	_crate(&"Felt", Vector3(43, 0, 17), 1.62)
	_crate(&"Reed", Vector3(17, 0, -21), 1.48)
	_crate(&"Shuttle", Vector3(-39, 0, -32), 1.62)
	_crate(&"Spindle", Vector3(-53, 6, 13), 1.48)
	_crate(&"Needles", Vector3(-11, 0, -40), 1.48)
	_crate(&"Bobbin", Vector3(32, 0, -56), 1.62)


func _bed(x: int, z: int, dx: int, dz: int, top: float) -> void:
	var axis := NORTH if dz > dx else EAST
	var extent := maxi(dx, dz)
	var span := Vector3(2*dx, 0, 2*dz)
	var origin := Vector3(x, 0, z)
	_block(origin + Vector3.UP*top/2, span + Vector3.UP*top, BLUE_TILE, true)
	for y in [0.19, top-0.18]:
		_slat(origin + Vector3.UP*y, span + Vector3(0.13, 0.14, 0.13), HONEY)
	var offset := origin + Vector3.UP*(top-1.0)
	for i in extent-1:
		var at := offset + axis*(2*i + 2 - extent)
		_lotus(_flowers, at, 1.53 + 0.29*sin(z+i), x+i, atan2(-x, -z))
	if top >= 2.0:
		_palm(_flowers, origin, top + 5.4 + 0.64*cos(z), z)


func _spool(at: Vector3, r: float, height: float, paint: Color) -> void:
	var cylinder := CylinderShape3D.new()
	cylinder.height = height
	cylinder.radius = r
	_collision(at + Vector3.UP*height/2, cylinder)
	for y in [0.23, height-0.23]:
		_ring(at + Vector3.UP*y, 2*r, 0.46, PINE)
		_ring(at + Vector3.UP*y, 2*r + 0.08, 0.085, THREAD)
	var turns := ceili((height-0.9)/0.24)
	var step := (height-0.9)/turns
	for i in turns:
		var axis := at + Vector3.UP*(0.45 + (i+0.5)*step)
		_ring(axis, 2*r-0.35 if i%2 else 2*r-0.4, step+0.01, paint.lightened(0.11*sin(i*1.67)+0.13))
	for s in [-1, 1]:
		var pin := at + Vector3(0.4*s, height, 0)
		_slat(pin + Vector3(0.3*s, 1.2, 0), Vector3(0.09, 2.5, 0.09), THREAD, -s*0.25)
		_jewel(pin + Vector3(0.6*s, 2.4, 0), 0.77)


func _atelier(at: Vector3, r: float, height: float) -> void:
	_block(at + Vector3.UP*height*0.5, Vector3(r*2, height, r*2), BRICK, true)
	for h in [0.49, 3.64, height-0.4]:
		_slat(at + Vector3.UP*h, Vector3(2*r+0.22, 0.36, 2*r+0.22), VIOLET)
		_slat(at + Vector3.UP*(h+0.21), Vector3(2*r+0.27, 0.06, 2*r+0.27), THREAD)
	for i in 4:
		var angle := PI*i/2
		var face := at + Vector3.BACK.rotated(Vector3.UP, angle)*r
		for j in [-1, 0, 1]:
			_window(face + EAST.rotated(Vector3.UP, angle)*(j*r*0.52) + Vector3.UP*2.15, angle)
		_jewel(face + Vector3.UP*(height*0.64), 1.85, angle)
	_dome(at + Vector3.UP*height, r)


func _emblem(base: Vector3, west: bool) -> void:
	for s in [-1, 1]:
		var foot: Vector3 = base + Vector3.RIGHT*s*6
		_block(foot + Vector3.UP*4, Vector3(4, 8, 4), SAND, true)
		for y in [0.34, 3.84, 7.72]:
			_slat(foot + Vector3.UP*y, Vector3(4.23, 0.42, 4.23), ROSE if west else INLAY)
			_slat(foot + Vector3.UP*(y+0.23), Vector3(4.27, 0.073, 4.27), THREAD)
		_window(foot + Vector3(0, 2.13, 2.03), 0)
		_jewel(foot + Vector3(0, 5.93, 2.03), 1.59)
		_dome(foot + Vector3.UP*8.01, 2.2)
	_arch(base + Vector3.UP*3.71, 4.02, 0.73)
	var emblem := base + Vector3.UP*10.91
	if west:
		_crescent(emblem, 3.8, 0.47)
	else:
		_jewel(emblem, 5.6)
	for i in 32:
		var angle := TAU*i/32
		var point := emblem + Vector3.UP.rotated(Vector3.BACK, angle)*4.3
		_slat(point, Vector3(0.52, 0.13 if i%2 else 0.42, 0.12), THREAD, angle)


# A suspended warp is visible over the bridge. The bobbins turn the corners
# of the arch, leaving the full gate aperture clear on both sides.
func _loom() -> void:
	for h in [10.26, 19.27]:
		_slat(Vector3(0, h, -36.4), Vector3(21.3, 0.64, 0.45), GILT)
	for s in [-1, 1]:
		var foot := Vector3(s*10, 9.0, -36.4)
		_spool(foot, 1.75, 12.0, ROSE if s < 0 else INLAY)
		_dome(foot + Vector3.UP*12.01, 1.91)
		for i in 15:
			var x: float = s*(0.28+i*0.52)
			_slat(Vector3(x, 14.6, -36.45), Vector3(0.106, 9, 0.13), ROSE if s < 0 else INLAY)
	# Moon above the lock, mirrored at the eye of the loom over the key.
	_crescent(Vector3(0, 15, -36.14), 5.51, 0.47)
	_jewel(Vector3(2, 16, -35.95), 2.26)
	_crescent(Vector3(0, 5.55, -47.7), 3.35, 0.47)
	_jewel(Vector3(1.11, 6.25, -47.5), 1.55)
	_rose(Vector3(0, 0, -46), 3.56, ROSE)


func _sky_garden() -> void:
	for s in [-1, 1]:
		for i in 16:
			var foot := Vector3(s*(62 + 1.7*cos(i)), 0, i*7.58-57)
			var height := 9 + sin(i*1.32)*3.2
			_palm(_flowers, foot, height, i*0.73)
			if i % 2:
				_lotus(_flowers, foot - Vector3.RIGHT*s*2.5, 2.2, i, -s*PI/2)
		for i in 14:
			var angle := (i+0.5)*PI/14
			var at := Vector3(s*sin(angle), 0, -cos(angle))*102
			var height := 11.0 + 5.4*sin(i*1.32 + s)
			_ring(at, 15, height*2, DUSK)
			_ring(at + Vector3.UP*height, 15.6, 0.57, BLUE_TILE)
			if i%2 == 0:
				_dome(at + Vector3.UP*height, 7.7)


func _finish() -> void:
	var leaf := StandardMaterial3D.new()
	leaf.vertex_color_use_as_albedo = true
	leaf.vertex_color_is_srgb = true
	leaf.cull_mode = BaseMaterial3D.CULL_DISABLED
	leaf.roughness = 0.94
	_flowers.set_material(leaf)
	_flowers.generate_normals()
	var plants := MeshInstance3D.new()
	plants.mesh = _flowers.commit()
	add_child(plants)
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
