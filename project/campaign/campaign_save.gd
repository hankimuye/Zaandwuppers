extends RefCounted
## One campaign checkpoint. The store handles files, the campaign validates their meaning.
const Store := preload("res://campaign/slot_store.gd")
const Route := preload("res://campaign/world_route.gd")
const Gear := preload("res://campaign/entry_gear.gd")
const Pistol := preload("res://player/water_pistol.gd")
const REVISION := "courtyards-v1"

var id := "a9d303d61ca100c149be4207d69c34d0"
var store := Store.new()
var revision := REVISION
var route := Route.new()
var completed: int:
	get: return route.completed
var gear: Gear
var recovered := false
var generation := 0
var _digest := ""
var _loaded := false


func restore() -> String:
	_loaded = false
	var result := store.read_save(id)
	var slot := 0
	var entry: Gear
	if result.error == "":
		var data: Dictionary = result.payload
		if data.size() != 4 or not data.get("campaign") is String or data.campaign != revision \
				or not data.has("entry") or not data.get("last_level") is String:
			return "SAVE_UNSUPPORTED"
		for number in range(1, Route.TOTAL + 1):
			if data.get("last_level") == Route.code(number):
				slot = number
				break
		if slot == 0:
			return "SAVE_LEVEL"
		if slot % Route.PER_WORLD == 0:
			if data.entry != null:
				return "SAVE_GEAR"
		else:
			entry = _decode(data.entry)
			if entry == null:
				return "SAVE_GEAR"
	elif result.error != "SAVE_MISSING":
		return result.error
	route.completed = slot
	gear = entry
	generation = result.generation
	_digest = result.digest
	recovered = result.recovered
	_loaded = true
	return ""


func commit(slot: int, entry: Gear) -> String:
	if not _loaded or slot != completed + 1 or slot > Route.TOTAL:
		return "SAVE_LEVEL"
	if (slot % Route.PER_WORLD == 0) != (entry == null):
		return "SAVE_GEAR"
	var payload := {"adventure_id": id, "campaign": revision, "last_level": Route.code(slot), "entry": null}
	if entry:
		# Use JSON number types so the store can compare the staged copy exactly.
		var slots := []
		for weapon in entry.slots:
			slots.append(float(weapon))
		payload.entry = {"slots": slots, "selected": float(entry.selected), "water": float(entry.water),
				"pack": float(entry.pack), "shield": float(entry.shield), "drowsiness": entry.drowsiness}
		if _decode(payload.entry) == null:
			return "SAVE_GEAR"
	var result := store.write_save(id, payload, generation, _digest)
	if result.error != "":
		return result.error
	route.finish(slot)
	gear = entry
	generation = result.generation
	_digest = result.digest
	recovered = false
	return ""


static func _integer(value: Variant, low: int, high: int) -> bool:
	return value is float and value >= low and value <= high and floorf(value) == value


static func _decode(data: Variant) -> Gear:
	if not data is Dictionary or data.size() != 6 or not data.get("slots") is Array:
		return null
	if not _integer(data.get("selected"), 1, 6) or not _integer(data.get("shield"), 0, 3) \
			or not _integer(data.get("water"), Gear.MIN_WATER, Pistol.CAPACITY) \
			or not _integer(data.get("pack"), 0, Pistol.PACK_CAPACITY):
		return null
	if not data.get("drowsiness") is float or not is_finite(data.drowsiness) \
			or data.drowsiness < 0 or data.drowsiness > Gear.MAX_DROWSINESS:
		return null
	var gun := Pistol.new(null, 0, 0)
	var previous := 0
	for slot in data.slots:
		if not _integer(slot, previous + 1, 6) or not Pistol.WEAPONS.has(int(slot)):
			return null
		previous = int(slot)
		gun.collect_weapon(previous)
	if not data.slots.has(float(Pistol.STARTER)) or not gun.owns(int(data.selected)):
		return null
	gun.slot = int(data.selected)
	gun.water = int(data.water)
	gun.pack = int(data.pack)
	return Gear.new(gun, int(data.shield), data.drowsiness)
