extends BaseButton
## The same focus ring follows the mouse, arrow keys and gamepad.
enum Kind { COMMAND, HERO, ROW, BINDING, ACTION, AVATAR, STEP }
const INK := Color("06192c")
const WELL := Color("0d304b")
const CREAM := Color("fff5d6")
const GOLD := Color("ffc443")
const FOAM := Color("84e7ee")
var kind := Kind.ACTION
var caption := ""
var detail := ""
var portrait: Texture2D
var crop := Rect2()
var active := false
var danger := false


func _ready() -> void:
	focus_mode = Control.FOCUS_ALL
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	accessibility_name = caption + " " + detail
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and not event.relative.is_zero_approx() and not has_focus():
		grab_focus()


func _plate(tint: Color, lift: float) -> void:
	var w := size.x
	var h := size.y
	var edge := minf(13.0, h * 0.18)
	draw_colored_polygon([Vector2(edge, lift), Vector2(w, lift), Vector2(w - edge, h + lift),
			Vector2(0, h + lift)], tint)


func _type(words: String, at: Vector2, width: float, px: int, tint: Color,
		align := HORIZONTAL_ALIGNMENT_LEFT, weight := 0) -> void:
	var font := ThemeDB.fallback_font
	while px > 12 and font.get_string_size(words, align, -1, px).x > width:
		px -= 1
	if weight:
		draw_string_outline(font, at, words, align, width, px, weight, tint)
	draw_string(font, at, words, align, width, px, tint)


func _draw() -> void:
	var focus := has_focus() and not disabled
	var accent := Color("ff896b") if danger else GOLD
	var w := size.x
	var h := size.y
	var mid := h * 0.5
	if kind == Kind.STEP:
		var centre := size * 0.5
		var direction := 1.0 if caption == "Next" else -1.0
		draw_circle(centre, 28, accent if focus else WELL, true, -1, true)
		draw_circle(centre, 28, CREAM if focus else Color("4c92a9"), false, 2, true)
		draw_polyline([centre + Vector2(-5*direction, -11), centre + Vector2(6*direction, 0),
				centre + Vector2(-5*direction, 11)], INK if focus else FOAM, 4, true)
		return
	if kind == Kind.HERO or kind == Kind.AVATAR:
		var frame := Rect2(Vector2.ZERO, size)
		draw_rect(frame.grow(6.0), INK)
		var lan := kind == Kind.AVATAR
		if lan:
			draw_rect(frame, Color("174b64") if active else WELL)
		else:
			draw_texture_rect_region(portrait, frame, crop, Color.WHITE if focus or active else Color("bbcedc"))
		var band := 40 if lan else 66
		draw_rect(Rect2(0, h-band, w, band), accent if focus else (FOAM if active else INK))
		_type(caption, Vector2(0, h-(12 if lan else 21)), w, 21 if lan else 33,
				INK if focus or active else CREAM, HORIZONTAL_ALIGNMENT_CENTER, 1)
		draw_rect(frame, accent if focus else (FOAM if active else Color("54819c")), false, 5 if focus else 2)
		if active:
			draw_circle(Vector2(24, 24), 16, INK)
			draw_polyline([Vector2(16, 24), Vector2(22, 30), Vector2(32, 18)], FOAM, 3, true)
		return
	if kind == Kind.COMMAND:
		if focus:
			_plate(Color("b75019"), 5)
			_plate(accent, 0)
			draw_line(Vector2(17, 2), Vector2(w-5, 2), Color("ffed95"), 3)
		else:
			draw_line(Vector2(28, h), Vector2(w-24, h), Color("49738b88"), 1.5)
		var x := 31 if focus else 20
		_mark(Vector2(x+13, mid), INK if focus else FOAM)
		_type(caption, Vector2(x+51, mid+12), w-x-65, 34, INK if focus else CREAM,
				HORIZONTAL_ALIGNMENT_LEFT, 1)
		return
	var box := Rect2(Vector2.ZERO, size)
	var face := (Color("174b64") if active else WELL) if not focus else accent
	draw_rect(box, face)
	draw_rect(box, Color("fff0ac") if focus else (FOAM if active else Color("37617a")), false, 2)
	var color := INK if focus else (Color("ffb29c") if danger else CREAM)
	if kind == Kind.ROW:
		if portrait:
			draw_texture_rect(portrait, Rect2(12, 12, h-24, h-24), false)
		else:
			_mark(Vector2(h * 0.5, mid), color)
		_type(caption, Vector2(h, mid-5), w-h-16, 25, color, HORIZONTAL_ALIGNMENT_LEFT, 1)
		_type(detail, Vector2(h, mid+24), w-h-16, 18, INK if focus else FOAM)
	elif kind == Kind.BINDING:
		_type(caption, Vector2(16, mid+7), w-174, 19, color)
		_type(detail, Vector2(w-161, mid+7), 145, 19, INK if focus else FOAM, HORIZONTAL_ALIGNMENT_RIGHT, 1)
	else:
		_type(caption, Vector2(0, mid+8), w, 21, color, HORIZONTAL_ALIGNMENT_CENTER, 1)


# The main actions each have a separate mark.
func _mark(p: Vector2, color: Color) -> void:
	draw_set_transform(p)
	match name:
		&"NewGame":
			draw_arc(Vector2.ZERO, 12, 0, TAU, 40, color, 3, true)
			draw_circle(Vector2.ZERO, 2.5, color)
			for axis: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
				draw_line(8 * axis, 18 * axis, color, 3, true)
		&"Deathmatch":
			for side in [-1, 1]:
				var x: int = 9 * side
				draw_arc(Vector2(x, -6), 5, 0, TAU, 28, color, 2.5, true)
				draw_arc(Vector2(x, 12), 7, PI, TAU, 24, color, 2.5, true)
		&"Settings":
			for i in 3:
				var y := (i-1) * 11
				var x := [-6, 6, -2][i] as int
				draw_line(Vector2(-16, y), Vector2(16, y), color, 2.5, true)
				draw_circle(Vector2(x, y), 4, color, true, -1, true)
		&"About":
			draw_arc(Vector2.ZERO, 15, 0, TAU, 44, color, 2.6, true)
			draw_circle(Vector2(0, -7), 2.3, color)
			draw_line(Vector2(0, -2), Vector2(0, 9), color, 4)
		&"Quit":
			draw_arc(Vector2.ZERO, 14, -PI * 0.32, PI * 1.32, 40, color, 3, true)
			draw_line(Vector2(0, -17), Vector2(0, 1), color, 3.5, true)
		_:
			draw_polyline([Vector2(-15, 11), Vector2(-15, -12), Vector2(-5, -12),
					Vector2(0, -7), Vector2(14, -7), Vector2(14, -2)], color, 2.6, true)
			draw_polyline([Vector2(-15, 11), Vector2(-11, -2), Vector2(18, -2),
					Vector2(14, 11), Vector2(-15, 11)], color, 2.6, true)
	draw_set_transform(Vector2.ZERO)
