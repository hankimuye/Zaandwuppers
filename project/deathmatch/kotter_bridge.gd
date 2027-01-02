extends RefCounted
## Working bridge on a kotter facing +X. The two outboard flights leave
## independent lanes through the crew quarters and across the bridge wings.
const WHITE := Color("f5f2e7")
const SALT := Color("b4cccf")
const STEEL := Color("506e7c")
const TAR := Color("182838")
const SEA := Color("135070")
const SIGNAL := Color("cf3925")
const GREEN := Color("0d997d")
const BRASS := Color("e4a241")
const WOOD := Color("895537")
const LAMP := Color("ffe6a3")
var _ship


func build(level) -> void:
	_ship = level
	_box(Vector3(-20.5, 3.8, 0), Vector3(13, 0.4, 16.4), WHITE)
	_ship._slat(Vector3(-20.5, 3.98, 0), Vector3(13.02, 0.05, 16.42), STEEL)
	_ship._slat(Vector3(-20.5, 3.7, 0), Vector3(13.04, 0.1, 16.44), SEA)
	_cabin()
	_pilothouse()
	for s: int in [-1, 1]:
		_flight(s)
		_rail(Vector3(-27,4,8.1*s), Vector3(-14,4,8.1*s))
	_rail(Vector3(-26.94,4,-8.1), Vector3(-26.94,4,8.1))
	_instruments()
	_mast()


func _box(p: Vector3, size: Vector3, colour: Color) -> void:
	_ship._block(p, size, colour, true)


# Cylinders and the rest of the small fittings share the arena's two batches.
func _rod(a: Vector3, b: Vector3, diameter: float, colour: Color) -> void:
	var basis := Basis(Quaternion(Vector3.UP, a.direction_to(b)))
	var size := Vector3(diameter, a.distance_to(b), diameter)
	_ship._bands.append([Transform3D(basis.scaled_local(size), (a+b)/2), colour])


func _rail(a: Vector3, b: Vector3) -> void:
	var count := ceili(a.distance_to(b)/2.0)
	for i in count+1:
		var post := a.lerp(b, float(i)/count)
		_rod(post, post+Vector3.UP*0.98, 0.078, WHITE)
	for height in [0.46, 0.97]:
		var up: Vector3 = Vector3.UP*height
		_rod(a+up, b+up, 0.081, WHITE)


func _flight(side: int) -> void:
	var foot := Vector3(-6, 0, 6.5*side)
	var rise := Vector3(-8, 4, 0)
	var wedge := ConvexPolygonShape3D.new()
	var points := PackedVector3Array()
	for s: int in [-1, 1]:
		var edge := Vector3.BACK*1.4*s
		points.append(edge)
		points.append(edge + Vector3.LEFT*8)
		points.append(edge + rise)
		_rail(foot + edge, foot + edge + rise)
	wedge.points = points
	_ship._collision(foot, wedge)
	_ship._stairway(foot, rise)
	for i in 20:
		var step := foot + Vector3.LEFT*(0.2+0.4*i)
		var h := 0.2*(i+1)
		_ship._slat(step + Vector3.UP*h/2, Vector3(0.4,h,2.8), SEA)
		_ship._slat(step + Vector3.UP*(h-0.045), Vector3(0.43,0.1,2.86), SALT)
		_ship._slat(step + Vector3.UP*h + Vector3.RIGHT*0.17, Vector3(0.09,0.02,2.82), BRASS)


func _light(p: Vector3) -> void:
	if DisplayServer.get_name() == "headless":
		return
	_ship._slat(p, Vector3(1.48,0.13,0.54), STEEL)
	_ship._slat(p + Vector3.DOWN*0.1, Vector3(1.35,0.11,0.41), LAMP)
	var lamp := OmniLight3D.new()
	lamp.light_color = LAMP
	lamp.position = p + Vector3.DOWN*0.34
	lamp.light_energy = 1.95
	lamp.omni_range = 6.1
	_ship.add_child(lamp)


func _hatch(p: Vector3, normal: Vector3, colour: Color) -> void:
	var side := normal.cross(Vector3.UP)
	var door := normal.abs()*0.32 + side.abs()*3.2
	_box(p + Vector3.UP*3.1, door + Vector3.UP, WHITE)
	_ship._slat(p + Vector3.UP*2.67, door + normal.abs()*0.15 + Vector3.UP*0.26, colour)
	for s: int in [-1,1]:
		var edge := p + side*1.54*s
		_ship._slat(edge + Vector3.UP*1.34, Vector3(0.42,2.68,0.42), colour)
		_ship._slat(edge + Vector3.UP*0.15, Vector3(0.45,0.3,0.45), TAR)
		_ship._slat(edge + Vector3.UP*2.3, Vector3(0.46,0.14,0.46), LAMP)


func _cabin() -> void:
	for s: int in [-1,1]:
		var x := -20.0 + s*6
		_hatch(Vector3(x,0,0), Vector3.RIGHT*s, SEA)
		_hatch(Vector3(-20,0,5*s), Vector3.BACK*s, SIGNAL if s < 0 else GREEN)
		for t: int in [-1,1]:
			var end := Vector3(x,1.8,3.3*t)
			var wall := Vector3(-20+3.75*t,1.8,5*s)
			_box(end, Vector3(0.32,3.6,3.6), WHITE)
			_box(wall, Vector3(4.5,3.6,0.32), WHITE)
			for offset in [-1.22,1.22]:
				_ship._slat(end + Vector3.UP*offset, Vector3(0.36,0.18,3.61), SEA)
				_ship._slat(wall + Vector3.UP*offset, Vector3(4.51,0.18,0.36), SEA)
			for k: float in [-0.88,0.88]:
				var p := wall + Vector3.RIGHT*k
				_rod(p-Vector3.BACK*0.21, p+Vector3.BACK*0.21, 0.79, STEEL)
				_rod(p-Vector3.BACK*0.24, p+Vector3.BACK*0.24, 0.63, TAR)
				_rod(p-Vector3.BACK*0.25, p+Vector3.BACK*0.25, 0.5, SEA)
		_light(Vector3(-20+3*s,3.5,0))
	# Two stacked bunks with a locker at the foot. Leave the cross aisle clear.
	_box(Vector3(-23.56,1.32,-3.99), Vector3(3.55,2.64,1.51), WOOD)
	for h in [0.6,1.72]:
		var bunk := Vector3(-23.56,h,-3.22)
		_ship._slat(bunk + Vector3.UP*0.32, Vector3(3.22,0.94,0.08), TAR)
		_ship._slat(bunk, Vector3(3.24,0.25,0.17), SALT)
		_ship._slat(bunk + Vector3(-1.07,0.21,0), Vector3(0.81,0.2,0.18), WHITE)
		_ship._slat(bunk + Vector3(0.64,0.09,0.05), Vector3(1.65,0.32,0.18), SIGNAL)
	_box(Vector3(-16.52,0.59,-4.18), Vector3(3.78,1.18,1.25), SEA)
	_ship._slat(Vector3(-16.52,1.19,-4.18), Vector3(3.93,0.09,1.35), WOOD)
	for i in 4:
		var p := Vector3(-17.87+i*0.9,0.59,-3.54)
		_ship._slat(p, Vector3(0.82,0.91,0.07), SALT)
		_ship._slat(p + Vector3.UP*0.24, Vector3(0.3,0.07,0.13), STEEL)
		_ship._ring(p + Vector3(0,0.66,-0.5), 0.51, 0.055, WHITE)


# Open lower panes give the helmsman a clear shot. The upper tinted bands
# and projecting brow echo the reverse rake of the trawler's wheelhouse.
func _windows(mid: Vector3, out: Vector3, span: float, n: int) -> void:
	var side := out.cross(Vector3.UP)
	var wall := side.abs()*span + out.abs()*0.31
	_box(mid+Vector3.UP*0.58, wall+Vector3.UP*1.16, WHITE)
	_box(mid+Vector3.UP*3.08, wall+Vector3.UP*1.04, TAR)
	_ship._slat(mid+Vector3.UP*1.1, wall+out.abs()*0.18+Vector3.UP*0.13, STEEL)
	_ship._slat(mid+Vector3.UP*3.36, wall+out.abs()*0.42+Vector3.UP*0.51, WHITE)
	for i in n+1:
		var post := mid + side*span*(float(i)/n-0.5)
		_box(post+Vector3.UP*1.85, Vector3(0.18,1.5,0.18), WHITE)
		_rod(post+Vector3.UP*1.1, post+Vector3.UP*3.26+out*0.36, 0.16, WHITE)
		if i < n:
			var pane := post + side*span/(2*n)
			_ship._slat(pane+Vector3.UP*2.84+out*0.2,
					side.abs()*(span/n-0.19)+out.abs()*0.16+Vector3.UP*0.48, Color("21465a"))


func _pilothouse() -> void:
	_box(Vector3(-20,7.83,0), Vector3(11.45,0.46,11.58), WHITE)
	_ship._slat(Vector3(-20,7.63,0), Vector3(11.57,0.12,11.7), STEEL)
	_ship._slat(Vector3(-20,8.04,0), Vector3(11.23,0.08,11.3), SEA)
	_windows(Vector3(-15,4,0), Vector3.RIGHT, 10.0, 7)
	_hatch(Vector3(-25,4,0), Vector3.LEFT, SEA)
	for s: int in [-1,1]:
		var colour := SIGNAL if s < 0 else GREEN
		_hatch(Vector3(-19,4,5*s), Vector3.BACK*s, colour)
		_windows(Vector3(-25,4,3.25*s), Vector3.LEFT,3.5,2)
		_windows(Vector3(-22.75,4,5*s), Vector3.BACK*s,4.5,3)
		_windows(Vector3(-16.25,4,5*s), Vector3.BACK*s,2.5,2)
		_light(Vector3(-22,7.49,2.9*s))
		_ship._slat(Vector3(-15,8.23,5*s), Vector3(0.8,0.39,0.67), colour)
		_rail(Vector3(-25.5,8,5.63*s), Vector3(-14.55,8,5.63*s))
		_rail(Vector3(-14.55,8,0), Vector3(-14.55,8,5.63*s))
		_rail(Vector3(-25.5,8,0), Vector3(-25.5,8,5.63*s))
	_light(Vector3(-17,7.49,0))


func _instruments() -> void:
	_box(Vector3(-16.02,4.49,0), Vector3(1.42,0.98,7.4), SEA)
	_ship._slat(Vector3(-16.02,5,0), Vector3(1.52,0.13,7.59), WOOD)
	var hub := Vector3(-17.06,5.11,0)
	_rod(hub-Vector3.RIGHT*0.12, hub+Vector3.RIGHT*0.72, 0.21, BRASS)
	for i in 12:
		var a := Vector3.UP.rotated(Vector3.RIGHT, i*TAU/12)
		var b := Vector3.UP.rotated(Vector3.RIGHT, (i+1)*TAU/12)
		_rod(hub+a*0.41, hub+b*0.41, 0.079, WOOD)
		_rod(hub+a*0.37, hub+b*0.37, 0.04, BRASS)
		if i%2 == 0:
			_rod(hub, hub+a*0.54, 0.048, BRASS)
			_rod(hub+a*0.46, hub+a*0.59, 0.076, WOOD)
	for s: int in [-1,1]:
		var centre := Vector3(-16.35,5.39,s*1.58)
		_ship._slat(centre, Vector3(0.18,0.83,1.24), TAR)
		_ship._slat(centre+Vector3.LEFT*0.1, Vector3(0.04,0.68,1.08), Color("032637"))
		for i in 12:
			var a := Vector3.UP.rotated(Vector3.RIGHT, i*TAU/12)
			var b := Vector3.UP.rotated(Vector3.RIGHT, (i+1)*TAU/12)
			var p := centre + Vector3.LEFT*0.13
			_rod(p+a*0.28, p+b*0.28, 0.014, GREEN)
			if i%3 == 0:
				_rod(p, p+a*0.28, 0.015, GREEN)
		for k in 5:
			var x := centre + Vector3(-0.15,0.06*cos(k*8),0.17*(k-2))
			_ship._slat(x, Vector3(0.035,0.035,0.035), Color("abf2ab"))
			var button := Vector3(-16.53,5.08,s*(2.45+k*0.21))
			_ship._ring(button, 0.14,0.074, SIGNAL if k%2 else BRASS)


func _mast() -> void:
	var step := Vector3(-20.5,8,0)
	var head := Vector3(-22.2,14.4,0)
	_rod(step, head, 0.68, SIGNAL)
	_rod(head, head + Vector3.UP*3.85, 0.11, WHITE)
	for s: int in [-1,1]:
		_rod(step+Vector3.BACK*s*1.9, head, 0.24, SIGNAL)
		_rod(step+Vector3(3,0,4*s), head, 0.042, TAR)
		var fan := step + Vector3(-3.9,0,3.96*s)
		_rod(fan, fan+Vector3.UP*2.16,0.79,TAR)
		_rod(fan+Vector3.UP*1.86,fan+Vector3.UP*1.98,0.86,SALT)
		_rod(fan+Vector3.UP*2.1, fan+Vector3.UP*3.31,0.04,STEEL)
		_ship._ring(head+Vector3(0,0.49,2*s),0.7,0.85,WHITE)
	_ship._slat(head, Vector3(1.7,0.22,5.2), SIGNAL)
	_ship._slat(head+Vector3.UP*1.18, Vector3(0.39,0.38,4.7), WHITE)
	_rod(step+Vector3.RIGHT*3, step+Vector3(3,2.4,0), 0.21, STEEL)
	_ship._slat(step+Vector3(3,2.4,0),Vector3(0.4,0.37,3.4), WHITE)
	for i in 3:
		_ship._slat(head+Vector3(-1.15,3.64-i*0.42,0), Vector3(2.3,0.42,0.06), [SIGNAL,WHITE,SEA][i])
