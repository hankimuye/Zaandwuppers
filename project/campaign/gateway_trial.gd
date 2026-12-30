extends "res://campaign/realm_sequence.gd"
## Original fixed-camera gateway trial. Keep its checkpoint independent.
const Hall := preload("res://campaign/gateway_hall.gd")
const HALL := preload("res://campaign/gateway_hall.tscn")

var _hall: Hall


func _ready() -> void:
	_error = save.restore()
	_show(0)


func _show(slot: int) -> void:
	if _hall:
		_hall.free()
		_hall = null
	super(slot)


func _show_hall() -> void:
	_hall = HALL.instantiate()
	_hall.route = route
	_hall.new_gate = _new_gate
	_hall.load_error = _error
	_hall.recovered = save.recovered
	_new_gate = 0
	add_child(_hall)


func _hall_key(key: Key) -> void:
	if key == KEY_Q:
		get_tree().quit()
	elif _error != "":
		if key == KEY_T:
			_error = save.restore()
			_changing = true
			_show.call_deferred(0)
	elif key == KEY_ENTER or key == KEY_KP_ENTER:
		_change(_hall.selected)
	else:
		_hall.select_key(key)
