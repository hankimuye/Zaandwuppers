extends Control
## Read-only feedback from the local session.
const Pistol := preload("res://player/water_pistol.gd")
const CAPACITY := Pistol.CAPACITY
const INK := Color("102b38")
const PAPER := Color("fff7db")
const ACCENT := Color("ffcd69")
const WATER := Color("38abff")
const PACK := Color("5ce7d4")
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
var _pack := 0
var _slot := Pistol.STARTER
var _strength := 0
var _drowsiness := 0.0
var _reserve := -1
var _near := false
var _dipped := false
var _message := ""
var _hit_tint := Color.TRANSPARENT
var _timer := 0.0
var _shield := 0
var _double := 0
var guard_name := "Korrel"
var _goal := ""
var _has_key := false
var _results := {}
var _totals := {}


func encounter(shield: int, seconds: int) -> void:
	if _shield != shield or _double != seconds:
		_shield = shield
		_double = seconds
		queue_redraw()


func show_goal(has_key: bool) -> void:
	if _goal.is_empty() or has_key != _has_key:
		_has_key = has_key
		_goal = "Exit by the starting gate" if has_key else "Find the key upstairs"
		queue_redraw()


func finish(result: Dictionary, totals: Dictionary) -> void:
	_results = result
	_totals = totals
	queue_redraw()


func show_weapon(slot: int, strength: int) -> void:
	if slot != _slot or strength != _strength:
		_slot = slot
		_strength = strength
		queue_redraw()


func set_water(value: int, pack: int) -> void:
	_remaining = value
	_pack = pack
	queue_redraw()


func set_drowsiness(value: float) -> void:
	_drowsiness = value
	queue_redraw()


func soak_feedback(heads: int, bodies: int, asleep: int, multiplier: int,
		base_hit := false, interrupted := false) -> void:
	var zone := "Body hit"
	if base_hit:
		zone = "Base hit!   ×%d" % multiplier if bodies == 0 else "Base + body"
	elif heads > 0:
		zone = "Headshot!   ×%d" % multiplier if bodies == 0 else "Head + body"
	var result := "One more splash" if guard_name == "Korrel" else guard_name + " dampened"
	if asleep > 0:
		result = "Two Korrels soaked!" if asleep == 2 else guard_name + " soaked!"
	elif interrupted:
		result = "Storm stopped!"
	feedback(zone + "    ·    " + result)
	_hit_tint = ACCENT if heads > 0 or base_hit else Color("72edff")


func interception(asleep: int, hit_guard: bool) -> void:
	var note := "Sandball stopped!"
	if hit_guard:
		note += "    ·    " + guard_name + (" soaked!" if asleep > 0 else " dampened")
	feedback(note)
	_hit_tint = Color("72edff")


func splash_feedback(wet: int, asleep: int, disc_power: int) -> void:
	if wet > 0:
		var note := guard_name + " dampened"
		if asleep == 2:
			note = "Two Korrels soaked!"
		elif asleep == 1:
			note = "One soaked, one damp!" if wet == 2 else guard_name + " soaked!"
		elif wet == 2:
			note = "Two Korrels dampened"
		feedback("Splash!    ·    " + note)
		_hit_tint = Color("72edff")
	elif disc_power > 0:
		feedback("Hit!   Soak %d" % disc_power)
	else:
		feedback("Miss")


func feedback(message: String) -> void:
	_hit_tint = Color.TRANSPARENT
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
	var extra := 40 if _pack > 0 else 0
	var p := Vector2(26, size.y - 143 - extra)
	_panel(Rect2(p - Vector2(0, 37), Vector2(244, 154 + extra)))
	var tag: String = ["1   Water pistol", "2   Blaster", "3   Double barrel",
			"4   Water bombs", "5   Rotary gun", "6   Rockets"][_slot - 1]
	var soak := "SOAK  %d" % _strength
	if _slot == Pistol.LAUNCHER or _slot == Pistol.ROCKET:
		soak = "MAX  %d" % _strength
	if _slot == Pistol.TWIN:
		soak = "SOAK  %d+%d" % [_strength, _strength]
	draw_string(ThemeDB.fallback_font, p + Vector2(15, -11), tag,
			HORIZONTAL_ALIGNMENT_LEFT, -1, 16, PAPER)
	draw_string(ThemeDB.fallback_font, p + Vector2(131, -11), soak,
			HORIZONTAL_ALIGNMENT_RIGHT, 95, 15, SLEEP if _double > 0 else ACCENT)
	draw_line(p + Vector2(15, 0), p + Vector2(228, 0), TRACK, 1.0)
	if _pack > 0:
		draw_string(ThemeDB.fallback_font, p + Vector2(16, 29), "PACK  +%d" % _pack,
				HORIZONTAL_ALIGNMENT_LEFT, -1, 15, PACK)
		var step := 132.0 / Pistol.PACK_CAPACITY
		for i in Pistol.PACK_CAPACITY:
			draw_rect(Rect2(p + Vector2(96 + i * step, 17), Vector2(step - 4, 12)),
					PACK if i < _pack else TRACK)
		p.y += extra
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
	if not _goal.is_empty():
		p.y -= extra
		_panel(Rect2(p - Vector2(0, 85), Vector2(244, 40)))
		draw_string(ThemeDB.fallback_font, p + Vector2(15, -59), "SHIELD  %d" % _shield,
				HORIZONTAL_ALIGNMENT_LEFT, -1, 16, ACCENT if _shield else PAPER)
		# One pearl per protected hit. Leave the empty sockets visible at zero.
		for i in 3:
			var pearl := p + Vector2(111 + 20 * i, -65)
			draw_circle(pearl, 7.5, ACCENT if i < _shield else TRACK, true, -1, true)
			draw_circle(pearl, 5.5, PAPER if i < _shield else INK, true, -1, true)
		if _double > 0:
			draw_string(ThemeDB.fallback_font, p + Vector2(161, -59), "2×  %ds" % _double,
					HORIZONTAL_ALIGNMENT_RIGHT, 69, 16, SLEEP)


func _objective() -> void:
	var p := Vector2(26, 24)
	_panel(Rect2(p, Vector2(277, 57)))
	var ink := Color("6ce6d0") if _has_key else ACCENT
	var icon := p + Vector2(29, 28)
	if _has_key:
		draw_line(icon + Vector2.LEFT * 12, icon + Vector2.RIGHT * 11, ink, 4, true)
		draw_polyline([icon + Vector2(1, -10), icon + Vector2(11, 0), icon + Vector2(1, 10)], ink, 4, true)
	else:
		draw_arc(icon + Vector2(6, -6), 7, 0, TAU, 24, ink, 4, true)
		draw_line(icon, icon + Vector2(-12, 12), ink, 4, true)
		draw_line(icon + Vector2(-11, 10), icon + Vector2(-6, 15), ink, 4, true)
	var font := ThemeDB.fallback_font
	draw_string(font, p + Vector2(55, 20), "GATE OPEN" if _has_key else "COURTYARD",
			HORIZONTAL_ALIGNMENT_LEFT, -1, 12, ink)
	draw_string(font, p + Vector2(55, 43), _goal, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, PAPER)


func _percentage(count: int, total: int) -> String:
	return "%d%%" % floori(100.0 * count / total) if total else "—"


func _scorecard(center: Vector2) -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(INK, 0.48))
	_panel(Rect2(center - Vector2(265, 201), Vector2(530, 402)))
	var font := ThemeDB.fallback_font
	_line("T H E   C O U R T Y A R D", center.y - 150, 15, ACCENT)
	_line("Level complete", center.y - 95, 40, PAPER)
	var names := {"kills": "Kills", "secrets": "Secrets found", "treasure": "Treasure found"}
	var y := center.y - 38
	for category in names:
		var count: int = _results[category]
		var total: int = _totals[category]
		var fraction := float(count) / total if total else 0.0
		var amount := _percentage(count, total)
		draw_string(font, Vector2(center.x - 212, y), names[category],
				HORIZONTAL_ALIGNMENT_LEFT, -1, 19, PAPER)
		draw_string(font, Vector2(center.x + 12, y), "%d / %d" % [count, total],
				HORIZONTAL_ALIGNMENT_RIGHT, 73, 19, PAPER)
		draw_string(font, Vector2(center.x + 117, y), amount, HORIZONTAL_ALIGNMENT_RIGHT, 95, 22, ACCENT)
		var start := Vector2(center.x - 212, y + 13)
		draw_line(start, start + Vector2.RIGHT * 424, TRACK, 5)
		if count > 0:
			draw_line(start, start + Vector2.RIGHT * 424 * fraction, Color("6ce6d0"), 5)
		y += 60
	_line("R   Play again      ·      Q   Quit", center.y + 162, 18, PAPER)


func _draw() -> void:
	var center := size * 0.5
	if not _results.is_empty():
		_scorecard(center)
		return
	if paused:
		draw_rect(Rect2(Vector2.ZERO, size), Color(INK, 0.82))
		_line("C O U R T Y A R D", center.y - 100, 16, ACCENT)
		_line("Paused", center.y - 38, 48, PAPER)
		_line("WASD   Move     ·     Mouse   Look     ·     Shift   Run     ·     Space   Jump", center.y + 10, 18, PAPER)
		_line("Left click   Fire     ·     Aim into the barrel, then press E to refill", center.y + 44, 18, PAPER)
		if not _goal.is_empty():
			_line("1   Pistol        2   Blaster        3   Double barrel", center.y + 73, 18, PAPER)
			_line("4   Water bombs        5   Rotary (hold fire)        6   Water rockets", center.y + 100, 18, PAPER)
		_line("Click or press Esc to resume     ·     Q to quit", center.y + 149, 20, ACCENT)
		return
	_gauges()
	if _drowsiness >= 100:
		draw_rect(Rect2(Vector2.ZERO, size), Color(INK, 0.68))
		_line("You fell asleep", center.y - 15, 48, PAPER)
		_line("Press R to try again", center.y + 40, 22, SLEEP)
		return
	var practice_hit := _message.begins_with("Hit!")
	var guard_hit := _hit_tint.a > 0.0 and not _message.is_empty()
	var hit := practice_hit or guard_hit
	var tint := _hit_tint if guard_hit else ACCENT
	for i in 4:
		var axis := Vector2.RIGHT.rotated(PI * (i * 0.5 + (0.25 if hit else 0.0)))
		var a := center + axis * 7
		var b := center + axis * (19 if hit else 13)
		draw_line(a, b, INK, 4.0, true)
		draw_line(a, b, tint if hit else Color.WHITE, 2.0, true)
	draw_circle(center, 3.0, INK, true, -1, true)
	draw_circle(center, 1.8, Color.WHITE, true, -1, true)
	var notice := not _message.is_empty() and not practice_hit and _message != "Miss"
	if not _goal.is_empty():
		_objective()
	var hint_y := 90.0 if size.x < 1050 and not _goal.is_empty() else 24.0
	if notice:
		_badge(_message, hint_y, tint if guard_hit else PAPER)
	elif hints:
		_badge("Left click   Fire     ·     Dip + E   Refill     ·     Esc   Controls", hint_y, PAPER)
	if practice_hit or _message == "Miss":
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
	elif _remaining == 0 and _pack == 0 and not _near:
		_badge("Find the water barrel", size.y - 105, ACCENT)
