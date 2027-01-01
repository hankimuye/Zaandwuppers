extends Node3D
## Keys and doors belong to one solo attempt. The level provides the openings.
const Lever := preload("res://levels/lever.gd")
const Supply := preload("res://campaign/pickup.gd")
const Guard := preload("res://campaign/sand_guard.gd")
const Gate := preload("res://levels/exit_gate.gd")
const Relic := preload("res://campaign/relic_view.gd")
@export var secret_name := "The storeroom"
@export var keyless := false
@export_multiline var controls_hint := ""
@onready var _key: Relic = get_node_or_null("GalleryKey")
@onready var _second: Relic = get_node_or_null("ExitKey")
@onready var _inner: Gate = get_node_or_null("InnerGate")
@onready var _room: CollisionShape3D = $Storeroom/Bounds
@onready var _treasures := $Treasures.get_children()

@onready var _passage: Gate = get_node_or_null("Passage")
var levers: Array[Lever] = []
var _released := true
var has_first := false
var has_key := false
var exit_guard: Guard
var exit_ready: bool:
	get: return _released and (keyless or has_key) and (not exit_guard or exit_guard.sleeping)
var complete := false
@onready var _roster := $"../Guards".get_children()
var _soaked := 0
var _found := {}
var _secrets: Array[CollisionShape3D] = []
var _collected := {}


func bind_level(gate: Gate, player: CharacterBody3D) -> void:
	assert(keyless == (_key == null))
	assert((_inner == null) == (_second == null) and (not keyless or not _second))
	_secrets.assign([_room])
	var extra := get_node_or_null("ExtraSecrets")
	if extra:
		for site in extra.get_children():
			_secrets.append(site.get_node("Bounds"))
	gate.mark_exit(_second != null)
	gate.mark_start(self, player.global_transform, _second != null)
	var controls := get_node_or_null("Levers")
	if controls:
		levers.assign(controls.get_children())
	var required := levers.filter(func(lever: Lever): return lever.reward < 0)
	_released = required.is_empty()
	if _released:
		return
	var target := _passage if _passage else gate
	if _passage or keyless:
		target.mark_switches()
	for i in required.size():
		var side := (float(i) - (required.size() - 1) * 0.5) * 2.45
		required[i].badge(target, Vector3(side, 2.80 if required.size() == 1 else 2.36, 0.43))


func focus(eye: Vector3, forward: Vector3) -> Lever:
	for lever in levers:
		if not lever.pulled and lever.reachable(eye, forward):
			return lever
	return null


func _pending() -> Lever:
	for lever in levers:
		if lever.reward < 0 and not lever.pulled:
			return lever
	return null


func lever_hint() -> String:
	if _released or (not _passage and not keyless and not has_key):
		return ""
	if not controls_hint.is_empty():
		return controls_hint
	return _pending().hint


func operate(lever: Lever) -> String:
	if lever.pulled or not levers.has(lever):
		return ""
	lever.pull()
	if lever.reward >= 0:
		var item := Supply.new()
		var supplies: Node3D = $"../Supplies"
		item.tier = lever.reward
		item.position = supplies.to_local(lever.to_global(Vector3(0, 0.74, 1.15)))
		supplies.add_child(item)
		return "Supply released"
	controls_hint = ""
	_released = _pending() == null
	if not _released:
		return "One more to go"
	if _passage:
		return _passage.open_label.capitalize() + " open"
	return "Gate unlocked" if exit_ready else "Switch on"


func results() -> Dictionary:
	return {"kills": _soaked, "secrets": _found.size(), "treasure": _collected.size()}


func totals() -> Dictionary:
	return {"kills": _roster.size(), "secrets": _secrets.size(), "treasure": _treasures.size()}


func _keys(delta: float, feet: Vector3, center: Vector3) -> String:
	if keyless or has_key or (_passage and not _passage.is_open()):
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
	return "Golden key found!    ·    Gate unlocked" if exit_ready else "Golden key found!"


func advance(delta: float, previous: Vector3, feet: Vector3, gate: Gate,
		half_height := 0.9) -> String:
	if complete:
		return ""
	for lever in levers:
		lever.advance(delta)
	if _passage and _released:
		_passage.open_step(delta)
	_soaked = 0
	for guard in _roster:
		if guard.sleeping:
			_soaked += 1
	var center := feet + Vector3.UP * half_height
	var message := _keys(delta, feet, center)
	if exit_ready:
		gate.open_step(delta)
		if gate.crossed(previous, feet):
			complete = true
			return ""

	# Check all three coordinates. The key is directly above the storeroom.
	for room in _secrets:
		if _found.has(room):
			continue
		var half: Vector3 = room.shape.size * 0.5
		if AABB(-half, half * 2).has_point(room.to_local(center)):
			_found[room] = true
			var title := secret_name if room == _room else str(room.get_parent().name).capitalize()
			message = "Secret found!    ·    " + title
	for pearl in _treasures:
		if _collected.has(pearl.name):
			continue
		pearl.advance(delta, feet)
		if pearl.global_position.distance_to(center) <= 0.86:
			_collected[pearl.name] = true
			pearl.hide()
			message = "Pearl found!    ·    %d / %d" % [_collected.size(), _treasures.size()]
	return message
