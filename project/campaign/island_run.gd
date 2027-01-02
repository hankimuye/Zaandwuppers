extends "res://campaign/realm_sequence.gd"
## Launch fixes the character. The bridge fixes the difficulty and creates
## the first checkpoint. Loading a run restores both before any gameplay.
const Library := preload("res://campaign/save_library.gd")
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
	18: preload("res://lost_slippers_trial.tscn"),
	19: preload("res://last_chime_trial.tscn"),
	20: preload("res://sandman_throne_trial.tscn"),
}
const Approach := preload("res://campaign/approach.gd")
const MODES := ["Easy", "Medium", "Hard"]
var bridge := -1
@export var heroes: Array[Hero]
var _choice := 0
var _configured := false


func new_game(index: int) -> String:
	if _configured or is_inside_tree() or index < 0 or index >= heroes.size():
		return "SAVE_PROFILE"
	_choice = index
	_configured = true
	return ""


func load_game(row: Dictionary, legacy_hero := -1) -> String:
	if _configured or is_inside_tree():
		return "SAVE_PROFILE"
	var existing := Library.open_game(row)
	if not existing:
		return "SAVE_STALE"
	if row.legacy:
		var error := Library.begin(save, legacy_hero, row.difficulty, existing)
		if error != "":
			return error
		_choice = legacy_hero
	else:
		save = existing
		route = save.route
		_choice = row.hero
	bridge = row.difficulty
	_configured = true
	return ""


func _ready() -> void:
	_configured = true
	_show(0 if route.completed % Route.PER_WORLD == 0 else route.completed + 1)


func _show_hall() -> void:
	var walk: Approach = START.instantiate()
	walk.bridge = bridge
	walk.hero = heroes[_choice]
	walk.bridge_crossed.connect(_lock_bridge, CONNECT_ONE_SHOT)
	walk.realm_entered.connect(_enter_realm)
	session = walk
	if menu_requested.has_connections():
		walk.menu_requested.connect(menu_requested.emit)
	add_child(walk)
	walk.halls.set_progress(route.completed)
	if _new_gate:
		walk.overlay.feedback(Route.WORLDS[_new_gate - 1] + " unlocked")
		_new_gate = 0


func _lock_bridge(index: int) -> void:
	if bridge >= 0:
		return
	bridge = index
	_save_bridge()


func _save_bridge() -> void:
	_error = Library.begin(save, _choice, bridge)
	if _error != "":
		session.overlay.feedback("Checkpoint unavailable    ·    T   Retry")
		return
	var walk := session as Approach
	walk.halls.set_progress(route.completed)
	walk.overlay.feedback(MODES[bridge] + "    ·    Locked    ·    Saved")


func _enter_realm(number: int) -> void:
	if bridge < 0 or not route.unlocked(number) or _error != "":
		return
	var first := (number - 1) * Route.PER_WORLD + 1
	# Completed doors replay the first stage. The active one resumes its next stage.
	_change(first if route.completed >= number * Route.PER_WORLD else route.completed + 1)


func _entry_capacity(_slot: int) -> int:
	# The scorecard previews the next level's tank without spawning that level.
	return Session.Pistol.LARGE_CAPACITY


func _make_session(slot: int) -> Session:
	var level: Session
	if LEVELS.has(slot):
		level = LEVELS[slot].instantiate()
	else:
		# Temporary encounters also serve the independent twelve-unit gateway trial.
		level = super(slot)
		level.campaign_combat = true
	level.hero = heroes[_choice]
	level.difficulty = bridge as Session.Watch.Difficulty
	var hud := level.get_node("Canvas/Overlay")
	hud.visual_refill = true
	return level


func _hall_key(key: Key) -> void:
	if session.paused:
		return
	if _error != "" and key == KEY_T:
		_save_bridge()


func _commit() -> void:
	super()
	if current == Route.TOTAL and _error == "":
		session.overlay.result_title = "Campaign complete"
		session.overlay.gateway_news = "Klaas Vaak is asleep"
