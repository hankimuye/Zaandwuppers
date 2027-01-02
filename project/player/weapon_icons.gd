extends RefCounted
## A 54 × 30 side view of each water gun. The dim rack uses the same contours.
const INK := Color("061928")
const SHELL := Color("fff0cb")
const WATER := Color("18dbea")
const BLUE := Color("188de8")
const ORANGE := Color("ff7924")
const GOLD := Color("ffd350")
const TEAL := Color("00aba9")
const VIOLET := Color("9858ed")
const LIME := Color("a5df1a")
const CORAL := Color("ff3d53")
var _canvas: CanvasItem
var _at: Vector2
var _owned: bool


static func draw(canvas: CanvasItem, origin: Vector2, slot: int, owned: bool) -> void:
	var icon := new()
	icon._canvas = canvas
	icon._at = origin
	icon._owned = owned
	icon._gun(slot)


func _paint(color: Color) -> Color:
	if _owned:
		return color
	return Color("30495d").lerp(Color("7995a7"), color.get_luminance())


func _stripe(x: int, y: int, w: int, h: int, color: Color) -> void:
	_canvas.draw_rect(Rect2(_at.x + x, _at.y + y, w, h), _paint(color))


func _tube(x: int, y: int, w: int, h: int, color: Color) -> void:
	_stripe(x - 1, y, w + 2, h, INK)
	_stripe(x, y - 1, w, h + 2, INK)
	_stripe(x, y, w, h, color.darkened(0.38))
	_stripe(x, y, w, h - maxi(1, h >> 2), color)
	_stripe(x, y + 1, w, 1, color.lightened(0.55))


func _gun(slot: int) -> void:
	# The tilted grip has a dark edge, coloured sleeve and a glint on its heel.
	var grip := BLUE if slot == 1 else Color("367793")
	var x := 30 if slot == 1 else 33
	_canvas.draw_line(_at + Vector2(x, 14), _at + Vector2(x + 4, 28), INK, 11, true)
	_canvas.draw_line(_at + Vector2(x, 14), _at + Vector2(x + 4, 27), _paint(grip), 8, true)
	_stripe(x + 1, 25, 6, 1, grip.lightened(0.38))
	match slot:
		1:
			_stripe(18, 13, 2, 7, BLUE)
			_stripe(19, 19, 10, 2, WATER)
			_stripe(23, 13, 3, 5, CORAL)
			_tube(9, 5, 32, 9, BLUE)
			_tube(6, 6, 4, 7, WATER)
			_stripe(12, 3, 4, 2, BLUE)
			_stripe(13, 9, 24, 2, WATER)
			_stripe(32, 6, 6, 1, SHELL)
		2:
			_tube(6, 10, 21, 6, TEAL)
			for i in 3:
				_stripe(12 + i * 3, 10, 1, 6, INK)
			_tube(4, 8, 6, 10, ORANGE)
			_tube(20, 10, 26, 10, SHELL)
			_stripe(26, 11, 4, 9, ORANGE)
			_tube(19, 3, 29, 9, ORANGE)
			_tube(23, 3, 20, 9, WATER)
			for i in 3:
				_stripe(27 + i * 5, 4, 1, 7, SHELL)
		3:
			for y in [4, 14]:
				_tube(6, y + 1, 38, 6, TEAL)
				_tube(3, y, 6, 8, ORANGE)
				_tube(18, y, 27, 8, SHELL)
				_tube(24, y, 16, 8, WATER)
				_stripe(20, y, 2, 8, CORAL)
		4:
			_tube(10, 7, 38, 14, VIOLET)
			_tube(18, 6, 21, 14, SHELL)
			for i in 3:
				_tube(20 + 6 * i, 7, 5, 12, WATER)
			_tube(7, 6, 7, 15, VIOLET)
			_tube(3, 3, 6, 21, ORANGE)
			_stripe(3, 5, 2, 17, GOLD)
		5:
			for i in 3:
				var y := 4 + 6 * i
				_tube(6, y, 23, 4, [LIME, CORAL, BLUE][i])
				_tube(3, y, 4, 4, ORANGE)
			_tube(25, 3, 5, 18, SHELL)
			_tube(31, 5, 18, 14, LIME)
			_tube(33, 6, 12, 12, WATER)
		6:
			_tube(3, 8, 7, 10, ORANGE)
			_tube(7, 5, 41, 16, CORAL)
			for side in [-1, 1]:
				_canvas.draw_colored_polygon([_at + Vector2(9, 13 + side * 7),
						_at + Vector2(19, 13 + side * 12), _at + Vector2(17, 13 + side * 7)], _paint(GOLD))
			_tube(18, 6, 20, 14, SHELL)
			_tube(20, 7, 7, 12, WATER)
			_tube(29, 7, 7, 12, WATER)
			_tube(43, 5, 6, 16, ORANGE)
		7:
			# Thin brass nozzle, water chamber, telescope and shoulder stock.
			_tube(2, 13, 25, 4, TEAL)
			_tube(2, 12, 4, 6, GOLD)
			_tube(13, 12, 3, 6, GOLD)
			_tube(16, 11, 23, 8, SHELL)
			_tube(17, 12, 10, 5, WATER)
			_tube(29, 11, 12, 8, TEAL)
			_tube(39, 13, 11, 7, ORANGE)
			_tube(49, 12, 3, 11, GOLD)
			_stripe(25, 7, 3, 4, GOLD)
			_stripe(35, 7, 3, 4, GOLD)
			_tube(22, 3, 18, 5, TEAL)
			_tube(19, 2, 5, 7, GOLD)
			_tube(39, 2, 4, 7, ORANGE)
