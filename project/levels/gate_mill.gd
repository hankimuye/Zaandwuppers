@tool
extends Node3D
## The mill stands on the south wall, with its sails facing north over the gate.
## Two painted surfaces keep the entire rotor on one moving transform.
const SAIL := Color("ff4329")
const CLOTH := Color("fff2c4")
const HONEY := Color("ffb22e")
const OAK := Color("723d2d")
const SEA := Color("0b8791")
const NAVY := Color("12374a")
const HUB := Vector3(0, 11.6, -5.1)
var _rotor := MeshInstance3D.new()
var _surface := SurfaceTool.new()
var _cube := BoxMesh.new().get_mesh_arrays()


func _ready() -> void:
	var paint := StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo = true
	paint.vertex_color_is_srgb = true
	paint.roughness = 1.0
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	for part: MeshInstance3D in [MeshInstance3D.new(), _rotor]:
		_surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		_surface.set_material(paint)
		_surface.set_smooth_group(-1)
		if part == _rotor:
			_sails()
			part.position = HUB
			part.rotation.z = 0.64
			part.scale = Vector3.ONE * 0.89  # Eight metres to the outer canvas corner.
		else:
			_tower()
		_surface.generate_normals()
		_surface.index()
		part.mesh = _surface.commit()
		add_child(part)
		_surface.clear()


# The session already steps the gate while the key is held. Pause freezes both.
func advance(delta: float) -> void:
	_rotor.rotate_z(0.48 * delta)


func _tower() -> void:
	# Octagonal skirt, staging and a limewashed taper under the stepped cap.
	var brace := Basis(Vector3.RIGHT, -0.99) * Basis.from_scale(Vector3(0.46, 3.22, 0.44))
	for x in [-1.26, 1.26]:
		_stamp(_cube, brace, Vector3(x, -0.85, -2.18), OAK)
	_tier(0, 2.4, 3.85, 3.46, SEA)
	_tier(2.1, 2.42, 4.8, 4.8, OAK)
	_tier(2.42, 2.58, 4.82, 4.82, HONEY)
	_tier(2.58, 10.15, 3.52, 2.35, CLOTH)
	_tier(2.58, 4.1, 3.6, 3.37, SAIL)
	_tier(9.65, 10.1, 2.55, 2.55, HONEY)
	_tier(10.1, 10.52, 3.05, 3.05, NAVY)
	_tier(10.52, 12.45, 2.95, 2.6, SEA)
	_tier(12.45, 13.72, 2.6, 1.35, NAVY)
	_tier(13.72, 14.24, 1.35, 0.22, SEA)
	_tier(14.24, 15.03, 0.19, 0.19, OAK)
	_tier(14.75, 15.2, 0.44, 0.23, HONEY)
	for i in 8:
		var side := Basis(Vector3.UP, i * PI / 4)
		_beam(side, Vector3(0, 3.62, -4.32), Vector3(3.66, 0.15, 0.14), OAK)
		for x in [-1.79, 0.0]:
			_beam(side, Vector3(x, 3.1, -4.32), Vector3(0.14, 1.13, 0.14), CLOTH)
		# A shuttered window on each face, pitched with the tower wall.
		var frame := side * Basis(Vector3.RIGHT, 0.142)
		_beam(frame, Vector3(0, 6.1, -3.68), Vector3(1.04, 1.87, 0.17), NAVY)
		_beam(frame, Vector3(0, 6.1, -3.78), Vector3(0.76, 1.55, 0.06), HONEY)
		_beam(frame, Vector3(0, 6.35, -3.84), Vector3(0.91, 0.11, 0.08), NAVY)
		for x in [-0.76, 0.76]:
			_beam(frame, Vector3(x, 6.1, -3.67), Vector3(0.4, 1.86, 0.14), SEA)
	_beam(Basis.IDENTITY, Vector3(0, HUB.y, -3.5), Vector3(1, 1, 3.4), OAK)


func _sails() -> void:
	for i in 4:
		var arm := Basis(Vector3.BACK, i * PI / 2)
		_beam(arm, Vector3(0, 4.35, 0), Vector3(0.32, 8.7, 0.34), OAK)
		_beam(arm, Vector3(-0.74, 5.26, 0), Vector3(0.12, 6.9, 0.16), OAK)
		for j in 10:
			_beam(arm, Vector3(-0.37, 1.95 + j * 0.74, 0), Vector3(0.88, 0.12, 0.14), OAK)
		# Each bolt of canvas widens towards the tip and bows out between its seams.
		var seams := [1.65, 2.28, 6.44, 7.68, 8.56, 8.72]
		var colors := [HONEY, SAIL, CLOTH, SAIL, HONEY]
		for j in colors.size():
			var a: float = seams[j]
			var b: float = seams[j + 1]
			_surface.set_color(colors[j])
			for k in 3:
				var left := k / 3.0
				var right := (k + 1) / 3.0
				for uv in [Vector2(left, a), Vector2(right, a), Vector2(right, b),
						Vector2(left, a), Vector2(right, b), Vector2(left, b)]:
					_surface.add_vertex(arm * Vector3(uv.x * (1.24 + 0.1 * uv.y),
							uv.y, -0.11 - 0.35 * sin(PI * uv.x)))
	_beam(Basis.IDENTITY, Vector3.ZERO, Vector3(1.45, 1.45, 0.85), NAVY)
	_beam(Basis(Vector3.BACK, PI / 4), Vector3.FORWARD * 0.52, Vector3(1.37, 1.37, 0.28), HONEY)
	_beam(Basis.IDENTITY, Vector3.FORWARD * 0.75, Vector3(0.61, 0.61, 0.25), SAIL)


func _tier(base: float, top: float, foot: float, crown: float, color: Color) -> void:
	var shape := CylinderMesh.new()
	shape.radial_segments = 8
	shape.rings = 0
	shape.height = top - base
	shape.bottom_radius = foot
	shape.top_radius = crown
	_stamp(shape.get_mesh_arrays(), Basis(Vector3.UP, PI / 8), Vector3.UP * (top + base) / 2, color)


func _beam(axis: Basis, at: Vector3, size: Vector3, color: Color) -> void:
	_stamp(_cube, axis * Basis.from_scale(size), axis * at, color)


func _stamp(arrays: Array, basis_for_part: Basis, origin_for_part: Vector3, color: Color) -> void:
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	_surface.set_color(color)
	for index in arrays[Mesh.ARRAY_INDEX]:
		_surface.add_vertex(origin_for_part + basis_for_part * vertices[index])
