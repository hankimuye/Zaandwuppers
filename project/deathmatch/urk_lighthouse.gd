extends Node3D
## Vuurtoren van Urk. The village side faces +Z. This skyline piece has no collision.
## Dimensions from RCE 35880 (13.90 m masonry) and the NVV (18.5 m overall).
const WHITE := Color("eee9df")
const STONE := Color("c5beaa")
const IRON := Color("212932")
const COPPER := Color("554442")
const RED := Color("c32526")
const BRICK := Color("935337")
const TILE := Color("cf5126")
const GLASS := Color("30516a")
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK

var _surface := SurfaceTool.new()


func _ready() -> void:
	# Bake the two annexes, tower and ironwork into a single static draw.
	_surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	_tower()
	_lantern()
	_buildings()
	var paint := StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo = true
	paint.vertex_color_is_srgb = true
	paint.roughness = 0.79
	_surface.set_material(paint)
	var model := MeshInstance3D.new()
	model.mesh = _surface.commit()
	_surface.clear()
	add_child(model)


func _tower() -> void:
	_profile([Vector2(2.51, -0.3), Vector2(1.86, 13.45), Vector2(1.92, 13.56),
			Vector2(1.92, 13.82)], WHITE)
	_profile([Vector2(2.56, -0.3), Vector2(2.56, 0.26), Vector2(2.47, 0.32)], STONE)
	_profile([Vector2(1.92, 13.81), Vector2(2, 13.84), Vector2(2, 13.9), Vector2(0, 13.9)], IRON)
	# The arched stair windows climb around the tower. Wall anchors follow the taper.
	for i in 8:
		var yaw := i * TAU / 8
		var face := Basis(Y, yaw) * Basis(X, -0.047)
		var out := face.z
		for h: float in [3.15, 6.35, 9.85]:
			var p := Y * h + out * (2.51 - 0.047*h)
			_box(p, Vector3(0.041, 0.73, 0.044), IRON, face)
			_box(p + out*0.022, Vector3(0.116, 0.10, 0.04), COPPER, face)
		var y := 12.02 if i % 2 == 0 else 8.31
		_window(Y * y + out * (2.49 - 0.047*y), face)


func _window(at: Vector3, face: Basis) -> void:
	var top := at + face.y * 0.26
	_box(at - face.y * 0.22, Vector3(0.95, 1, 0.076), IRON, face)
	_box(at - face.y * 0.22 + face.z*0.05, Vector3(0.71, 0.94, 0.03), GLASS, face)
	_box(at - face.y * 0.74, Vector3(1.06, 0.095, 0.31), COPPER, face)
	for i in 10:
		var a := PI*i/10
		var x := face * Vector3(-cos(a), sin(a), 0)
		var y := face * Vector3(-cos(a+PI/10), sin(a+PI/10), 0)
		_quad(top, top+x*0.48, top+y*0.48, top+y*0.48, IRON)
		var inset := top + face.z*0.04
		_quad(inset, inset+x*0.36, inset+y*0.36, inset+y*0.36, GLASS)
		_rod(inset+x*0.37, inset+y*0.37, 0.055, WHITE)
	for s: int in [-1, 0, 1]:
		var start := top + face.z*0.08
		var p := start + face.x*s*0.36
		_rod(p, p-face.y*0.95, 0.049, WHITE)
		_rod(start, start + face.y * 0.28 + face.x*s*0.24, 0.042, WHITE)
	for h: float in [0.26, -0.19, -0.66]:
		_box(at + face.y*h + face.z*0.08, Vector3(0.76, 0.047, 0.05), WHITE, face)


func _lantern() -> void:
	# Black gallery around the red cast iron drum.
	for h: float in [14.06, 14.51, 15.07]:
		_profile([Vector2(1.98, h), Vector2(1.98, h+0.052)], IRON)
	for i in 72:
		var p := Basis(Y, i*TAU/72).z*1.954
		_rod(p+Y*13.9, p+Y*15.11, 0.062 if i%6 == 0 else 0.023, IRON)
	_profile([Vector2(1.06, 13.9), Vector2(1.06, 15.96), Vector2(0, 15.96)], RED)
	_profile([Vector2(1.095, 15.92), Vector2(1.095, 16.02)], IRON)
	# Open panes leave the Fresnel lens visible against the sky, even from the street.
	for i in 12:
		var post := Basis(Y, (i+0.5)*TAU/12).z * 1.02
		_rod(post+Y*15.93, post+Y*17.09, 0.054, IRON)
		var last := post*1.07 + Y*17.16
		for j in range(1, 8):
			var angle := j*PI/14
			var p := post*1.07*cos(angle) + Y*(17.16+0.91*sin(angle))
			_rod(last, p, 0.038, IRON)
			last = p
	_profile([Vector2(1.14, 17.07), Vector2(1.14, 17.16)], IRON)
	_profile([Vector2(0, 17.07), Vector2(1.14, 17.07)], Color("a5bbc2"))
	_profile([Vector2(1.09, 17.15), Vector2(1, 17.52), Vector2(0.77, 17.8),
			Vector2(0.46, 18), Vector2(0.11, 18.06)], COPPER)
	_profile([Vector2(0.17, 18.04), Vector2(0.11, 18.2), Vector2(0.24, 18.21),
			Vector2(0.18, 18.4), Vector2(0, 18.5)], IRON, 12)
	_rod(Y*15.95, Y*17.12, 0.12, IRON)
	_profile([Vector2(0.14, 16), Vector2(0.35, 16.39), Vector2(0.35, 16.78),
			Vector2(0.14, 16.97)], Color("ffd069"), 12)
	for i in 4:
		var y := 16.42 + i*0.105
		_profile([Vector2(0.36, y), Vector2(0.36, y+0.055)], Color("fff7cf"), 12)
	_flag()


func _flag() -> void:
	var mast := Vector3(1.86, 19.42, 0.34)
	_rod(mast-Y*5.53, mast, 0.066, WHITE)
	var start := mast - Y*0.11
	var stripe := Y*0.53
	for i in 14:
		var next := start + X*0.195 + Z*sin(i*0.65)*0.109 + Y*(cos(i*0.6)-0.25)*0.045
		var a := start
		var b := next
		for band in [RED, WHITE, Color("19478d")]:
			_quad(a-stripe, b-stripe, b, a, band)
			_quad(a, b, b-stripe, a-stripe, band)
			a -= stripe
			b -= stripe
		start = next


func _buildings() -> void:
	# Keeper's house with two stacks, white link, then the lower engine room opposite.
	_gable(-7.12, 5.65, 6.3, 5.02, 2.03, BRICK)
	_gable(-3.08, 4.12, 2.9, 3.04, 1.23, WHITE, PI/2)
	_gable(4.95, 4.51, 6.35, 2.89, 1.64, Color("a96e48"), PI/2)
	# The keeper's side door looks over the dike.
	_box(Vector3(-9.96, 1.18, 1.69), Vector3(0.17, 2.4, 1.74), WHITE)
	_box(Vector3(-10.06, 1.11, 1.69), Vector3(0.08, 2.25, 1.51), COPPER)
	_box(Vector3(-10.12, 1.75, 1.69), Vector3(0.04, 0.63, 1.23), GLASS)
	_frame(Vector3(-9.96, 1.52, -1.39), -PI/2, 1.85, 1.43)
	_frame(Vector3(-9.96, 3.78, -1.39), -PI/2, 1.59, 1.26)
	_frame(Vector3(8.15, 1.53, 0.31), PI/2, 0.71, 0.89)
	_frame(Vector3(8.15, 3.21, 0), PI/2, 0.66, 0.78)
	for side: int in [-1, 1]:
		var yaw := 0.0 if side == 1 else PI
		_rod(Vector3(-9.99, 0.05, 2.88*side), Vector3(-9.99, 4.93, 2.88*side), 0.12, COPPER)
		_rod(Vector3(7.84, 0.05, 2.29*side), Vector3(7.84, 2.75, 2.29*side), 0.11, COPPER)
		var stack := Vector3(-7.12, 7.29, side*2.7)
		_box(stack, Vector3(0.64, 1.34, 0.69), BRICK)
		_box(stack+Y*0.6, Vector3(0.84, 0.16, 0.89), IRON)
		for x in [-8.28, -5.96]:
			_frame(Vector3(x, 3.85, side*3.17), yaw, 1.37, 1.12)
		_frame(Vector3(-8.14, 1.47, side*3.17), yaw, 1.87, 1.36)
		_frame(Vector3(-5.65, 1.58, side*3.17), yaw, 0.65, 0.79)
		_frame(Vector3(-3.37, 1.95, side*2.08), yaw, 0.63, 0.84)
		_frame(Vector3(6.34, 1.57, side*2.27), yaw, 0.99, 1.14)
		_box(Vector3(4.17, 1.11, side*2.27), Vector3(1.15, 2.25, 0.1), WHITE)
		_box(Vector3(4.17, 1.06, side*2.34), Vector3(0.99, 2.12, 0.07), Color("174c42"))
		_box(Vector3(4.52, 1.06, side*2.41), Vector3(0.15, 0.06, 0.1), STONE)


func _frame(at: Vector3, yaw: float, width: float, height: float) -> void:
	var face := Basis(Y, yaw)
	_box(at, Vector3(width, height, 0.12), WHITE, face)
	_box(at+face.z*0.066, Vector3(width-0.15, height-0.16, 0.04), GLASS, face)
	_box(at-Y*height/2, Vector3(width+0.14, 0.087, 0.28), IRON, face)
	if width > 1:
		_box(at+face.z*0.09, Vector3(0.069, height, 0.04), WHITE, face)
		_box(at+face.z*0.09+Y*height*0.27, Vector3(width, 0.053, 0.039), WHITE, face)
		# Shallow brick lintel with a soldier course.
		var lintel := at + Y*(height/2+0.14)
		_box(lintel, Vector3(width+0.12, 0.23, 0.106), BRICK.lightened(0.12), face)
		for j in 8:
			_box(lintel+face.x*(j-3.5)*width/8, Vector3(width/11, 0.23, 0.126), BRICK, face)


func _gable(x: float, w: float, d: float, h: float, rise: float, tint: Color, yaw := 0.0) -> void:
	var axes := Basis(Y, yaw)
	var p := X*x
	_box(p+Y*h/2, Vector3(w, h, d), tint, axes)
	_box(p, Vector3(w+0.04, 0.61, d+0.04), IRON, axes)
	var ridge := p+Y*(h+rise)
	_rod(ridge-axes.z*(d/2+0.19), ridge+axes.z*(d/2+0.19), 0.19, TILE)
	for side: int in [-1, 1]:
		var end := axes.z * side * d/2
		var edge := axes.x * side * w/2
		var corner := p + edge + Y*h
		var apex := ridge + end
		_quad(apex, corner+end, corner-2*edge+end, corner-2*edge+end, tint)
		var slope := (corner-ridge).normalized()
		var angle := -side*atan2(rise, w/2)
		_box((ridge+corner)*0.5 + slope*0.11, Vector3(ridge.distance_to(corner)+0.25, 0.15,
				d+0.34), TILE, axes*Basis(Z, angle))
		var trim := apex + axes.z*side*0.168 - Y*0.056
		for gable_side: int in [-1, 1]:
			var rake := edge*gable_side - Y*rise
			_rod(trim, trim+rake+rake.normalized()*0.25, 0.17, WHITE)
		_rod(corner+end+slope*0.22, corner-end+slope*0.22, 0.17, IRON)
		var count := ceili(d/0.23)
		for i in count:
			var start := ridge + axes.z*(d*i/count - d/2) + Y*0.09
			_rod(start, start + corner-ridge + slope*0.25, 0.082, Color("ed7638"))


# Clockwise faces for Godot. A zero top radius closes a ring.
func _profile(points: Array[Vector2], color: Color, steps := 36) -> void:
	for i in steps:
		var a := Basis(Y, TAU*i/steps).z
		var b := Basis(Y, TAU*(i+1)/steps).z
		for j in range(1, points.size()):
			var lo := points[j-1]
			var hi := points[j]
			_quad(a*lo.x+Y*lo.y, a*hi.x+Y*hi.y, b*hi.x+Y*hi.y, b*lo.x+Y*lo.y, color)


func _rod(a: Vector3, b: Vector3, width: float, color: Color) -> void:
	var axis := (b-a).normalized()
	var along := axis.cross(Y if absf(axis.y) < 0.99 else Z).normalized()
	_box((a+b)*0.5, Vector3(width, width, a.distance_to(b)), color, Basis(along, axis.cross(along), axis))


func _box(p: Vector3, size: Vector3, color: Color, axes := Basis.IDENTITY) -> void:
	var half := axes.scaled_local(size*0.5)
	for i in 3:
		var x := half[(i+1)%3]
		var y := half[(i+2)%3]
		var front := p + half[i]
		var back := p - half[i]
		_quad(front-x-y, front-x+y, front+x+y, front+x-y, color)
		_quad(back+x-y, back+x+y, back-x+y, back-x-y, color)


func _quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, color: Color) -> void:
	_surface.set_color(color)
	_surface.set_normal((d-b).cross(c-a).normalized())
	if b != c:
		_surface.add_vertex(a)
		_surface.add_vertex(b)
		_surface.add_vertex(c)
	if a != d and c != d:
		_surface.add_vertex(a)
		_surface.add_vertex(c)
		_surface.add_vertex(d)
