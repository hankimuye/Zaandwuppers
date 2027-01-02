extends TextureRect
## Use the same meshes as the live match. A stationary preview renders once.
const Model := preload("res://deathmatch/dressed_player.gd")
var model: Model
var _stage := SubViewport.new()
var _dragging := false
var _elapsed := 0.0


func setup(hero: int, code: int, turnable := false) -> void:
	set_process(turnable)
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	mouse_filter = Control.MOUSE_FILTER_STOP if turnable else Control.MOUSE_FILTER_IGNORE
	if turnable:
		mouse_default_cursor_shape = Control.CURSOR_HSIZE
	_stage.own_world_3d = true
	_stage.transparent_bg = true
	_stage.size = Vector2i(size) * 2
	_stage.msaa_3d = Viewport.MSAA_2X
	_stage.gui_disable_input = true
	add_child(_stage)
	texture = _stage.get_texture()
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 2.12 if turnable else 2.05
	cam.position = Vector3(0, 1.48, 6)
	cam.rotation.x = -0.084
	var env := Environment.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("b4d2ff")
	env.ambient_light_energy = 0.62
	cam.environment = env
	_stage.add_child(cam)
	_light(Vector3(-32, -31, 0), Color("fff0d6"), 0.76)
	_light(Vector3(-19, 133, 0), Color("a5e5ff"), 1.25)
	show_outfit(hero, code)
	model.rotation.y = -0.12 if turnable else (0.32 if hero == 0 else -0.32)


func _light(angle: Vector3, tint: Color, energy: float) -> void:
	var lamp := DirectionalLight3D.new()
	lamp.rotation_degrees = angle
	lamp.light_color = tint
	lamp.light_energy = energy
	_stage.add_child(lamp)


func show_outfit(hero: int, code: int) -> void:
	var angle := 0.0
	if model:
		angle = model.rotation.y
		model.free()
	model = Model.new()
	_stage.add_child(model)
	model.build(hero, code)
	model.rotation.y = angle
	_stage.render_target_update_mode = SubViewport.UPDATE_ONCE


# Keep the small host portraits static. Only animate the open editor.
func _process(delta: float) -> void:
	_elapsed += delta
	if model and _elapsed >= 1.0 / 24:
		model.motion.idle(_elapsed)
		_elapsed = 0.0
		_stage.render_target_update_mode = SubViewport.UPDATE_ONCE


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_dragging = event.pressed
	if _dragging and event is InputEventMouseMotion:
		model.rotate_y(event.relative.x * 0.014)
		_stage.render_target_update_mode = SubViewport.UPDATE_ONCE
