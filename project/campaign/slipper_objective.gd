extends "res://campaign/courtyard_objective.gd"
## Walk through either half first. A partial pair survives a detour or a
## repeated crossing. Only the lone star leads out of this room.
signal marked(at: Vector3)
const Arch := preload("res://levels/slipper_arch.gd")
const Sound := preload("res://player/sound_settings.gd")
const BOTH := 3
const MARKS := ["Sun", "Moon"]
var pairs := [0, 0]
var _arches: Array[Arch] = []
var _time := 0.0
@onready var _star: Arch = $Star


func bind_level(gate: Gate, player: CharacterBody3D) -> void:
	super(gate, player)
	_released = false
	gate.mark_switches()
	_arches.assign($Pairs.get_children())
	var available := [0, 0]
	for arch in _arches:
		available[arch.motif] |= 2 if arch.right_foot else 1
	assert(available == [BOTH, BOTH] and _arches.size() == 4)


func lever_hint() -> String:
	# These pads are activated by walking. The panel shows each half separately.
	return ""


func _step_on_pad(feet: Vector3) -> String:
	for arch in _arches:
		var bit := 2 if arch.right_foot else 1
		if pairs[arch.motif] & bit:
			continue
		var point := arch.to_local(feet)
		# Stay inside the opening, including ordinary jumps. A player on
		# the other storey or passing outside a column never trips the pad.
		if Vector2(point.x, point.z).length_squared() > 4.0 or point.y < -0.1 or point.y > 1.35:
			continue
		pairs[arch.motif] |= bit
		arch.light_up()
		_released = pairs[0] == BOTH and pairs[1] == BOTH
		marked.emit(arch.global_position)
		Sound.chime(self)
		if _released:
			_star.light_up()
			return "Both pairs!    ·    Star gate open"
		if pairs[arch.motif] == BOTH:
			return MARKS[arch.motif] + " pair complete!"
		var other := "downstairs" if arch.right_foot else "upstairs"
		return "%s slipper    ·    Match %s" % [MARKS[arch.motif], other]
	return ""


func advance(delta: float, previous: Vector3, feet: Vector3, gate: Gate,
		half_height := 0.9) -> String:
	var news := "" if _released else _step_on_pad(feet)
	if not _released:
		_time += delta
		for arch in _arches:
			# The other half has been found. Pulse only the missing pad.
			if pairs[arch.motif] == (1 if arch.right_foot else 2):
				arch.beckon(_time)
	var message := super(delta, previous, feet, gate, half_height)
	return news if not news.is_empty() else message
