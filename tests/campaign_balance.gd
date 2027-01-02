extends SceneTree
## Check the live weapon and HUD in every campaign slot. The older courtyard
## fixtures also serve as placeholders, so verify their standalone settings.
const Campaign := preload("res://campaign/island_run.gd")
const Island := preload("res://island_run.tscn")
const Session := preload("res://main.gd")
const Save := preload("res://campaign/campaign_save.gd")
const SHOTS := [24, 8, 8, 3, 24, 2, 4]
const SOAK := [1, 3, 2, 4, 1, 6, 5]
const VATS := {"Small": 3, "Medium": 6, "Large": 12, "GalleryBarrel": 24}
var failures := 0
var checks := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	checks += 1
	failures += int(not ok)
	print("PASS " if ok else "FAIL ", label)


func _loadout(level: Session) -> bool:
	var gun := level.pistol
	if gun.water != 24 or gun.capacity != 24 or level.overlay._capacity != 24:
		return false
	for i in SHOTS.size():
		gun.collect_weapon(i + 1)
		level.overlay.show_weapon(gun, gun.strength())
		if level.overlay.shots_left() != SHOTS[i] or gun.strength() != SOAK[i]:
			return false
	return true


func _vats(level: Session) -> void:
	var gun := level.pistol
	gun.pack = 6
	var sequence := 1
	gun.select_weapon(1, 1, sequence, gun.STARTER)
	for id: String in VATS:
		var vat: Session.Barrel = level.get_node("Encounter/Vats/" + id)
		level.player.position = vat.global_position + Vector3(0, 0.01, 1.05)
		await physics_frame
		var aim := Basis.looking_at(vat.global_position + Vector3.UP * vat.water_y - level.eyes.global_position)
		gun.water = 0
		gun.update_dip(0.25, aim)
		sequence += 1
		var amount := gun.refill(1, 1, sequence, aim)
		var renewable: bool = id == "GalleryBarrel"
		_check(amount == VATS[id] and gun.water == amount
				and gun.pack == 6 and vat.remaining == (-1 if renewable else 0), id + " dip")


func _checkpoints() -> void:
	var save := Save.new()
	var entry := {"slots": [1.0], "selected": 1.0, "water": 9.0,
			"pack": 2.0, "shield": 0.0, "drowsiness": 0.0}
	var old := save._decode(entry)
	_check(old.water_for(12) == 9 and old.water_for(24) == 18 and old.pack == 2, "old fill ratio and reserve")
	entry.water = 9.5
	_check(save._decode(entry) == null, "gateway retains whole units")
	save.profile = {"hero": "fisherman", "difficulty": "hard"}
	_check(save._decode(entry).water_for(24) == 19, "precise odd carry in an island game")
	entry.slots = [1.0, 7.0]
	entry.selected = 7.0
	var rifle := save._decode(entry)
	_check(rifle != null and rifle.selected == 7 and rifle.slots == [1,7], "keep owned rifle across a checkpoint")
	entry.slots = [1.0,8.0]
	_check(save._decode(entry) == null, "reject unrecognised inventory slot")
	entry.slots = [1.0]
	_check(save._decode(entry) == null, "reject unowned rifle selection")
	entry.selected = 1.0
	for bad in [5.5, 6.25, 12.5, "6"]:
		entry.water = bad
		_check(save._decode(entry) == null, "reject malformed water amount %s" % bad)


func _run() -> void:
	_checkpoints()
	var island: Campaign = Island.instantiate()
	island.bridge = 1
	for slot in range(1, Campaign.Route.TOTAL + 1):
		var level := island._make_session(slot)
		root.add_child(level)
		level.set_physics_process(false)
		await physics_frame
		_check(_loadout(level), Campaign.Route.code(slot) + " campaign shots and soak")
		if slot == 1:
			await _vats(level)
		level.free()
	island.free()
	for scene in Campaign.YARDS + [Campaign.START]:
		var practice: Session = scene.instantiate()
		root.add_child(practice)
		practice.pistol.collect_weapon(practice.pistol.BLASTER)
		_check(not practice.campaign_combat and practice.pistol.capacity == 12
				and practice.pistol.strength() == 2 and practice.pistol.shot_cost() == 2,
				scene.resource_path + " original setup")
		practice.free()
	await process_frame
	print("Campaign balance ", checks, " checks, ", failures, " failures")
	quit(1 if failures else 0)
