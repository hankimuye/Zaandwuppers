extends Control
## Read-only feedback from the local session.
const Controls := preload("res://player/controls.gd")
const Hero := preload("res://player/hero.gd")
const Pistol := preload("res://player/water_pistol.gd")
const Sight := preload("res://player/rifle_sight.gd")
const WeaponIcons := preload("res://player/weapon_icons.gd")
const RefillCue := preload("res://player/refill_cue.gd")
const Moon := preload("res://player/sleep_moon.gd")
const BAR_WIDTH := 1280.0
const BAR_HEIGHT := 104.0
const WELL := Color("071925")
const STEEL := Color("37586b")
const NAMES := ["Water pistol", "Blaster", "Double barrel", "Water bombs", "Rotary gun", "Rockets", "Water rifle"]
const SHELL_COLORS := [Color("7598ac"), Color("45dfdc"), Color("ff8f82"), Color("ffbd58")]
const INK := Color("102b38")
const PAPER := Color("fff7db")
const ACCENT := Color("ffcd69")
const WATER := Color("38abff")
const PACK := Color("5ce7d4")
const SLEEP := Color("c6afff")
const TRACK := Color("456072")
const DIP_HINT := "Dip the nozzle in the barrel first"

var hero: Hero:
	set(value):
		hero = value
		queue_redraw()
var can_return := false
var hints := true:
	set(value):
		if hints != value:
			hints = value
			queue_redraw()
var paused := false:
	set(value):
		paused = value
		queue_redraw()
var _bubble_time := 0.0
var _air := 1.0
var _submerged := false
var _swimming := false
var _capacity := Pistol.CAPACITY
var _remaining := Pistol.CAPACITY
var _pack := 0
var zoomed := false:
	set(value):
		if zoomed != value:
			zoomed = value
			queue_redraw()
var rifle_time := 0.0:
	set(value):
		if rifle_time != value:
			rifle_time = value
			queue_redraw()
var _slot := Pistol.STARTER
var _shot_cost := 1
var _inventory := 1 << Pistol.STARTER
var _strength := 0
var defeat_title := "You fell asleep"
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
var _lever_hint := ""
var lever_prompt := "":
	set(value):
		if value != lever_prompt:
			lever_prompt = value
			queue_redraw()
var _goal := ""
var _exit_ready := false
var _has_first := false
var _guardian := ""
var _guard_strength := 0.0
var _results := {}
var _totals := {}
var difficulty := -1
var trial_stage := 0
var gear_summary := ""
var level_code := ""
@export var visual_refill := false
var _refill := RefillCue.new()
@export var trial_name := "COURTYARD"
@export var second_hint := ""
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


func show_air(fraction: float, below: bool, swimming: bool) -> void:
	if _air != fraction or _submerged != below or _swimming != swimming:
		_air = fraction
		_submerged = below
		_swimming = swimming
		queue_redraw()


func show_goal(exit_ready: bool, has_first := false, lever_hint := "") -> void:
	if _lever_hint != lever_hint or _goal.is_empty() or exit_ready != _exit_ready or has_first != _has_first:
		_exit_ready = exit_ready
		_has_first = has_first
		_lever_hint = lever_hint
		_goal = exit_hint if exit_ready else (second_hint if has_first else key_hint)
		if not lever_hint.is_empty():
			_goal = lever_hint
		queue_redraw()


func show_guardian(title: String, strength: float) -> void:
	if _guard_strength != strength or _guardian != title:
		_guardian = title
		_guard_strength = strength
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
	var cost := gun.shot_cost()
	if gun.slot != _slot or strength != _strength or inventory != _inventory or cost != _shot_cost:
		_inventory = inventory
		_shot_cost = cost
		_slot = gun.slot
		_strength = strength
		queue_redraw()


func set_capacity(amount: int) -> void:
	# Initialise both before restoring gear so spawning cannot play a refill.
	_capacity = amount
	_remaining = amount


func set_water(value: int, pack: int) -> void:
	if visual_refill and value > _remaining and not _swimming:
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
	var deflected := false

	func add(species: String, sleeping: bool, armoured := false) -> void:
		if armoured:
			deflected = true
		elif sleeping:
			soaked.append(species)
		else:
			damp.append(species)

	func is_empty() -> bool:
		return soaked.is_empty() and damp.is_empty() and not deflected

	func only_deflected() -> bool:
		return deflected and soaked.is_empty() and damp.is_empty()

	func summary() -> String:
		if only_deflected():
			return "Deflected!"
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
		base_hit := false, interrupted := false, belly := false) -> void:
	if report.only_deflected():
		feedback(report.summary())
		return
	var zone := "Body hit"
	if base_hit:
		zone = "Base hit!   ×%d" % multiplier if bodies == 0 else "Base + body"
	elif belly:
		zone = "Belly hit!   ×%d" % multiplier if bodies == 0 else "Belly + body"
	elif heads > 0:
		zone = "Headshot!   ×%d" % multiplier if bodies == 0 else "Head + body"
	var result := report.summary()
	if interrupted:
		result = "Storm stopped!"
	feedback(zone + "    ·    " + result)
	_hit_tint = ACCENT if heads > 0 or base_hit or belly else Color("72edff")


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
		_refill.feedback(_remaining == _capacity)
	else:
		feedback(message)


func refill_hint() -> void:
	refill_feedback("Empty vat" if _near and _reserve == 0 else DIP_HINT)


func advance(delta: float, near_station: bool, dipped: bool, reserve: int) -> void:
	if _submerged:
		_bubble_time += delta
		queue_redraw()
	if visual_refill and _refill.advance(delta, near_station, dipped, reserve,
			_remaining < _capacity, _remaining + _pack == 0):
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


func _bubbles() -> void:
	for i in 12:
		var age := fmod(_bubble_time * (0.25 + 0.024 * (i % 5)) + i * 0.38, 1.0)
		var drift := 0.05 + 0.035 * (i % 6) + sin(i + age * 10) * 0.016
		var point := Vector2(size.x * (drift if i % 2 else 1.0 - drift), _bar_top() * (1.0 - age))
		var radius := 2.0 + (i % 4) + age * 3.0
		draw_circle(point, radius, Color(PACK, sin(age * PI) * 0.52), false, 1.0, true)
		draw_arc(point, radius * 0.7, 3.6, 4.7, 6, Color(PAPER, sin(age * PI) * 0.76), 1.5, true)


func _breath() -> void:
	var color := PACK
	if _air < 0.25:
		color = ACCENT.lerp(Color("ff645a"), 0.5 + 0.5 * sin(_bubble_time * 9))
	_panel(Rect2(7, -50, 206, 44))
	_label(20, -22, "AIR", 17, color)
	for i in 10:
		var point := Vector2(68 + 14 * i, -28)
		draw_circle(point, 5.5, STEEL, true, -1, true)
		var amount := clampf(_air * 10.0 - i, 0.0, 1.0)
		if amount > 0.0:
			draw_circle(point, 5.5 * sqrt(amount), color, true, -1, true)
			draw_circle(point - Vector2(1.5, 1.5), 1.6, PAPER, true, -1, true)


func _water(x: float) -> void:
	var p := Vector2(x + 42, 53)
	draw_circle(p, 19, Color("127ae0"), true, -1, true)
	draw_colored_polygon([p + Vector2(-16, -10), p + Vector2(0, -37), p + Vector2(16, -10)], WATER)
	draw_circle(p - Vector2(1, 3), 17.5, WATER, true, -1, true)
	draw_arc(p, 14.5, 0.3, 1.6, 14, Color("6deaff"), 3, true)
	draw_circle(p + Vector2(-7, -4), 4, Color.WHITE, true, -1, true)
	draw_circle(p + Vector2(-3, -12), 1.8, Color.WHITE, true, -1, true)
	_label(x + 76, 31, "WATER", 15, PAPER)
	if _swimming and _remaining < _capacity:
		_label(x + 136, 33, "+", 24, PACK)
	_label(x + 71, 69, str(_remaining), 38, Color("55caff"), 46, HORIZONTAL_ALIGNMENT_RIGHT)
	_label(x + 121, 68, "/%d" % _capacity, 19, Color("afccdc"))
	if _pack > 0:
		_label(x + 163, 31, "PACK", 14, PACK)
		_label(x + 164, 62, "+%d" % _pack, 24, PACK)
		for i in Pistol.PACK_CAPACITY:
			draw_rect(Rect2(x + 163 + 7 * i, 67, 5, 5), PACK if i < _pack else WELL)
	_meter(x + 20, float(_remaining) / _capacity, WATER, _capacity)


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


func shots_left() -> int:
	return floori(float(_remaining + _pack) / _shot_cost)


func _rack() -> void:
	for i in NAMES.size():
		var x := 426 + 62 * i
		var selected := _slot == i + 1
		var owned := has_weapon(i + 1)
		draw_rect(Rect2(x, 15, 58, 51), ACCENT if selected else STEEL)
		draw_rect(Rect2(x + 2, 17, 54, 47), Color("235675") if selected else WELL)
		WeaponIcons.draw(self, Vector2(x + 2, 32), i + 1, owned)
		_label(x + 5, 33, str(i + 1), 15, ACCENT if selected else (PAPER if owned else Color("94aabd")))
		if selected and (_capacity == Pistol.LARGE_CAPACITY or _slot == Pistol.RIFLE):
			var shots := shots_left()
			_label(x + 16, 31, "×%d" % shots, 15, WATER if shots else ACCENT, 38, HORIZONTAL_ALIGNMENT_RIGHT)
	var soak := "SOAK  %d" % _strength
	if _slot == Pistol.LAUNCHER or _slot == Pistol.ROCKET:
		soak = "MAX  %d" % _strength
	elif _slot == Pistol.TWIN:
		soak = "SOAK  %d+%d" % [_strength, _strength]
	_label(426, 90, NAMES[_slot - 1], 19, PAPER)
	if _double > 0:
		_label(566, 90, "2×   %ds" % _double, 17, SLEEP, 148, HORIZONTAL_ALIGNMENT_CENTER)
	_label(724, 90, soak, 17, SLEEP if _double > 0 else ACCENT, 130, HORIZONTAL_ALIGNMENT_RIGHT)


func _portrait(profile: Hero, rect: Rect2, selected := true) -> void:
	draw_rect(rect.grow(4), WELL)
	draw_rect(rect.grow(2), ACCENT if selected else STEEL)
	draw_texture_rect(profile.portrait, rect, false, Color.WHITE if selected else Color(0.55, 0.65, 0.74))


func _sleep(x: float) -> void:
	if hero and not _goal.is_empty():
		_portrait(hero, Rect2(x + 15, 17, 56, 56))
		Moon.draw(self, Vector2(x + 196, 54), _drowsiness, 0.62)
	else:
		Moon.draw(self, Vector2(x + 44, 46), _drowsiness)
	_label(x + 81, 31, "DROWSINESS", 15, PAPER)
	_label(x + 81, 69, "%d%%" % floori(_drowsiness), 38, SLEEP)
	_meter(x + 23, _drowsiness / 100.0, SLEEP, 4)


func _objective() -> void:
	if _guard_strength > 0.0:
		_label(1104, 44, _guardian.to_upper(), 18, ACCENT, 161, HORIZONTAL_ALIGNMENT_CENTER)
		for i in 12:
			var x := 1108 + 13 * i
			var filled := clampf(12 * _guard_strength - i, 0.0, 1.0)
			draw_rect(Rect2(x, 58, 11, 15), STEEL)
			draw_rect(Rect2(x, 58, 11 * filled, 15), ACCENT)
			draw_rect(Rect2(x, 58, 11 * filled, 3), PAPER)
		return
	var ink := PACK if _exit_ready else (WATER if _has_first else ACCENT)
	var icon := Vector2(1123, 30)
	if _exit_ready:
		# An open arch echoes the current hall without implying a turn to the right.
		draw_arc(icon, 8, PI, TAU, 18, ink, 3, true)
		for side in [-1, 1]:
			var post := icon + Vector2(side * 8, 0)
			draw_line(post, post + Vector2.DOWN * 10, ink, 3, true)
	elif not _lever_hint.is_empty():
		draw_rect(Rect2(icon + Vector2(-11, 6), Vector2(22, 5)), ink)
		draw_line(icon + Vector2(0, 8), icon + Vector2(6, -7), ink, 4, true)
		draw_circle(icon + Vector2(6, -7), 5, ink)
	else:
		var edges := 4 if _has_first else 24
		draw_arc(icon + Vector2(5, -5), 6, 0, TAU, edges + 1, ink, 3, true)
		draw_line(icon, icon + Vector2(-11, 11), ink, 3, true)
		draw_line(icon + Vector2(-9, 8), icon + Vector2(-5, 12), ink, 3, true)
	var stage := "LEVEL %d / 2" % trial_stage if trial_stage else trial_name
	if not level_code.is_empty():
		stage = "LEVEL " + level_code
	var title := "GATE OPEN" if _exit_ready else stage
	var font_size := 15
	# Standalone level names share the same space as the short campaign code.
	while font_size > 11 and ThemeDB.fallback_font.get_string_size(title,
			HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > 125:
		font_size -= 1
	_label(1143, 35, title, font_size, ink)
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
	if _submerged or _air < 1:
		_breath()
	var practice := _goal.is_empty()
	var dividers := [410, 870] if practice else [220, 410, 870, 1096]
	for x: int in dividers:
		draw_rect(Rect2(x - 2, 9, 4, 91), WELL)
		draw_rect(Rect2(x + 2, 9, 1, 91), STEEL)
		for y in [17, 92]:
			draw_circle(Vector2(x, y), 4.5, WELL, true, -1, true)
			draw_circle(Vector2(x, y), 2.6, Color("b58b53"), true, -1, true)
			draw_circle(Vector2(x, y - 1), 1.4, ACCENT, true, -1, true)
	if practice and hero:
		_portrait(hero, Rect2(19, 19, 68, 68))
	_water(95 if practice else 0)
	_rack()
	_sleep(962 if practice else 870)
	if not practice:
		_shell()
		_objective()
	draw_set_transform(Vector2.ZERO)


func _percentage(count: int, total: int) -> String:
	return "%d%%" % floori(100.0 * count / total) if total else "—"


func _menu_hint() -> String:
	if not can_return:
		return ""
	return "     ·     " + ("View" if Controls.controller else "M") + "   Main menu"


func _hall_hint() -> String:
	if level_code.is_empty():
		return ""
	return "     ·     " + ("B" if Controls.controller else "H") + "   Courtyard"


func _replay_hint() -> String:
	var hint := Controls.binding(&"retry") + "   Replay"
	return hint + (_menu_hint() if can_return else "     ·     Q   Quit")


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
		_line(("X" if Controls.controller else "T") + "   Retry save      ·      Q   Quit without saving",
				center.y + 169, 18, PAPER)
	elif offer:
		_next_level(center)
	elif not level_code.is_empty():
		_line(gateway_news, center.y + 131, 19, PACK)
		_line(("A" if Controls.controller else "Enter") + "   Hall      ·      " + _replay_hint(),
				center.y + 169, 18, PAPER)
	elif trial_stage == 2:
		_line("Enter   New run      ·      " + _replay_hint(), center.y + 162, 17, PAPER)
	else:
		_line(_replay_hint(), center.y + 162, 18, PAPER)


func _next_level(center: Vector2) -> void:
	var destination := "COURTYARD CORNERS" if next_level.is_empty() else "LEVEL " + next_level
	_line("NEXT    ·    " + destination, center.y + 152, 16, PACK)
	for i in NAMES.size():
		var origin := center + Vector2(-248 + 72 * i, 166)
		draw_rect(Rect2(origin, Vector2(64, 40)), WELL)
		if i + 1 == _slot:
			draw_rect(Rect2(origin, Vector2(64, 40)), ACCENT, false, 2)
		WeaponIcons.draw(self, origin + Vector2(5, 5), i + 1, has_weapon(i + 1))
	_line(gear_summary, center.y + 233, 16, PAPER)
	var advance := "Enter   Take gear      ·      P   Fresh pistol" if next_level.is_empty() else \
			("A   Continue      ·      B   Hall" if Controls.controller else "Enter   Continue      ·      H   Hall")
	_line(advance, center.y + 287, 21, ACCENT)
	_line(_replay_hint(), center.y + 328, 16, PAPER)


func _pause_view(center: Vector2) -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(INK, 0.62))
	_panel(Rect2(center - Vector2(394, 224), Vector2(788, 448)))
	var heading := trial_name
	if hero:
		heading += "    ·    " + hero.display_name.to_upper()
	if difficulty >= 0:
		heading += "    ·    " + ["Easy", "Medium", "Hard"][difficulty] + " locked"
	_line(heading, center.y - 175, 16, PACK)
	_line("Paused", center.y - 113, 48, PAPER)
	var movement := "Left stick   Move    ·    Right stick   Look"
	if not Controls.controller:
		movement = "%s %s %s %s   Move    ·    Mouse   Look" % [
				Controls.keycap(&"move_forward"), Controls.keycap(&"move_left"),
				Controls.keycap(&"move_back"), Controls.keycap(&"move_right")]
	_line(movement, center.y - 56, 20, PAPER)
	_line("%s   Run    ·    %s   Jump / Surface    ·    %s   Crawl / Dive" % [
			Controls.binding(&"run"), Controls.binding(&"jump"), Controls.binding(&"crawl")],
			center.y - 16, 19, PAPER)
	_line("%s   Fire    ·    %s   Use / Refill    ·    %s   %s" % [Controls.keycap(&"fire"),
			Controls.keycap(&"use"), Controls.keycap(&"zoom"), Controls.label(&"zoom")],
			center.y + 24, 19, PAPER)
	if not _goal.is_empty():
		var selection := ""
		if Controls.controller:
			selection = Controls.binding(&"previous_weapon") + " / " + Controls.binding(&"next_weapon")
		else:
			for i in range(1, NAMES.size()+1):
				selection += Controls.keycap("weapon_%d" % i) + " "
		_line(selection + "   Weapons    ·    " + Controls.binding(&"retry") + "   Retry",
				center.y + 64, 18, PACK)
	draw_line(center + Vector2(-313, 96), center + Vector2(313, 96), TRACK, 2)
	_line(Controls.keycap(&"pause") + "   Resume" + _hall_hint() + _menu_hint(),
			center.y + 142, 20, ACCENT)
	_line("Q   Quit", center.y + 181, 16, PAPER)


func _draw() -> void:
	var center := size * 0.5
	if not _results.is_empty():
		_scorecard(center)
		return
	if paused:
		_pause_view(center)
		return
	if _submerged:
		_bubbles()
	if zoomed:
		Sight.draw(self, center, _bar_top(), Controls.SCOPE_POWER)
	_gauges()
	if _drowsiness >= 100:
		draw_rect(Rect2(Vector2.ZERO, size), Color(INK, 0.68))
		_line(defeat_title, center.y - 15, 48, PAPER)
		_line(Controls.binding(&"retry") + "   Try again" + _hall_hint() + _menu_hint(),
				center.y + 40, 22, SLEEP)
		return
	var practice_hit := _message.begins_with("Hit!")
	var guard_hit := _hit_tint.a > 0.0 and not _message.is_empty()
	var hit := practice_hit or guard_hit
	var tint := _hit_tint if guard_hit else ACCENT
	if _slot == Pistol.RIFLE and rifle_time > 0.0:
		Sight.reload_arc(self, center, 1.0 - rifle_time / Pistol.RIFLE_INTERVAL)
	for i in (0 if zoomed and not hit else 4):
		var axis := Vector2.RIGHT.rotated(PI * (i * 0.5 + (0.25 if hit else 0.0)))
		var a := center + axis * 7
		var b := center + axis * (19 if hit else 13)
		draw_line(a, b, INK, 4.0, true)
		draw_line(a, b, tint if hit else Color.WHITE, 2.0, true)
	draw_circle(center, 2.5 if zoomed else 3.0, INK, true, -1, true)
	draw_circle(center, 1.6 if zoomed else 1.8, ACCENT if zoomed else Color.WHITE, true, -1, true)
	if not lever_prompt.is_empty():
		_badge(lever_prompt, _bar_top() - 48.0, ACCENT)
		return
	if visual_refill and not _swimming and (_message.is_empty() or _dipped):
		var origin := Vector2(center.x, _bar_top() - 68)
		var scale_factor := minf(1.0, size.x / BAR_WIDTH)
		var meter := Vector2(center.x - 530 * scale_factor, _bar_top() + 49 * scale_factor)
		if _refill.draw(self, origin, meter, _slot, _reserve):
			return
	var prompt_y := _bar_top() - 48.0
	if not _message.is_empty():
		_badge(_message, prompt_y, tint if hit else PAPER)
	elif not visual_refill and _dipped:
		var amount := _capacity - _remaining
		if _reserve >= 0:
			amount = mini(amount, _reserve)
		var supply := "Unlimited" if _reserve < 0 else "%d in vat" % _reserve
		_badge("%s   Refill +%d    ·    %s" % [Controls.binding(&"use"), amount, supply], prompt_y, PAPER)
	elif not visual_refill and _near and _reserve == 0:
		_badge("Empty vat", prompt_y, ACCENT)
	elif not visual_refill and _near and _remaining < _capacity:
		_badge("Aim down into the barrel", prompt_y, PAPER)
	elif _sleep_warning:
		_badge("Falling asleep!    ·    Find an energy drink", prompt_y, SLEEP)
	elif not visual_refill and _remaining == 0 and _pack == 0 and not _near:
		_badge("Find the water barrel", prompt_y, ACCENT)
	elif hints and visual_refill and not _goal.is_empty():
		_badge("%s   Fire     ·     %s   Controls" % [Controls.binding(&"fire"),
				Controls.keycap(&"pause")], prompt_y, PAPER)
	elif hints and not visual_refill:
		_badge("%s   Fire     ·     Dip + %s   Refill     ·     %s   Controls" % [
				Controls.binding(&"fire"), Controls.binding(&"use"), Controls.keycap(&"pause")], prompt_y, PAPER)
