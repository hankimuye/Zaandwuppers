extends "res://main.gd"
## One continuous walk from the quay to the practice court and four halls.
signal bridge_crossed(index: int)
signal realm_entered(number: int)

const Bridges := preload("res://levels/three_bridges.gd")
const Halls := preload("res://levels/realm_halls.gd")
const Door := preload("res://levels/castle_door.gd")
@onready var halls: Halls = $RealmHalls
@onready var door: Door = $Courtyard/ExitGate
var bridge := -1
var _lane := -1


func _ready() -> void:
	super()
	if bridge >= 0:
		player.position = Vector3(0, 0.01, -60)
		player.reset_physics_interpolation()
		door.open_step(door.SECONDS)
		difficulty = bridge as Watch.Difficulty
		overlay.difficulty = bridge


func _at_door() -> bool:
	var p := player.position
	return bridge >= 0 and absf(p.x) <= 2.55 and p.z < -38.2 and p.z > -42.0


func _act(action: StringName) -> void:
	if action == &"use" and _at_door() and not door.is_open():
		door.start()
		return
	super(action)


func _physics_process(delta: float) -> void:
	if paused:
		return
	super(delta)
	var p := player.position
	if p.y < -1.30:
		# Missing the gap never chooses a bridge or costs water.
		var x: float = Bridges.CENTRES[_lane] if _lane >= 0 else 0.0
		player.position = Vector3(x, 0.02, Bridges.NEAR_BANK + 2.5)
		player.velocity = Vector3.ZERO
		player.reset_physics_interpolation()
		_pause(false)
		return
	if p.z > Bridges.FAR_BANK and p.z < Bridges.NEAR_BANK:
		for i in Bridges.CENTRES.size():
			if absf(p.x - Bridges.CENTRES[i]) < 2.6:
				_lane = i
	elif bridge < 0 and p.z <= Bridges.FAR_BANK and player.is_on_floor() and _lane >= 0:
		bridge = _lane
		difficulty = bridge as Watch.Difficulty
		overlay.difficulty = bridge
		bridge_crossed.emit(bridge)
	door.advance(delta, _at_door())
	if bridge >= 0 and p.z <= Halls.DOOR_Z:
		for i in Halls.CENTRES.size():
			if absf(p.x - Halls.CENTRES[i]) <= 2.0:
				realm_entered.emit(i + 1)
				return
