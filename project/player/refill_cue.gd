extends RefCounted
## Read-only pictograms. Contact and the water transfer come from the session.
const Icons := preload("res://player/weapon_icons.gd")
const Controls := preload("res://player/controls.gd")
const INK := Color("071925")
const WATER := Color("38abff")
const FOAM := Color("78efff")
const GOLD := Color("ffcd69")
const MINT := Color("5ce7d4")
enum { NONE, FIND, DRY, DIP, PRESS, FILLED, FULL }

var _mode := NONE
var _age := 0.0
var _flash := 0.0
var _gain := 0  # -1 prompts a search, 0 means full, positive values confirm a transfer.


func feedback(full: bool) -> void:
	_flash = 0.85
	_gain = 0 if full else -1


func filled(units: int) -> void:
	_flash = 0.92
	_gain = units


func advance(delta: float, near: bool, dipped: bool, reserve: int, needs_water: bool,
		empty: bool) -> bool:
	var next := NONE
	_flash = maxf(0.0, _flash - delta)
	if dipped and reserve != 0 and needs_water:
		next = PRESS
	elif _flash > 0 and _gain >= 0:
		next = FILLED if _gain > 0 else FULL
	elif near and needs_water:
		next = DRY if reserve == 0 else DIP
	elif empty or (_flash > 0 and _gain < 0):
		next = FIND
	var redraw := next != NONE or next != _mode
	_age = _age + delta if next == _mode else 0.0
	_mode = next
	return redraw


func _drop(c: CanvasItem, at: Vector2, radius: float) -> void:
	c.draw_circle(at, radius + 1.5, INK, true, -1, true)
	c.draw_circle(at, radius, WATER, true, -1, true)
	c.draw_colored_polygon([at + Vector2(-0.9, -0.4) * radius, at + Vector2(0, -2.0) * radius,
			at + Vector2(0.9, -0.4) * radius], WATER)
	c.draw_circle(at - Vector2.ONE * radius * 0.25, radius * 0.32, Color.WHITE, true, -1, true)


func _barrel(c: CanvasItem, reserve: int) -> void:
	# Coordinate origin is the centre of the water surface.
	c.draw_colored_polygon([Vector2(-29, 0), Vector2(29, 0), Vector2(25, 41),
			Vector2(-25, 41)], Color("b76b37"))
	for i in range(-2, 3):
		c.draw_line(Vector2(i * 11, 1), Vector2(i * 10, 40), Color("ea9f51"), 7, true)
	for y in [6, 36]:
		c.draw_rect(Rect2(-29, y - 3, 58, 6), INK)
		c.draw_rect(Rect2(-29, y - 3, 58, 1), GOLD)
	c.draw_rect(Rect2(-30, -5, 60, 9), GOLD)
	c.draw_rect(Rect2(-27, -4, 54, 7), INK if reserve == 0 else WATER)
	if reserve != 0:
		c.draw_rect(Rect2(-25, -3, 50, 2), FOAM)
	c.draw_circle(Vector2(0, 21), 14, INK, true, -1, true)
	if reserve < 0:
		_drop(c, Vector2(0, 24), 6)
	else:
		c.draw_string(ThemeDB.fallback_font, Vector2(-15, 27), str(reserve),
				HORIZONTAL_ALIGNMENT_CENTER, 30, 17, Color.WHITE)


func draw(c: Control, origin: Vector2, meter: Vector2, slot: int, reserve: int) -> bool:
	if _mode == NONE:
		return false
	var pulse := 0.5 - 0.5 * cos(_age * TAU)
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color("102b38ed")
	panel.set_corner_radius_all(15)
	var aiming := _mode in [DIP, PRESS]
	var width := 172 if aiming or _mode == FILLED else 136
	var height := 110 if aiming else 70
	origin.y += (110 - height) * 0.5
	c.draw_set_transform(origin)
	c.draw_style_box(panel, Rect2(-width * 0.5, -height * 0.5, width, height))
	var action := origin + Vector2(32 - width * 0.5, 0)
	var at := action + Vector2(58, 4 if aiming else -18)
	c.draw_set_transform(at)
	_barrel(c, -1 if _mode == FIND else reserve)
	if aiming:
		# Animate the current weapon into the opening. Only real contact enables refill.
		var lower := 1.0 if _mode == PRESS else smoothstep(0.1, 0.8, pulse)
		var tip := at + Vector2(1, lerpf(-25, 0, lower))
		c.draw_set_transform(tip, -0.35 - 0.51 * lower, Vector2.ONE * (1.45 if slot == 1 else 1.25))
		Icons.draw(c, Vector2(-5, -11), slot, true)
		c.draw_set_transform(at)
		if lower > 0.86:
			c.draw_line(Vector2(-21, 1), Vector2(17, 1), FOAM, 3, true)
			for i in 3:
				var t := fmod(_age * 1.6 + i / 3.0, 1.0)
				_drop(c, Vector2(-9 - 17 * t, -4 - 26 * t), 3.8 - 1.6 * t)
	c.draw_set_transform(action)
	match _mode:
		DIP:
			_drop(c, Vector2(0, lerpf(-10.0, 9.0, pulse)), 10)
		PRESS:
			panel.set_corner_radius_all(7)
			panel.bg_color = Color("b56828")
			c.draw_style_box(panel, Rect2(-21, -20, 42, 46))
			panel.bg_color = GOLD.lerp(Color.WHITE, pulse)
			c.draw_style_box(panel, Rect2(-21, -22 + 5 * pulse, 42, 42))
			var cap := Controls.keycap(&"use")
			var px := clampi(floori(54.0 / cap.length()), 9, 30)
			c.draw_string(ThemeDB.fallback_font, Vector2(-21, px * 0.3 + 5 * pulse),
					cap, HORIZONTAL_ALIGNMENT_CENTER, 42, px, INK)
		FIND:
			_drop(c, Vector2(0, 6), 11)
		DRY:
			for side in [-1, 1]:
				c.draw_line(Vector2(-11, 11 * side), Vector2(11, -11 * side), Color("ff9173"), 6, true)
		FULL, FILLED:
			c.draw_polyline([Vector2(-13, 1), Vector2(-3, 10), Vector2(14, -11)], MINT, 6, true)
	c.draw_set_transform(Vector2.ZERO)
	if _mode == FILLED:
		c.draw_string(ThemeDB.fallback_font, origin + Vector2(33, 7), "+%d" % _gain,
				HORIZONTAL_ALIGNMENT_CENTER, 50, 22, FOAM)
		for i in 4:
			var t := clampf((_age - i * 0.078) / 0.65, 0.0, 1.0)
			if t > 0 and t < 1:
				_drop(c, at.lerp(meter, t) + Vector2.UP * sin(t * PI) * 84, 7)
	return true
