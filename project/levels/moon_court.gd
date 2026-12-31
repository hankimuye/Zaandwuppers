@tool
extends "res://levels/breakwater_stone.gd"
## Moon Court. The garden rises beyond the rails. Two observatories divide
## the outdoor courts, leaving an open arcade and two flanking routes.
const DUSK := Color("242349")
const BLUE_TILE := Color("2a767f")
const HONEY := Color("ffbf64")
const IVY := Color("16655b")
const TIP_ANGLE := 1.13
var _leaf_vertices := 0
var _glass := []
var _halos := []


func _ready() -> void:
	_paving()
	_night()
	_materials[BRICK].set_shader_parameter("tint", Color("69608a"))
	_materials[SAND].set_shader_parameter("tint", Color("c49485"))
	_limits.collision_layer = 32
	_limits.collision_mask = 0
	add_child(_limits)
	_rock_block(-13, 13, -24, 21, 2, FLOOR, -2)
	_rim(Vector3(13, 0, -24), Vector3(13, 0, 21))
	_rim(Vector3(-13, 0, -24), Vector3(-13, 0, -15))
	_rim(Vector3(-13, 0, -9), Vector3(-13, 0, 21))
	_rim(Vector3(-13, 0, -24), Vector3(13, 0, -24))
	_alcove()
	_gatehouse()
	_observatories()
	_orrery()
	_garden()
	_crate(&"Linen", Vector3(-11.6, 0, 16), 1.56)
	_crate(&"Spools", Vector3(11.6, 0, 0.5), 1.48)
	_crate(&"Bobbins", Vector3(-11.6, 0, -21.5), 1.62)
	_crate(&"Velvet", Vector3(11.6, 0, -18.5), 1.48)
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


# Keep light close to the surface it belongs to. Foreground geometry
# occludes the halo just as it occludes the glass.
func _halo(at: Vector3, yaw: float, width: float, height: float, light: Color) -> void:
	var axes := Basis(Vector3.UP, yaw).scaled_local(Vector3(width, height, 1.0))
	_halos.append([Transform3D(axes, at), light])


func _alcove() -> void:
	_rock_block(-19, -13, -15, -9, 2, FLOOR, -2)
	_rock_block(-20, -19, -16, -8, 6, BRICK)
	_rock_block(-20, -13, -16, -15, 6, SAND)
	_rock_block(-20, -13, -9, -8, 6, SAND)
	_rock_block(-20, -13, -16, -8, 0.6, DUSK, 5.4)
	_rock_block(-14, -13, -15, -9, 2.8, BRICK, 3.2)
	_jump_limit(_limits, Vector3(-13.1, 19, -12), Vector3(0.2, 30, 7))
	_arch(Vector3(-13, 2.65, -12), 3.1, 0.64, PI/2)
	_dome(Vector3(-16.5, 6, -12), 3.4)
	for z in [-16, -12, -8]:
		_slat(Vector3(-16.5, 5.94, z), Vector3(7.5, 0.41, 0.46), BLUE_TILE)
	for x in [-18.8, -16.6, -14.4]:
		_window(Vector3(x, 2.7, -7.98), 0)
		_window(Vector3(x, 2.7, -16.02), PI)
	_jewel(Vector3(-18.86, 2.77, -12), 2.95, PI/2)
	for z in [-15.5, -8.5]:
		_slat(Vector3(-13, 2.98, z), Vector3(0.54, 6.25, 0.77), BLUE_TILE)
		for y in [0.39, 2.74, 5.72]:
			_slat(Vector3(-13, y, z), Vector3(0.77, 0.2, 0.92), GILT)
		_lantern(Vector3(-18.5, 2.32, z + (-1 if z > -12 else 1)))


func _gatehouse() -> void:
	$ExitGate.position.z = 21
	_rock_block(-2, 2, 21, 23, 2, FLOOR, -2)
	_rock_block(-2, 2, 23, 24, 5, DUSK)
	_rock_block(-13, 13, 21, 22, 6, BRICK, 3)
	_arch(Vector3(0, 3.22, 21), 2.42, 0.74)
	_jump_limit(_limits, Vector3(0, 19, 21.5), Vector3(27, 30, 1))
	for s in [-1, 1]:
		_block(Vector3(7.2*s, 1.5, 21.5), Vector3(11.6, 3, 1), BRICK, true)
		_block(Vector3(1.7*s, 1.5, 22.5), Vector3(0.6, 3, 1), DUSK, true)
		_block(Vector3(11*s, 5.5, 22), Vector3(4, 11, 2), SAND, true)
		_lantern(Vector3(2.56*s, 2.35, 20.64))
		_dome(Vector3(11*s, 11, 22.9), 2.34)
		for y in [0.45, 3.18, 8.67]:
			_slat(Vector3(7.6*s, y, 20.95), Vector3(10.91, 0.34, 0.48), DUSK)
			_slat(Vector3(7.6*s, y+0.2, 20.91), Vector3(10.91, 0.09, 0.53), GILT)
		for j in 4:
			_window(Vector3(s*(3.92 + 1.34*j), 5.7, 20.98), PI)
		_jewel(Vector3(s*11, 6.06, 20.9), 2.4, PI)
	_slat(Vector3(0, 9.16, 21.3), Vector3(19, 0.44, 1.9), BLUE_TILE)
	_jewel(Vector3(0, 7.16, 20.86), 1.98, PI)


func _observatories() -> void:
	_portal(Vector3(0, 0, -3), 4.2, BLUE_TILE)
	for side in [-1, 1]:
		var x: float = side * 5.5
		_block(Vector3(x, 4.3, -3), Vector3(4, 8.6, 4), BRICK, true)
		_dome(Vector3(x, 8.6, -3), 2.18)
		for y in [0.34, 3.55, 7.64, 8.38]:
			_slat(Vector3(x, y, -3), Vector3(4.28, 0.29, 4.28), DUSK)
			_slat(Vector3(x, y+0.18, -3), Vector3(4.32, 0.08, 4.32), GILT)
		for i in 4:
			var a := PI*i/2
			var at := Vector3(x, 1.94, -3) + Vector3.BACK.rotated(Vector3.UP, a)*2.02
			for j in [-1, 0, 1]:
				_window(at + EAST.rotated(Vector3.UP, a)*1.02*j, a)
			_jewel(at + Vector3.UP*3.7, 2.26, a)


func _night() -> void:
	var glow := _material(LAMP) as StandardMaterial3D
	glow.emission_enabled = true
	glow.emission = LAMP
	glow.emission_energy_multiplier = 0.83
	var quilt := ShaderMaterial.new()
	quilt.shader = preload("res://levels/moon_quilt.gdshader")
	_materials[FLOOR] = quilt


# A two-sided crescent with a raised spine and gilded rims. Its two tips
# converge at the intersections of the offset circular arcs.
func _crescent(axis: Vector3, radius: float, turn: float) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rim := [0.0, 0.035, 0.09, 0.50, 0.91, 0.965, 1.0]
	var hues := [BRASS, HONEY, Color("fff3a2"), Color("ffce59"), Color("f49e40"), HONEY, BRASS]
	for i in 65:
		var t := i / 64.0
		var outer := Vector3.RIGHT.rotated(Vector3.BACK, lerpf(TIP_ANGLE, TAU-TIP_ANGLE, t))
		var inner := Vector3.RIGHT.rotated(Vector3.BACK, lerpf(PI-TIP_ANGLE, PI+TIP_ANGLE, t))
		inner.x += 2.0 * cos(TIP_ANGLE)
		for j in rim.size():
			var p := outer.lerp(inner, rim[j])
			p.z = (outer.x - inner.x) * (0.03 + 0.22 * sin(PI * rim[j]))
			tool.set_color(hues[j])
			tool.add_vertex(p * radius)
			if i and j:
				var n := i * rim.size() + j
				for corner in [n-8, n-7, n, n-8, n, n-1]:
					tool.add_index(corner)
	tool.generate_normals()
	var finish := StandardMaterial3D.new()
	finish.cull_mode = BaseMaterial3D.CULL_DISABLED
	finish.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	finish.vertex_color_use_as_albedo = true
	finish.vertex_color_is_srgb = true
	tool.set_material(finish)
	var moon := MeshInstance3D.new()
	moon.mesh = tool.commit()
	moon.position = axis
	moon.rotation.z = turn
	add_child(moon)
	var aura := MeshInstance3D.new()
	var veil := QuadMesh.new()
	veil.size = Vector2.ONE * 3.2
	var glow := ShaderMaterial.new()
	glow.shader = preload("res://levels/moon_halo.gdshader")
	glow.set_shader_parameter("offset", 2.0 * cos(TIP_ANGLE))
	veil.material = glow
	aura.mesh = veil
	aura.scale = Vector3.ONE * radius
	aura.position.z = 0.02
	aura.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	moon.add_child(aura)


func _jewel(at: Vector3, scale: float, yaw := 0.0) -> void:
	for i in 4:
		var a := PI * i / 4
		var length := scale * (1.0 if i%2 else 1.36)
		_slat(at, Vector3(scale*0.19, length, scale*0.15), GILT, a, 0, yaw)
	var stone := Basis.from_euler(Vector3(0, yaw, PI/4)).scaled_local(Vector3.ONE*0.52*scale)
	_glass.append([Transform3D(stone, at), LAMP])
	var face := at + Vector3.BACK.rotated(Vector3.UP, yaw) * (scale * 0.09)
	_halo(face, yaw, 2.62 * scale, 2.62 * scale, Color(1.0, 0.54, 0.17, 0.68))


func _dome(top: Vector3, r: float) -> void:
	# Malachite cupola, scalloped eaves and a long copper needle.
	_ring(top, r*2.15, 0.31, DUSK)
	_ring(top + Vector3.UP*0.18, r*2.14, 0.09, HONEY)
	var cap := SphereMesh.new()
	cap.is_hemisphere = true
	cap.radius = r
	cap.height = r*1.35
	cap.radial_segments = 24
	cap.rings = 9
	var visual := MeshInstance3D.new()
	visual.position = top + Vector3.UP*0.2
	visual.mesh = cap
	visual.material_override = _material(BLUE_TILE)
	add_child(visual)
	for i in 12:
		var a := TAU*i/12
		var ray := Vector3.BACK.rotated(Vector3.UP, a)
		for j in 7:
			var u := PI*j/14
			var v := PI*(j+1)/14
			_beam(visual.position + (ray*cos(u) + Vector3.UP*1.35*sin(u))*r,
					visual.position + (ray*cos(v) + Vector3.UP*1.35*sin(v))*r, 0.07, 0.07, GILT)
	_ring(top + Vector3.UP*r*1.41, 0.63, 0.4, GILT)
	_ring(top + Vector3.UP*r*1.89, 0.105, 1.22*r, BRASS)
	_jewel(top + Vector3.UP*r*2.32, 0.53)


func _orrery() -> void:
	var axis := Vector3(0, 7.6, -26.6)
	_crescent(axis, 5.7, 0.49)
	_jewel(axis + Vector3(1.8, 0.6, 0), 2.31)
	for i in 72:
		var a := TAU*i/72
		var up := Vector3.UP.rotated(Vector3.BACK, a)
		_slat(axis + up*6.35, Vector3(0.58, 0.24, 0.29), HONEY, a)
		_slat(axis + up*6.71, Vector3(0.09, 0.52 if i%3 else 0.86, 0.12), BRASS, a)
		if i%6 == 0:
			_jewel(axis + up*7.4, 0.65)
	for s in [-1, 1]:
		var base := Vector3(8.7*s, 0, -27.6)
		_ring(base + Vector3.UP*3, 3.8, 13, DUSK)
		for y in [1.32, 6, 9.18]:
			_ring(base + Vector3.UP*y, 4.12, 0.27, BLUE_TILE)
			_ring(base + Vector3.UP*(y+0.21), 4.16, 0.11, HONEY)
		_dome(base + Vector3.UP*9.39, 2.25)
		for i in 10:
			var a := TAU*i/10
			var out := Vector3.BACK.rotated(Vector3.UP, a)
			_window(base + out*1.88 + Vector3.UP*7.6, a)
			_window(base + out*1.88 + Vector3.UP*3.6, a)
	_lantern(Vector3(0, 1.42, -24.4))


func _window(at: Vector3, yaw: float) -> void:
	var out := Vector3.BACK.rotated(Vector3.UP, yaw)
	_slat(at, Vector3(0.85, 2.29, 0.18), DUSK, 0, 0, yaw)
	var pane := at + out*0.11
	_glass.append([Transform3D(Basis(Vector3.UP, yaw).scaled_local(Vector3(0.53, 1.63, 0.07)), pane), HONEY])
	_halo(pane + out * 0.045, yaw, 2.14, 4.12, Color(1.0, 0.43, 0.10, 0.46))
	for h in [-0.81, 0.81]:
		var frame := Basis.from_euler(Vector3(0, yaw, PI/4)).scaled_local(Vector3(0.38, 0.38, 0.07))
		_glass.append([Transform3D(frame, pane + Vector3.UP*h), HONEY])
	_slat(at + out*0.16, Vector3(0.09, 2.13, 0.12), COPPER, 0, 0, yaw)
	for h in [-0.56, 0.56]:
		_slat(at + out*0.16 + Vector3.UP*h, Vector3(0.61, 0.074, 0.12), COPPER, 0, 0, yaw)


# No scenery enters the play space at ground level. The crescent in the
# central opening remains visible from the first court.
func _garden() -> void:
	var foliage := SurfaceTool.new()
	foliage.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side in [-1, 1]:
		for i in 8:
			var z := i*6.2 - 23.0
			# The row spans five pots. Keep the whole row behind the west
			# alcove wall if its last lotus or its palm would enter the room.
			var inset := 8.0 if side < 0 and z > -20.0 and z < -5.0 else 0.0
			var foot := Vector3((17.12 + inset + 1.7*sin(i*7.9))*side, 0, z)
			_palm(foliage, foot, 5.3 + 3.8*sin(i*12.01 + side*8.6), i*3.43)
			for j in 5:
				var pot := Vector3((15.33 + inset + sin(j*4.5)*0.3)*side, 0, z + j*1.17)
				_lotus(foliage, pot, 1.5 + 0.37 * sin(z+j), i+j, -side * PI/2)
		for i in 8:
			var pot := Vector3((i*1.4+1.6)*side, 0, -26.17)
			_lotus(foliage, pot, 1.45 + 0.35*cos(i*2.7), i)
		for i in 15:
			var angle := 0.33 + i*0.187
			var at := Vector3(sin(angle)*side, 0, -cos(angle))*61
			var height := 8.0 + 5.2*sin(i*1.3+side)
			_ring(at, 11, 2.0*height, DUSK)
			_ring(at + Vector3.UP*height, 11.6, 0.6, BLUE_TILE)
			if i%2 == 0:
				_dome(at + Vector3.UP*height, 5.8)
	var leaves := StandardMaterial3D.new()
	leaves.vertex_color_use_as_albedo = true
	leaves.vertex_color_is_srgb = true
	leaves.cull_mode = BaseMaterial3D.CULL_DISABLED
	leaves.roughness = 0.94
	foliage.set_material(leaves)
	foliage.generate_normals()
	var plants := MeshInstance3D.new()
	plants.mesh = foliage.commit()
	add_child(plants)


func _palm(tool: SurfaceTool, at: Vector3, height: float, phase: float) -> void:
	_ring(at + Vector3.UP*(height/2-2), 0.54, height+4, PINE)
	var crown := at + Vector3.UP*height
	for i in 12:
		var angle := i*2.4 + phase
		var axis := Vector3.BACK.rotated(Vector3.UP, angle)
		var green := IVY.lerp(AZURE, 0.19 + 0.13*sin(angle*4.3))
		var span := 2.95 + 0.55*sin(i*2.9)
		var rise := 1.62 + 0.94 * cos(i*2.9)
		_leaf(tool, crown, axis, Vector3(span, rise, -0.75 + sin(i*3.16)), green)


func _lotus(tool: SurfaceTool, at: Vector3, height: float, seed_value: int, yaw := 0.0) -> void:
	var bud := at + Vector3.UP*height
	_ring(at, 3.8, 2.13, IVY.darkened(0.23))
	_ring(bud, 0.47, 0.43, HONEY)
	var toward := Vector3.BACK.rotated(Vector3.UP, yaw)
	_halo(bud + toward * 0.31 + Vector3.UP * 0.18, yaw,
			2.3, 2.16, Color(1.0, 0.32, 0.58, 0.53))
	for i in 12:
		var axis := Vector3.BACK.rotated(Vector3.UP, i*2.4 + seed_value)
		var shade := IVY.lerp(BLUE_TILE, 0.57 + 0.39*sin(i*3.29))
		_leaf(tool, at, axis, Vector3(1.13, 0.56, height*0.88), shade)
		if i >= 7:
			continue
		var tone := Color("ea8cbd") if seed_value % 3 else Color("ffc79d")
		_leaf(tool, bud, axis, Vector3(0.63, -0.13, 0.55 + 0.31*cos(i*2.9)), tone)


# A folded leaf tapers from a stem through a curved, lighter midrib.
func _leaf(tool: SurfaceTool, base: Vector3, axis: Vector3, shape: Vector3, color: Color) -> void:
	var across := axis.cross(Vector3.UP)
	for j in 7:
		var t := j/6.0
		var w := sin(t*PI)
		var centre := base + axis*shape.x*t + Vector3.UP*(shape.y*w + shape.z*t)
		var points := [centre - across*shape.x*w*0.29, centre + Vector3.UP*w*0.21, centre + across*shape.x*w*0.29]
		for k in 3:
			tool.set_color(color.darkened(0.44*(1.0-t)).lightened(0.082 if k == 1 else 0.0))
			tool.add_vertex(points[k])
			if j and k:
				var n := _leaf_vertices
				for corner in [n-4, n-3, n, n-4, n, n-1]:
					tool.add_index(corner)
			_leaf_vertices += 1
