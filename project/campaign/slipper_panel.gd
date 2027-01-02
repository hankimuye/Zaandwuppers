extends "res://player/overlay.gd"
## A small two-storey scorecard mirrors the sun and moon arches in the room.
## The usual exit cue replaces it when both pairs are lit.
const Objective := preload("res://campaign/slipper_objective.gd")
var _pairs: Objective


func _ready() -> void:
	get_node("../..").ready.connect(_bind, CONNECT_ONE_SHOT)


func _bind() -> void:
	_pairs = get_node_or_null("../../Encounter/Objective")
	if _pairs:
		_pairs.marked.connect(queue_redraw.unbind(1))
		queue_redraw()


func _objective() -> void:
	if _exit_ready or not _pairs:
		super()
		return
	var code := trial_name if level_code.is_empty() else "LEVEL " + level_code
	_label(1100, 20, code, 15, ACCENT, 166, HORIZONTAL_ALIGNMENT_CENTER)
	for i in 2:
		var tint: Color = Objective.Arch.LAMP[i]
		var at := Vector2(1201 + 41 * i, 38)
		draw_circle(at, 8, tint, true, -1, true)
		if i == 0:
			for ray in 8:
				var spoke := Vector2.UP.rotated(ray * PI / 4.0)
				draw_line(at + spoke * 9, at + spoke * 12, tint, 2, true)
		else:
			draw_circle(at + Vector2(3, -3), 7, INK, true, -1, true)
		for floor_index in 2:
			var lit: bool = (_pairs.pairs[i] & (1 << floor_index)) != 0
			var dot := Vector2(at.x, 84 - floor_index * 23)
			draw_circle(dot, 8, tint if lit else WELL, true, -1, true)
			draw_circle(dot, 8, tint if lit else STEEL, false, 2.0, true)
			if lit:
				draw_polyline([dot + Vector2(-4, 0), dot + Vector2(-1, 3), dot + Vector2(5, -4)], INK, 2.2, true)
	_label(1107, 67, "UPPER", 15, PAPER)
	_label(1107, 90, "LOWER", 15, PAPER)
