extends "res://campaign/sand_guard.gd"
const Storm := preload("res://campaign/sandstorm.gd")
const Look := preload("res://campaign/zaandskipper_view.gd")
const SOAK_REQUIRED := 16
const MARK := 1.4
const CYCLE := 5.0
var _show_hint: bool


func _init(view: Model = Look.new(), show_hint := true) -> void:
	_show_hint = show_hint
	super("Zaandskipper", view, Storm.new(),
			SOAK_REQUIRED, preload("res://campaign/zaandskipper_zones.gd").new())


func _ready() -> void:
	super._ready()
	_shape.radius = 0.66
	_shape.height = 2.30
	_collider.position.y = 1.15


func splash_center() -> Vector3:
	return global_position + Vector3.UP * 1.35


func _attack(delta: float, player: CharacterBody3D, offset: Vector3) -> void:
	var before := _time
	_time += delta
	if before + 0.00001 < MARK and _time + 0.00001 >= MARK:
		var eyes := global_position + Vector3.UP * 1.74
		var distant := notice_range > 0.0 and offset.length() > hunt.range_for(notice_range)
		if not distant and _clear(eyes, player.global_position + Vector3.UP * 1.55):
			hunt.spotted(player.global_position)
			sand.launch(eyes, player.global_position, get_rid())
		if not sand.visible:
			_time = MARK - 0.2
		elif _show_hint:
			warning.emit("Sandstorm!    ·    Move or shoot the base")
	winding_up = sand.visible and _time + 0.00001 < MARK + Storm.WARNING
	var wind := clampf((_time - MARK) / Storm.WARNING, 0.0, 1.0) if winding_up else 0.0
	_model.pose(_time, Vector3.ONE, wind, 0.0, winding_up, false)
	if _time >= CYCLE:
		_time -= CYCLE + rest_adjustment
