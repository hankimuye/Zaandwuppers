@tool
extends RefCounted
## A bottle kiln on the key terrace. The firebox faces +Z. All dimensions are
## relative to the terrace floor and every fitting stays inside a 12 m square.
const Kiln := preload("res://levels/firing_kiln.gd")
const ENAMEL := preload("res://campaign/bucket_enamel.gdshader")
const BRICK := Color("a34428")
const IRON := Color("302930")
const COPPER := Color("32776d")
const GOLD := Color("ed9f35")
const LIGHT := Color("ffe089")
const LIME := Color("f0cd92")
const PROFILE := [
	# Height and radius. Leave a long curved shoulder above the iron hoops.
	Vector2(0, 5.43), Vector2(4.6, 5.43), Vector2(7, 5.28), Vector2(9, 4.97),
	Vector2(11, 4.45), Vector2(14.6, 3.08), Vector2(16.6, 2.46),
	Vector2(18, 2.2), Vector2(20.8, 2.14),
]


func build(yard: Node3D, foot: Vector3) -> void:
	_bottle(yard, foot)
	_hoops(yard, foot)
	_crest(yard, foot + Vector3(0, 9.16, 4.985))
	# Flatten just the front of the round wall to take the grate and its arch.
	yard._block(foot + Vector3(0, 1.95, 5.1), Vector3(4.25, 3.9, 1.06), IRON, true)
	Kiln.new()._mouth(yard, foot + Vector3(0, 1.82, 5.65))
	for side in [-1, 1]:
		var jamb := foot + Vector3(side * 1.91, 1.9, 5.66)
		yard._slat(jamb, Vector3(0.24, 3.79, 0.23), COPPER)
		for y in [-1.44, 0.0, 1.44]:
			yard._slat(jamb + Vector3(0, y, 0.13), Vector3.ONE * 0.16, GOLD, PI / 4)
	for y in [0.15, 3.91]:
		yard._slat(foot + Vector3(0, y, 5.34), Vector3(4.46, 0.28, 1.26), LIME)


func _bottle(yard: Node3D, foot: Vector3) -> void:
	# One continuous exterior. A coarser Jolt hull follows the same profile.
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var points := PackedVector3Array()
	const SIDES := 48
	for i in PROFILE.size():
		var row: Vector2 = PROFILE[i]
		var ring := PackedVector3Array()
		for j in SIDES:
			var point := Vector3.UP * row.x + Vector3.BACK.rotated(Vector3.UP, TAU*j/SIDES) * row.y
			surface.add_vertex(point)
			if j % 2 == 0:
				ring.append(point)
			if i > 0:
				var a := i * SIDES + j
				var b := i * SIDES + (j + 1) % SIDES
				for index in [a - SIDES, a, b, b, b - SIDES, a - SIDES]:
					surface.add_index(index)
		points.append_array(ring)
		# Split at the shoulders. A single convex hull would fill in the neck.
		if is_equal_approx(row.x, 14.6) or row.x == 18 or i == PROFILE.size() - 1:
			var hull := ConvexPolygonShape3D.new()
			hull.points = points
			yard._collision(foot, hull)
			points = ring
	surface.generate_normals()
	var wall := MeshInstance3D.new()
	var clay := ShaderMaterial.new()
	clay.shader = yard.MASONRY
	clay.set_shader_parameter("tint", BRICK)
	wall.mesh = surface.commit()
	wall.material_override = clay
	wall.position = foot
	yard.add_child(wall)
	var cap := CylinderShape3D.new()
	cap.height = 2.25
	cap.radius = 2.61
	yard._collision(foot + Vector3.UP * 21.75, cap)


func _disc(yard: Node3D, at: Vector3, r: float, h: float, paint: Color, normal := Vector3.UP) -> void:
	var basis := Basis(Quaternion(Vector3.UP, normal)).scaled_local(Vector3(r * 2, h, r * 2))
	yard._bands.append([Transform3D(basis, at), paint])


func _hoops(yard: Node3D, foot: Vector3) -> void:
	for row in [
		# Height, radius, thickness, colour. The rim flares out over a vented cowl.
		[0.19, 5.65, 0.38, LIME], [0.49, 5.59, 0.19, IRON],
		[3.88, 5.57, 0.27, IRON], [4.25, 5.73, 0.48, COPPER],
		[4.5, 5.84, 0.15, GOLD], [4.75, 5.69, 0.36, LIME],
		[5.14, 5.52, 0.16, IRON], [8.4, 5.24, 0.26, IRON],
		[11.8, 4.34, 0.31, IRON], [13.76, 3.66, 0.42, LIME],
		[14.17, 3.52, 0.42, COPPER], [14.44, 3.39, 0.17, GOLD],
		[17.07, 2.51, 0.27, IRON], [19.69, 2.29, 0.24, IRON],
		[20.12, 2.44, 0.61, LIME], [20.52, 2.72, 0.22, GOLD],
		[20.7, 2.85, 0.22, IRON], [21.36, 2.18, 1.23, IRON],
		[22.03, 2.91, 0.29, COPPER], [22.3, 3.06, 0.28, GOLD],
		[22.56, 2.85, 0.28, LIME], [22.73, 2.29, 0.12, IRON],
	]:
		_disc(yard, foot + Vector3.UP * row[0], row[1], row[2], row[3])
	for i in 16:
		var a := (i + 0.5) * TAU / 16
		var normal := Vector3.BACK.rotated(Vector3.UP, a)
		yard._slat(foot + normal * 2.41 + Vector3.UP * 21.35, Vector3(0.55, 1.3, 0.47), BRICK, 0, 0, a)
		yard._slat(foot + normal * 2.66 + Vector3.UP * 21.35, Vector3(0.34, 0.34, 0.09), GOLD, PI/4, 0, a)
		if i > 0 and i < 15:
			yard._slat(foot + normal * 5.41 + Vector3.UP * 2.15, Vector3(0.41, 3.8, 0.23), IRON, 0, 0, a)
			for y in [0.84, 2.15, 3.46]:
				_disc(yard, foot + normal * 5.52 + Vector3.UP * y, 0.115, 0.134, GOLD, normal)


func _crest(yard: Node3D, at: Vector3) -> void:
	# Incline the bronze medallion with the kiln. Long rays break the rim.
	var axis := Vector3.BACK.rotated(Vector3.RIGHT, -0.155)
	_disc(yard, at - axis * 0.43, 3.61, 1.05, IRON, axis)
	_disc(yard, at + axis * 0.11, 3.48, 0.24, GOLD, axis)
	_disc(yard, at + axis * 0.21, 3.33, 0.13, IRON, axis)
	var boss := CylinderShape3D.new()
	boss.height = 1.21
	boss.radius = 3.54
	var contact := CollisionShape3D.new()
	contact.shape = boss
	contact.transform = Transform3D(Basis(Quaternion(Vector3.UP, axis)), at - axis * 0.29)
	yard.add_child(contact)
	# Use the same worn enamel as the copper bucket. The two UV channels
	# control exposure and wear, so the raised outer edge shows more copper.
	var face := SurfaceTool.new()
	face.begin(Mesh.PRIMITIVE_TRIANGLES)
	face.set_normal(Vector3.BACK)
	face.set_uv(Vector2(0.65, 0))
	face.add_vertex(Vector3.ZERO)
	for j in 21:
		face.set_uv(Vector2(0.95, 0.34))
		face.add_vertex(Vector3.UP.rotated(Vector3.BACK, -j * TAU/20) * 0.5)
		if j:
			face.add_index(0)
			face.add_index(j)
			face.add_index(j + 1)
	var enamel := ShaderMaterial.new()
	enamel.shader = ENAMEL
	enamel.set_shader_parameter("enamel", Color("105762"))
	var shield := MeshInstance3D.new()
	shield.mesh = face.commit()
	shield.material_override = enamel
	shield.transform = Transform3D(Basis(Quaternion(Vector3.BACK, axis)).scaled_local(
			Vector3.ONE * 6.49), at + axis * 0.29)
	yard.add_child(shield)

	var rays := SurfaceTool.new()
	rays.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 16:
		var out := Vector3.UP.rotated(Vector3.BACK, i * TAU / 16)
		var side := out.cross(Vector3.BACK)
		var root := out * 1.3
		var peak := root + Vector3.BACK * 0.28
		var tip := out * (4.06 if i % 2 == 0 else 2.88)
		rays.set_color(LIGHT)
		for v in [root - side * 0.26, tip, peak]:
			rays.add_vertex(v)
		rays.set_color(GOLD)
		for v in [root + side * 0.26, peak, tip]:
			rays.add_vertex(v)
	rays.generate_normals()
	var gold := StandardMaterial3D.new()
	gold.vertex_color_use_as_albedo = true
	gold.cull_mode = BaseMaterial3D.CULL_DISABLED
	var sun := MeshInstance3D.new()
	sun.mesh = rays.commit()
	sun.material_override = gold
	sun.transform = Transform3D(Basis(Quaternion(Vector3.BACK, axis)), at + axis * 0.32)
	yard.add_child(sun)
	for row in [[0.4, 1.56, GOLD], [0.53, 1.32, IRON], [0.63, 1.19, LIGHT], [0.71, 1.06, GOLD]]:
		_disc(yard, at + axis * row[0], row[1], 0.2, row[2], axis)
