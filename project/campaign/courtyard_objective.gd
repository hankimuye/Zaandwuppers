extends Node3D
## Keys and doors belong to one solo attempt. The level provides the openings.
const Guard := preload("res://campaign/sand_guard.gd")
const Gate := preload("res://levels/exit_gate.gd")
const Relic := preload("res://campaign/relic_view.gd")
@export var secret_name := "The storeroom"
@export var keyless := false
@onready var _key: Relic = get_node_or_null("GalleryKey")
@onready var _second: Relic = get_node_or_null("ExitKey")
@onready var _inner: Gate = get_node_or_null("InnerGate")
@onready var _room: CollisionShape3D = $Storeroom/Bounds
@onready var _treasures := $Treasures.get_children()

var has_first := false
var has_key := false
var exit_guard: Guard
var exit_ready: bool:
	get: return (keyless or has_key) and (not exit_guard or exit_guard.sleeping)
var complete := false
@onready var _roster := $"../Guards".get_children()
var _soaked := 0
var _discovered := false
var _collected := {}


func bind_level(gate: Gate, player: CharacterBody3D) -> void:
	assert(keyless == (_key == null))
	assert((_inner == null) == (_second == null) and (not keyless or not _second))
	gate.mark_exit(_second != null)
	gate.mark_start(self, player.global_transform, _second != null)


func results() -> Dictionary:
	return {"kills": _soaked, "secrets": int(_discovered), "treasure": _collected.size()}


func totals() -> Dictionary:
	return {"kills": _roster.size(), "secrets": 1, "treasure": _treasures.size()}


func _keys(delta: float, feet: Vector3, center: Vector3) -> String:
	if exit_ready:
		return ""
	if _second:
		_second.advance(delta, feet)
		if has_first:
			_inner.open_step(delta)
			if _inner.is_open() and _second.global_position.distance_to(center) <= 0.94:
				_second.hide()
				has_key = true
				return "Blue key B    ·    Exit unlocked"
			return ""
	_key.advance(delta, feet)
	if _key.global_position.distance_to(center) > 0.94:
		return ""
	_key.hide()
	if _second:
		has_first = true
		return "Gold key A    ·    Door A unlocked"
	has_key = true
	return "Golden key found!    ·    Gate unlocked"


func advance(delta: float, previous: Vector3, feet: Vector3, gate: Gate) -> String:
	if complete:
		return ""
	_soaked = 0
	for guard in _roster:
		if guard.sleeping:
			_soaked += 1
	var center := feet + Vector3.UP * 0.90
	var message := _keys(delta, feet, center)
	if exit_ready:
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
