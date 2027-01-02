extends "res://campaign/courtyard_objective.gd"
## One control, two effects. The rail is a shortcut. Either bunk is reachable first.
const BedRail := preload("res://levels/bed_rail.gd")
@onready var rail: BedRail = $Rail
@onready var handle: Lever = $Levers/RailLever


func lever_hint() -> String:
	return handle.hint if not handle.pulled else ""


func operate(lever: Lever) -> String:
	var message := super(lever)
	if lever == handle and not message.is_empty() and not exit_ready:
		return "Lowering bed rail"
	return message


func advance(delta: float, previous: Vector3, feet: Vector3, gate: Gate,
		half_height := 0.9) -> String:
	if handle.pulled and not complete:
		rail.lower(delta)
	return super(delta, previous, feet, gate, half_height)
