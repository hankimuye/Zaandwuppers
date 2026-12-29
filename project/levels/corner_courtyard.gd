@tool
extends "res://levels/courtyard.gd"
## A split approach to the same yard. All three faces use ordinary level collision.


func _ready() -> void:
	super()
	_block(Vector3(0, 1.65, 3.9), Vector3(4.7, 3.3, 0.64), SAND, true)
	_block(Vector3(0, 1.65, 2.59), Vector3(0.6, 3.3, 1.98), SAND, true)
	_block(Vector3(0, 3.22, 3.9), Vector3(4.82, 0.16, 0.78), CREAM)
	_block(Vector3(0, 3.22, 2.59), Vector3(0.74, 0.16, 2.04), CREAM)
	_block(Vector3(0, 0.17, 3.9), Vector3(4.73, 0.34, 0.69), CLAY)
	for side in [-1, 1]:
		var paint := CORAL if side < 0 else TEAL
		_block(Vector3(side * 1.175, 3.04, 3.9), Vector3(2.35, 0.14, 0.69), paint)
		_block(Vector3(side * 2.16, 1.64, 3.9), Vector3(0.38, 3.04, 0.72), CREAM)
		_block(Vector3(side * 2.16, 1.62, 3.9), Vector3(0.26, 2.76, 0.73), paint)
		for x in [1.08, 1.53]:
			for y in [-1, 1]:
				var stripe := _block(Vector3(side * x, 1.62 + y * 0.155, 4.24),
						Vector3(0.44, 0.13, 0.035), paint)
				stripe.rotation.z = -side * y * PI / 4
	_water_banner()


func _water_banner() -> void:
	_block(Vector3(0, 2.88, 4.29), Vector3(1.44, 0.09, 0.1), TIMBER)
	_block(Vector3(0, 2.19, 4.26), Vector3(1.24, 1.34, 0.05), DEEP)
	_triangle(Vector3(-0.62, 1.52, 4.28), Vector3(0.62, 1.52, 4.28),
			Vector3(0, 1.16, 4.28), DEEP)
	for side in [-1, 1]:
		_block(Vector3(0.54 * side, 2.19, 4.29), Vector3(0.035, 1.34, 0.016), GOLD)
	var blue := Color("25c9fb")
	var centre := Vector3(0, 2.01, 4.3)
	_triangle(centre + Vector3(-0.284, 0.15, 0), centre + Vector3(0.284, 0.15, 0),
			centre + Vector3.UP * 0.65, blue)
	for i in 18:
		var a := Vector2.from_angle(i * TAU / 18) * 0.32
		var b := Vector2.from_angle((i + 1) * TAU / 18) * 0.32
		_triangle(centre, centre + Vector3(a.x, a.y, 0), centre + Vector3(b.x, b.y, 0), blue)
	_block(centre + Vector3(-0.15, -0.1, 0.012), Vector3(0.095, 0.095, 0.012), CREAM).rotation.z = PI / 4
