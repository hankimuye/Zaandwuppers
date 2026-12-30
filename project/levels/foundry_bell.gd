@tool
extends Node3D
## A hollow bronze casting over the north apron. A separate staircase
## reaches the chamber inside. The exit clock drives one peal on unlock.
const PEAL := 4.0
const STRIKE := 0.50
const HINGE := 25.0
const OAK := Color("7a3925")
const IRON := Color("203543")
const OXIDE := Color("ad4026")
const JADE := Color("196e70")
const ROOF := Color("115565")
const BRASS := Color("dd8129")
const GOLD := Color("ffca54")
const STONE := Color("e2be86")
enum Alloy { PATINA, GILT, BRONZE, SHADOW, VAULT, LIGHT }

# Radius, height and finish of the following strip. Start at the underside
# of the crown, descend the hollow, roll over the lip and return outside.
const BELL := [
	[0.0, 25.56, Alloy.BRONZE], [1.71, 25.56, Alloy.LIGHT], [1.87, 25.50, Alloy.VAULT],
	[4.72, 24.36, Alloy.GILT], [4.94, 24.18, Alloy.VAULT], [5.96, 22.33, Alloy.LIGHT],
	[6.08, 22.00, Alloy.VAULT], [7.03, 19.34, Alloy.BRONZE], [7.18, 19.21, Alloy.GILT],
	[7.31, 19.04, Alloy.VAULT], [8.44, 16.61, Alloy.LIGHT], [8.51, 16.41, Alloy.VAULT],
	[9.46, 14.66, Alloy.GILT], [9.56, 14.34, Alloy.VAULT], [9.93, 12.60, Alloy.SHADOW],
	[10.01, 12.12, Alloy.LIGHT], [10.04, 12.00, Alloy.BRONZE], [10.18, 11.32, Alloy.GILT],
	[10.39, 11.20, Alloy.BRONZE], [11.35, 11.20, Alloy.GILT], [11.55, 11.45, Alloy.BRONZE],
	[11.44, 11.72, Alloy.SHADOW], [11.22, 11.83, Alloy.PATINA], [10.96, 12.19, Alloy.GILT],
	[10.91, 12.33, Alloy.BRONZE], [10.55, 13.06, Alloy.GILT], [10.62, 13.19, Alloy.GILT],
	[10.50, 13.36, Alloy.SHADOW], [10.30, 13.36, Alloy.SHADOW], [9.92, 14.70, Alloy.BRONZE],
	[10.05, 14.81, Alloy.GILT], [10.04, 14.95, Alloy.GILT], [9.75, 15.11, Alloy.PATINA],
	[8.41, 18.19, Alloy.PATINA], [7.58, 21.25, Alloy.PATINA], [7.17, 23.88, Alloy.BRONZE],
	[7.36, 24.02, Alloy.GILT], [7.31, 24.26, Alloy.SHADOW], [7.11, 24.30, Alloy.PATINA],
	[6.91, 24.95, Alloy.GILT], [7.06, 25.09, Alloy.GILT], [6.94, 25.28, Alloy.PATINA],
	[6.14, 26.06, Alloy.PATINA], [4.81, 26.71, Alloy.PATINA], [3.01, 27.10, Alloy.BRONZE],
	[2.62, 27.28, Alloy.GILT], [2.62, 27.55, Alloy.SHADOW], [0.0, 27.55, Alloy.SHADOW]]
const CLAPPER := [
	[0.0,-8.84,Alloy.GILT], [0.38,-8.80,Alloy.BRONZE], [0.56,-8.29,Alloy.BRONZE],
	[1.04,-8.09,Alloy.GILT], [1.31,-7.60,Alloy.SHADOW], [1.35,-7.39,Alloy.LIGHT],
	[1.35,-7.21,Alloy.SHADOW], [1.31,-7.00,Alloy.GILT], [1.04,-6.51,Alloy.BRONZE],
	[0.56,-6.31,Alloy.GILT], [0.51,-5.83,Alloy.PATINA], [0.31,-5.78,Alloy.PATINA],
	[0.31,-1.45,Alloy.GILT], [0.51,-1.42,Alloy.BRONZE], [0.58,0.65,Alloy.BRONZE]]

var ring_time := 0.0
var _striker := StaticBody3D.new()
var _finish := ShaderMaterial.new()
var _trim := SurfaceTool.new()
var _cube := BoxMesh.new().get_mesh_arrays()


func _ready() -> void:
	_finish.shader = preload("res://levels/foundry_bell.gdshader")
	var shell := StaticBody3D.new()
	shell.collision_mask = 0
	add_child(shell)
	_cast(shell, BELL, 96)
	_striker.position.y = HINGE
	_striker.collision_mask = 0
	add_child(_striker)
	_cast(_striker, CLAPPER, 40)
	# Keep the landing readable in the shadow of the casting.
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(-1.5, 15.4, 0)
	lamp.light_color = Color("ffc772")
	lamp.light_energy = 4.1
	lamp.omni_range = 8.0
	add_child(lamp)
	_trim.begin(Mesh.PRIMITIVE_TRIANGLES)
	_trim.set_smooth_group(-1)
	_frame(shell)
	_relief()
	var trim := MeshInstance3D.new()
	var paint := StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo = true
	paint.vertex_color_is_srgb = true
	paint.roughness = 0.56
	_trim.generate_normals()
	_trim.index()
	_trim.set_material(paint)
	trim.mesh = _trim.commit()
	_trim.clear()
	add_child(trim)


func advance(delta: float) -> void:
	if ring_time >= PEAL:
		return
	ring_time = minf(PEAL, ring_time + delta)
	# At 0.83 radians the head meets the inner wall. Let the rebounds
	# die out without letting the striker cut through the bronze.
	var swing := sin(minf(1.0, ring_time / STRIKE) * PI / 2)
	if ring_time > STRIKE:
		var t := (ring_time - STRIKE) / (PEAL - STRIKE)
		swing = cos(t * TAU * 1.5) * (1.0 - t) * (1.0 - t)
	_striker.rotation.z = 0.83 * swing
	_finish.set_shader_parameter("peal", ring_time)


func _cast(body: StaticBody3D, profile: Array, sides: int) -> void:
	var model := MeshInstance3D.new()
	model.mesh = _lathe(profile, sides)
	model.material_override = _finish
	body.add_child(model)
	# Replicate both sides of the profile at lower angular resolution.
	var collider := CollisionShape3D.new()
	collider.shape = _lathe(profile, sides >> 1).create_trimesh_shape()
	collider.shape.backface_collision = true
	body.add_child(collider)


func _lathe(profile: Array, sides: int) -> ArrayMesh:
	var skin := SurfaceTool.new()
	skin.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in profile.size() - 1:
		var low: Array = profile[row]
		var high: Array = profile[row + 1]
		var slope := Vector2(high[1]-low[1], low[0]-high[0]).normalized()
		for i in sides + 1:
			var u := float(i) / sides
			var out := Vector3(sin(u*TAU), 0, cos(u*TAU))
			for p in [low, high]:
				skin.set_normal(out * slope.x + Vector3.UP * slope.y)
				skin.set_uv(Vector2(u, p[1]))
				skin.set_uv2(Vector2(low[2], 0))
				skin.add_vertex(out * p[0] + Vector3.UP * p[1])
			if i:
				var n := 2 * (row * (sides+1) + i)
				if high[0] > 0.0:
					for k in [n-2, n-1, n+1]:
						skin.add_index(k)
				if low[0] > 0.0:
					for k in [n-2, n+1, n]:
						skin.add_index(k)
	return skin.commit()


func _solid(body: StaticBody3D, at: Vector3, size: Vector3) -> void:
	var collider := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	collider.shape = box
	collider.position = at
	body.add_child(collider)


func _box(at: Vector3, size: Vector3, tint: Color, axis := Basis.IDENTITY) -> void:
	var vertices: PackedVector3Array = _cube[Mesh.ARRAY_VERTEX]
	_trim.set_color(tint)
	for i in _cube[Mesh.ARRAY_INDEX]:
		_trim.add_vertex(at + axis * (vertices[i] * size))


func _frame(body: StaticBody3D) -> void:
	for x in [-12, 12]:
		for z in [-9, 9]:
			var p := Vector3(x, 0, z)
			_solid(body, p + Vector3.UP*15, Vector3(4, 30, 4))
			_box(p + Vector3.UP*15, Vector3(3.76, 30, 3.76), OXIDE)
			for y in [0.62, 4.22, 10.1, 23.7, 28.5]:
				_box(p + Vector3.UP*y, Vector3(3.96, 1.18, 3.96), IRON)
				_box(p + Vector3.UP*(y+0.46), Vector3(4, 0.14, 4), GOLD)
				_box(p + Vector3.UP*(y-0.46), Vector3(4, 0.14, 4), BRASS)
			for face in 4:
				var axis := Basis(Vector3.UP, face * PI / 2)
				var side := p + axis.z * 1.90
				_box(side + Vector3.UP*16.91, Vector3(1.86, 11.55, 0.1), JADE, axis)
				_box(side + axis.z*0.06 + Vector3.UP*19.56, Vector3(1.16, 1.16, 0.056),
						GOLD, axis * Basis(Vector3.BACK, PI/4))
				_box(side + Vector3.UP*2.39, Vector3(2.42, 2.02, 0.08), OAK, axis)
				_box(side + Vector3.UP*2.39 + axis.z*0.05, Vector3(1.04, 1.04, 0.075),
						IRON, axis * Basis(Vector3.BACK, PI/4))
				_box(side + Vector3.UP*2.39 + axis.z*0.07, Vector3(0.52, 0.52, 0.055),
						BRASS, axis * Basis(Vector3.BACK, PI/4))
				for s in [-1, 1]:
					_box(side + axis.x*s*1.52 + Vector3.UP*15, Vector3(0.26, 30, 0.12), STONE, axis)
					_box(side + axis.x*s*0.73 + Vector3.UP*16.91 + axis.z*0.06,
							Vector3(0.084, 10.96, 0.052), BRASS, axis)
			_box(p + Vector3.UP*31.14, Vector3(4.26, 2.73, 4.26), JADE)
			_box(p + Vector3.UP*32.58, Vector3(4.38, 0.28, 4.38), GOLD)
			_box(p + Vector3.UP*33.1, Vector3(4.64, 0.76, 4.64), IRON)
			_spire(p + Vector3.UP*33.44)
		_box(Vector3(x,30.1,0), Vector3(3.2,2.4,22.4), OAK)
		_solid(body, Vector3(x,30.1,0), Vector3(3.2,2.4,22.4))
		for s in [-1, 1]:
			var pivot := Vector3(x, 30.1, s * 11.28)
			var axis := Basis(Vector3.UP, 0.0 if s > 0 else PI)
			_disc(pivot, axis, 1.40, IRON)
			_disc(pivot + axis.z * 0.11, axis, 1.19, BRASS)
			_disc(pivot + axis.z * 0.21, axis, 0.79, JADE)
			_disc(pivot + axis.z * 0.31, axis, 0.47, GOLD)
			_box(Vector3(x,26.65,5*s), Vector3(1.42,1.56,9.7),
					OAK, Basis(Vector3.RIGHT, 0.59*s))
	_box(Vector3(0,30.1,0), Vector3(26.4,3.8,3.6), OAK)
	_solid(body, Vector3(0,30.1,0), Vector3(26.4,3.8,3.6))
	for y in [28.58, 31.7]:
		_box(Vector3(0,y,0), Vector3(26.8,0.40,3.86), IRON)
		_box(Vector3(0,y+0.14,0), Vector3(26.8,0.13,3.95), GOLD)
	for x in [-8.7, -1.32, 1.32, 8.7]:
		_box(Vector3(x,29.92,0), Vector3(0.95,5.02,4.14), IRON)
		_box(Vector3(x,29.92,0), Vector3(0.49,5.18,4.22), BRASS)


func _spire(base: Vector3) -> void:
	for i in 4:
		var axis := Basis(Vector3.UP, PI/2*i)
		_trim.set_color(JADE if i%2 else ROOF)
		for p in [Vector3(-2.31,0,2.31), Vector3(0,4.57,0), Vector3(2.31,0,2.31)]:
			_trim.add_vertex(base + axis * p)
	_box(base + Vector3.UP*4.86, Vector3(0.32, 2.7, 0.32), BRASS)
	_box(base + Vector3.UP*5.49, Vector3(0.82, 0.82, 0.82), GOLD, Basis(Vector3.BACK, PI/4))


func _relief() -> void:
	for i in 48:
		var axis := Basis(Vector3.UP, i*TAU/48)
		_box(axis.z*10.15 + Vector3.UP*14.03, Vector3(0.73, 0.73, 0.25), GOLD if i%2 else JADE,
				axis * Basis(Vector3.RIGHT, -0.27) * Basis(Vector3.BACK, PI/4))
	# Four compass suns around the casting. Bend the rays over the waist.
	for face in 4:
		var turn := Basis(Vector3.UP, face * PI/2)
		var center := turn.z*8.01 + Vector3.UP*20
		var axis := turn * Basis(Vector3.RIGHT, -0.25)
		for i in 24:
			var angle := TAU*i/24
			var ray := Vector3.UP.rotated(Vector3.BACK, angle)
			var point := center + axis * (2.79*ray - Vector3.BACK*0.43*ray.x*ray.x)
			_box(point, Vector3(0.26, 1.94 if i%2 else 1.31, 0.34), GOLD if i%2 else BRASS,
					axis * Basis(Vector3.UP, ray.x*0.34) * Basis(Vector3.BACK, angle))
		for ridge in [[2.24,0.13,IRON],[2.04,0.23,GOLD],[1.68,0.32,JADE],[1.3,0.49,IRON],[1.09,0.62,GOLD]]:
			_disc(center + axis.z*ridge[1], axis, ridge[0], ridge[2])


func _disc(center: Vector3, axis: Basis, r: float, tint: Color) -> void:
	const SIDES := 24
	for i in SIDES:
		var a := Vector3.UP.rotated(Vector3.BACK, TAU*i/SIDES)
		var b := Vector3.UP.rotated(Vector3.BACK, TAU*(i+1)/SIDES)
		_trim.set_color(tint)
		for p in [Vector3.ZERO, b*r, a*r, a*r, b*r, b*r - Vector3.BACK*0.36,
				a*r, b*r - Vector3.BACK*0.36, a*r - Vector3.BACK*0.36]:
			_trim.add_vertex(center + axis*p)
