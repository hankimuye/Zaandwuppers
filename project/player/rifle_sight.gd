extends RefCounted
## Etched glass in a brass rim. The opening and graduations stay centred on
## the actual camera ray even though the instrument panel occupies the bottom.
const RIM := Color("102c39")
const SHADE := Color("040e17fa")
const BRASS := Color("c98942")
const GOLD := Color("ffe0a2")
const GLASS := Color("6cfafa")
const HAIR := Color("041b26eb")


static func draw(canvas: Control, center: Vector2, height: float, power: float) -> void:
	var radius := minf(height - center.y, center.x) - 19.0
	if radius < 30:
		return
	# Two half-masks leave the magnified view unobstructed inside the lens.
	for side in [-1, 1]:
		var edge := PackedVector2Array([Vector2(center.x, 0), Vector2(center.x*(1+side), 0),
				Vector2(center.x*(1+side), height), Vector2(center.x,height)])
		for i in 81:
			var dir := Vector2.DOWN.rotated(-side * PI * i / 80.0)
			edge.append(center + dir * radius)
		canvas.draw_colored_polygon(edge, SHADE)
	for band in [[8.0, 15.0, RIM], [14.0, 2.0, BRASS], [4.0, 3.0, BRASS],
			[2.0, 1.0, GOLD], [-4.0, 8.0, Color("07233154")], [-10.0, 5.0, Color("07233120")]]:
		canvas.draw_circle(center, radius+band[0], band[2], false, band[1], true)
	for i in 60:
		var axis := Vector2.RIGHT.rotated(TAU * i / 60.0)
		var a := center + axis * (radius + 7)
		canvas.draw_line(a, a + axis * (6 if i%5 == 0 else 3), GOLD if i%5 == 0 else BRASS, 1.3, true)
	for i in 4:
		var axis := Vector2.RIGHT.rotated(i * PI * 0.5)
		var outer := center + axis * radius
		var inner := center + axis * 7
		canvas.draw_line(inner, outer, Color("ffffff80"), 2.7, true)
		canvas.draw_line(inner, outer, HAIR, 1.4, true)
		canvas.draw_line(center + axis * radius * 0.67, outer, HAIR, 5, true)
		for j in range(1, 8):
			var mark := center + axis * radius * (j * 0.08)
			var tick := axis.orthogonal() * (6 if j%2 == 0 else 3)
			canvas.draw_line(mark - tick, mark + tick, HAIR, 1.6, true)
		var bolt := center + axis.rotated(PI/4) * (radius+9)
		canvas.draw_circle(bolt, 4, GOLD, true, -1, true)
		canvas.draw_line(bolt-axis*3, bolt+axis*3, RIM, 1.6, true)
	var label := center + Vector2(radius+31, 6)
	if label.x + 45 < canvas.size.x:
		canvas.draw_string(ThemeDB.fallback_font, label, "%d×" % int(power),
				HORIZONTAL_ALIGNMENT_LEFT, -1, 21, GOLD)


static func reload_arc(canvas: Control, center: Vector2, fraction: float) -> void:
	var start := PI * 0.16
	var end := PI * 0.84
	canvas.draw_arc(center, 33, start, end, 38, HAIR, 7, true)
	canvas.draw_arc(center, 33, start, end, 38, RIM.lightened(0.23), 3, true)
	canvas.draw_arc(center, 33, start, lerpf(start, end, fraction), 38, GLASS, 3, true)
