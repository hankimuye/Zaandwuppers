extends RefCounted
## The moon loses its grin, yawns and nods off as the meter fills.
const INK := Color("182245")
const LIGHT := Color("fff5ff")
const FACE := Color("d5c3ff")


static func draw(canvas: CanvasItem, center: Vector2, drowsiness: float) -> void:
	var stage := clampi(floori(drowsiness / 25.0), 0, 4)
	canvas.draw_circle(center, 25.5, INK, true, -1, true)
	canvas.draw_circle(center, 24.0, Color("9070d2"), true, -1, true)
	canvas.draw_circle(center - Vector2(1.6, 2.2), 21.3, FACE, true, -1, true)
	canvas.draw_arc(center, 22.8, 3.6, 4.95, 18, LIGHT, 1.8, true)
	for spot in [Vector3(-10, -14, 3.2), Vector3(-4, -17, 1.6), Vector3(15, 10, 2.4)]:
		var p := center + Vector2(spot.x, spot.y)
		canvas.draw_circle(p + Vector2.DOWN, spot.z, Color("f2e2ff"), true, -1, true)
		canvas.draw_circle(p, spot.z, Color("ad93e7"), true, -1, true)

	var face := center + Vector2.DOWN * stage * 0.7
	for side in [-1, 1]:
		var eye := face + Vector2(side * 8.0, -3)
		canvas.draw_circle(eye + Vector2(side * 4, 6), 2.8, Color("f497bb"), true, -1, true)
		if stage < 3:
			canvas.draw_circle(eye, 4.1, INK, true, -1, true)
			canvas.draw_circle(eye - Vector2(1.1, 1.2), 1.4, LIGHT, true, -1, true)
			if stage > 0:
				var lid := eye + Vector2.DOWN * (stage * 2 - 4)
				canvas.draw_rect(Rect2(eye - Vector2(5, 5), Vector2(10, stage * 2 + 1)), FACE)
				canvas.draw_line(lid + Vector2.LEFT * 5, lid + Vector2.RIGHT * 5, INK, 2, true)
		else:
			canvas.draw_arc(eye - Vector2.DOWN * 2, 5, 0.4, PI - 0.4, 10, INK, 2.6, true)

	var mouth := face + Vector2(0, 6)
	if stage == 2 or stage == 3:
		canvas.draw_circle(mouth, 2.5 if stage == 2 else 4.5, INK, true, -1, true)
	else:
		var radius := 6.5 if stage == 0 else 4.5
		canvas.draw_arc(mouth - Vector2.DOWN * 3, radius, 0.43, PI - 0.43, 12, INK, 2.6, true)
	if stage == 4:
		var z := center + Vector2(8, -17)
		canvas.draw_polyline([z, z + Vector2(8, 0), z + Vector2(0, 8), z + Vector2(8, 8)], INK, 2.2, true)
