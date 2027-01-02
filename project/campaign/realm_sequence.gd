@abstract
extends Node
## The gateway trial and island run share slot transitions. Each owns its checkpoint.
signal menu_requested

const Route := preload("res://campaign/world_route.gd")
const Controls := preload("res://player/controls.gd")
const Gear := preload("res://campaign/entry_gear.gd")
const Save := preload("res://campaign/campaign_save.gd")
const Session := preload("res://main.gd")
const YARDS := [
	preload("res://main.tscn"), preload("res://zaandkieper_trial.tscn"),
	preload("res://mixed_trial.tscn"), preload("res://zaandskipper_trial.tscn"),
	preload("res://corner_trial.tscn"),
]

var save := Save.new()
var route := save.route
var current := 0
var replay := false
var session: Session
var _pending: Gear
var _error := ""
var _changing := false
var _new_gate := 0


@abstract func _show_hall() -> void
@abstract func _hall_key(key: Key) -> void


func _show(slot: int) -> void:
	if session:
		session.free()
		session = null
	current = slot
	replay = current > 0 and current <= route.completed
	if current == 0:
		_show_hall()
	else:
		session = _make_session(current)
		session.entry_gear = null if replay else save.gear
		session.retry_requested.connect(_change.bind(current))
		if menu_requested.has_connections():
			session.menu_requested.connect(menu_requested.emit)
		session.level_finished.connect(_finish, CONNECT_ONE_SHOT)
		add_child(session)
		var hud := session.overlay
		hud.level_code = Route.code(current)
		hud.feedback(("Replay    ·    " if replay else "") + Route.WORLDS[Route.world(current) - 1]
				+ "    ·    " + hud.level_code)
	_changing = false


func _make_session(slot: int) -> Session:
	return YARDS[(slot - 1) % Route.PER_WORLD].instantiate()


func _entry_capacity(_slot: int) -> int:
	return Session.Pistol.CAPACITY


func _finish() -> void:
	if replay:
		session.overlay.result_title = "Replay complete"
		return
	if current % Route.PER_WORLD != 0:
		_pending = Gear.new(session.pistol, session.shield, session.drowsiness)
	_commit()


func _commit() -> void:
	var hud := session.overlay
	_error = save.commit(current, _pending)
	hud.save_error = _error
	hud.queue_redraw()
	if _error != "":
		return
	_pending = null
	hud.saved = true
	if current % Route.PER_WORLD == 0:
		if current == Route.TOTAL:
			hud.result_title = "Trial complete"
		else:
			_new_gate = Route.world(current) + 1
			hud.result_title = "World complete"
			hud.gateway_news = Route.WORLDS[_new_gate - 1] + " unlocked"
	else:
		hud.gear_summary = save.gear.summary(_entry_capacity(current + 1))
		hud.next_level = Route.code(current + 1)


func _input(event: InputEvent) -> void:
	if _changing:
		return
	var key := Controls.menu_key(event)
	if key == KEY_NONE:
		return
	var enter := key == KEY_ENTER or key == KEY_KP_ENTER
	if current == 0:
		_hall_key(key)
	elif _error != "":
		if key == KEY_T:
			_commit()
		elif key == KEY_Q:
			get_tree().quit()
	elif key == KEY_H and (session.objective.complete or session.paused or session.drowsiness >= 100):
		_change(0)
	elif enter and session.objective.complete:
		_change(0 if replay or current % Route.PER_WORLD == 0 else current + 1)


func _change(slot: int) -> void:
	if _changing or _error != "" or (slot != 0 and not route.selectable(slot)):
		return
	_changing = true
	_show.call_deferred(slot)
