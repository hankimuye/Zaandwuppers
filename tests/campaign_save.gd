extends SceneTree
## Work in one new adventure, leaving the player's campaign alone.
const Save := preload("res://campaign/campaign_save.gd")
const Store := preload("res://campaign/slot_store.gd")
const Gear := preload("res://campaign/entry_gear.gd")
const Pistol := preload("res://player/water_pistol.gd")

var id := Crypto.new().generate_random_bytes(16).hex_encode()
var base := Store.ROOT + id + "/"
var a := base + Store.SLOTS[0]
var b := base + Store.SLOTS[1]
var failures := 0


func _check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
	print("PASS " if ok else "FAIL ", label)


func _reader() -> Save:
	var save := Save.new()
	save.id = id
	return save


func _initialize() -> void:
	if DirAccess.dir_exists_absolute(base):
		quit(1)
		return
	_run()
	for file in [a, b]:
		if FileAccess.file_exists(file):
			DirAccess.remove_absolute(file)
	if DirAccess.dir_exists_absolute(base):
		DirAccess.remove_absolute(base)
	print("ZA-04P campaign save failures: ", failures)
	quit(0 if failures == 0 else 1)


func _run() -> void:
	var gun := Pistol.new(null, 1, 1)
	gun.collect_weapon(3)
	gun.collect_weapon(6)
	gun.water = 9
	gun.pack = 4
	var gear := Gear.new(gun, 2, 31.25)
	var save := _reader()
	_check(save.restore() == "" and save.completed == 0 and save.gear == null
			and not DirAccess.dir_exists_absolute(base), "an empty campaign needs no disk writes")
	_check(save.commit(2, gear) != "" and not FileAccess.file_exists(a), "cannot skip the first exit")
	var error := save.commit(1, gear)
	_check(error == "" and save.generation == 1, "first completion writes one checkpoint")
	if error != "":
		return
	var other := _reader()
	_check(other.restore() == "" and other.completed == 1 and other.gear != null
			and other.gear.slots == gear.slots and other.gear.selected == 6 and other.gear.water == 9
			and other.gear.pack == 4 and other.gear.shield == 2 and other.gear.drowsiness == 31.25,
			"another instance restores the exact entrance including fractional drowsiness")
	var first := FileAccess.get_file_as_bytes(a)
	_check(save.commit(2, gear) == "" and FileAccess.file_exists(b)
			and FileAccess.get_file_as_bytes(a) == first, "second exit keeps the first slot intact")
	var second := FileAccess.get_file_as_bytes(b)
	_check(other.commit(2, gear) != "" and other.completed == 1 and FileAccess.get_file_as_bytes(a) == first
			and FileAccess.get_file_as_bytes(b) == second, "a stale writer cannot displace a newer checkpoint")
	var file := FileAccess.open(b, FileAccess.WRITE)
	file.store_buffer(second.slice(0, 17))
	file.close()
	var backup := _reader()
	_check(backup.restore() == "" and backup.recovered and backup.completed == 1
			and backup.gear != null and backup.gear.selected == 6, "truncated latest slot reports recovery")
	_check(backup.commit(2, gear) == "" and FileAccess.get_file_as_bytes(a) == first
			and FileAccess.get_file_as_bytes(b) == second, "repeating the exit repairs only the damaged slot")

	# A valid envelope with an unknown campaign or invalid gear must survive untouched.
	var store := Store.new()
	var original := store.read_save(id)
	for change in [{"campaign": "future"}, {"campaign": {}}, {"last_level": 1.0},
			{"last_level": "2-0"}, {"last_level": "1-5"}, {"entry": []}, {"slots": [1.0, "6"]},
			{"entry": null}, {"selected": 4.0}, {"slots": [1.0, 6.0, 6.0]}, {"slots": [6.0]},
			{"water": 9.5}, {"pack": 7.0}, {"shield": -1.0}, {"drowsiness": 51.0}]:
		var payload: Dictionary = original.payload.duplicate(true)
		var field: String = change.keys()[0]
		if payload.has(field):
			payload[field] = change[field]
		else:
			payload.entry[field] = change[field]
		DirAccess.remove_absolute(b)
		var result := store.write_save(id, payload, 1)
		var before := FileAccess.get_file_as_bytes(b)
		var reader := _reader()
		_check(result.error == "" and reader.restore() != "" and reader.commit(1, gear) != ""
				and FileAccess.get_file_as_bytes(a) == first and FileAccess.get_file_as_bytes(b) == before,
				"preserve both slots when the newest contains " + str(change))
