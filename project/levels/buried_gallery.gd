@tool
extends "res://levels/underpass.gd"
## An optional flank inside one continuous patch of already accessible ground.
## The two colours repeat at the stairs, in the light fittings and on the piers.
enum Style { SUN, MINE, REEF, DREAM }
const PALETTES := [
	[Color("108484"), Color("d1492d"), Color("b16c43")],
	[Color("ce7623"), Color("239a88"), Color("695045")],
	[Color("208bb9"), Color("db4637"), Color("4c747d")],
	[Color("ae4176"), Color("27b8b8"), Color("65517e")],
]
var _style: Style


func _init(points: Array, style: Style) -> void:
	_style = style
	var palette: Array = PALETTES[style]
	super(points, palette[0], palette[1], 3.6)
	_brick_tint = palette[2]


func lay(level, bounds: Rect2, hall: Rect2, thickness: float, sea: ShaderMaterial) -> void:
	# Leave thick quay edges intact. Only the roof over the passage is thin.
	var roof := hall
	for p in path:
		roof = roof.expand(p)
	roof = roof.grow(2.2)
	assert(bounds.encloses(roof))
	if sea:
		sea.set_shader_parameter("passage_cut", Vector4(roof.position.x, roof.position.y, roof.end.x, roof.end.y))
	if thickness > 0.5:
		for r in _outside(bounds, roof):
			level._block(_xyz(r.get_center(), -thickness/2), _xyz(r.size, thickness), level.FLOOR, true)
	else:
		roof = bounds
	slab(level, _xyz(roof.get_center(), -0.25), _xyz(roof.size, 0.5), level.FLOOR)
	_gate(level, path[0], path[1], _colours[0])
	_gate(level, path[-1], path[-2], _colours[1])
	_hall(level, hall)
	build(level, hall)


func _gate(level, top: Vector2, foot: Vector2, colour: Color) -> void:
	var axis := top.direction_to(foot)
	var side := axis.orthogonal()
	var cap: Color = DARK if _style == Style.MINE else level.SAND
	# A low return wall on all three sides leaves the street end open.
	for s: int in [-1, 1]:
		var offset := side * (s * 2.0)
		var edge := top + offset + axis * 3.0
		var span := axis.abs()*6.0 + side.abs()*0.4
		level._block(_xyz(edge, 0.38), _xyz(span, 0.76), cap, true)
		_slat(_xyz(edge, 0.79), _xyz(span + side.abs()*0.06, 0.10), colour)
		var post := top + offset + axis * 0.24
		level._block(_xyz(post, 1.24), Vector3(0.47, 2.48, 0.47), DARK, true)
		for y in [0.96, 1.87, 2.28]:
			_slat(_xyz(post,y), Vector3(0.53,0.10,0.53), GOLD)
		_slat(_xyz(post,2.08), Vector3(0.50,0.28,0.50), IVORY)
	var rear := top + axis*6.2
	var end := side.abs()*4.4 + axis.abs()*0.4
	level._block(_xyz(rear,0.38), _xyz(end,0.76), cap, true)
	_slat(_xyz(rear,0.79), _xyz(end,0.10), colour)
	var header := top + axis*0.24
	level._block(_xyz(header,2.62), _xyz(end,0.28), colour, true)
	_slat(_xyz(header,2.79), _xyz(end+Vector2(0.16,0.16),0.08), DARK)
	_badge(_xyz(header,2.61), axis, colour)


func _badge(at: Vector3, normal: Vector2, colour: Color) -> void:
	var basis := Basis.looking_at(_xyz(normal,0))
	_slat(at, Vector3(0.75,0.51,0.63), DARK, basis)
	var twist := basis.rotated(_xyz(normal,0), PI/4)
	_slat(at, Vector3(0.42,0.42,0.67), GOLD, twist)
	_slat(at, Vector3(0.28,0.28,0.71), colour, twist)


func _hall(level, hall: Rect2) -> void:
	# Keep the inside lane open for a running player. The outer lanes
	# let a pursuer or a retreating player break line of sight.
	var middle := hall.get_center()
	for x in [-1, 1]:
		for z in [-1, 1]:
			var p := middle + (hall.size/2 - Vector2(2.6,2.6))*Vector2(x,z)
			var clear := true
			for i in range(1,path.size()-2):
				if p.distance_to(Geometry2D.get_closest_point_to_segment(p,path[i],path[i+1])) < 2.0:
					clear = false
			if not clear:
				continue
			var tint := _colours[0 if p.distance_to(path[0]) < p.distance_to(path[-1]) else 1]
			var beam: Color = DARK if _style == Style.MINE else level.SAND
			level._block(_xyz(p,-2.25), Vector3(1.15,3.5,1.15), beam, true)
			for band in [[-3.77,0.46,DARK],[-3.47,0.15,GOLD],[-1.42,0.32,tint],[-1.18,0.11,GOLD],[-0.82,0.57,DARK]]:
				_slat(_xyz(p,band[0]), Vector3(1.35,band[1],1.35), band[2])
			if _style == Style.REEF:
				for y in [-3.1,-2.88,-2.66]:
					_slat(_xyz(p,y), Vector3(1.20,0.10,1.20), IVORY)
			elif _style == Style.DREAM:
				for side: Vector2 in [Vector2.RIGHT, Vector2.DOWN]:
					for s: int in [-1,1]:
						_badge(_xyz(p + side*s*0.31,-2.4),side,tint)
	for s: int in [-1,1]:
		var light := middle + (Vector2.RIGHT*hall.size.x if hall.size.x > hall.size.y else Vector2.DOWN*hall.size.y)*s*0.32
		_lamp(level, light, _colours[0 if light.distance_to(path[0]) < light.distance_to(path[-1]) else 1])


# Wayfinding repeats the colour of the closest entrance. These reliefs sit
# against solid walls. They share the handrails' single draw submission.
func _wall(level, edge: Vector2, normal: Vector2, span: Vector2) -> void:
	super(level, edge, normal, span)
	if DisplayServer.get_name() == "headless" or span.length() < 5.2:
		return
	var count := ceili(span.length()/13.0)
	var basis := Basis.looking_at(_xyz(normal,0))
	for i in count:
		var p := edge + span * ((i+0.5)/count - 0.5)
		# Keep the faces alongside the slopes clear.
		if minf(p.distance_to(path[0]), p.distance_to(path[-1])) < 9:
			continue
		var tint := _colours[0 if p.distance_to(path[0]) < p.distance_to(path[-1]) else 1]
		var at := _xyz(p - normal*0.04, -2.13)
		match _style:
			Style.SUN:
				_slat(at, Vector3(1.42,2.4,0.06), tint, basis)
				for s in [-1,1]:
					_slat(at+basis.x*s*0.62, Vector3(0.055,2.4,0.09), GOLD, basis)
					_slat(at+basis.y*s*1.14, Vector3(1.62,0.08,0.12), GOLD, basis)
				for j in 12:
					var ray := basis.rotated(basis.z,j*TAU/12)
					_slat(at+ray.y*0.41, Vector3(0.075,0.22,0.10), GOLD, ray)
					if j < 3:
						_slat(at+basis.z*(0.01*j), Vector3(0.43,0.43,0.10), IVORY, ray)
			Style.MINE:
				_slat(at, Vector3(2.4,2.5,0.07), DARK, basis)
				for j in range(-4,5):
					_slat(at + basis.x*j*0.26, Vector3(0.15,2.5,0.12), level.TIMBER, basis)
				for s in [-1,1]:
					_slat(at + basis.x*s*1.27, Vector3(0.21,3.55,0.21), level.TIMBER, basis)
					_slat(at + basis.y*s*1.19, Vector3(2.9,0.18,0.23), tint, basis)
				_slat(at, Vector3(0.16,3.05,0.22), GOLD, basis.rotated(basis.z,PI/4))
			Style.REEF:
				# Brass-rimmed deadlights with alternating dogs.
				for j in 16:
					var arc := basis.rotated(basis.z,j*TAU/16)
					_slat(at + arc.y*0.76, Vector3(0.31,0.15,0.16), GOLD, arc)
					if j%2 == 0:
						_slat(at + arc.y*0.76, Vector3(0.075,0.075,0.21), DARK, arc)
					if j < 4:
						_slat(at + basis.z*(0.004*j), Vector3(1.04,1.04,0.08), DARK, arc)
				for s in range(-1,2):
					_slat(at + basis.y*s*0.31, Vector3(1.36,0.08,0.13), IVORY, basis)
			Style.DREAM:
				for j in range(-2,3):
					var patch := at + basis.x*j*0.79
					var cloth: Color = tint if j%2 else IVORY
					var stitch := basis.rotated(basis.z,PI/4)
					_slat(patch, Vector3(0.55,0.55,0.05), cloth, stitch)
					_slat(patch, Vector3(0.32,0.32,0.07), DARK, stitch)
					_slat(patch, Vector3(0.16,0.16,0.09), GOLD, stitch)
					for s in [-1,1]:
						_slat(patch + basis.y*s*0.79, Vector3(0.26,0.26,0.06), cloth, stitch)
