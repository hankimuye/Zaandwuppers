extends SceneTree
## Only touch fresh, private test IDs. Existing island and gateway runs are read-only.
const Library := preload("res://campaign/save_library.gd")
const Island := preload("res://island_run.tscn")
const Store := preload("res://campaign/slot_store.gd")
const Gear := preload("res://campaign/entry_gear.gd")
const Save := preload("res://campaign/campaign_save.gd")
var failures := 0
var checks := 0
var menus := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	checks += 1
	failures += int(not ok)
	print("PASS " if ok else "FAIL ", label)


func _row(id: String) -> Dictionary:
	for item in Library.games():
		if item.id == id:
			return item
	return {}


func _new(hero: int):
	var game = Island.instantiate()
	_check(game.new_game(hero) == "" and game.new_game(1 - hero) != "", "only one character selection")
	root.add_child(game)
	_check(game.bridge == -1 and game.session.hero == game.heroes[hero], "chosen hero on the quay")
	game._lock_bridge(1)
	_check(game.save.generation == 1 and game.save.completed == 0, "bridge creates first autosave")
	return game


func _run() -> void:
	var first = _new(0)
	var a := _row(first.save.id)
	_check(a.hero == 0 and a.difficulty == 1 and not a.legacy and not a.recovered, "first named checkpoint")
	first.free()
	var second = _new(1)
	var b := _row(second.save.id)
	_check(a.id != b.id and b.hero == 1 and b.difficulty == 1 and _row(a.id) == a,
			"same bridge, independent saves")
	second.free()

	var run = Island.instantiate()
	run.menu_requested.connect(func(): menus += 1)
	_check(run.load_game(b, 0) == "", "resume the second campaign")
	root.add_child(run)
	_check(run.current == 0 and run.session.player.position.z < -42 and run.bridge == 1
			and run.session.hero.id == &"urker_woman" and run.session.hero.display_name == "Naatjen",
			"bridge save opens the practice court with the saved character")
	run.session.menu_requested.emit()
	_check(menus == 1, "courtyard can return to menu")
	run._enter_realm(1)
	await process_frame
	_check(run.current == 1 and run.new_game(0) != "" and run.session.hero.id == &"urker_woman",
			"character remains locked in the level")
	run.session.menu_requested.emit()
	_check(menus == 2, "scored level can return to menu")
	var gun = run.session.pistol
	gun.collect_weapon(2)
	gun.water = 10
	var gear := Gear.new(gun, 2, 31.5)
	_check(run.save.commit(1, gear) == "", "autosave the next entrance")
	run.free()
	var updated := _row(b.id)
	_check(updated.hero == 1 and updated.completed == 1 and updated.generation == 2
			and updated.location.begins_with("1-2"), "listing follows latest valid generation")
	_check(Library.erase(b) != "" and not Library.open_game(b) and _row(updated.id) == updated,
			"stale selection cannot erase or load newer data")
	run = Island.instantiate()
	_check(run.load_game(updated) == "", "load the level checkpoint")
	root.add_child(run)
	_check(run.current == 2 and run.session.hero == run.heroes[1] and run.session.pistol.slot == 2
			and run.session.pistol.water == 10 and run.session.shield == 2 and run.session.drowsiness == 31.5,
			"restore the exact next entrance without crossing the island again")
	run.free()

	var path: String = Store.ROOT + updated.id + "/"
	var bad := FileAccess.open(path + Store.SLOTS[1], FileAccess.WRITE)
	bad.store_string("incomplete")
	bad.close()
	var backup := _row(updated.id)
	_check(backup.recovered and backup.generation == 1 and backup.hero == 1,
			"a broken second write exposes the older checkpoint as recovered")
	_check(Library.erase(updated) != "" and Library.erase(backup) == "" and _row(updated.id).is_empty()
			and not DirAccess.dir_exists_absolute(path), "delete both copies after recovery")
	_check(_row(a.id) == a and Library.erase(a) == "" and Library.erase(a) != "", "delete only the selected run")

	var gateway := Save.new()
	gateway.id = Crypto.new().generate_random_bytes(16).hex_encode()
	if DirAccess.dir_exists_absolute(Store.ROOT + gateway.id):
		quit(1)
		return
	_check(gateway.restore() == "" and gateway.commit(1, gear) == "", "independent gateway fixture")
	var forged := a.duplicate()
	forged.id = gateway.id
	_check(_row(gateway.id).is_empty() and Library.erase(forged) != ""
			and gateway.restore() == "" and gateway.completed == 1, "gateway is neither listed nor deletable")
	gateway.store.delete_save(gateway.id, gateway.generation, gateway.digest)
	print("Menu saves ", checks, " checks, ", failures, " failures")
	quit(1 if failures else 0)
