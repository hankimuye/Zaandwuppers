extends RefCounted
## The moon wanes in quarter steps as drowsiness rises.
const INK := Color("292741")
const LIGHT := Color("e8e0fa")
const SILVER := Color("c8b4ea")


static func draw(canvas: CanvasItem, center: Vector2, drowsiness: float, factor := 1.0) -> void:
	var stage := clampi(floori(drowsiness / 25.0), 0, 4)
	canvas.draw_circle(center, 24 * factor, INK, true, -1, true)
	canvas.draw_arc(center, 24 * factor, 0, TAU, 48, SILVER, 1.75, true)
	if stage == 4:
		return
	# The outer limb stays circular. An elliptical terminator moves across it.
	var limb := PackedVector2Array()
	for i in 25:
		limb.append(center + Vector2.from_angle(PI * (0.5 + i / 24.0)) * 21.0 * factor)
	if stage != 2:
		for i in range(1, 24):
			var p := Vector2.from_angle(PI * (i / 24.0 - 0.5))
			limb.append(center + Vector2(p.x * (1.0 - stage * 0.5), p.y) * 21.0 * factor)
	canvas.draw_colored_polygon(limb, SILVER)
	canvas.draw_arc(center, 20.5 * factor, 2.9, 4.45, 16, LIGHT, 2.2, true)
	for mark in [Vector3(-13, -7, 3.1), Vector3(-15, -1, 1.6), Vector3(-14, 8, 2.2)]:
		canvas.draw_circle(center + Vector2(mark.x, mark.y) * factor, mark.z * factor, Color("9381b8"), true, -1, true)
