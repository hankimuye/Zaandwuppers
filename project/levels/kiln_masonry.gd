@tool
extends "res://levels/market.gd"
## Brick, glazed trim and passable arcades shared by the potteries.
const RUSSET := Color("a34629")
const LAPIS := Color("1c5265")
const JADE := Color("29857b")
const GLAZE := Color("f3d395")
const BRICK := Color("a95537")
const CHAR := Color("442d27")
const NORTH := Vector3.FORWARD
const EAST := Vector3.RIGHT


func _paving() -> void:
	for tint in [SAND, FLOOR, BRICK]:
		var stone := ShaderMaterial.new()
		stone.shader = MASONRY
		stone.set_shader_parameter("court_half_extent", Vector2(50, 52))
		stone.set_shader_parameter("tint", Color("d5a267") if tint == SAND else
				(Color("bba184") if tint == FLOOR else BRICK))
		_materials[tint] = stone


func _wall(x: float, z: float, width: float, depth: float, height: float, paint: Color, y := 0.0) -> void:
	var at := Vector3(x, y, z)
	_block(at + Vector3.UP * height/2, Vector3(width, height, depth), SAND, true)
	for row in [[0.27, 0.54, CHAR], [0.62, 0.16, SALT], [height - 0.62, 0.36, paint],
			[height - 0.28, 0.24, CHAR], [height - 0.09, 0.18, GLAZE]]:
		_slat(at + Vector3.UP * row[0], Vector3(width + 0.17, row[1], depth + 0.17), row[2])
	for side in [-1, 1]:
		for end in [-1, 1]:
			var post := at + Vector3(side * (width/2 - 0.18), height/2, end * (depth/2 - 0.18))
			_slat(post, Vector3(0.53, height - 0.36, 0.53), BRICK)
	# Tall workshops have recessed louvres and dark tile roofs.
	if height > 3.2 and minf(width, depth) >= 3.0:
		var roof := at + Vector3.UP * height
		_slat(roof, Vector3(width - 0.46, 0.06, depth - 0.46), paint.darkened(0.39))
		for j in range(1, ceili(depth / 0.67)):
			_slat(roof + Vector3.BACK * (j * 0.67 - depth/2), Vector3(width - 0.5, 0.11, 0.11), paint)
		for angle in [0.0, PI/2, PI, 3*PI/2]:
			var along := EAST.rotated(Vector3.UP, angle)
			var out := Vector3.BACK.rotated(Vector3.UP, angle)
			var span := width if absf(along.x) > 0.5 else depth
			var rim := at + out * (depth if absf(along.x) > 0.5 else width) * 0.5
			var count := floori(span/3.6)
			for j in count:
				var vent := rim + along * span * ((j+0.5)/count - 0.5) + Vector3.UP * (height-2.05)
				_slat(vent, Vector3(1.64, 1.48, 0.15), CHAR, 0, 0, angle)
				for slat in 5:
					var p := vent + Vector3.UP * (slat-2) * 0.26 + out * 0.12
					_slat(p, Vector3(1.46, 0.12, 0.19), paint, 0, 0.39, angle)
				_slat(vent + Vector3.DOWN * 0.8, Vector3(2, 0.16, 0.51), SALT, 0, 0, angle)


# The outer ring of the castle continues beyond the playable potteries.
func _skyline() -> void:
	for data: Vector3 in [Vector3(-56, 25, -55), Vector3(54, 28, -58), Vector3(-28, 19, -65),
			Vector3(23, 21, -64), Vector3(66, 23, 8), Vector3(-60, 22, 22),
			Vector3(-37, 24, 60), Vector3(40, 22, 57)]:
		var radius := 4.4 if data.y < 24 else 6.2
		var wall := CylinderMesh.new()
		wall.top_radius = radius
		wall.bottom_radius = radius + 1.1
		wall.height = data.y
		var drum := MeshInstance3D.new()
		drum.mesh = wall
		drum.material_override = _material(SAND)
		drum.position = data - Vector3.UP * wall.height/2
		add_child(drum)
		_ring(data - Vector3.UP * 0.53, 2*radius+0.47, 0.51, BRICK)
		_ring(data - Vector3.UP * 0.13, 2*radius+0.96, 0.37, SALT)
		for i in 12:
			var yaw := i * TAU/12
			var out := Vector3.BACK.rotated(Vector3.UP, yaw)
			var base := data + out * (radius - 0.43)
			_slat(base + Vector3.UP * 0.73, Vector3(radius*0.32, 1.46, 1.08), SALT, 0, 0, yaw)
			_slat(base + Vector3.UP * 1.5, Vector3(radius*0.35, 0.17, 1.21), BRICK, 0, 0, yaw)
			_slat(base + out * 0.56 - Vector3.UP * 3, Vector3(0.44, 2.4, 0.25), CHAR, 0, 0, yaw)
		if data.y > 23:
			_ring(data + Vector3.UP * 2.32, radius * 1.3, 4.64, LAPIS)
			_ring(data + Vector3.UP * 4.62, radius * 1.53, 0.38, BRASS)
			var roof := CylinderMesh.new()
			roof.top_radius = 0.19
			roof.bottom_radius = radius * 0.775
			roof.height = 6.4
			roof.radial_segments = 12
			var tip := MeshInstance3D.new()
			tip.mesh = roof
			tip.material_override = _material(JADE)
			tip.position = data + Vector3.UP * 7.99
			add_child(tip)
			_ring(data + Vector3.UP * 11.4, 0.76, 1.3, BRASS)


func _enclosure() -> void:
	$ExitGate.position.z = 52
	_lower_floor(Rect2(-50, -52, 100, 104), [
			Vector2(-39, -26), Vector2(-31, -26), Vector2(-8, -26), Vector2(-8, -16),
			Vector2(10, -16), Vector2(10, -24), Vector2(21, -24), Vector2(29, -24)],
			Rect2(-8, -23, 18, 14), Gallery.Style.SUN)
	_block(Vector3(0, 7, -52.5), Vector3(102, 14, 1), SAND, true)
	_block(Vector3(0, 8.5, 52.5), Vector3(2.8, 11, 1), SAND, true)
	_block(Vector3(0, -0.25, 52.8), Vector3(3.6, 0.5, 1.6), FLOOR, true)
	_block(Vector3(0, 1.5, 53.7), Vector3(3.6, 3, 0.2), SAND, true)
	var bounds := StaticBody3D.new()
	bounds.collision_layer = 32
	bounds.collision_mask = 0
	add_child(bounds)
	for side in [-1, 1]:
		_block(Vector3(side * 50.5, 7, 0), Vector3(1, 14, 104), SAND, true)
		_block(Vector3(side * 25.7, 7, 52.5), Vector3(48.6, 14, 1), SAND, true)
		_block(Vector3(side * 1.6, 1.5, 53), Vector3(0.4, 3, 1.2), SAND, true)
		for angle in [0.0, PI/2]:
			var along := EAST.rotated(Vector3.UP, angle)
			var out: Vector3 = Vector3.BACK.rotated(Vector3.UP, angle) * side
			var rim := out * (52.5 if angle == 0 else 50.5) + Vector3.UP * 14
			var span := 102 if angle == 0 else 104
			# Invisible high extension keeps boosted jumps inside the ring.
			var box := BoxShape3D.new()
			box.size = Vector3(span, 38, 1) if angle == 0 else Vector3(1, 38, span)
			var shape := CollisionShape3D.new()
			shape.shape = box
			shape.position = rim + Vector3.UP * 18.9
			bounds.add_child(shape)
			for row in [[-0.9, 0.58, BRICK], [-0.48, 0.15, CHAR], [-0.16, 0.32, SALT]]:
				_slat(rim + Vector3.UP * row[0], Vector3(span, row[1], 1.36), row[2], 0, 0, angle)
			for i in range(-16, 17):
				var cap := rim + along * i * 3
				_slat(cap + Vector3.UP * 0.52, Vector3(1.71, 1.04, 1), BRICK, 0, 0, angle)
				_slat(cap + Vector3.UP * 1.06, Vector3(1.92, 0.18, 1.21), SALT, 0, 0, angle)
				if i % 4:
					var slit := cap - out * 0.5 - Vector3.UP * 3.1
					_slat(slit, Vector3(0.32, 2.24, 0.095), CHAR, 0, 0, angle)
					_slat(slit - Vector3.UP * 1.14, Vector3(0.72, 0.22, 0.38), BRICK, 0, 0, angle)
				elif i != 0 or angle != 0 or side != 1:
					var pier := cap - out * 0.84 - Vector3.UP * 6.85
					_block(pier, Vector3(1.66, 14.3, 1.66), BRICK, true)
					_slat(pier + Vector3.UP * 7.22, Vector3(2.05, 0.34, 2.05), SALT)
		# A pair of blue-glazed chimneys with brass rings identifies the exit.
		var at := Vector3(side * 4, 0, 50.8)
		_wall(at.x, at.z, 2.6, 2.4, 10, JADE)
		_slat(at + Vector3(0, 5.4, -1.22), Vector3(1.8, 7.2, 0.14), LAPIS)
		for j in range(-2, 3):
			_slat(at + Vector3(0, 5.4 + j * 1.32, -1.32), Vector3.ONE * 0.73, JADE, PI/4)
		for row in [[10.0, 3.18, 0.42, BRASS], [13.4, 2.58, 6.4, LAPIS], [16.4, 3.22, 0.29, BRASS],
				[17.1, 2.94, 1.16, JADE], [17.8, 3.29, 0.3, SALT], [18.03, 3.14, 0.22, CHAR]]:
			_ring(at + Vector3.UP * row[0], row[1], row[2], row[3])
		var shaft := CylinderShape3D.new()
		shaft.height = 8
		shaft.radius = 1.31
		_collision(at + Vector3.UP * 14, shaft)
	_arch(Vector3(0, 3.1, 51.82), 2.34, 0.5)
	_slat(Vector3(0, 6.4, 51.1), Vector3(6.2, 0.48, 1.8), JADE)


func _ring(at: Vector3, diameter: float, height: float, tint: Color) -> void:
	var scale := Vector3(diameter, height, diameter)
	_bands.append([Transform3D(Basis.from_scale(scale), at), tint])


func _arch(at: Vector3, radius: float, depth: float, yaw := 0.0) -> void:
	var along := EAST.rotated(Vector3.UP, yaw)
	for i in range(-8, 9):
		var a := PI * i / 17
		var p := at + (along * sin(a) + Vector3.UP * cos(a)) * radius
		_slat(p, Vector3(radius * 0.182, 0.78 if not i else 0.48, depth),
				GLAZE if i % 2 == 0 else BRICK, -a, 0, yaw)


# Slabs sit on brick piers. Keep the space underneath open for the lower circuit.
func _terrace(x1: int, x2: int, z1: int, z2: int, top: int, paint: Color) -> void:
	var center := Vector3((x1+x2)*0.5, top, (z1+z2)*0.5)
	var span := Vector3(x2-x1, 0, z2-z1)
	_block(center + Vector3.DOWN * 0.34, span + Vector3.UP * 0.68, FLOOR, true)
	_slat(center + Vector3.DOWN * 0.49, span + Vector3(0.11, 0.32, 0.11), paint)
	_slat(center + Vector3.DOWN * 0.16, span + Vector3(0.18, 0.16, 0.18), GLAZE)


func _pier(x: float, z: float, h: float) -> void:
	var foot := Vector3(x, 0, z)
	_block(foot + Vector3.UP * h/2, Vector3(1.34, h-0.02, 1.34), BRICK, true)
	for y in [0.22, h-1.05]:
		_slat(foot + Vector3.UP * y, Vector3(1.7, 0.46, 1.7), SALT)
		_slat(foot + Vector3.UP * (y+0.24), Vector3(1.81, 0.11, 1.81), CHAR)


func _flight(foot: Vector3, heading: Vector3, rise: int, paint: Color) -> void:
	var across := heading.cross(Vector3.UP)
	var run := heading * (rise * 7.0/3.0)
	var wedge := ConvexPolygonShape3D.new()
	var points := PackedVector3Array()
	for side in [-1, 1]:
		var edge: Vector3 = across * side * 4
		points.append(edge)
		points.append(edge + run)
		points.append(edge + run + Vector3.UP * rise)
	wedge.points = points
	_collision(foot, wedge)
	_stairway(foot, run + Vector3.UP * rise)
	var count := roundi(rise * 16.0 / 3)
	for step in count:
		var h := (step+1) * 0.1875
		var at := foot + run * ((step+0.5)/count)
		var size := across.abs() * 8 + heading.abs() * 0.438
		_slat(at + Vector3.UP * h/2, size + Vector3.UP * h, BRICK)
		_slat(at + Vector3.UP * (h-0.035), size + Vector3(0.05, 0.07, 0.05), GLAZE)
		for side in [-1, 1]:
			_slat(at + across * side * 3.32 + Vector3.UP * (h - 0.081),
					across.abs() * 0.72 + Vector3.UP * 0.19 + heading.abs() * 0.51, paint)
