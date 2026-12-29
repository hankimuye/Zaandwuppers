extends Node
## One in-memory run. Only successful first visits can change the next entrance.
const Route := preload("res://campaign/world_route.gd")
const Gear := preload("res://campaign/entry_gear.gd")
const Session := preload("res://main.gd")
const Hall := preload("res://campaign/gateway_hall.gd")
const HALL := preload("res://campaign/gateway_hall.tscn")
const YARDS := [
	preload("res://main.tscn"), preload("res://zaandkieper_trial.tscn"),
	preload("res://mixed_trial.tscn"), preload("res://zaandskipper_trial.tscn"),
	preload("res://corner_trial.tscn"),
]

var route := Route.new()
var current := 0
var replay := false
var session: Session
var _hall: Hall
var _entrance: Gear
var _changing := false
var _new_gate := 0


func _ready() -> void:
	_show(0)


func _show(slot: int) -> void:
	if session:
		session.free()
		session = null
	if _hall:
		_hall.free()
		_hall = null
	current = slot
	replay = current > 0 and current <= route.completed
	if current == 0:
		_hall = HALL.instantiate()
		_hall.route = route
		_hall.new_gate = _new_gate
		_new_gate = 0
		add_child(_hall)
	else:
		session = YARDS[(current - 1) % Route.PER_WORLD].instantiate()
		session.entry_gear = null if replay else _entrance
		session.retry_requested.connect(_change.bind(current))
		session.level_finished.connect(_finish, CONNECT_ONE_SHOT)
		add_child(session)
		var hud := session.overlay
		hud.level_code = Route.code(current)
		hud.feedback(("Replay    ·    " if replay else "") + Route.WORLDS[Route.world(current) - 1]
				+ "    ·    " + hud.level_code)
	_changing = false


func _finish() -> void:
	var hud := session.overlay
	if not route.finish(current):
		hud.result_title = "Replay complete"
	elif current % Route.PER_WORLD == 0:
		_entrance = null
		if current == Route.TOTAL:
			hud.result_title = "Trial complete"
		else:
			_new_gate = Route.world(current) + 1
			hud.result_title = "World complete"
			hud.gateway_news = Route.WORLDS[_new_gate - 1] + " unlocked"
	else:
		_entrance = Gear.new(session.pistol, session.shield, session.drowsiness)
		hud.gear_summary = _entrance.summary()
		hud.next_level = Route.code(current + 1)


func _input(event: InputEvent) -> void:
	if _changing or not event is InputEventKey or not event.pressed or event.echo:
		return
	var key: Key = event.keycode if event.keycode else event.physical_keycode
	var enter := key == KEY_ENTER or key == KEY_KP_ENTER
	if _hall:
		if enter:
			_change(_hall.selected)
		elif key == KEY_Q:
			get_tree().quit()
		else:
			_hall.select_key(key)
	elif key == KEY_H and (session.objective.complete or session.paused or session.drowsiness >= 100):
		_change(0)
	elif enter and session.objective.complete:
		_change(0 if replay or current % Route.PER_WORLD == 0 else current + 1)


func _change(slot: int) -> void:
	if _changing or (slot != 0 and not route.selectable(slot)):
		return
	_changing = true
	_show.call_deferred(slot)
