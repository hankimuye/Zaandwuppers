extends CanvasLayer
## Local navigation never pauses a server or another player's clock.
signal resume
signal leave
var _header := Label.new()
var _body := Label.new()
var _resume := Button.new()
var _leave := Button.new()


func _ready() -> void:
	layer = 12
	var shade := ColorRect.new()
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color("041428de")
	var center := CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var box := VBoxContainer.new()
	center.add_child(box)
	box.add_theme_constant_override("separation", 20)
	for label in [_header, _body]:
		box.add_child(label)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size", 38 if label == _header else 23)
		label.add_theme_color_override("font_color", Color("ffcd69") if label == _header else Color("fff7db"))
	for button in [_resume, _leave]:
		box.add_child(button)
		button.custom_minimum_size = Vector2(420, 52)
		button.add_theme_font_size_override("font_size", 22)
		for state in ["normal", "hover", "pressed", "focus"]:
			var theme_box := StyleBoxFlat.new()
			theme_box.bg_color = Color("0d354a") if state == "normal" else Color("126274")
			theme_box.border_color = Color("ffcd69") if state == "focus" else Color("468699")
			theme_box.set_border_width_all(2)
			if state == "focus":
				theme_box.draw_center = false
			button.add_theme_stylebox_override(state, theme_box)
	_resume.text = "Resume"
	_resume.pressed.connect(resume.emit)
	_leave.pressed.connect(leave.emit)
	visible = false


func show_message(title: String, detail: String, active := false, hosting := false) -> void:
	visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_header.text = title
	_body.text = detail
	_resume.visible = active
	_leave.text = ("End server" if hosting else "Leave match") if active else "Main menu"
	(_resume if active else _leave).grab_focus()
