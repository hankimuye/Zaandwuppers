extends Control
## Read-only feedback from the local session.
const CAPACITY := preload("res://player/water_pistol.gd").CAPACITY
const INK := Color("102b38")
const PAPER := Color("fff7db")
const ACCENT := Color("ffcd69")
const WATER := Color("4be2f6")

var hints := true:
	set(value):
		if hints != value:
			hints = value
			queue_redraw()
var paused := false:
	set(value):
		paused = value
		queue_redraw()
var _remaining := CAPACITY
var _near := false
var _message := ""
var _timer := 0.0


func set_water(value: int) -> void:
	_remaining = value
	queue_redraw()


func feedback(message: String) -> void:
	_message = message
	_timer = 0.38 if message in ["Hit!", "Miss"] else 0.85
	queue_redraw()


func advance(delta: float, near_station: bool) -> void:
	if _near != near_station:
		_near = near_station
		queue_redraw()
	if _timer > 0.0:
		_timer -= delta
		if _timer <= 0.0:
			_message = ""
			queue_redraw()


func _line(words: String, y: float, height: int, tint: Color) -> void:
	draw_string(ThemeDB.fallback_font, Vector2(0, y), words, HORIZONTAL_ALIGNMENT_CENTER,
			size.x, height, tint)


func _panel(rect: Rect2) -> void:
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color(INK, 0.90)
	panel.set_corner_radius_all(10)
	draw_style_box(panel, rect)


func _badge(words: String, y: float, tint: Color) -> void:
	var width := ThemeDB.fallback_font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 36
	_panel(Rect2((size.x - width) * 0.5, y, width, 38))
	_line(words, y + 25, 16, tint)


func _tank() -> void:
	var p := Vector2(26, size.y - 100)
	_panel(Rect2(p, Vector2(202, 74)))
	var color := WATER if _remaining > 2 else ACCENT
	var c := p + Vector2(25, 30)
	draw_circle(c, 9.0, color, true, -1, true)
	draw_colored_polygon([c + Vector2(-8, -4), c + Vector2(0, -18), c + Vector2(8, -4)], color)
	draw_circle(c + Vector2(-3, 2), 2.0, PAPER, true, -1, true)
	draw_string(ThemeDB.fallback_font, p + Vector2(46, 34), "WATER", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, PAPER)
	draw_string(ThemeDB.fallback_font, p + Vector2(104, 37), str(_remaining),
			HORIZONTAL_ALIGNMENT_RIGHT, 44, 27, color)
	draw_string(ThemeDB.fallback_font, p + Vector2(153, 36), "/ %d" % CAPACITY,
			HORIZONTAL_ALIGNMENT_LEFT, -1, 16, PAPER)
	for i in CAPACITY:
		draw_rect(Rect2(p + Vector2(18 + i * 14, 50), Vector2(11, 9)),
				color if i < _remaining else Color("476678"))


func _draw() -> void:
	var center := size * 0.5
	if paused:
		draw_rect(Rect2(Vector2.ZERO, size), Color(INK, 0.82))
		_line("C O U R T Y A R D", center.y - 100, 16, ACCENT)
		_line("Paused", center.y - 38, 48, PAPER)
		_line("WASD   Move     ·     Mouse   Look     ·     Shift   Run     ·     Space   Jump", center.y + 10, 18, PAPER)
		_line("Left click   Fire     ·     E   Refill near the tank", center.y + 44, 18, PAPER)
		_line("Click or press Esc to resume     ·     Q to quit", center.y + 106, 20, ACCENT)
		return
	_tank()
	var hit := _message == "Hit!"
	for i in 4:
		var axis := Vector2.RIGHT.rotated(PI * (i * 0.5 + (0.25 if hit else 0.0)))
		var a := center + axis * 7
		var b := center + axis * (19 if hit else 13)
		draw_line(a, b, INK, 4.0, true)
		draw_line(a, b, ACCENT if hit else Color.WHITE, 2.0, true)
	draw_circle(center, 3.0, INK, true, -1, true)
	draw_circle(center, 1.8, Color.WHITE, true, -1, true)
	if hints:
		_badge("Left click   Fire     ·     E   Refill     ·     Esc   Controls", 24, PAPER)
	if not _message.is_empty():
		_badge(_message, center.y + 44, ACCENT if hit else PAPER)
	if _near and _remaining < CAPACITY:
		_badge("E   Refill water", size.y - 112, WATER)
	elif _remaining == 0:
		_badge("Find the blue water tank", size.y - 112, ACCENT)
