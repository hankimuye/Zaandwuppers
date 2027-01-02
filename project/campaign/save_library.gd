extends RefCounted
## Menu access to island checkpoints only. Every run owns its own slot pair.
const Save := preload("res://campaign/campaign_save.gd")
const Store := preload("res://campaign/slot_store.gd")
const Route := preload("res://campaign/world_route.gd")
const REVISION := "three-bridges-v2"
const MODES := ["easy", "medium", "hard"]
const HEROES := ["fisherman", "urker_woman"]
const LEGACY := ["ac82ca0123044db19ec48f84f9229a69", "77186ff0dd934356b26420d83aad9981",
		"fc16f2dc1a9e483d8a6e4d8d8613fc59"]
const LEVELS := ["Sun Gate", "Bucket Bazaar", "Kiln Steps", "Pennant Run", "Sandglass",
		"Chalk Shaft", "Rattleworks", "Whispering Forks", "Lantern Vault", "Stien",
		"Reed Locks", "Shell Breakwater", "Bell Foundry", "Funnel Court", "Crown Reef",
		"Quilt Gardens", "Midnight Nursery", "Lost Slippers", "Last Chime", "The Sandman's Throne"]


static func begin(save: Save, hero: int, difficulty: int, source: Save = null) -> String:
	if hero < 0 or hero >= HEROES.size() or difficulty < 0 or difficulty >= MODES.size():
		return "SAVE_PROFILE"
	save.id = Crypto.new().generate_random_bytes(16).hex_encode()
	save.revision = REVISION
	save.profile = {"hero": HEROES[hero], "difficulty": MODES[difficulty]}
	return save.start(source)


static func _read(id: String) -> Save:
	var save := Save.new()
	save.id = id
	var result := save.store.read_save(id)
	if result.error != "":
		return null
	var data: Dictionary = result.payload
	var lane := LEGACY.find(id)
	if lane >= 0:
		save.revision = "three-bridges-v1-" + MODES[lane]
	else:
		save.revision = REVISION
		if not data.get("profile") is Dictionary:
			return null
		var profile: Dictionary = data.profile
		if profile.size() != 2 or profile.get("hero") not in HEROES or profile.get("difficulty") not in MODES:
			return null
		save.profile = profile
	return save if save._restore(result) == "" else null


static func _location(done: int) -> String:
	if done == Route.TOTAL:
		return "Campaign complete"
	if done % Route.PER_WORLD == 0:
		return "Courtyard · " + Route.WORLDS[Route.world(done + 1) - 1]
	var level: String = LEVELS[done] if done < LEVELS.size() else Route.WORLDS[Route.world(done + 1) - 1]
	return Route.code(done + 1) + " · " + level


static func _row(save: Save) -> Dictionary:
	var old := save.profile.is_empty()
	return {"id": save.id, "hero": -1 if old else HEROES.find(save.profile.hero),
			"difficulty": LEGACY.find(save.id) if old else MODES.find(save.profile.difficulty),
			"completed": save.completed, "location": _location(save.completed), "modified": save.modified,
			"recovered": save.recovered, "legacy": old, "generation": save.generation, "digest": save.digest}


static func games() -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	for id in Store.new().list_ids():
		var save := _read(id)
		if save:
			list.append(_row(save))
	list.sort_custom(func(a: Dictionary, b: Dictionary): return a.modified > b.modified)
	return list


# Never act on stale selection data. This also protects unrelated saves
# (including the independent gateway trial) from a fabricated menu entry.
static func open_game(row: Dictionary) -> Save:
	if not row.get("id") is String:
		return null
	var save := _read(row.id)
	return save if save and _row(save) == row else null


static func erase(row: Dictionary) -> String:
	var save := open_game(row)
	if not save:
		return "SAVE_STALE"
	return save.store.delete_save(save.id, save.generation, save.digest)
