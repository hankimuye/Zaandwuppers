@tool
extends "res://levels/shaft_timbers.gd"
## Shared capstans, dial, rope and beacons for the Sunken World.
const TAR := Color("23383a")
const HEMP := Color("ba9164")
const ROOF := Color("237a73")
const OXIDE := Color("ae4926")


func _jump_limit(bounds: StaticBody3D, at: Vector3, size: Vector3) -> void:
	var wall := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	wall.shape = shape
	wall.position = at
	bounds.add_child(wall)


func _capstan(at: Vector3) -> void:
	var hull := CylinderShape3D.new()
	hull.radius = 0.8
	hull.height = 2.2
	_collision(at + Vector3.UP * 1.1, hull)
	_ring(at + Vector3.UP * 1.1, 1.28, 2.18, OIL)
	for i in 16:
		var a := i * TAU / 16
		var out := Vector3.BACK.rotated(Vector3.UP, a)
		_slat(at + Vector3.UP * 1.1 + out * 0.66, Vector3(0.255, 1.92, 0.1),
				OAK.lightened((i * 3 % 5) * 0.034), 0, 0, a)
		_slat(at + Vector3.UP * 1.94 + out * 0.778, Vector3(0.085, 0.085, 0.065), BRASS, PI/4, 0, a)
	for band in [[0.17, 1.6, 0.34, TAR], [0.36, 1.57, 0.06, BRASS], [1.94, 1.57, 0.31, TAR],
			[2.12, 1.6, 0.1, BRASS], [2.18, 1.46, 0.04, ROOF]]:
		_ring(at + Vector3.UP * band[0], band[1], band[2], band[3])
	for i in 5:
		_ring(at + Vector3.UP * (0.53 + 0.121 * i), 1.54 - (i % 3) * 0.027, 0.11, HEMP)


func _helm(at: Vector3) -> void:
	for i in 36:
		var a := TAU * i / 36
		var out := Vector3.RIGHT.rotated(Vector3.BACK, a)
		_slat(at + out * 2.36, Vector3(0.31, 0.45, 0.36), BRASS, a)
		_slat(at + out * 2.36 + Vector3.BACK * 0.17, Vector3(0.15, 0.43, 0.074), ROOF, a)
		if i % 3 == 0:
			_slat(at + out * 1.53, Vector3(3.05, 0.22, 0.27), BRASS, a)
			_slat(at + out * 3.02, Vector3(0.4, 0.34, 0.34), COPPER, a)
			_slat(at + out * 2.36 + Vector3.BACK * 0.24, Vector3(0.13, 0.13, 0.09), GLAZE, a + PI/4)
	for hub in [[1.63, 0.5, TAR], [1.38, 0.63, BRASS], [1.18, 0.71, ROOF], [0.57, 0.82, GILT]]:
		var basis := Basis(Vector3.RIGHT, PI / 2).scaled_local(Vector3(hub[0], hub[1], hub[0]))
		_bands.append([Transform3D(basis, at), hub[2]])


func _beacon(top: Vector3, radius: float) -> void:
	var drum := CylinderMesh.new()
	drum.radial_segments = 24
	drum.height = top.y + 1
	drum.top_radius = radius
	drum.bottom_radius = radius * 1.12
	var tower := MeshInstance3D.new()
	tower.mesh = drum
	tower.material_override = _material(SAND)
	tower.position = top - Vector3.UP * drum.height / 2
	add_child(tower)
	for band in [[-0.8, 2.08, 0.57, ROOF], [-0.31, 2.2, 0.42, TAR], [-0.04, 2.28, 0.18, BRASS],
			[0.39, 1.51, 0.77, COPPER], [1.32, 1.31, 1.18, INK], [2.08, 1.77, 0.26, BRASS]]:
		_ring(top + Vector3.UP * band[0], band[1] * radius, band[2], band[3])
	for j in 12:
		var a := TAU * j / 12
		var out := Vector3.BACK.rotated(Vector3.UP, a)
		_slat(top + out * radius * 0.66 + Vector3.UP * 1.36, Vector3(0.16, 1.2, 0.31), BRASS, 0, 0, a)
		_slat(top + out * radius * 1.027 - Vector3.UP * 3, Vector3(0.42, 2.45, 0.19), TAR, 0, 0, a)
	var roof := CylinderMesh.new()
	roof.top_radius = 0.16
	roof.bottom_radius = radius * 0.93
	roof.height = radius * 1.27
	roof.radial_segments = 12
	var cone := MeshInstance3D.new()
	cone.mesh = roof
	cone.position = top + Vector3.UP * (2.2 + roof.height / 2)
	cone.material_override = _material(ROOF)
	add_child(cone)
	var finial := top + Vector3.UP * (2.2 + roof.height)
	_ring(finial, 0.39, 0.78, BRASS)
	_ring(finial + Vector3.UP * 1.45, 0.11, 3.1, TAR)
	_triangle(finial + Vector3.UP * 2.9, finial + Vector3.UP * 1.55, finial + Vector3(3.6, 2.5, 0.8), OXIDE)


func _hawser(a: Vector3, b: Vector3, sag: float) -> void:
	var previous := a
	for i in range(1, 13):
		var t := i / 12.0
		var point := a.lerp(b, t) + Vector3.DOWN * (4 * sag * t * (1 - t))
		_beam(previous, point, 0.11, 0.11, OIL)
		previous = point
