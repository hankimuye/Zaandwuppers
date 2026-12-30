@tool
extends "res://levels/breakwater_stone.gd"
## Two dry casting aprons. The furnaces, hoists and bell hang outside the
## rails. The mould store opens off the west apron under a low lintel.
const BRONZE := Color("bd7630")
const AGED := Color("26655f")
const SOOT := Color("222c32")
const CINDER := Color("903b27")
const HEAT := Color("ff7015")


func _ready() -> void:
	_paving()
	_materials[FLOOR].set_shader_parameter("tint", Color("b6a997"))
	_materials[FLOOR].set_shader_parameter("court_half_extent", Vector2(13, 24))
	_materials[SAND].set_shader_parameter("tint", Color("dbab7a"))
	_rock_block(-13, 13, -24, 21, 2, FLOOR, -2)
	_sea()
	_rim(Vector3(13, 0, -24), Vector3(13, 0, 21))
	_rim(Vector3(-13, 0, -24), Vector3(-13, 0, -15))
	_rim(Vector3(-13, 0, -9), Vector3(-13, 0, 21))
	_rim(Vector3(-13, 0, -24), Vector3(13, 0, -24))
	_rose(Vector3(0, 0, 6), 6.4, AGED)
	_rose(Vector3(0, 0, -13), 6.4, CINDER)
	_strip(Vector3(0, 0, -6.5), Vector3(0, 0, -0.5), SOOT)
	_store()
	_gatehouse()
	_screen()
	_furnace(1, 9)
	_furnace(1, -12)
	_furnace(-1, 0)
	_hoist(-18, 12, 1)
	_hoist(22, -5, -1)
	_belfry()
	_crate(&"Mold", Vector3(-11.6, 0, 16), 1.56)
	_crate(&"Flux", Vector3(11.6, 0, 0.5), 1.48)
	_crate(&"Cast", Vector3(-11.6, 0, -21.5), 1.62)
	_crate(&"Ingot", Vector3(11.6, 0, -18.5), 1.48)
	_batch(BoxMesh.new(), _trim)
	_batch(_drum(0.5), _bands)


func _store() -> void:
	_rock_block(-19, -13, -15, -9, 2, FLOOR, -2)
	_rock_block(-20, -19, -16, -8, 6, BRICK)
	_rock_block(-20, -13, -16, -15, 6, SAND)
	_rock_block(-20, -13, -9, -8, 6, SAND)
	_rock_block(-20, -13, -16, -8, 0.6, OIL, 5.4)
	_rock_block(-14, -13, -15, -9, 2.8, BRICK, 3.2)
	_jump_limit(_limits, Vector3(-13.1, 19, -12), Vector3(0.2, 30, 7))
	_arch(Vector3(-13, 2.65, -12), 3.1, 0.64, PI/2)
	for z in [-15.5, -8.5]:
		_slat(Vector3(-12.95, 2.8, z), Vector3(0.35, 5.6, 0.72), COPPER)
		_lantern(Vector3(-18.5, 2.32, z + (-1 if z > -12 else 1)))
		for y in [0.51, 2.98]:
			_slat(Vector3(-16, y, z), Vector3(6, 0.32, 1.16), SOOT)
	for x in [-18.5, -16, -13.5]:
		_slat(Vector3(x, 5.18, -12), Vector3(0.39, 0.54, 6), PINE)
	for y in [3.2, 5.93]:
		_slat(Vector3(-12.85, y, -12), Vector3(0.4, 0.23, 8.24), AGED)
	# The pattern used to cast the bell's sunburst is stored over the pearl.
	var mold := Vector3(-19, 2.65, -12)
	for disk in [[4.25, 0.19, SOOT], [4, 0.25, BRONZE], [3.75, 0.31, AGED], [1.71, 0.42, GILT], [1.39, 0.45, SOOT], [1, 0.53, BRONZE]]:
		var basis := Basis(Vector3.BACK, -PI/2).scaled_local(Vector3(disk[0], disk[1], disk[0]))
		_bands.append([Transform3D(basis, mold), disk[2]])
	for i in 32:
		var a := i*TAU/32
		var pin := mold + Vector3(0.18, 1.23, 0).rotated(EAST, a)
		_slat(pin, Vector3(0.08, 0.52 if i%2 else 0.93, 0.1), BRONZE, 0, a)
	_rose(Vector3(-17, 0, -12), 1.52, BRONZE)


func _gatehouse() -> void:
	$ExitGate.position.z = 21
	_rock_block(-2, 2, 21, 23, 2, FLOOR, -2)
	_rock_block(-2, 2, 23, 24, 5, TAR)
	_rock_block(-13, 13, 21, 22, 6, BRICK, 3)
	_arch(Vector3(0, 3.22, 21), 2.42, 0.74)
	_jump_limit(_limits, Vector3(0, 19, 21.5), Vector3(27, 30, 1))
	for s in [-1, 1]:
		_block(Vector3(7.2*s, 1.5, 21.5), Vector3(11.6, 3, 1), BRICK, true)
		_block(Vector3(1.7*s, 1.5, 22.5), Vector3(0.6, 3, 1), OIL, true)
		_wall(11*s, 22, 4, 2, 11, AGED)
		_beacon(Vector3(12*s, 11.6, 24.7), 2.83)
		_banner(Vector3(6*s, 7.6, 20.82), 2.42, ROOF, -1)
		_lantern(Vector3(2.56*s, 2.35, 20.64))
	for y in [0.45, 2.7]:
		for s in [-1, 1]:
			_slat(Vector3(7.76*s, y, 20.93), Vector3(10.47, 0.46, 0.42), SOOT)
	_slat(Vector3(0, 8.73, 21.5), Vector3(19, 0.62, 1.44), SOOT)
	_slat(Vector3(0, 9.12, 21.5), Vector3(19.2, 0.16, 1.58), GILT)
	for i in range(-5, 6):
		_slat(Vector3(1.62*i, 9.61, 21.5), Vector3(1.1, 0.87, 1.38), SAND)


func _screen() -> void:
	_portal(Vector3(0, 0, -3), 4.2, AGED)
	for side in [-1, 1]:
		var x: float = side * 5.5
		_block(Vector3(x, 4.3, -3), Vector3(4, 8.6, 4), BRICK, true)
		for y in [0.3, 3.85, 8.43]:
			_slat(Vector3(x, y, -3), Vector3(4.23, 0.46, 4.28), SOOT)
			_slat(Vector3(x, y + 0.25, -3), Vector3(4.25, 0.09, 4.29), GILT)
		for face in [-1, 1]:
			var p := Vector3(x, 2.13, -3 + 2.05*face)
			_slat(p, Vector3(2.56, 2.95, 0.18), SOOT)
			for i in range(-3, 4):
				_slat(p + Vector3(0.33*i, 0, 0.10*face), Vector3(0.13, 2.61, 0.11), COPPER)
			_banner(Vector3(x, 7.89, -3 + face*2.08), 2.28, AGED, face)
		_ring(Vector3(x, 9.87, -3), 2.97, 2.42, COPPER)
		for y in [8.98, 10.86]:
			_ring(Vector3(x, y, -3), 3.31, 0.29, SOOT)
			_ring(Vector3(x, y+0.18, -3), 3.36, 0.08, BRASS)
		_ring(Vector3(x, 11.1, -3), 2.55, 0.05, SOOT)


func _furnace(s: int, z: int) -> void:
	# Hot metal remains beyond the ironwork and outside the player bounds.
	var hearth := Vector3(s*16.8, 0, z)
	_block(hearth + Vector3.UP*2.42, Vector3(4.6, 8.84, 7.2), BRICK)
	_arch(hearth + Vector3(-2.31*s, 2.1, 0), 2.51, 0.69, PI/2)
	var mouth := hearth + Vector3(-2.39*s, 1.64, 0)
	_slat(mouth, Vector3(0.29, 3.19, 4.78), SOOT)
	_block(mouth - EAST*s*0.17, Vector3(0.08, 2.85, 4.4), HEAT)
	var hot := _material(HEAT) as StandardMaterial3D
	hot.emission_enabled = true
	hot.emission = HEAT
	hot.emission_energy_multiplier = 1.24
	for i in range(-6, 7):
		_slat(mouth + Vector3(-0.31*s, 0, i*0.36), Vector3(0.23, 3.36, 0.135), IRON)
	for y in [0.1, 3.04, 5.52, 6.81]:
		_slat(hearth + Vector3.UP*y, Vector3(5.1, 0.28, 7.48), SOOT)
		_slat(hearth + Vector3.UP*(y+0.19), Vector3(5.17, 0.11, 7.57), BRONZE)
	for i in [-1, 1]:
		var at := hearth + Vector3(0, 0, 2*i)
		_ring(at + Vector3.UP*9.5, 2.44, 5.14, AGED)
		for h in [7.6, 10.66, 11.96]:
			_ring(at + Vector3.UP*h, 2.67, 0.24, SOOT)
			_ring(at + Vector3.UP*(h+0.18), 2.7, 0.12, BRASS)
		_ring(at + Vector3.UP*12.23, 2.41, 0.03, SOOT)
	_block(Vector3(13.45*s, 0.38, z), Vector3(0.94, 0.27, 8.33), HEAT)
	for x in [13.05, 13.94]:
		_slat(Vector3(x*s, 0, z), Vector3(0.22, 1.29, 8.55), IRON)


func _hoist(x: int, z: int, s: int) -> void:
	var mast := Vector3(x, 0, z)
	var end := mast + Vector3(1.1*s, 11, 6)
	_ring(mast + Vector3.UP*4, 3, 12, SOOT)
	_ring(mast + Vector3.UP*11.7, 0.54, 5, COPPER)
	for y in [1.32, 8.41, 9.55]:
		_ring(mast + Vector3.UP*y, 3.41, 0.44, BRONZE)
	for i in 10:
		var a := TAU*i/10
		_slat(mast + Vector3(0, 4.86, 1.51).rotated(Vector3.UP, a), Vector3(0.23, 6.99, 0.18), AGED, 0, 0, a)
	_beam(mast + Vector3.UP*6, end, 0.64, 0.67, PINE)
	_beam(mast + Vector3.UP*10 - Vector3.BACK*2, end, 0.46, 0.47, SOOT)
	_hawser(mast + Vector3.UP*14, end, 0.13)
	_ring(end - Vector3.UP*2.11, 0.16, 4.22, TAR)
	for layer in [[6.4, 2.51, 0.28, GILT], [5.39, 2.34, 1.78, AGED], [4.57, 2.36, 0.21, SOOT]]:
		_ring(Vector3(end.x, layer[0], end.z), layer[1], layer[2], layer[3])


func _belfry() -> void:
	var axis := Vector3(0, 0, -30)
	_block(axis + Vector3.UP*0.05, Vector3(21.3, 4.1, 10.74), BRICK)
	_slat(axis + Vector3.UP*2.08, Vector3(21.5, 0.39, 11), SOOT)
	_slat(axis + Vector3.UP*2.31, Vector3(21.7, 0.12, 11.2), GILT)
	_slat(axis + Vector3.UP*12.77, Vector3(19.25, 1.52, 1.94), OAK)
	_slat(axis + Vector3.UP*13.65, Vector3(19.43, 0.29, 2.15), SOOT)
	for s in [-1, 1]:
		var foot := Vector3(s*7.72, 0, -30)
		_block(foot + Vector3.UP*6.96, Vector3(3.21, 14, 4.5), SAND)
		for y in [2.77, 9.16, 11.66, 14.11]:
			_slat(foot + Vector3.UP*y, Vector3(3.55, 0.56, 4.76), AGED)
			_slat(foot + Vector3.UP*(y+0.33), Vector3(3.61, 0.13, 4.83), GILT)
		_banner(foot + Vector3(0, 8.76, 2.41), 2.04, OXIDE)
		_beam(foot + Vector3.UP*8.46, axis + Vector3(s*3.48, 12.62, 0), 0.62, 0.68, SOOT)
		_slat(axis + Vector3(s*1.04, 12.48, 0), Vector3(0.58, 2.44, 2.45), GILT)
		_ring(foot + Vector3.UP*15.25, 0.17, 3.68, SOOT)
		_triangle(foot + Vector3.UP*17, foot + Vector3.UP*15.51, foot + Vector3(3.31, 16.3, 1.7), OXIDE)
		_beacon(Vector3(s*16.8, 8.4, -26.6), 2.74)
	_ring(axis + Vector3.UP*11.56, 2.65, 1.94, SOOT)
	_ring(axis + Vector3.UP*4.4, 0.56, 3.08, SOOT)
	_ring(axis + Vector3.UP*3.23, 1.37, 0.91, BRONZE)
	_cast_bell(axis)
	# Raised diamonds below the lip fillet and shell rays around the boss.
	for i in 32:
		var a := TAU*i/32
		var point := axis + Vector3.BACK.rotated(Vector3.UP, a)*4.11
		_slat(point + Vector3.UP*5.77, Vector3(0.35, 0.35, 0.18), GILT, PI/4, -0.54, a)
	var center := axis + Vector3(0, 8.13, 3.27)
	for i in 32:
		var a := TAU*i/32
		var ray := Vector3.UP.rotated(Vector3.BACK, a)
		var pin := center + ray*1.05
		pin.z += -0.2*ray.y - 0.136*ray.x*ray.x
		_slat(pin, Vector3(0.09, 0.89 if i%2 else 1.16, 0.19), BRONZE, a, -0.2)
	for hub in [[1.86, 0.53, GILT], [1.58, 0.65, SOOT], [1.31, 0.71, AGED], [0.8, 0.88, GILT]]:
		var basis := Basis(Vector3.RIGHT, PI/2-0.2).scaled_local(Vector3(hub[0], hub[1], hub[0]))
		_bands.append([Transform3D(basis, center), hub[2]])


# Revolve the cross-section from the dark inside of the casting over
# the sound bow to the crown. Each ridge and beading catches real light.
func _cast_bell(axis: Vector3) -> void:
	const PROFILE := [
		[1.2, 8.22, SOOT], [3.77, 4.34, SOOT], [4.52, 3.69, COPPER],
		[5.06, 3.69, BRASS], [5.21, 3.76, GILT], [5.14, 3.92, BRONZE],
		[4.93, 4.02, SOOT], [4.93, 4.15, SOOT], [5.05, 4.28, GILT],
		[4.96, 4.41, BRONZE], [4.71, 4.58, BRONZE], [4.51, 4.97, AGED],
		[4.49, 5.17, AGED], [4.57, 5.28, GILT], [4.46, 5.42, BRONZE],
		[4.29, 5.43, SOOT], [3.86, 6.09, SOOT], [3.98, 6.13, BRONZE],
		[3.91, 6.24, GILT], [3.74, 6.27, AGED], [3.52, 6.89, AGED],
		[3.28, 8.01, AGED], [3.04, 9.37, AGED], [3.06, 9.67, BRONZE],
		[3.18, 9.81, GILT], [3.04, 9.92, BRONZE], [3.04, 10.14, SOOT],
		[3.14, 10.23, GILT], [3.08, 10.32, BRONZE], [2.87, 10.48, AGED],
		[2.62, 10.87, AGED], [2.23, 11.18, AGED], [1.76, 11.36, AGED],
		[1.08, 11.43, BRONZE]]
	const SIDES := 96
	const STRIDE := SIDES+1
	var lathe := SurfaceTool.new()
	lathe.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in PROFILE.size():
		var strip: Array = PROFILE[row]
		for i in STRIDE:
			var a := i*TAU/SIDES
			var oxide := 0.08*sin(a*22+row*0.42) + 0.05*cos(a*14-row*0.73)
			var color: Color = strip[2]
			lathe.set_color(color.lightened(oxide))
			lathe.add_vertex(Vector3(sin(a)*strip[0], strip[1], cos(a)*strip[0]))
			if i and row:
				var n := row*STRIDE+i
				for corner in [n-STRIDE-1, n-1, n, n-STRIDE-1, n, n-STRIDE]:
					lathe.add_index(corner)
	lathe.generate_normals()
	var bronze := StandardMaterial3D.new()
	bronze.vertex_color_use_as_albedo = true
	bronze.vertex_color_is_srgb = true
	bronze.metallic = 0.32
	bronze.roughness = 0.49
	lathe.set_material(bronze)
	var bell := MeshInstance3D.new()
	bell.mesh = lathe.commit()
	bell.position = axis
	add_child(bell)
