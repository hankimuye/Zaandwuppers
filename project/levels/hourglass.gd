@tool
extends RefCounted
## Turned brass, two glass bulbs and a falling sand column. All heights in
## metres, with the neck opposite the bridge. The frame shares the level batches.
const GLASS := preload("res://levels/hour_glass.gdshader")
const SAND := preload("res://levels/hour_sand.gdshader")
const NAVY := Color("152748")
const SEA := Color("137a89")
const BRONZE := Color("984a21")
const GOLD := Color("f5a438")
const LIGHT := Color("ffe098")
const BULBS := [
	# Height, radius
	Vector2(1.88, 4.4), Vector2(2.15, 5.43), Vector2(2.68, 6.1),
	Vector2(3.45, 6.55), Vector2(4.5, 6.74), Vector2(5.65, 6.54),
	Vector2(6.9, 5.95), Vector2(8.3, 4.86), Vector2(11.25, 1.9),
	Vector2(12.18, 1.17), Vector2(13, 0.98), Vector2(13.98, 1.13),
	Vector2(15.16, 1.8), Vector2(19.68, 5.45), Vector2(21.1, 6.19),
	Vector2(22.55, 6.6), Vector2(24, 6.67), Vector2(25.4, 6.38),
	Vector2(26.62, 5.71), Vector2(27.61, 4.49)
]
const GRAINS := [
	Vector2(1.89, 4.1), Vector2(2.3, 5.02), Vector2(2.89, 5.94),
	Vector2(3.5, 6.28), Vector2(3.58, 6.29), Vector2(6.48, 0.8),
	Vector2(6.6, 0.51), Vector2(6.77, 0.3), Vector2(10.2, 0.22),
	Vector2(12.3, 0.32), Vector2(13.02, 0.71), Vector2(13.98, 0.88),
	Vector2(15.16, 1.56), Vector2(19.68, 5.18), Vector2(21.1, 5.94),
	Vector2(21.98, 6.16), Vector2(22, 6.12), Vector2(21.65, 1.5),
	Vector2(21.28, 0.56), Vector2(21.17, 0.0)
]


func build(host: Node3D) -> void:
	_turn(host, BULBS, GLASS)
	_turn(host, GRAINS, SAND)
	_frame(host, 0.0, 1.0)
	_frame(host, 29.55, -1.0)
	for i in 4:
		_column(host, TAU * (i + 0.5) / 4)
	for row in [[12.79, 2.37, 0.13, GOLD], [13, 2.27, 0.31, NAVY],
			[13.21, 2.37, 0.13, LIGHT]]:
		host._ring(Vector3.UP * row[0], row[1], row[2], row[3])


func _solid(host: Node3D, at: Vector3, radius: float, height: float) -> void:
	var cylinder := CylinderShape3D.new()
	cylinder.radius = radius
	cylinder.height = height
	host._collision(at, cylinder)


func _turn(host: Node3D, profile: Array, paint: Shader) -> void:
	const SIDES := 56
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var points := PackedVector3Array()
	for i in profile.size():
		var row: Vector2 = profile[i]
		var ring := PackedVector3Array()
		for j in SIDES:
			var point := Vector3.UP * row.x + Vector3.BACK.rotated(Vector3.UP, TAU * j / SIDES) * row.y
			surface.add_vertex(point)
			if paint == GLASS and j % 2 == 0:
				ring.append(point)
			if i > 0:
				var a := i * SIDES + j
				var b := i * SIDES + (j + 1) % SIDES
				for index in [a - SIDES, a, b, b, b - SIDES, a - SIDES]:
					surface.add_index(index)
		# Split the convex hulls at the shoulders to leave the neck clear.
		if paint == GLASS:
			points.append_array(ring)
			if i in [7, 9, 11, 13, profile.size() - 1]:
				var hull := ConvexPolygonShape3D.new()
				hull.points = points
				host._collision(Vector3.ZERO, hull)
				points = ring
	surface.generate_normals()
	var material := ShaderMaterial.new()
	material.shader = paint
	var body := MeshInstance3D.new()
	body.mesh = surface.commit()
	body.material_override = material
	if paint == GLASS:
		body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	host.add_child(body)


# A double brass bezel with a dial of long and short ticks.
func _frame(host: Node3D, y: float, sign_y: float) -> void:
	var center := Vector3.UP * y
	_solid(host, center + Vector3.UP * sign_y, 10.2, 2.0)
	for row in [[0.17, 20.3, 0.34, BRONZE], [0.36, 20.5, 0.13, LIGHT],
			[0.9, 19.88, 0.99, NAVY], [1.44, 20.33, 0.14, GOLD],
			[1.58, 20.42, 0.13, LIGHT], [1.79, 19.68, 0.30, SEA],
			[1.98, 19.79, 0.12, GOLD], [2.12, 10.7, 0.26, NAVY],
			[2.27, 11.3, 0.15, LIGHT]]:
		host._ring(center + Vector3.UP * sign_y * row[0], row[1], row[2], row[3])
	for i in 60:
		var yaw := TAU * (i + 0.5) / 60
		var point := center + Vector3.BACK.rotated(Vector3.UP, yaw) * 9.88
		if i % 5 == 0:
			var boss := point + Vector3.UP * sign_y * 0.91
			host._slat(boss, Vector3(0.61, 0.61, 0.36), GOLD, PI / 4, 0, yaw)
			host._slat(boss, Vector3(0.31, 0.31, 0.41), SEA, PI / 4, 0, yaw)
		else:
			host._slat(point + Vector3.UP * sign_y * 1.08, Vector3(0.1, 0.46, 0.28), LIGHT, 0, 0, yaw)


func _column(host: Node3D, yaw: float) -> void:
	var out := Vector3.BACK.rotated(Vector3.UP, yaw)
	var foot := out * 9.0
	_solid(host, foot + Vector3.UP * 14.8, 0.65, 25.6)
	host._ring(foot + Vector3.UP * 14.8, 1.13, 25.6, NAVY)
	for i in 8:
		var angle := TAU * i / 8
		var shaft := foot + Vector3.UP * 14.8 + Vector3.BACK.rotated(Vector3.UP, angle) * 0.56
		host._slat(shaft, Vector3(0.103, 23.0, 0.081), GOLD, 0, 0, angle)
	for base in [0.0, 29.55]:
		var turn := 1.0 if base == 0.0 else -1.0
		for row in [[2.27, 2.06, 0.5, BRONZE], [2.64, 2.19, 0.24, LIGHT],
				[3.18, 1.62, 0.86, SEA], [3.61, 1.8, 0.21, GOLD],
				[3.86, 1.45, 0.29, BRONZE], [4.05, 1.44, 0.1, LIGHT],
				[5.6, 1.33, 0.19, GOLD], [5.93, 1.27, 0.1, LIGHT]]:
			host._ring(foot + Vector3.UP * (base + turn * row[0]), row[1], row[2], row[3])
	for row in [[12.17, 1.44, 0.21, GOLD], [13, 1.33, 1.47, SEA],
			[13.83, 1.44, 0.21, LIGHT], [29.69, 1.99, 0.3, GOLD],
			[30.04, 1.32, 0.45, NAVY], [30.37, 1.65, 0.23, LIGHT],
			[30.68, 1.07, 0.49, SEA], [31.18, 0.63, 0.59, GOLD],
			[31.95, 0.25, 1.11, LIGHT]]:
		host._ring(foot + Vector3.UP * row[0], row[1], row[2], row[3])
	var center := foot + Vector3.UP * 13 + out * 0.63
	host._slat(center, Vector3(1.33, 1.33, 0.39), GOLD, PI / 4, 0, yaw)
	host._slat(center + out * 0.14, Vector3(0.98, 0.98, 0.26), NAVY, PI / 4, 0, yaw)
	host._slat(center + out * 0.28, Vector3(0.48, 0.48, 0.19), LIGHT, PI / 4, 0, yaw)
