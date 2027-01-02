extends RefCounted
## One indexed surface per vessel. All measurements are in ship metres.
## Fine rails, wires and electronics are omitted from distant silhouettes.
const WHITE := Color("fbf6e8")
const YELLOW := Color("f5bf51")
const RED := Color("cf3420")
const BOOT := Color("14202b")
const STEEL := Color("405669")
const GLASS := Color("102438")
const TEAK := Color("9b714d")
const BLUE := Color("144ba2")
const GREEN := Color("147153")
const LETTERS := {
	"U": [[0, 7, 0, 1, 1, 0, 4, 0, 5, 1, 5, 7]],
	"K": [[0, 0, 0, 7], [0, 3, 5, 7], [1.5, 4.2, 5, 0]],
	"-": [[0.35, 3, 4.65, 3]],
	"4": [[4, 0, 4, 7, 0, 2, 5.2, 2]],
	"5": [[5, 7, 0, 7, 0, 4, 4, 4, 5, 3, 5, 1, 4, 0, 1, 0, 0, 1]],
	"6": [[5, 6, 4, 7, 1, 7, 0, 6, 0, 1, 1, 0, 4, 0, 5, 1, 5, 3, 4, 4, 0, 4]]}
var _mesh := SurfaceTool.new()
var _stations: Array
var _close: bool
var _paint: Color


func build(stations: Array, bridge: Array, gantry: Vector3, crown: Vector3,
		green: bool, close_up: bool) -> ArrayMesh:
	_close = close_up
	_paint = GREEN if green else BLUE
	_stations = stations
	_mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var finish := StandardMaterial3D.new()
	finish.vertex_color_use_as_albedo = true
	finish.vertex_color_is_srgb = true
	finish.cull_mode = BaseMaterial3D.CULL_DISABLED
	finish.roughness = 0.58
	_mesh.set_material(finish)
	_hull()
	_bridge(bridge)
	_derricks(gantry, crown)
	if _close:
		for side: int in [-1, 1]:
			_registration(side, "UK-45" if green else "UK-46")
		_deck()
	_mesh.index()
	return _mesh.commit()


func _plate(a: Vector3, b: Vector3, c: Vector3, d: Vector3, paint: Color) -> void:
	_mesh.set_color(paint)
	_mesh.set_normal((d-a).cross(b-a).normalized())
	_mesh.add_vertex(a)
	_mesh.add_vertex(b)
	_mesh.add_vertex(c)
	if c != d:
		_mesh.add_vertex(a)
		_mesh.add_vertex(c)
		_mesh.add_vertex(d)


func _band(a: Array, b: Array, paint: Color) -> void:
	for i in a.size():
		_plate(a[i-1], a[i], b[i], b[i-1], paint)


func _box(at: Vector3, size: Vector3, paint: Color) -> void:
	var base := []
	var top := []
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		base.append(at + size * Vector3(corner.x, -1, corner.y) * 0.5)
		top.append(base[-1] + Vector3.UP * size.y)
	_band(base, top, paint)
	_plate(base[0], base[1], base[2], base[3], paint)
	_plate(top[3], top[2], top[1], top[0], paint)


func _spar(a: Vector3, b: Vector3, r: float, paint: Color, tip := 0.0) -> void:
	var axis := a.direction_to(b)
	var radial := axis.cross(Vector3.UP if absf(axis.y) < 0.96 else Vector3.RIGHT).normalized()
	var count := 4 if r < 0.1 else 8
	var end := tip if tip > 0 else r
	for i in count:
		var u := radial.rotated(axis, TAU * i / count)
		var v := radial.rotated(axis, TAU * (i+1) / count)
		_plate(a + u*r, a + v*r, b + v*end, b + u*end, paint)
		if r >= 0.1:
			_plate(b, b + u*end, b + v*end, b + v*end, paint)
			_plate(a, a + v*r, a + u*r, a + u*r, paint)


func _rail(a: Vector3, b: Vector3, height: float) -> void:
	var posts := ceili(a.distance_to(b) / 1.65)
	for i in posts:
		var root := a.lerp(b, float(i)/posts)
		_spar(root, root + Vector3.UP * height, 0.041, WHITE)
	for y in [height*0.49, height]:
		_spar(a + Vector3.UP*y, b + Vector3.UP*y, 0.046, WHITE)


func _hull() -> void:
	var mirror := Vector3(1, 1, -1)
	for i in _stations.size()-1:
		var a: Array = _stations[i]
		var b: Array = _stations[i+1]
		_plate(a[0], b[0], b[0]*mirror, a[0]*mirror, BOOT)
		_plate(a[3], b[3], b[3]*mirror, a[3]*mirror, TEAK)
		for side: int in [-1, 1]:
			var flip := Vector3(1, 1, side)
			var left: Vector3 = a[3] * flip
			var right: Vector3 = b[3] * flip
			for j in 3:
				var tint := _paint if j == 2 else Color("632b29")
				_plate(a[j]*flip, a[j+1]*flip, b[j+1]*flip, b[j]*flip, tint)
			_spar(left, right, 0.117, WHITE)
			var shift := Vector3.BACK * side * 0.035
			var low_a: Vector3 = a[2] * flip
			var low_b: Vector3 = b[2] * flip
			_spar(low_a.lerp(left, 0.27)+shift, low_b.lerp(right, 0.27)+shift,
					0.083, WHITE if _paint == GREEN else _paint.lightened(0.13))
			if _close:
				_spar(low_a, low_b, 0.104, BOOT)
				_rail(left, right, 0.94 if left.x > 8 else 0.74)
				if left.x >= 14:
					for k in 3:
						var h := 0.94 - k*0.078
						var u := 0.048 * (i-9) / 5.0
						var v := 0.048 * (i-8) / 5.0
						_plate(low_a.lerp(left, h)+shift, low_b.lerp(right, h)+shift,
								low_b.lerp(right, h-v)+shift, low_a.lerp(left, h-u)+shift, WHITE)
	for row: Array in [_stations[0], _stations[-1]]:
		for j in 3:
			_plate(row[j], row[j+1], row[j+1]*mirror, row[j]*mirror,
					_paint if j == 2 else Color("632b29"))
		if _close:
			_rail(row[3], row[3]*mirror, 0.9)


# Lay individual strokes onto the flared plating, with the text direction
# reversed on the port side. No flat label floating off the hull at the bow.
func _skin(x: float, y: float, side: int) -> Vector3:
	for i in range(1, _stations.size()):
		var a: Array = _stations[i-1]
		var b: Array = _stations[i]
		if x <= b[3].x:
			var t := inverse_lerp(a[3].x, b[3].x, x)
			var p: Vector3 = a[2].lerp(a[3], y).lerp(b[2].lerp(b[3], y), t)
			return Vector3(p.x, p.y, (p.z + 0.047)*side)
	return Vector3.ZERO


func _registration(side: int, code: String) -> void:
	for i in code.length():
		for stroke: Array in LETTERS[code[i]]:
			for j in range(2, stroke.size(), 2):
				var a := Vector2(stroke[j-2], stroke[j-1])
				var b := Vector2(stroke[j], stroke[j+1])
				var edge := a.direction_to(b)*0.55
				var w := edge.orthogonal()
				var corners := []
				for v: Vector2 in [a-edge-w, a-edge+w, b+edge+w, b+edge-w]:
					var x := 11.74 + (i*7.2 + v.x - 16.9)*0.188*side
					corners.append(_skin(x, 0.386 + v.y*0.052, side))
				_plate(corners[0], corners[1], corners[2], corners[3], WHITE)


# Aft wheelhouse. Chamfered corners and outward leaning glazing follow the
# bridge wings, with a continuous rubber seal and separate mullions.
func _rim(row: Vector4) -> Array:
	var rim := []
	for s: int in [-1, 1]:
		var x := row.z if s > 0 else row.x
		rim.append(Vector3(x - s*0.85, row.y, row.w*s))
		rim.append(Vector3(x, row.y, (row.w-0.98)*s))
		rim.append(Vector3(x, row.y, -(row.w-0.98)*s))
		rim.append(Vector3(x - s*0.85, row.y, -row.w*s))
	return rim


func _bridge(rows: Array) -> void:
	for i in rows.size()-1:
		_band(_rim(rows[i]), _rim(rows[i+1]), WHITE)
	var sills := _rim(rows[2])
	var lintels := _rim(rows[3])
	for i in 8:
		var count: int = [7, 1, 4, 1][i%4]
		var span: Vector3 = sills[i] - sills[i-1]
		var offset := span.cross(Vector3.UP).normalized() * 0.028
		for j in count:
			var pane := []
			for end: Vector2 in [Vector2(0, 0), Vector2(0, 1), Vector2(1, 1), Vector2(1, 0)]:
				var t := (j + lerpf(0.071, 0.929, end.x)) / count
				var bottom: Vector3 = sills[i-1].lerp(sills[i], t)
				var top: Vector3 = lintels[i-1].lerp(lintels[i], t)
				pane.append(bottom.lerp(top, lerpf(0.09, 0.93, end.y)) + offset)
			_plate(pane[0], pane[1], pane[2], pane[3], GLASS)
			if _close:
				_plate(pane[0]+offset, pane[0].lerp(pane[1], 0.64)+offset,
						pane[3].lerp(pane[2], 0.4)+offset, pane[3]+offset, Color("21465a"))
	var roof := _rim(Vector4(-15.9, 7.65, -3.4, 4.21))
	var top := _rim(Vector4(-15.75, 8.07, -3.55, 4.1))
	_band(roof, top, WHITE)
	for i in 8:
		_plate(top[i-1], top[i], Vector3(-9, 8.07, 0), Vector3(-9, 8.07, 0), WHITE)
		_plate(roof[i-1], roof[i], Vector3(-9, 7.65, 0), Vector3(-9, 7.65, 0), STEEL)
		if _close:
			_rail(top[i-1], top[i], 0.86)
	# Sloping red radar support, aerials and two sweeps
	_spar(Vector3(-10, 8, 0), Vector3(-11.48, 12.85, 0), 0.69, RED, 0.28)
	_spar(Vector3(-11.48, 12.6, 0), Vector3(-11.48, 15.75, 0), 0.092, WHITE)
	_box(Vector3(-11.43, 12.64, 0), Vector3(1.82, 0.16, 4.31), RED)
	_box(Vector3(-11.4, 13.43, 0), Vector3(0.35, 0.24, 4.02), WHITE)
	_spar(Vector3(-8.14, 8, 0), Vector3(-8.14, 10.05, 0), 0.11, STEEL)
	_box(Vector3(-8.14, 10.05, 0), Vector3(0.42, 0.28, 3.8), WHITE)
	if _close:
		# Folded Dutch ensign below the aft antenna.
		for i in 3:
			var start := Vector3(-11.48, 15.55-0.31*i, 0)
			var kink := start + Vector3(-0.88, -0.07, 0.28)
			var end := start + Vector3(-1.85, 0.07, 0.17)
			var down := Vector3.DOWN*0.31
			var dye: Color = [RED, WHITE, BLUE][i]
			_plate(start, kink, kink+down, start+down, dye)
			_plate(kink, end, end+down, kink+down, dye)
		# Forward door below the swept-out windows.
		_box(Vector3(-5.05, 3.94, 0), Vector3(0.23, 2.52, 1.35), STEEL)
		_box(Vector3(-4.91, 3.89, 0), Vector3(0.09, 2.36, 1.18), WHITE)
		_box(Vector3(-4.84, 4.45, 0), Vector3(0.08, 0.62, 0.86), GLASS)
		_box(Vector3(-4.82, 3.7, 0.26), Vector3(0.12, 0.11, 0.41), BOOT)
		for s in [-1, 1]:
			_spar(Vector3(-5.14, 4.36, s*1.65), Vector3(-5.04, 4.36, s*1.65), 0.38, STEEL)
			_spar(Vector3(-5.04, 4.36, s*1.65), Vector3(-5, 4.36, s*1.65), 0.31, GLASS)
			_box(Vector3(-6.35, 5.45, 3.42*s), Vector3(1.48, 0.24, 0.94), WHITE)
			_box(Vector3(-6.35, 5.51, 3.86*s), Vector3(1.1, 0.31, 0.2), RED if s < 0 else GREEN)
	for side in [-1, 1]:
		_spar(Vector3(-14.18, 7.96, 2.38*side), Vector3(-14.18, 9.43, 2.38*side), 0.62, BOOT)
		_spar(Vector3(-11.5, 12.7, 1.52*side), Vector3(-11.5, 13.46, 1.52*side), 0.39, WHITE)
		if _close:
			_spar(Vector3(-12.4, 8.0, 2.57*side), Vector3(-13.02, 13.61, 2.57*side), 0.047, STEEL)
			_box(Vector3(-4.33, 8.24, 2.87*side), Vector3(0.45, 0.31, 0.41), RED if side < 0 else GREEN)
			for j in 5:
				_spar(Vector3(-13+1.6*j, 4.28, 2.96*side), Vector3(-13+1.6*j, 4.28, 3.06*side), 0.29, GLASS)


func _derricks(gantry: Vector3, crown: Vector3) -> void:
	_box(Vector3(crown.x, crown.y, 0), Vector3(1.6, 0.58, 5.08), YELLOW)
	_spar(Vector3(crown.x, crown.y, 0), Vector3(4.44, 19.09, 0), 0.17, WHITE, 0.077)
	_box(Vector3(4.83, 16.76, 0), Vector3(0.24, 0.14, 4.23), WHITE)
	for side in [-1, 1]:
		var flip := Vector3(1, 1, side)
		var head := crown*flip
		var pivot := gantry*flip + Vector3(0, 1.28, 0.88*side)
		var tip := Vector3(10.32, 18.95, 7.23*side)
		_spar(gantry*flip, head, 0.4, YELLOW, 0.27)
		_spar(pivot, tip, 0.28, YELLOW, 0.154)
		_spar(pivot.lerp(tip, 0.948), tip, 0.21, RED)
		_spar(head, tip, 0.041, BOOT)
		_spar(head, Vector3(-5.19, 3.4, 3.96*side), 0.044, BOOT)
		_spar(tip, Vector3(17.92, 5.02, 2.0*side), 0.034, BOOT)
		_spar(tip, Vector3(-5.4, 3.5, 4.1*side), 0.035, BOOT)
		_spar(head, Vector3(12.37, 3.92, 3.33*side), 0.04, STEEL)
		if not _close:
			continue
		_spar(pivot, pivot-Vector3.UP*1.35, 0.56, RED)
		_spar(pivot, pivot.lerp(head, 0.78), 0.057, STEEL)
		_spar(pivot+Vector3.RIGHT*0.62, head+Vector3.RIGHT*0.62, 0.05, YELLOW)
		_spar(head, tip-Vector3.UP*0.26, 0.033, STEEL)
		for j in 28:
			var at := (gantry*flip).lerp(head, (j+1)/29.0)
			_spar(at, at+Vector3.RIGHT*0.66, 0.04, YELLOW)
		_box(head + Vector3(0, -0.75, 0.78*side), Vector3(0.49, 0.96, 0.44), BLUE)
		_rail(head + Vector3(-0.74, 0.26, 0.91*side), head + Vector3(0.74, 0.26, 0.91*side), 1.0)
		var toe := Vector3(crown.x + 0.74*side, crown.y+0.26, 2.26*side)
		_rail(toe, toe*Vector3(1, 1, -1), 1.0)


func _deck() -> void:
	_box(Vector3(0.65, 2.69, 0), Vector3(4.88, 0.58, 3.28), STEEL)
	for j in 5:
		_box(Vector3(-1.25+j*0.95, 3.01, 0), Vector3(0.88, 0.16, 3.1), Color("9bafb4"))
	for side in [-1, 1]:
		# Raised aft bulwark with a row of freeing ports and a cap rail.
		var sheer := Vector3(-13.54, 3.19, side*4.31)
		_box(sheer, Vector3(8.6, 0.96, 0.23), _paint)
		_box(sheer+Vector3.UP*0.51, Vector3(8.83, 0.17, 0.37), WHITE)
		for j in 5:
			var port := sheer + Vector3(1.66*(j-2), -0.12, 0.1*side)
			_spar(port, port+Vector3.BACK*0.052*side, 0.21, BOOT)
		# Net drums, a bollard, lifebuoy and three fenders.
		for x in [-17.62, 4.43]:
			var at := Vector3(x, 3.61, 2.04*side)
			_spar(at-Vector3.BACK*0.8, at+Vector3.BACK*0.8, 0.69, STEEL)
			for z in [-0.8, 0.8]:
				_spar(at+Vector3.BACK*z, at+Vector3.BACK*(z*1.25), 0.91, BLUE)
				_box(at+Vector3(0, -0.55, z*1.29), Vector3(0.36, 1.15, 0.24), YELLOW)
		_spar(Vector3(15, 4, 1.36*side), Vector3(15, 4.99, 1.36*side), 0.26, BOOT)
		var ring := Vector3(-6.42, 4.2, 3.25*side)
		for j in 16:
			var axis := Vector3.UP*0.55
			_spar(ring+axis.rotated(Vector3.BACK, j*PI/8),
					ring+axis.rotated(Vector3.BACK, (j+1)*PI/8), 0.129, WHITE if j%4 == 0 else RED)
		for x in [-15, -3, 4]:
			var fender := Vector3(x, 1.86, 4.72*side)
			_spar(fender, Vector3(x-0.16, 3.3, 4.42*side), 0.045, BOOT)
			_spar(fender-Vector3.UP*0.98, fender+Vector3.UP*0.48, 0.32, BOOT)
			_spar(fender+Vector3.UP*0.24, fender+Vector3.UP*0.38, 0.33, WHITE)
