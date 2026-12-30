extends Node3D
## The demo level is one attempt, with a required key and independent optional finds.
const Gate := preload("res://levels/exit_gate.gd")
@export var secret_name := "The storeroom"
@onready var _key := $GalleryKey
@onready var _room: CollisionShape3D = $Storeroom/Bounds
@onready var _treasures := $Treasures.get_children()

var has_key := false
var complete := false
@onready var _roster := $"../Guards".get_children()
var _soaked := 0
var _discovered := false
var _collected := {}


func results() -> Dictionary:
	return {"kills": _soaked, "secrets": int(_discovered), "treasure": _collected.size()}


func totals() -> Dictionary:
	return {"kills": _roster.size(), "secrets": 1, "treasure": _treasures.size()}


func advance(delta: float, previous: Vector3, feet: Vector3, gate: Gate) -> String:
	if complete:
		return ""
	_soaked = 0
	for guard in _roster:
		if guard.sleeping:
			_soaked += 1
	var message := ""
	var center := feet + Vector3.UP * 0.90
	if not has_key:
		_key.advance(delta, feet)
		if _key.global_position.distance_to(center) <= 0.94:
			has_key = true
			_key.hide()
			message = "Golden key found!    ·    Gate unlocked"
	if has_key:
		gate.open_step(delta)
		if gate.crossed(previous, feet):
			complete = true
			return ""

	# Check all three coordinates. The key is directly above the storeroom.
	if not _discovered:
		var half: Vector3 = _room.shape.size * 0.5
		if AABB(-half, half * 2).has_point(_room.to_local(center)):
			_discovered = true
			message = "Secret found!    ·    " + secret_name
	for pearl in _treasures:
		if _collected.has(pearl.name):
			continue
		pearl.advance(delta, feet)
		if pearl.global_position.distance_to(center) <= 0.86:
			_collected[pearl.name] = true
			pearl.hide()
			message = "Pearl found!    ·    %d / %d" % [_collected.size(), _treasures.size()]
	return message
