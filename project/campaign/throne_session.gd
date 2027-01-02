extends "res://main.gd"
## Only this court has a rotating floor over a bottomless clock.
const Hand := preload("res://levels/clock_hand.gd")
@onready var hand: Hand = $Courtyard/Hand


func _ready() -> void:
	super()
	# The hand explicitly transports its rider before normal movement.
	player.platform_floor_layers = 0


func _physics_process(delta: float) -> void:
	if paused or drowsiness >= 100 or objective.complete:
		return
	var leaving := hand.boarded
	var arrived := hand.docked
	hand.advance(delta, player)
	if not leaving and hand.boarded:
		WaterAudio.chime(self)
	if not arrived and hand.docked:
		WaterAudio.peal(self)
	$Courtyard/Dial.spin(delta * (13.0 if hand.boarded and not hand.docked else 3.2))
	super(delta)
	var feet := player.global_position
	if absf(feet.z) < Hand.REACH + 0.5 and feet.y < -0.8:
		overlay.defeat_title = "You fell from the clock"
		drowsiness = 100
		_held.clear()
		_pending = &""
