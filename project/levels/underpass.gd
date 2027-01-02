@tool
extends RefCounted
## Cut two stair wells in a level's paving. A centre line at y = -4 joins
## the flights. Its first and last segments are the two eight-metre stairs.
## The level supplies its own surface entrances and any cover in the hall.
const DEPTH := 4.0
const STONE := preload("res://levels/stone.gdshader")
const DARK := Color("253546")
const IVORY := Color("ffe6bd")
const GOLD := Color("e6ad58")
var path: PackedVector2Array
var openings: Array[Rect2] = []
var _width: float
var _colours: Array[Color]
var _trim := []
var _brick := ShaderMaterial.new()
var _brick_tint := Color("9b583b")
var _lamps := PackedVector2Array()


func _init(points: Array, first: Color, last: Color, width := 4.0) -> void:
	path = PackedVector2Array(points)
	_width = width
	_colours = [first, last]
	for i in [0, -1]:
		var top := path[i]
		var down := path[1 if i == 0 else -2] - top
		assert(is_equal_approx(down.length(), 8.0))
		var across := down.normalized().orthogonal() * width/2
		openings.append(Rect2(top - across, down*0.75 + across*2).abs())


static func _xyz(p: Vector2, height: float) -> Vector3:
	return Vector3(p.x, height, p.y)


# Split only where a well intersects this slab, leaving the rest untouched.
static func _outside(r: Rect2, hole: Rect2) -> Array[Rect2]:
	var cut := r.intersection(hole)
	var parts: Array[Rect2] = []
	if not cut.has_area():
		parts.append(r)
		return parts
	for part: Rect2 in [
			Rect2(r.position.x, r.position.y, r.size.x, cut.position.y-r.position.y),
			Rect2(r.position.x, cut.end.y, r.size.x, r.end.y-cut.end.y),
			Rect2(r.position.x, cut.position.y, cut.position.x-r.position.x, cut.size.y),
			Rect2(cut.end.x, cut.position.y, r.end.x-cut.end.x, cut.size.y)]:
		if minf(part.size.x, part.size.y) > 0.001:
			parts.append(part)
	return parts


func slab(level, at: Vector3, size: Vector3, tint: Color) -> void:
	var span := Vector2(size.x, size.z)
	var base := Rect2(Vector2(at.x, at.z)-span/2, span)
	for left in _outside(base, openings[0]):
		for r in _outside(left, openings[1]):
			level._block(_xyz(r.get_center(), at.y), _xyz(r.size, size.y), tint, true)


func build(level, hall := Rect2()) -> void:
	var rooms: Array[Rect2] = []
	for i in path.size()-1:
		var a := path[i]
		var b := path[i+1]
		var step := a.direction_to(b)
		assert(is_zero_approx(step.x) != is_zero_approx(step.y))
		var offset := step.orthogonal().abs() * _width/2
		if i > 0:
			a -= step * _width/2
		if i < path.size()-2:
			b += step * _width/2
		var r := Rect2(a, b-a).abs().grow_individual(offset.x, offset.y, offset.x, offset.y)
		rooms.append(r)
	if hall.has_area():
		rooms.append(hall)
	_foundation(level, rooms)
	for i in 2:
		_stair(level, path[-1 if i else 0], path[-2 if i else 1], _colours[i])
	for i in range(1, path.size()-2):
		var length := path[i].distance_to(path[i+1])
		var count := ceili(length / 8.5)
		for j in count:
			var p := path[i].lerp(path[i+1], (j+0.5)/count)
			if not hall.has_point(p):
				_lamp(level, p, _colours[0 if i*2 < path.size()-1 else 1])
	if hall.has_area():
		_lamp(level, hall.get_center(), GOLD)
	if DisplayServer.get_name() != "headless":
		_batch(level)


# Merge adjacent rectangles into horizontal strips. Build only exposed
# edges, so junctions and the mouths of the hall have no internal walls.
func _foundation(level, rooms: Array[Rect2]) -> void:
	var xs := []
	var zs := []
	for r in rooms:
		for v in [r.position, r.end]:
			# Keep shared edges coincident even for fractional stair widths.
			var corner: Vector2 = v.snappedf(0.001)
			if corner.x not in xs:
				xs.append(corner.x)
			if corner.y not in zs:
				zs.append(corner.y)
	xs.sort()
	zs.sort()
	var cells := {}
	for j in zs.size()-1:
		for i in xs.size()-1:
			var mid := Vector2((xs[i]+xs[i+1])/2, (zs[j]+zs[j+1])/2)
			for r in rooms:
				if r.has_point(mid):
					cells[Vector2i(i,j)] = true
					break
	for cell: Vector2i in cells:
		for direction: Vector2i in [Vector2i.ZERO, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var floor_strip := direction == Vector2i.ZERO
			if not floor_strip and cells.has(cell + direction):
				continue
			var stride := Vector2i.RIGHT if direction.x == 0 else Vector2i.DOWN
			if cells.has(cell-stride) and (floor_strip or not cells.has(cell-stride+direction)):
				continue
			var stop := cell+stride
			while cells.has(stop) and (floor_strip or not cells.has(stop+direction)):
				stop += stride
			var end := stop-stride+Vector2i.ONE
			var corner := Vector2(xs[cell.x],zs[cell.y])
			var extent := Vector2(xs[end.x],zs[end.y]) - corner
			if floor_strip:
				# Overlap only the collision strips by a centimetre on each side.
				# At an exact seam Jolt can return a vertical face to a floor ray.
				var at := _xyz(corner+extent/2, -4.18)
				level._block(at, _xyz(extent, 0.36), level.FLOOR)
				var floor_shape := BoxShape3D.new()
				floor_shape.size = _xyz(extent + Vector2(0,0.02), 0.36)
				level._collision(at, floor_shape)
			else:
				var normal := Vector2(direction)
				var edge := corner+extent/2 + normal*extent/2
				_wall(level, edge, normal, extent*Vector2(stride))


func _wall(level, edge: Vector2, normal: Vector2, span: Vector2) -> void:
	var centre := edge + normal*0.16
	var size := span + normal.abs()*0.32
	var block: MeshInstance3D = level._block(_xyz(centre,-2.015), _xyz(size,3.97), Color("8c4c37"),true)
	if DisplayServer.get_name() == "headless":
		return
	block.material_override = _brick
	for band in [[-3.78,0.44,DARK],[-3.53,0.065,GOLD],[-0.65,0.26,DARK]]:
		_slat(_xyz(centre,band[0]), _xyz(size+normal.abs()*0.10,band[1]),band[2])


func _stair(level, top: Vector2, foot: Vector2, colour: Color) -> void:
	var start := _xyz(foot, -DEPTH)
	var run := _xyz(top-foot, 0)
	var up := Vector3.UP
	var cross := run.normalized().cross(up)
	var wedge := ConvexPolygonShape3D.new()
	var points := PackedVector3Array()
	for s: int in [-1,1]:
		var edge := cross * (_width/2*s)
		points.append(edge)
		points.append(edge+run)
		points.append(edge+run+up*DEPTH)
	wedge.points = points
	level._collision(start, wedge)
	level._stairway(start, run + up*DEPTH)
	if DisplayServer.get_name() == "headless":
		return
	for j in 20:
		var step := start + run*((j+0.5)/20.0)
		var h := (j+1)*0.2
		var extent := cross.abs()*_width + run.abs()/20
		_slat(step + up*h/2, extent+up*h, DARK)
		# A pale nosing separates the treads when seen from above.
		_slat(step - run*0.021 + up*(h-0.035), cross.abs()*_width + run.abs()*0.0085 + up*0.079, IVORY)
		for s: int in [-1,1]:
			var p := step+cross*s*(_width/2-0.21)+up*h
			_slat(p, cross.abs()*0.31+run.abs()/20+up*0.02, colour)
	for s: int in [-1,1]:
		var side := start + cross*(_width/2-0.075)*s
		for j in 6:
			var post := side + (run + up*DEPTH) * (j+0.34)/6
			_slat(post + up*0.42, Vector3(0.13,0.94,0.13), DARK)
			_slat(post + up*0.79, Vector3(0.17,0.095,0.17), GOLD)
		var beam := run + up*DEPTH
		_slat(side+up*0.98+beam/2, Vector3(0.16,0.16,beam.length()), colour, Basis.looking_at(beam))


func _lamp(level, p: Vector2, tint: Color) -> void:
	if DisplayServer.get_name() == "headless":
		return
	for other in _lamps:
		if p.distance_to(other) < 3.8:
			return
	_lamps.append(p)
	var beam := _xyz(p,-0.73)
	for row in [[0.08,0.20,0.55,DARK],[-0.13,0.23,0.36,IVORY],[-0.27,0.08,0.49,tint]]:
		_slat(beam+Vector3.UP*row[0],Vector3(row[2],row[1],row[2]),row[3])
	var lamp := OmniLight3D.new()
	lamp.light_color = tint.lightened(0.63)
	lamp.position = beam+Vector3.DOWN*0.48
	lamp.light_energy = 3.1
	lamp.omni_range = 7.6
	lamp.distance_fade_enabled = true
	lamp.distance_fade_begin = 20.0
	lamp.distance_fade_length = 8.0
	level.add_child(lamp)


func _slat(at: Vector3, size: Vector3, colour: Color, basis := Basis.IDENTITY) -> void:
	_trim.append([Transform3D(basis.scaled_local(size), at), colour])


func _batch(level) -> void:
	_brick.shader = STONE
	_brick.set_shader_parameter("tint", _brick_tint)
	var paint := StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo = true
	var boxes := BoxMesh.new()
	boxes.material = paint
	var data := MultiMesh.new()
	data.mesh = boxes
	data.transform_format = MultiMesh.TRANSFORM_3D
	data.use_colors = true
	data.instance_count = _trim.size()
	for i in _trim.size():
		data.set_instance_transform(i,_trim[i][0])
		data.set_instance_color(i,_trim[i][1])
	var view := MultiMeshInstance3D.new()
	view.multimesh = data
	level.add_child(view)
	_trim.clear()
