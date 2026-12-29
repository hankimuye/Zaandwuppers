extends Control
## Read-only feedback from the local session.
const CAPACITY := preload("res://player/water_pistol.gd").CAPACITY
const INK := Color("102b38")
const PAPER := Color("fff7db")
const ACCENT := Color("ffcd69")
const WATER := Color("38abff")
const SLEEP := Color("c6afff")
const TRACK := Color("456072")
const DIP_HINT := "Dip the nozzle in the barrel first"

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
var _drowsiness := 0.0
var _reserve := -1
var _near := false
var _dipped := false
var _message := ""
var _timer := 0.0
var _shield := 0
var _double := 0
var _cleared := false


func encounter(shield: int, seconds: int, cleared: bool) -> void:
	if _shield != shield or _double != seconds or _cleared != cleared:
		_shield = shield
		_double = seconds
		_cleared = cleared
		queue_redraw()


func set_water(value: int) -> void:
	_remaining = value
	queue_redraw()


func set_drowsiness(value: float) -> void:
	_drowsiness = value
	queue_redraw()


func feedback(message: String) -> void:
	_message = message
	_timer = 0.38 if message.begins_with("Hit!") or message == "Miss" else 0.85
	queue_redraw()


func refill_hint() -> void:
	feedback("Empty vat" if _near and _reserve == 0 else DIP_HINT)


func advance(delta: float, near_station: bool, dipped: bool, reserve: int) -> void:
	if _near != near_station or _dipped != dipped or _reserve != reserve:
		_reserve = reserve
		_dipped = dipped
		if dipped and _message in [DIP_HINT, "Empty vat"]:
			_message = ""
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


func _meter(origin: Vector2, label: String, amount: String, fraction: float, tint: Color) -> void:
	var font := ThemeDB.fallback_font
	draw_string(font, origin, label, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, PAPER)
	draw_string(font, origin + Vector2(114, 0), amount,
			HORIZONTAL_ALIGNMENT_RIGHT, 65, 17, tint)
	var start := origin + Vector2(0, 13)
	draw_line(start, start + Vector2(177, 0), TRACK, 7.0)
	if fraction > 0.0:
		draw_line(start, start + Vector2(177 * fraction, 0), tint, 7.0)


func _gauges() -> void:
	var p := Vector2(26, size.y - 143)
	_panel(Rect2(p, Vector2(244, 117)))
	var drop := p + Vector2(25, 37)
	draw_circle(drop, 9.0, WATER, true, -1, true)
	draw_colored_polygon([drop + Vector2(-8, -4), drop + Vector2(0, -18), drop + Vector2(8, -4)], WATER)
	draw_circle(drop + Vector2(-3, 2), 2.0, PAPER, true, -1, true)
	_meter(p + Vector2(47, 31), "WATER", "%d / %d" % [_remaining, CAPACITY],
			float(_remaining) / CAPACITY, WATER)
	var moon := p + Vector2(25, 83)
	draw_circle(moon, 10.0, SLEEP, true, -1, true)
	draw_circle(moon + Vector2(4, -4), 8.5, INK, true, -1, true)
	draw_circle(moon + Vector2(8, -7), 1.8, PAPER, true, -1, true)
	_meter(p + Vector2(47, 81), "DROWSINESS", "%d%%" % floori(_drowsiness),
			_drowsiness / 100.0, SLEEP)
	if _shield > 0 or _double > 0:
		_panel(Rect2(p - Vector2(0, 44), Vector2(244, 36)))
		if _shield > 0:
			draw_string(ThemeDB.fallback_font, p + Vector2(15, -20), "SHELL   × %d" % _shield,
					HORIZONTAL_ALIGNMENT_LEFT, -1, 16, ACCENT)
		if _double > 0:
			draw_string(ThemeDB.fallback_font, p + Vector2(143, -20), "2×   %ds" % _double,
					HORIZONTAL_ALIGNMENT_LEFT, -1, 16, SLEEP)


func _draw() -> void:
	var center := size * 0.5
	if paused:
		draw_rect(Rect2(Vector2.ZERO, size), Color(INK, 0.82))
		_line("C O U R T Y A R D", center.y - 100, 16, ACCENT)
		_line("Paused", center.y - 38, 48, PAPER)
		_line("WASD   Move     ·     Mouse   Look     ·     Shift   Run     ·     Space   Jump", center.y + 10, 18, PAPER)
		_line("Left click   Fire     ·     Aim into the barrel, then press E to refill", center.y + 44, 18, PAPER)
		_line("Click or press Esc to resume     ·     Q to quit", center.y + 106, 20, ACCENT)
		return
	_gauges()
	if _drowsiness >= 100:
		draw_rect(Rect2(Vector2.ZERO, size), Color(INK, 0.68))
		_line("You fell asleep", center.y - 15, 48, PAPER)
		_line("Press R to try again", center.y + 40, 22, SLEEP)
		return
	var hit := _message.begins_with("Hit!") or _message == "Korrel soaked!"
	for i in 4:
		var axis := Vector2.RIGHT.rotated(PI * (i * 0.5 + (0.25 if hit else 0.0)))
		var a := center + axis * 7
		var b := center + axis * (19 if hit else 13)
		draw_line(a, b, INK, 4.0, true)
		draw_line(a, b, ACCENT if hit else Color.WHITE, 2.0, true)
	draw_circle(center, 3.0, INK, true, -1, true)
	draw_circle(center, 1.8, Color.WHITE, true, -1, true)
	var notice := not _message.is_empty() and not hit and _message != "Miss"
	if notice:
		_badge(_message, 24, PAPER)
	elif _cleared:
		_badge("Korrel is asleep    ·    R   Play again", 24, PAPER)
	elif hints:
		_badge("Left click   Fire     ·     Dip + E   Refill     ·     Esc   Controls", 24, PAPER)
	if (hit and _message != "Korrel soaked!") or _message == "Miss":
		_badge(_message, center.y + 44, ACCENT if hit else PAPER)
	if _dipped:
		var amount := CAPACITY - _remaining
		if _reserve >= 0:
			amount = mini(amount, _reserve)
		var supply := "Unlimited" if _reserve < 0 else "%d in vat" % _reserve
		_badge("E   Refill +%d    ·    %s" % [amount, supply], size.y - 105, PAPER)
	elif _near and _reserve == 0 and _message.is_empty():
		_badge("Empty vat", size.y - 105, ACCENT)
	elif _near and _remaining < CAPACITY and _message.is_empty():
		_badge("Aim down into the barrel", size.y - 105, PAPER)
	elif _remaining == 0 and not _near:
		_badge("Find the water barrel", size.y - 105, ACCENT)
