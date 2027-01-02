@tool
extends Node3D
## Large carved playthings. Batch the turned fittings and the cut wood separately.
const WALNUT := Color("58263a")
const WOOD := Color("ba5c36")
const CHESTNUT := Color("85392d")
const GILT := Color("ffbf52")
const BRASS := Color("cb742a")
const IVORY := Color("ffe6b7")
const TEAL := Color("0d8c95")
const SEA := Color("4aded6")
const RED := Color("d73547")
const INK := Color("14203b")
const MANE := Color("322034")
var _square := []
var _round := []
var _turned := []
var _carving := SurfaceTool.new()
var _origin := Vector3.ZERO
var _scale := Vector3.ONE


func _ready() -> void:
	_carving.begin(Mesh.PRIMITIVE_TRIANGLES)
	_carving.set_smooth_group(-1)
	_origin = Vector3(0, 0, 17)
	_horse()
	_origin = Vector3(0, 0, -38)
	_boat()
	for base: Vector3 in [Vector3(-13, 0, 43), Vector3(13, 0, 43), Vector3(-31, 6, -6),
			Vector3(31, 6, 6), Vector3(-26, 12, -9), Vector3(24, 12, -2)]:
		_origin = base
		_scale = Vector3.ONE if base.y == 0 else Vector3(0.667, 0.675, 0.8)
		_music_box(TEAL if base.x < 0 else RED)
	var ball := SphereMesh.new()
	ball.radial_segments = 16
	ball.rings = 9
	var disc := CylinderMesh.new()
	disc.radial_segments = 16
	disc.height = 1.0
	_batch(BoxMesh.new(), _square)
	_batch(ball, _round)
	_batch(disc, _turned)
	_carving.generate_normals()
	var wood := MeshInstance3D.new()
	wood.mesh = _carving.commit()
	wood.material_override = _paint()
	add_child(wood)
	_carving.clear()


func _paint() -> StandardMaterial3D:
	var finish := StandardMaterial3D.new()
	finish.vertex_color_use_as_albedo = true
	finish.vertex_color_is_srgb = true
	finish.cull_mode = BaseMaterial3D.CULL_DISABLED
	finish.roughness = 0.53
	return finish


func _batch(mesh: PrimitiveMesh, pieces: Array) -> void:
	mesh.material = _paint()
	var data := MultiMesh.new()
	data.mesh = mesh
	data.transform_format = MultiMesh.TRANSFORM_3D
	data.use_colors = true
	data.instance_count = pieces.size()
	for i in pieces.size():
		data.set_instance_transform(i, pieces[i][0])
		data.set_instance_color(i, pieces[i][1])
	var fittings := MultiMeshInstance3D.new()
	fittings.multimesh = data
	add_child(fittings)
	pieces.clear()


func _part(list: Array, p: Vector3, size: Vector3, color: Color, axes := Basis.IDENTITY) -> void:
	var basis := axes.scaled_local(size).scaled(_scale)
	list.append([Transform3D(basis, _origin + p*_scale), color])


func _block(p: Vector3, size: Vector3, color: Color, roll := 0.0) -> void:
	_part(_square, p, size, color, Basis(Vector3.BACK, roll))


func _oval(p: Vector3, size: Vector3, color: Color, roll := 0.0) -> void:
	_part(_round, p, size, color, Basis(Vector3.BACK, roll))


func _rod(a: Vector3, b: Vector3, width: float, color: Color) -> void:
	var axes := Basis(Quaternion(Vector3.UP, a.direction_to(b)))
	_part(_turned, (a+b)/2, Vector3(width, a.distance_to(b), width), color, axes)


func _triangle(a: Vector3, b: Vector3, c: Vector3, color: Color) -> void:
	_carving.set_color(color)
	for point: Vector3 in [a, b, c]:
		_carving.add_vertex(_origin + point*_scale)


func _panel(a: Vector3, b: Vector3, c: Vector3, d: Vector3, color: Color) -> void:
	_triangle(a, b, c, color)
	_triangle(c, d, a, color)


# Cross sections of the carving, given as centre x, centre y, two radii.
func _profile(rows: Array, color: Color, horizontal := false, z := 0.0) -> void:
	var last := PackedVector3Array()
	for row: Vector4 in rows:
		var ring := PackedVector3Array()
		for i in 16:
			var a := i*TAU/16
			var offset := (Vector3.UP if horizontal else Vector3.RIGHT)*cos(a)*row.z
			ring.append(Vector3(row.x, row.y, z + sin(a)*row.w) + offset)
		if not last.is_empty():
			for i in 16:
				_panel(last[i-1], last[i], ring[i], ring[i-1], color)
		last = ring


func _star(at: Vector3, r: float, yaw: float) -> void:
	var normal := Vector3.BACK.rotated(Vector3.UP, yaw)
	var edge := Vector3.RIGHT.rotated(Vector3.UP, yaw)
	var previous := at + Vector3.UP*r
	for i in range(1, 11):
		var angle := TAU*i/10
		var point := at + (edge*sin(angle) + Vector3.UP*cos(angle))*r*(0.46 if i%2 else 1.0)
		_triangle(previous, point, at + normal*r*0.29, GILT if i%2 else IVORY)
		previous = point


func _horse() -> void:
	# Two swept runners carry the transverse bars between the gilded hooves.
	for s in [-1, 1]:
		for i in range(-14, 14):
			var x := (i+0.5)*0.31
			var slope := atan(0.157*x)
			for y in [0.25, 0.49, 0.765]:
				_block(Vector3(x, y+0.0785*x*x, 1.66*s), Vector3(0.36/cos(slope), 0.53 if y==0.49 else 0.105,
						0.65 if y==0.49 else 0.70), TEAL if y==0.49 else GILT, slope)
			if i%2:
				_oval(Vector3(x, 0.5+0.0785*x*x, 2*s), Vector3(0.16, 0.16, 0.1), GILT)
		for f in [-1, 1]:
			_oval(Vector3(4.32*f, 2.01, 1.66*s), Vector3(0.57, 0.6, 0.73), BRASS)
			_rod(Vector3(4.32*f, 2.01, 1.66*s), Vector3(4.32*f, 2.01, 2.07*s), 0.38, GILT)
		_block(Vector3(s*2.35, 1.05, 0), Vector3(0.9, 0.42, 3.5), WALNUT)
		var z: float = s*0.82
		for f in [-1, 1]:
			var x: float = f*2.35
			_profile([Vector4(x, 1.2, 0.41, 0.36), Vector4(x, 1.6, 0.3, 0.32),
					Vector4(1.95*f, 2.36, 0.28, 0.25), Vector4(1.98*f, 2.62, 0.37, 0.3),
					Vector4(1.61*f, 3.74, 0.58, 0.47)], IVORY, false, z)
			_block(Vector3(x, 1.44, z), Vector3(0.86, 0.42, 0.81), INK)
			_block(Vector3(x, 1.62, z), Vector3(0.87, 0.12, 0.83), GILT)
			_oval(Vector3(f*1.98, 2.55, z), Vector3(0.76, 0.51, 0.63), WOOD)
	# Swept tail, barrel, withers and the arched neck.
	_profile([Vector4(3.96, 2.23, 0.01, 0.02), Vector4(3.3, 2.61, 0.6, 0.44),
			Vector4(3.14, 3.57, 0.4, 0.42), Vector4(2.84, 4.24, 0.53, 0.46),
			Vector4(2.08, 4.61, 0.42, 0.4), Vector4(2.08, 4.85, 0.03, 0.03)], MANE)
	_profile([Vector4(-2.61, 4.14, 0.01, 0.01), Vector4(-2.38, 4, 0.74, 0.81),
			Vector4(-1.68, 3.98, 1.12, 1.18), Vector4(-0.2, 3.86, 1.05, 1.26),
			Vector4(1.46, 4, 1.11, 1.23), Vector4(2.21, 4.12, 0.89, 0.84), Vector4(2.66, 4.13, 0.02, 0.02)], WOOD, true)
	_profile([Vector4(-1.59, 3.68, 0.6, 0.66), Vector4(-1.83, 4.7, 0.8, 0.95),
			Vector4(-1.98, 5.49, 0.64, 0.78), Vector4(-2.31, 6.12, 0.59, 0.68),
			Vector4(-2.59, 6.62, 0.53, 0.55), Vector4(-2.63, 6.89, 0.02, 0.03)], WOOD)
	for i in 8:
		var t := i/7.0
		_oval(Vector3(-0.72-1.6*t*t, 4.94+t*1.89, 0), Vector3(0.96, 0.66, 1.24-0.45*t), MANE, -0.65)
	_oval(Vector3(-2.78, 6.15, 0), Vector3(1.74, 1.48, 1.46), WOOD, 0.5)
	_oval(Vector3(-3.48, 5.77, 0), Vector3(1.75, 1.01, 1.1), WOOD, 0.58)
	_oval(Vector3(-3.94, 5.46, 0), Vector3(1.04, 0.95, 1.12), IVORY, 0.58)
	_oval(Vector3(-3.64, 5.64, 0), Vector3(0.29, 1.11, 1.27), RED, 0.58)
	_oval(Vector3(-2.7, 6.09, 0), Vector3(0.24, 1.64, 1.57), WALNUT, 0.28)
	_oval(Vector3(-2.74, 6.1, 0), Vector3(0.078, 1.65, 1.59), GILT, 0.28)
	for s in [-1, 1]:
		_profile([Vector4(-2.64, 6.49, 0.27, 0.18), Vector4(-2.57, 7, 0.22, 0.15),
				Vector4(-2.43, 7.53, 0.01, 0.01)], CHESTNUT, false, 0.36*s)
		_oval(Vector3(-3.1, 6.33, 0.615*s), Vector3(0.38, 0.39, 0.2), GILT)
		_oval(Vector3(-3.12, 6.33, 0.675*s), Vector3(0.31, 0.32, 0.22), INK)
		_oval(Vector3(-3.19, 6.4, 0.77*s), Vector3.ONE*0.08, IVORY)
		_oval(Vector3(-4.14, 5.51, 0.49*s), Vector3(0.21, 0.14, 0.065), MANE, 0.24)
		_rod(Vector3(-3.71, 5.5, 0.56*s), Vector3(-2.53, 5.76, 0.76*s), 0.1, WALNUT)
		_rod(Vector3(-2.53, 5.76, 0.76*s), Vector3(-2.53, 5.76, 0.87*s), 0.29, GILT)
		for i in 15:
			var p := Vector3(-2.53+i*0.14, 5.76-0.76*sin(i*PI/15.0)-i*0.03, s*(0.88+0.022*i))
			_oval(p, Vector3.ONE*0.15, GILT)
		_block(Vector3(0.2, 4.19, s*1.23), Vector3(2.1, 1.33, 0.13), GILT)
		_block(Vector3(0.2, 4.19, s*1.26), Vector3(1.97, 1.19, 0.13), RED)
		_oval(Vector3(0.2, 4.16, s*1.34), Vector3(1.2, 1.2, 0.14), TEAL)
		_star(Vector3(0.2, 4.16, s*1.42), 0.52, PI if s<0 else 0.0)
		_oval(Vector3(0.16+s*0.84, 4.99, 0), Vector3(0.52, 0.87, 1.91), WALNUT, 0.41*s)
		_rod(Vector3(-0.57, 5.18, s*1.188), Vector3(-0.57, 4.94, s*0.86), 0.122, BRASS)
	_oval(Vector3(0.18, 4.85, 0), Vector3(2.22, 0.49, 2.69), WALNUT)


# Broadside view of a wooden model on a brass cradle.
func _boat() -> void:
	for s in [-1, 1]:
		_block(Vector3(0, 0.28, s*1.79), Vector3(10, 0.56, 0.8), WALNUT)
		_block(Vector3(0, 0.51, s*1.79), Vector3(10.2, 0.16, 0.84), GILT)
		_block(Vector3(s*3.6, 0.46, 0), Vector3(0.58, 0.92, 4), WOOD)
		for f in [-1, 1]:
			_rod(Vector3(s*3.6, 0.41, 1.66*f), Vector3(s*3.6, 2.1, 2.34*f), 0.52, BRASS)
		var hull := [WALNUT, CHESTNUT, WOOD, RED, GILT, TEAL, TEAL, TEAL, GILT, WALNUT, WOOD, GILT]
		var last := PackedVector3Array()
		for n in range(-10, 11):
			var t := n/10.0
			var width := 1-0.8*pow(absf(t), 4.0)
			var rail := PackedVector3Array()
			for i in 13:
				var h := i/12.0
				var x := t*(5.2+1.66*h)
				var y := 0.6+2.9*h + (0.36+t*0.2)*t*t*(1+h)
				var z: float = width*s*(0.1+2.63*sin(h*1.72))
				if i in [4, 5, 8, 9, 11, 12]:
					z += s*0.07
				rail.append(Vector3(x, y, z))
				if n>-10 and i>0:
					_panel(last[i-1], last[i], rail[i], rail[i-1], hull[i-1])
			if n>-10:
				_panel(last[12], rail[12], Vector3(rail[12].x, rail[12].y, 0), Vector3(last[12].x, last[12].y, 0), WOOD)
			if absi(n)==10:
				for i in range(1, 13):
					_panel(rail[i-1], rail[i], Vector3(rail[i].x, rail[i].y, 0), Vector3(rail[i-1].x, rail[i-1].y, 0), hull[i-1])
			last = rail
		for i in range(-4, 5):
			var x := i*1.0
			var y := 2.19+0.013*x*x
			var edge := 2.2*(1-0.8*pow(absf(x)/6, 4.0))
			var at := Vector3(x, y, (edge-0.37)*s)
			_rod(at, at+Vector3.BACK*0.69*s, 0.57, BRASS)
			_rod(at+Vector3.BACK*0.64*s, at+Vector3.BACK*0.8*s, 0.68, GILT)
			_rod(at+Vector3.BACK*0.75*s, at+Vector3.BACK*0.825*s, 0.47, INK)
			_rod(at+Vector3.BACK*0.8*s, at+Vector3.BACK*0.85*s, 0.33, SEA)
		_rod(Vector3(6.6, 4.45, 0), Vector3(3.21, 8.52, 0), 0.048, INK)
		for x in [-1.32, 3.21]:
			for offset in [-1.11, 1.11]:
				_rod(Vector3(x+offset, 3.42, s*2.02), Vector3(x, 7.99, 0), 0.046, WALNUT)
	_rod(Vector3(-7.3, 4.62, 0), Vector3(-1.32, 9.43, 0), 0.048, INK)
	_rod(Vector3(-4.76, 3.53, 0), Vector3(-7.48, 4.72, 0), 0.22, WOOD)
	_rod(Vector3(-1.32, 3.4, 0), Vector3(-1.32, 10.03, 0), 0.27, WOOD)
	_rod(Vector3(3.21, 3.4, 0), Vector3(3.21, 8.94, 0), 0.25, WOOD)
	_oval(Vector3(-1.32, 10.01, 0), Vector3.ONE*0.43, GILT)
	_oval(Vector3(3.21, 8.97, 0), Vector3.ONE*0.36, GILT)
	_sail(-1.32, 4.14, 7.12, 4.96)
	_sail(-1.32, 7.33, 8.84, 3.86)
	_sail(3.21, 4.28, 7.96, 3.41)
	var tack := Vector3(-7.14, 4.75, 0)
	var clew := Vector3(-4.15, 4.32, 0)
	var head := Vector3(-4.47, 6.89, 0)
	_triangle(tack, clew, head, IVORY)
	_rod(tack, clew, 0.05, RED)
	_rod(head, clew, 0.05, RED)
	_rod(clew, Vector3(-3.11, 3.61, 0), 0.035, WALNUT)
	_triangle(Vector3(-1.32, 9.06, 0), Vector3(-1.32, 9.95, 0), Vector3(2.42, 9.64, 0.53), RED)
	_triangle(Vector3(3.21, 8.27, 0), Vector3(3.21, 8.94, 0), Vector3(5.83, 8.74, -0.2), RED)


func _sail(x: float, y: float, top: float, width: float) -> void:
	_rod(Vector3(x-width*0.55, top, 0), Vector3(x+width*0.55, top, 0), 0.15, WALNUT)
	var prev := PackedVector3Array()
	for i in 11:
		var t := i/10.0
		var row := PackedVector3Array()
		for j in 17:
			var u := j/16.0
			var bow := sin(u*PI)
			var p := Vector3(x+(u-0.5)*width*(1.0-0.12*t), lerpf(y+0.28*bow, top, t), sin(t*PI)*0.63+0.21*(1-t)*bow)
			row.append(p)
			if i>0 and j>0:
				var color := RED if j in [1, 16] else (IVORY if j%2 else Color("efcd9d"))
				_panel(prev[j-1], prev[j], p, row[j-1], color)
			if j%4==0 and i>0:
				_rod(prev[j], p, 0.034, BRASS)
		prev = row
	for s in [-1, 1]:
		_star(Vector3(x, (y+top)/2, 0.795 if s>0 else 0.45), 0.29*(top-y), 0.0 if s>0 else PI)


func _music_box(color: Color) -> void:
	_block(Vector3(0, 2, 0), Vector3(5.9, 3.97, 3.88), WALNUT)
	for y in [0.87, 2.84]:
		_block(Vector3(0, y, 0), Vector3(5.94, 1.54, 3.93), color)
		for s in [-1, 1]:
			_block(Vector3(0, y+0.65*s, 0), Vector3(5.99, 0.071, 3.99), GILT)
			for k in [-1, 1]:
				_block(Vector3(2.78*s, y, 1.8*k), Vector3(0.44, 1.57, 0.4), BRASS)
				_block(Vector3(2.41*s, y, 1.45*k), Vector3(1.19, 0.091, 1.13), GILT)
			for side in [true, false]:
				var normal: Vector3 = (Vector3.BACK if side else Vector3.RIGHT)*s
				var pos: Vector3 = Vector3.UP*y + normal*(1.95 if side else 2.96)
				var axis := normal.cross(Vector3.UP)
				_rod(pos, pos+normal*0.057, 1.18, BRASS)
				_rod(pos+normal*0.04, pos+normal*0.087, 1.02, INK)
				_star(pos+normal*0.09, 0.49, atan2(normal.x, normal.z))
				for f in [-1, 1]:
					for i in (6 if side else 3):
						var spot: Vector3 = pos + axis*(0.84+i*0.31)*f
						_rod(spot, spot+normal*0.063, 0.12, GILT)
	for y in [1.73, 1.96, 3.74, 3.96]:
		_block(Vector3(0, y, 0), Vector3(6, 0.08, 4), GILT)
