extends Control
## Read-only feedback from the local session.
const Pistol := preload("res://player/water_pistol.gd")
const WeaponIcons := preload("res://player/weapon_icons.gd")
const RefillCue := preload("res://player/refill_cue.gd")
const Moon := preload("res://player/sleep_moon.gd")
const BAR_WIDTH := 1280.0
const BAR_HEIGHT := 104.0
const WELL := Color("071925")
const STEEL := Color("37586b")
const NAMES := ["Water pistol", "Blaster", "Double barrel", "Water bombs", "Rotary gun", "Rockets"]
const SHELL_COLORS := [Color("7598ac"), Color("45dfdc"), Color("ff8f82"), Color("ffbd58")]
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
var _inventory := 1 << Pistol.STARTER
var _strength := 0
var _drowsiness := 0.0
var _sleep_warning := false
var _reserve := -1
var _near := false
var _dipped := false
var _message := ""
var _hit_tint := Color.TRANSPARENT
var _timer := 0.0
var _shield := 0
var _double := 0
var _goal := ""
var _has_key := false
var _results := {}
var _totals := {}
var difficulty := -1
var trial_stage := 0
var gear_summary := ""
var level_code := ""
@export var visual_refill := false
var _refill := RefillCue.new()
@export var trial_name := "COURTYARD"
@export var key_hint := "Find the key upstairs"
@export var exit_hint := "Exit by the starting gate"
var result_title := "Level complete"
var gateway_news := ""
var next_level := ""
var saved := false
var save_error := ""


func encounter(shield: int, seconds: int) -> void:
	if _shield != shield or _double != seconds:
		_shield = shield
		_double = seconds
		queue_redraw()


func show_goal(has_key: bool) -> void:
	if _goal.is_empty() or has_key != _has_key:
		_has_key = has_key
		_goal = exit_hint if has_key else key_hint
		queue_redraw()


func finish(result: Dictionary, totals: Dictionary) -> void:
	_results = result
	_totals = totals
	queue_redraw()


func has_weapon(slot: int) -> bool:
	return (_inventory & (1 << slot)) != 0


func show_weapon(gun: Pistol, strength: int) -> void:
	var inventory := 0
	for slot: int in Pistol.WEAPONS:
		if gun.owns(slot):
			inventory |= 1 << slot
	if gun.slot != _slot or strength != _strength or inventory != _inventory:
		_inventory = inventory
		_slot = gun.slot
		_strength = strength
		queue_redraw()


func set_water(value: int, pack: int) -> void:
	if visual_refill and value > _remaining:
		_message = ""
		_refill.filled(value - _remaining)
	_remaining = value
	_pack = pack
	queue_redraw()


func set_drowsiness(value: float, warning := false) -> void:
	_drowsiness = value
	_sleep_warning = warning
	queue_redraw()


## One entry per affected guard, after combining streams on the same target.
class GuardHits:
	var soaked: Array[String] = []
	var damp: Array[String] = []

	func add(species: String, sleeping: bool) -> void:
		if sleeping:
			soaked.append(species)
		else:
			damp.append(species)

	func is_empty() -> bool:
		return soaked.is_empty() and damp.is_empty()

	func summary() -> String:
		if soaked == ["Korrel", "Korrel"]:
			return "Two Korrels soaked!"
		if damp == ["Korrel", "Korrel"]:
			return "Two Korrels dampened"
		if soaked == ["Korrel"] and damp == ["Korrel"]:
			return "One soaked, one damp!"
		var notes: Array[String] = []
		if not soaked.is_empty():
			notes.append(" & ".join(soaked) + " soaked!")
		if not damp.is_empty():
			notes.append(" & ".join(damp) + " dampened")
		return "    ·    ".join(notes)


func soak_feedback(heads: int, bodies: int, report: GuardHits, multiplier: int,
		base_hit := false, interrupted := false) -> void:
	var zone := "Body hit"
	if base_hit:
		zone = "Base hit!   ×%d" % multiplier if bodies == 0 else "Base + body"
	elif heads > 0:
		zone = "Headshot!   ×%d" % multiplier if bodies == 0 else "Head + body"
	var result := report.summary()
	if interrupted:
		result = "Storm stopped!"
	elif report.soaked.is_empty() and report.damp == ["Korrel"]:
		result = "Korrel    ·    One more splash"
	feedback(zone + "    ·    " + result)
	_hit_tint = ACCENT if heads > 0 or base_hit else Color("72edff")


func interception(report: GuardHits) -> void:
	var note := "Sandball stopped!"
	if not report.is_empty():
		note += "    ·    " + report.summary()
	feedback(note)
	_hit_tint = Color("72edff")


func splash_feedback(report: GuardHits, disc_power: int) -> void:
	if not report.is_empty():
		feedback("Splash!    ·    " + report.summary())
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


func refill_feedback(message: String) -> void:
	if visual_refill:
		_refill.feedback(_remaining == CAPACITY)
	else:
		feedback(message)


func refill_hint() -> void:
	refill_feedback("Empty vat" if _near and _reserve == 0 else DIP_HINT)


func advance(delta: float, near_station: bool, dipped: bool, reserve: int) -> void:
	if visual_refill and _refill.advance(delta, near_station, dipped, reserve,
			_remaining < CAPACITY, _remaining + _pack == 0):
		queue_redraw()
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


func _label(x: float, y: float, words: String, px: int, color: Color,
		width := -1, align := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(x, y + 2), words, align, width, px, WELL)
	draw_string_outline(font, Vector2(x, y), words, align, width, px, 1, Color(color, 0.45))
	draw_string(font, Vector2(x, y), words, align, width, px, color)


func _meter(x: float, fraction: float, tint: Color, steps: int) -> void:
	draw_rect(Rect2(x - 2, 79, 184, 15), STEEL)
	draw_rect(Rect2(x - 2, 78, 184, 15), WELL)
	draw_rect(Rect2(x, 80, 180, 11), Color("243e51"))
	if fraction > 0:
		draw_rect(Rect2(x, 80, 180 * fraction, 11), tint)
		draw_rect(Rect2(x, 81, 180 * fraction, 3), tint.lightened(0.4))
	for i in range(1, steps):
		draw_rect(Rect2(x + i * 180.0 / steps, 80, 1, 11), Color(WELL, 0.55))


func _water(x: float) -> void:
	var p := Vector2(x + 42, 53)
	draw_circle(p, 19, Color("127ae0"), true, -1, true)
	draw_colored_polygon([p + Vector2(-16, -10), p + Vector2(0, -37), p + Vector2(16, -10)], WATER)
	draw_circle(p - Vector2(1, 3), 17.5, WATER, true, -1, true)
	draw_arc(p, 14.5, 0.3, 1.6, 14, Color("6deaff"), 3, true)
	draw_circle(p + Vector2(-7, -4), 4, Color.WHITE, true, -1, true)
	draw_circle(p + Vector2(-3, -12), 1.8, Color.WHITE, true, -1, true)
	_label(x + 76, 31, "WATER", 15, PAPER)
	_label(x + 71, 69, str(_remaining), 38, Color("55caff"), 46, HORIZONTAL_ALIGNMENT_RIGHT)
	_label(x + 121, 68, "/%d" % CAPACITY, 19, Color("afccdc"))
	if _pack > 0:
		_label(x + 163, 31, "PACK", 14, PACK)
		_label(x + 164, 62, "+%d" % _pack, 24, PACK)
		for i in Pistol.PACK_CAPACITY:
			draw_rect(Rect2(x + 163 + 7 * i, 67, 5, 5), PACK if i < _pack else WELL)
	_meter(x + 20, float(_remaining) / CAPACITY, WATER, CAPACITY)


func _shell() -> void:
	var shell: Color = SHELL_COLORS[_shield]
	var hinge := Vector2(271, 72)
	for i in range(-4, 5):
		var tip := hinge + Vector2.UP.rotated(i * 0.222) * (43.0 - absi(i) * 2)
		draw_line(hinge, tip, shell.darkened(0.42), 11, true)
		draw_circle(tip, 5.5, shell, true, -1, true)
		draw_line(hinge, tip, shell, 6, true)
		draw_arc(tip, 4, PI, TAU, 8, shell.lightened(0.48), 2, true)
	draw_circle(hinge, 6, shell.lightened(0.32), true, -1, true)
	_label(307, 31, "SHIELD", 15, PAPER)
	_label(307, 69, str(_shield), 38, shell.lightened(0.18), 66, HORIZONTAL_ALIGNMENT_CENTER)
	for i in 3:
		var pearl := Vector2(317 + i * 23, 85)
		draw_circle(pearl, 8, WELL, true, -1, true)
		draw_circle(pearl, 6, shell if i < _shield else STEEL, true, -1, true)
		draw_circle(pearl - Vector2(0.7, 1), 4.5, PAPER if i < _shield else WELL, true, -1, true)


func _rack() -> void:
	for i in NAMES.size():
		var x := 426 + 72 * i
		var selected := _slot == i + 1
		var owned := has_weapon(i + 1)
		draw_rect(Rect2(x, 15, 68, 51), ACCENT if selected else STEEL)
		draw_rect(Rect2(x + 2, 17, 64, 47), Color("235675") if selected else WELL)
		WeaponIcons.draw(self, Vector2(x + 9, 31), i + 1, owned)
		_label(x + 5, 33, str(i + 1), 15, ACCENT if selected else (PAPER if owned else Color("94aabd")))
	var soak := "SOAK  %d" % _strength
	if _slot == Pistol.LAUNCHER or _slot == Pistol.ROCKET:
		soak = "MAX  %d" % _strength
	elif _slot == Pistol.TWIN:
		soak = "SOAK  %d+%d" % [_strength, _strength]
	_label(426, 90, NAMES[_slot - 1], 19, PAPER)
	if _double > 0:
		_label(566, 90, "2×   %ds" % _double, 17, SLEEP, 148, HORIZONTAL_ALIGNMENT_CENTER)
	_label(724, 90, soak, 17, SLEEP if _double > 0 else ACCENT, 130, HORIZONTAL_ALIGNMENT_RIGHT)


func _sleep(x: float) -> void:
	Moon.draw(self, Vector2(x + 44, 46), _drowsiness)
	_label(x + 81, 31, "DROWSINESS", 15, PAPER)
	_label(x + 81, 69, "%d%%" % floori(_drowsiness), 38, SLEEP)
	_meter(x + 23, _drowsiness / 100.0, SLEEP, 4)


func _objective() -> void:
	var ink := PACK if _has_key else ACCENT
	var icon := Vector2(1123, 30)
	if _has_key:
		draw_line(icon + Vector2.LEFT * 10, icon + Vector2.RIGHT * 10, ink, 4, true)
		draw_polyline([icon + Vector2(1, -9), icon + Vector2(10, 0), icon + Vector2(1, 9)], ink, 4, true)
	else:
		draw_arc(icon + Vector2(5, -5), 6, 0, TAU, 24, ink, 3, true)
		draw_line(icon, icon + Vector2(-11, 11), ink, 3, true)
		draw_line(icon + Vector2(-9, 8), icon + Vector2(-5, 12), ink, 3, true)
	var stage := "LEVEL %d / 2" % trial_stage if trial_stage else trial_name
	if not level_code.is_empty():
		stage = "LEVEL " + level_code
	_label(1143, 35, "GATE OPEN" if _has_key else stage, 15, ink)
	draw_multiline_string(ThemeDB.fallback_font, Vector2(1104, 62), _goal,
			HORIZONTAL_ALIGNMENT_CENTER, 161, 19, 2, PAPER)


func _bar_top() -> float:
	return size.y - BAR_HEIGHT * minf(1.0, size.x / BAR_WIDTH)


func _gauges() -> void:
	var scale_factor := minf(1.0, size.x / BAR_WIDTH)
	var top := _bar_top()
	var offset := (size.x - BAR_WIDTH * scale_factor) * 0.5
	draw_rect(Rect2(0, top, size.x, size.y - top), INK)
	draw_rect(Rect2(0, top, size.x, 9 * scale_factor), WELL)
	draw_rect(Rect2(0, top + 2 * scale_factor, size.x, 4 * scale_factor), ACCENT)
	draw_rect(Rect2(0, top + 2 * scale_factor, size.x, scale_factor), PAPER)
	draw_rect(Rect2(0, size.y - 4 * scale_factor, size.x, 4 * scale_factor), WELL)
	draw_set_transform(Vector2(offset, top), 0, Vector2.ONE * scale_factor)
	var practice := _goal.is_empty()
	var dividers := [410, 870] if practice else [220, 410, 870, 1096]
	for x: int in dividers:
		draw_rect(Rect2(x - 2, 9, 4, 91), WELL)
		draw_rect(Rect2(x + 2, 9, 1, 91), STEEL)
		for y in [17, 92]:
			draw_circle(Vector2(x, y), 4.5, WELL, true, -1, true)
			draw_circle(Vector2(x, y), 2.6, Color("b58b53"), true, -1, true)
			draw_circle(Vector2(x, y - 1), 1.4, ACCENT, true, -1, true)
	_water(95 if practice else 0)
	_rack()
	_sleep(962 if practice else 870)
	if not practice:
		_shell()
		_objective()
	draw_set_transform(Vector2.ZERO)


func _percentage(count: int, total: int) -> String:
	return "%d%%" % floori(100.0 * count / total) if total else "—"


func _scorecard(center: Vector2) -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(INK, 0.48))
	var offer := not gear_summary.is_empty()
	var extra := 164 if offer else 0
	center.y -= extra * 0.5
	_panel(Rect2(center - Vector2(265, 201), Vector2(530, 402 + extra)))
	var font := ThemeDB.fallback_font
	var title := "T H E   C O U R T Y A R D" if trial_name == "COURTYARD" else trial_name
	if trial_stage:
		title = "1 / 2     ·     OPEN COURTYARD" if offer else "2 / 2     ·     COURTYARD CORNERS"
	elif not level_code.is_empty():
		title = "S A N D C A S T L E      ·      " + level_code
		if saved:
			title += "      ·      SAVED"
	_line(title, center.y - 150, 15, PACK if saved else ACCENT)
	_line("Trial complete" if trial_stage == 2 else result_title, center.y - 95, 40, PAPER)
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
	if not save_error.is_empty():
		var message := "Save failed" if save_error != "SAVE_STALE" else "Save changed in another session"
		_line(message, center.y + 131, 20, ACCENT)
		_line("T   Retry save      ·      Q   Quit without saving", center.y + 169, 18, PAPER)
	elif offer:
		_next_level(center)
	elif not level_code.is_empty():
		_line(gateway_news, center.y + 131, 19, PACK)
		_line("Enter   Hall      ·      R   Replay      ·      Q   Quit", center.y + 169, 18, PAPER)
	elif trial_stage == 2:
		_line("Enter   New run      ·      R   Replay      ·      Q   Quit", center.y + 162, 17, PAPER)
	else:
		_line("R   Play again      ·      Q   Quit", center.y + 162, 18, PAPER)


func _next_level(center: Vector2) -> void:
	var destination := "COURTYARD CORNERS" if next_level.is_empty() else "LEVEL " + next_level
	_line("NEXT    ·    " + destination, center.y + 152, 16, PACK)
	for i in 6:
		var origin := center + Vector2(-212 + 72 * i, 166)
		draw_rect(Rect2(origin, Vector2(64, 40)), WELL)
		if i + 1 == _slot:
			draw_rect(Rect2(origin, Vector2(64, 40)), ACCENT, false, 2)
		WeaponIcons.draw(self, origin + Vector2(5, 5), i + 1, has_weapon(i + 1))
	_line(gear_summary, center.y + 233, 16, PAPER)
	var advance := "Enter   Take gear      ·      P   Fresh pistol" if next_level.is_empty() else \
			"Enter   Continue      ·      H   Hall"
	_line(advance, center.y + 287, 21, ACCENT)
	_line("R   Replay      ·      Q   Quit", center.y + 328, 16, PAPER)


func difficulty_at(point: Vector2) -> int:
	var offset := point - (size * 0.5 - Vector2(0, 34))
	if difficulty < 0 or absf(offset.y) > 29 or absf(offset.x) > 272:
		return -1
	if absf(offset.x) > 224:
		return wrapi(difficulty + signi(int(offset.x)), 0, 3)
	return clampi(floori((offset.x + 219) / 146.0), 0, 2)


func _difficulty_row(at: Vector2) -> void:
	var modes := ["Easy", "Medium", "Hard"]
	var font := ThemeDB.fallback_font
	var start := at - Vector2(219, 24)
	var panel := StyleBoxFlat.new()
	panel.bg_color = WELL
	panel.set_corner_radius_all(14)
	draw_style_box(panel, Rect2(start - Vector2(5, 5), Vector2(448, 58)))
	for i in 3:
		var pos := start + Vector2(146 * i, 0)
		if i == difficulty:
			panel.bg_color = PACK
			draw_style_box(panel, Rect2(pos, Vector2(146, 48)))
		draw_string(font, pos + Vector2(0, 31), modes[i], HORIZONTAL_ALIGNMENT_CENTER,
				146, 21, INK if i == difficulty else PAPER)
	for side in [-1, 1]:
		var tip := at + Vector2(side * 255, 0)
		draw_polyline([tip + Vector2(-side * 11, -11), tip, tip + Vector2(-side * 11, 11)],
				ACCENT, 4, true)


func _draw() -> void:
	var center := size * 0.5
	if not _results.is_empty():
		_scorecard(center)
		return
	if paused:
		draw_rect(Rect2(Vector2.ZERO, size), Color(INK, 0.82))
		if difficulty >= 0:
			_line(trial_name, center.y - 159, 16, ACCENT)
			_line("Paused", center.y - 100, 46, PAPER)
			_difficulty_row(center - Vector2(0, 34))
			_line("WASD   Move     ·     Mouse   Look     ·     Shift   Run     ·     Space   Jump",
					center.y + 42, 18, PAPER)
			_line("Left click   Fire     ·     1   Pistol     ·     2   Blaster", center.y + 76, 18, PAPER)
			_line("Esc   Resume     ·     Q   Quit", center.y + 137, 20, ACCENT)
			return
		_line("C O U R T Y A R D", center.y - 100, 16, ACCENT)
		_line("Paused", center.y - 38, 48, PAPER)
		_line("WASD   Move     ·     Mouse   Look     ·     Shift   Run     ·     Space   Jump", center.y + 10, 18, PAPER)
		_line("Left click   Fire     ·     Aim into the barrel, then press E to refill", center.y + 44, 18, PAPER)
		if not _goal.is_empty():
			_line("1   Pistol        2   Blaster        3   Double barrel", center.y + 73, 18, PAPER)
			_line("4   Water bombs        5   Rotary (hold fire)        6   Water rockets", center.y + 100, 18, PAPER)
		var hall := "     ·     H for hall" if not level_code.is_empty() else ""
		_line("Click or press Esc to resume" + hall + "     ·     Q to quit", center.y + 149, 20, ACCENT)
		return
	_gauges()
	if _drowsiness >= 100:
		draw_rect(Rect2(Vector2.ZERO, size), Color(INK, 0.68))
		_line("You fell asleep", center.y - 15, 48, PAPER)
		var hall := "     ·     H for hall" if not level_code.is_empty() else ""
		_line("Press R to try again" + hall, center.y + 40, 22, SLEEP)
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
	if visual_refill and (_message.is_empty() or _dipped):
		var origin := Vector2(center.x, _bar_top() - 68)
		var scale_factor := minf(1.0, size.x / BAR_WIDTH)
		var meter := Vector2(center.x - 530 * scale_factor, _bar_top() + 49 * scale_factor)
		if _refill.draw(self, origin, meter, _slot, _reserve):
			return
	var prompt_y := _bar_top() - 48.0
	if not _message.is_empty():
		_badge(_message, prompt_y, tint if hit else PAPER)
	elif not visual_refill and _dipped:
		var amount := CAPACITY - _remaining
		if _reserve >= 0:
			amount = mini(amount, _reserve)
		var supply := "Unlimited" if _reserve < 0 else "%d in vat" % _reserve
		_badge("E   Refill +%d    ·    %s" % [amount, supply], prompt_y, PAPER)
	elif not visual_refill and _near and _reserve == 0:
		_badge("Empty vat", prompt_y, ACCENT)
	elif not visual_refill and _near and _remaining < CAPACITY:
		_badge("Aim down into the barrel", prompt_y, PAPER)
	elif _sleep_warning:
		_badge("Falling asleep!    ·    Find an energy drink", prompt_y, SLEEP)
	elif not visual_refill and _remaining == 0 and _pack == 0 and not _near:
		_badge("Find the water barrel", prompt_y, ACCENT)
	elif hints and visual_refill:
		_badge("Left click   Fire     ·     Esc   Controls", prompt_y, PAPER)
	elif hints:
		_badge("Left click   Fire     ·     Dip + E   Refill     ·     Esc   Controls", prompt_y, PAPER)
