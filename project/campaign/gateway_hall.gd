extends "res://levels/courtyard.gd"
## Fixed view of the four existing sliding doors. The hall has no combat session.
const Route := preload("res://campaign/world_route.gd")
const Gate := preload("res://levels/exit_gate.gd")
const BANNERS := [Color("d84427"), Color("128963"), Color("0879c2"), Color("7d48c8")]
const INK := Color("102b38")
const PAPER := Color("fff7db")
const SUN := Color("ffcd69")
const AQUA := Color("5ce7d4")

var route := Route.new()
var selected := 1
var new_gate := 0
var load_error := ""
var recovered := false
var _opening: Gate
var _notice := ""
@onready var _panel: Control = $Panel


func _ready() -> void:
	selected = mini(route.completed + 1, Route.TOTAL)
	_build_hall()
	_panel.draw.connect(_draw_panel)
	_panel.resized.connect(_resize)
	_resize()
	set_process(_opening != null)


func _resize() -> void:
	var wide := _panel.size.aspect() >= 16.0 / 9.0
	$Camera.keep_aspect = Camera3D.KEEP_HEIGHT if wide else Camera3D.KEEP_WIDTH
	$Camera.fov = 47.0 if wide else rad_to_deg(2 * atan(tan(deg_to_rad(23.5)) * 16 / 9))
	_panel.queue_redraw()


func _process(delta: float) -> void:
	_opening.open_step(delta)
	if _opening.is_open():
		set_process(false)


func _build_hall() -> void:
	# Recess the paving below the yard's painted centre mark.
	_block(Vector3(0, -0.27, 1), Vector3(32, 0.5, 11), FLOOR)
	_block(Vector3(0, 4.4, -0.59), Vector3(32, 2.8, 1.18), SAND)
	_block(Vector3(0, 5.72, -0.45), Vector3(32, 0.23, 1.55), CREAM)
	_block(Vector3(0, 5.43, -0.45), Vector3(32, 0.21, 1.25), TEAL)
	for side in [-1, 1]:
		_block(Vector3(13.55 * side, 1.5, -0.59), Vector3(4.9, 3, 1.18), SAND)
	for i in range(-10, 11):
		_block(Vector3(i * 1.38, 6.1, -0.6), Vector3(0.74, 0.54, 0.92), SAND)
	for i in range(-2, 3):
		var x := i * 5.0
		_block(Vector3(x, 1.5, -0.59), Vector3(2.2, 3, 1.18), SAND)
		_block(Vector3(x, 3.26, -0.17), Vector3(1.12, 6.52, 1.42), SAND)
		for y in [0.2, 5.55, 6.53]:
			_block(Vector3(x, y, -0.12), Vector3(1.41, 0.28, 1.62), CREAM)
			_block(Vector3(x, y + 0.21, -0.12), Vector3(1.24, 0.14, 1.46), TEAL)
		_banner(Vector3(x, 4.61, 0.60), 0.86, TEAL)
	for x in [-10, 0]:
		_pennants(Vector3(x, 7.38, 0.60), Vector3(x + 10, 7.38, 0.60))
	for i in Route.WORLDS.size():
		var gate: Gate = $ExitGate if i == 0 else Gate.new()
		if i > 0:
			add_child(gate)
		gate.position = Vector3((i - 1.5) * 5.0, 0, 0)
		gate.rotation = Vector3.ZERO
		gate.open_label = "CLEAR" if route.completed >= (i + 1) * Route.PER_WORLD else "OPEN"
		if i + 1 == new_gate:
			_opening = gate
		elif route.unlocked(i + 1):
			gate.open_step(Gate.SECONDS)
		_standard(gate.position.x, i)


func _standard(x: float, i: int) -> void:
	var tint: Color = BANNERS[i]
	_block(Vector3(x, 5.39, 0.2), Vector3(1.75, 0.09, 0.14), TIMBER)
	_block(Vector3(x, 4.67, 0.2), Vector3(1.39, 1.39, 0.06), tint)
	_triangle(Vector3(x - 0.695, 3.98, 0.23), Vector3(x + 0.695, 3.98, 0.23),
			Vector3(x, 3.70, 0.23), tint)
	for side in [-1, 1]:
		_block(Vector3(x + side * 0.61, 4.67, 0.24), Vector3(0.036, 1.39, 0.02), GOLD)
	var numeral := Label3D.new()
	numeral.text = str(i + 1)
	numeral.modulate = PAPER
	numeral.outline_size = 0
	numeral.font_size = 144
	numeral.pixel_size = 0.0075
	numeral.position = Vector3(x, 4.66, 0.26)
	add_child(numeral)


func select_key(key: Key) -> void:
	var number := Route.world(selected)
	_notice = ""
	if key >= KEY_1 and key <= KEY_4:
		number = key - KEY_1 + 1
	elif key == KEY_LEFT or key == KEY_RIGHT:
		number = clampi(number + (1 if key == KEY_RIGHT else -1), 1, Route.WORLDS.size())
	elif key == KEY_UP or key == KEY_DOWN:
		var slot := selected + (1 if key == KEY_UP else -1)
		if route.selectable(slot) and Route.world(slot) == number:
			selected = slot
		_panel.queue_redraw()
		return
	else:
		return
	if route.unlocked(number):
		selected = mini(route.completed + 1, number * Route.PER_WORLD)
	else:
		_notice = "Finish %d-5 to open %s" % [number - 1, Route.WORLDS[number - 1]]
	_panel.queue_redraw()


func _text(x: float, y: float, words: String, height: int, color: Color) -> void:
	_panel.draw_string(ThemeDB.fallback_font, Vector2(x - 320, y), words,
			HORIZONTAL_ALIGNMENT_CENTER, 640, height, color)


func _draw_panel() -> void:
	var size := _panel.size
	var factor := minf(size.x / 1280, size.y / 720)
	var offset := (size - Vector2(1280, 720) * factor) / 2
	_panel.draw_rect(Rect2(0, offset.y + 551 * factor, size.x, size.y), INK)
	_panel.draw_set_transform(offset, 0, Vector2.ONE * factor)
	for i in Route.WORLDS.size():
		var x := 160 + i * 320
		var active := Route.world(selected) == i + 1
		var color := SUN if active else PAPER
		_panel.draw_rect(Rect2(x - 160, 551, 320, 6), SUN if active else Color("37586b"))
		_text(x, 589, Route.WORLDS[i], 21, color)
		for j in Route.PER_WORLD:
			var slot := i * Route.PER_WORLD + j + 1
			var at := Vector2(x + (j - 2) * 33, 616)
			var pearl := AQUA if slot <= route.completed else Color("496879")
			_panel.draw_circle(at, 7, pearl, true, -1, true)
			if slot == selected:
				_panel.draw_circle(at, 11, SUN, false, 3, true)
	_panel.draw_rect(Rect2(0, 640, 1280, 80), Color("071925"))
	if not load_error.is_empty():
		var reason := "Cannot read the checkpoint"
		if load_error == "SAVE_UNSUPPORTED":
			reason = "This checkpoint needs another version"
		elif load_error in ["SAVE_DAMAGED", "SAVE_GEAR", "SAVE_LEVEL"]:
			reason = "No usable checkpoint found"
		_text(640, 669, reason + "    ·    Files kept", 21, SUN)
		_text(640, 701, "T   Try loading again      ·      Q   Quit", 17, PAPER)
		return
	var action := "Resume" if route.completed else "Enter"
	if selected <= route.completed:
		action = "Replay"
	var prompt := "%s level %s" % [action, Route.code(selected)]
	if route.completed == Route.TOTAL:
		prompt = "All four worlds complete    ·    " + prompt
	if not _notice.is_empty():
		prompt = _notice + "    ·    " + prompt
	elif recovered:
		prompt = "Recovered from backup    ·    " + prompt
	_text(640, 669, prompt, 21, SUN)
	_text(640, 701, "1 – 4   World      ·      ↑ ↓   Level      ·      Enter   Play      ·      Q   Quit", 17, PAPER)
