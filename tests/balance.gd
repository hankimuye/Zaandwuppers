extends SceneTree
## Fire each gun at the earliest legal tick, both with and without a fresh pack.
const Pistol := preload("res://player/water_pistol.gd")
# Per slot: ticks per shot, direct body soak if all streams land, shots from 12, shots from 12 + 6.
const TRIAL := {
	Pistol.STARTER: [12, 1, 12, 18],
	Pistol.BLASTER: [20, 2, 6, 9],
	Pistol.TWIN: [39, 4, 4, 6],
	Pistol.LAUNCHER: [51, 4, 3, 4],
	Pistol.ROTARY: [8, 1, 12, 18],
	Pistol.ROCKET: [66, 6, 2, 3],
}


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var actor := CharacterBody3D.new()
	root.add_child(actor)
	await physics_frame
	var failures := 0
	for slot in TRIAL:
		for packed in [false, true]:
			var ok := _empty_gun(actor, slot, packed)
			print("PASS " if ok else "FAIL ", "slot ", slot, " with pack" if packed else " alone")
			if not ok:
				failures += 1
	print("ZA-04H balance failures: ", failures)
	quit(0 if failures == 0 else 1)


func _empty_gun(actor: CharacterBody3D, slot: int, packed: bool) -> bool:
	var gun := Pistol.new(actor, 1, 1)
	gun.collect_weapon(slot)
	if packed:
		gun.collect_pack()
	var ticks: int = TRIAL[slot][0]
	var shots: int = TRIAL[slot][3 if packed else 2]
	for tick in range(ticks * shots):
		gun.advance(1.0 / 60.0)
		var shot := gun.fire(1, 1, tick + 1, Basis.IDENTITY)
		if tick % ticks != 0:
			if shot.status != "rejected":
				return false
			continue
		if shot.status not in ["shot", "projectile"]:
			return false
		var streams: int = shot.streams.size() if shot.status == "shot" else 1
		if shot.strength * streams != TRIAL[slot][1]:
			return false
	gun.advance(1.0 / 60.0)
	var last := gun.fire(1, 1, ticks * shots + 1, Basis.IDENTITY)
	var left := 2 if packed and slot == Pistol.LAUNCHER else 0
	return last.status == "empty" and gun.water == left and gun.pack == 0
