extends Control
## A small centre mark while walking. Escape brings the controls back.
var hints := true:
	set(value):
		if hints != value:
			hints = value
			queue_redraw()
var paused := false:
	set(value):
		paused = value
		queue_redraw()

const INK := Color("102b38")
const PAPER := Color("fff7db")
const ACCENT := Color("ffcd69")


func _line(words: String, y: float, height: int, tint: Color) -> void:
	draw_string(ThemeDB.fallback_font, Vector2(0, y), words, HORIZONTAL_ALIGNMENT_CENTER,
			size.x, height, tint)


func _draw() -> void:
	var center := size * 0.5
	if paused:
		draw_rect(Rect2(Vector2.ZERO, size), Color(INK, 0.82))
		_line("C O U R T Y A R D", center.y - 78, 16, ACCENT)
		_line("Paused", center.y - 16, 48, PAPER)
		_line("Click or press Esc to resume     ·     Q to quit", center.y + 39, 20, PAPER)
	else:
		draw_circle(center, 3.5, Color(INK, 0.7), true, -1.0, true)
		draw_circle(center, 2.0, Color.WHITE, true, -1.0, true)
	if hints or paused:
		var panel := StyleBoxFlat.new()
		panel.bg_color = Color(INK, 0.88)
		panel.set_corner_radius_all(8)
		draw_style_box(panel, Rect2(center.x - 340, size.y - 75, 680, 45))
		var help := "WASD   Move      ·      Mouse   Look      ·      Shift   Run      ·      Space   Jump"
		if not paused:
			help += "      ·      Esc   Pause"
		_line(help, size.y - 47, 15, PAPER)
