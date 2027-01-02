extends "res://campaign/courtyard_objective.gd"
## Both handles operate the same shaft. Once the key and shaft are ready,
## defend the dial for one turn. Stepping off pauses it without losing time.
signal sounded(at: Vector3)
const Sound := preload("res://player/sound_settings.gd")
const Bell := preload("res://levels/chime_bell.gd")
const Plate := preload("res://levels/chime_plate.gd")
const TURN := 4.0
var held := 0.0
var wound := false
var swinging := false
@onready var bell: Bell = $Bell
@onready var plate: Plate = $Plate
@onready var _dial = $Clock


func operate(lever: Lever) -> String:
	if wound or not levers.has(lever):
		return ""
	for handle in levers:
		handle.pull()
	wound = true
	Sound.chime(self)
	sounded.emit(lever.global_position)
	return "Clock wound    ·    Ring the bell" if has_key else "Clock wound"


func lever_hint() -> String:
	if held > 0 and not _released:
		return "Bell circle\n%d%%" % (100 if swinging else floori(100 * held / TURN))
	if has_key and not _released:
		return "Bell circle\nat the top" if wound else "Wind clock\nfirst floor"
	return ""


func advance(delta: float, previous: Vector3, feet: Vector3, gate: Gate,
		half_height := 0.9) -> String:
	var had_key := has_key
	var message := super(delta, previous, feet, gate, half_height)
	_dial.advance(delta, wound, _released)
	if not wound or not has_key:
		return message
	if not had_key:
		message = "Golden key found!    ·    Ring the bell"
	if not swinging and plate.contains(feet):
		held = minf(held + delta, TURN)
		swinging = is_equal_approx(held, TURN)
	if swinging:
		bell.advance(delta)
		if not _released and bell.ring_time >= Bell.STRIKE:
			_released = true
			Sound.peal(self)
			sounded.emit(plate.global_position)
			message = "Midnight    ·    Belfry gate open"
	plate.illuminate(delta, held / TURN, _released)
	return message
