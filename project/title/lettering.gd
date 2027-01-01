extends Control
## The two lines of type stay independent of the painted background.
@export_multiline var title := "Attack of the\nZaandwuppers"


func _draw() -> void:
	var scale_factor := minf(size.x / 1280.0, size.y / 720.0)
	var margin := (size - Vector2(1280, 720) * scale_factor) * 0.5
	var frame := Transform2D(0.0, Vector2.ONE * scale_factor, 0.0, margin)
	var words := title.to_upper().split("\n", false, 1)
	if words.is_empty():
		return
	var font := FontVariation.new()
	font.base_font = ThemeDB.fallback_font
	font.spacing_glyph = 5
	var name_width := font.get_string_size(words[-1], HORIZONTAL_ALIGNMENT_LEFT, -1, 120).x
	var width := minf(1050.0, 1.26 * name_width)
	var face := Transform2D(Vector2(width / name_width, 0), Vector2(-0.23, 0.88),
			Vector2(625 - width * 0.5, 119))
	draw_set_transform_matrix(frame * face)
	var ink := Color("180f27")
	var top := Color("ffd430")
	for i in range(10, -1, -2):
		var pos := Vector2(0, i)
		draw_string_outline(font, pos, words[-1], HORIZONTAL_ALIGNMENT_LEFT, -1, 120, 10, ink)
		draw_string_outline(font, pos, words[-1], HORIZONTAL_ALIGNMENT_LEFT, -1, 120, 6,
				Color("80211b") if i else Color("fff094"))
		draw_string(font, pos, words[-1], HORIZONTAL_ALIGNMENT_LEFT, -1, 120, ink)
	# Paint the face last, with a bright bevel above the hot orange edge.
	for i in [4, 0]:
		var color := Color("ed5c12") if i else top
		draw_string_outline(font, Vector2(0, i), words[-1], HORIZONTAL_ALIGNMENT_LEFT, -1, 120, 4, color)
		draw_string(font, Vector2(0, i), words[-1], HORIZONTAL_ALIGNMENT_LEFT, -1, 120, color)
	if words.size() == 2:
		font = FontVariation.new()
		font.base_font = ThemeDB.fallback_font
		font.spacing_glyph = 2
		var half := font.get_string_size(words[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 32).x * 0.5
		draw_set_transform_matrix(frame * Transform2D(Vector2.RIGHT, Vector2(-0.26, 1), Vector2(640, 33)))
		for side in [-1, 1]:
			var x: float = (half + 17) * side
			draw_colored_polygon([Vector2(x, -15), Vector2(x, -8), Vector2(x + 110 * side, -12)], top)
		draw_string_outline(font, Vector2(-half, 0), words[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 32, 4, ink)
		draw_string_outline(font, Vector2(-half, 0), words[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 32, 1, Color.WHITE)
		draw_string(font, Vector2(-half, 0), words[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 32, Color("fff5d5"))
