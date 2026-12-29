extends Node
## F6 comparison only. Each courtyard remains independently playable.
const Session := preload("res://main.gd")
const Gear := preload("res://campaign/entry_gear.gd")
const OPEN := preload("res://main.tscn")
const CORNERS := preload("res://corner_trial.tscn")

var session: Session
var _level := OPEN
var _offer: Gear
var _changing := false


func _ready() -> void:
	_start(OPEN, null)


func _start(level: PackedScene, gear: Gear) -> void:
	if session:
		session.free()
	_level = level
	_offer = null
	session = level.instantiate()
	session.entry_gear = gear
	session.retry_requested.connect(_retry)
	session.level_finished.connect(_finish)
	add_child(session)
	session.overlay.trial_stage = 1 if level == OPEN else 2
	var message := "1 / 2    ·    Open courtyard"
	if level == CORNERS:
		message = "2 / 2    ·    Courtyard corners    ·    " + ("Gear carried" if gear else "Fresh pistol")
	session.overlay.feedback(message)
	_changing = false


func _finish() -> void:
	if _level == OPEN:
		_offer = Gear.new(session.pistol, session.shield, session.drowsiness)
		session.overlay.gear_summary = "Water  %d/12     Pack  +%d     Shield  %d     Drowsiness  %d%%" % [
				_offer.water, _offer.pack, _offer.shield, floori(_offer.drowsiness)]


func _retry() -> void:
	# A replay starts fresh. A failed attempt returns to its original entrance.
	_change(_level, null if session.objective.complete else session.entry_gear)


func _input(event: InputEvent) -> void:
	if _changing or not session.objective.complete or not event is InputEventKey:
		return
	if not event.pressed or event.echo:
		return
	var key: Key = event.keycode if event.keycode else event.physical_keycode
	if key == KEY_ENTER or key == KEY_KP_ENTER:
		_change(CORNERS if _level == OPEN else OPEN, _offer)
	elif key == KEY_P and _level == OPEN:
		_change(CORNERS, null)


func _change(level: PackedScene, gear: Gear) -> void:
	if _changing:
		return
	_changing = true
	_start.call_deferred(level, gear)
