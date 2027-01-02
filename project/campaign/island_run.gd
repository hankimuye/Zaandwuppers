extends "res://campaign/realm_sequence.gd"
## Sharing progression never implies sharing a save. A bridge opens one adventure.
const Hero := preload("res://player/hero.gd")
const START := preload("res://campaign/approach.tscn")
const LEVELS: Dictionary[int, PackedScene] = {
	1: preload("res://sun_gate_trial.tscn"),
	2: preload("res://bucket_bazaar_trial.tscn"),
	3: preload("res://kiln_steps_trial.tscn"),
	4: preload("res://pennant_run_trial.tscn"),
	5: preload("res://sandglass_trial.tscn"),
	6: preload("res://chalk_shaft_trial.tscn"),
	7: preload("res://rattleworks_trial.tscn"),
	8: preload("res://whispering_forks_trial.tscn"),
	9: preload("res://lantern_vault_trial.tscn"),
	10: preload("res://stien_trial.tscn"),
	11: preload("res://reed_locks_trial.tscn"),
	12: preload("res://shell_breakwater_trial.tscn"),
	13: preload("res://bell_foundry_trial.tscn"),
	14: preload("res://funnel_court_trial.tscn"),
	15: preload("res://crown_reef_trial.tscn"),
	16: preload("res://quilt_gardens_trial.tscn"),
	17: preload("res://midnight_nursery_trial.tscn"),
}
const Approach := preload("res://campaign/approach.gd")
const MODES := ["Easy", "Medium", "Hard"]
var adventures := ["ac82ca0123044db19ec48f84f9229a69", "77186ff0dd934356b26420d83aad9981",
		"fc16f2dc1a9e483d8a6e4d8d8613fc59"]
var bridge := -1
@export var heroes: Array[Hero]
var _choice := 0


func _ready() -> void:
	_show(0)


func _show_hall() -> void:
	var walk: Approach = START.instantiate()
	walk.bridge = bridge
	walk.hero = heroes[_choice]
	walk.bridge_crossed.connect(_lock_bridge, CONNECT_ONE_SHOT)
	walk.realm_entered.connect(_enter_realm)
	session = walk
	add_child(walk)
	if bridge < 0:
		walk.overlay.show_choices(heroes)
	walk.halls.set_progress(route.completed)
	if _new_gate:
		walk.overlay.feedback(Route.WORLDS[_new_gate - 1] + " unlocked")
		_new_gate = 0


func _lock_bridge(index: int) -> void:
	if bridge >= 0:
		return
	bridge = index
	session.overlay.show_choices([])
	save.id = adventures[index]
	save.revision = "three-bridges-v1-" + MODES[index].to_lower()
	_load_bridge()


func _load_bridge() -> void:
	_error = save.restore()
	if _error != "":
		session.overlay.feedback("Checkpoint unavailable    ·    T   Retry")
		return
	var walk := session as Approach
	walk.halls.set_progress(route.completed)
	var notice: String = MODES[bridge] + "    ·    Locked"
	if route.completed > 0 and route.completed < Route.TOTAL:
		notice += "    ·    " + Route.code(route.completed + 1)
	if save.recovered:
		notice += "    ·    Recovered"
	walk.overlay.feedback(notice)


func _enter_realm(number: int) -> void:
	if bridge < 0 or not route.unlocked(number) or _error != "":
		return
	var first := (number - 1) * Route.PER_WORLD + 1
	# Completed doors replay the first stage. The active one resumes its next stage.
	_change(first if route.completed >= number * Route.PER_WORLD else route.completed + 1)


func _entry_capacity(slot: int) -> int:
	# The scorecard previews the next level's tank without spawning that level.
	return Session.Pistol.LARGE_CAPACITY if slot == 17 else Session.Pistol.CAPACITY


func _make_session(slot: int) -> Session:
	var level: Session = LEVELS[slot].instantiate() if LEVELS.has(slot) else super(slot)
	level.hero = heroes[_choice]
	level.difficulty = bridge as Session.Watch.Difficulty
	var hud := level.get_node("Canvas/Overlay")
	hud.visual_refill = true
	return level


func _hall_key(key: Key) -> void:
	if session.paused:
		return
	if bridge < 0 and key == KEY_V:
		_choice = (_choice + 1) % heroes.size()
		session.hero = heroes[_choice]
	elif _error != "" and key == KEY_T:
		_load_bridge()
