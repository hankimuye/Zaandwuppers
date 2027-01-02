extends SceneTree
## Dedicated settings, network update size and per-player precision.
const Options := preload("res://deathmatch/server_options.gd")
const Snapshot := preload("res://deathmatch/snapshot.gd")
const Battle := preload("res://deathmatch/battle.gd")
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	failures += int(not ok)
	print("PASS " if ok else "FAIL ", label)


func _run() -> void:
	var defaults := Options.parse(["--dedicated"])
	_check(defaults.port == 24680 and defaults.limit == 4 and defaults.seconds == 300, "defaults")
	var custom := Options.parse(["--dedicated", "--players", "8", "--minutes", "60",
			"--port", "60000", "--map", "breakwater"])
	_check(custom.map == 1 and custom.port == 60000 and custom.limit == 8 and
			custom.seconds == 3600, "dedicated limits")
	for invalid in [["--players", "9"], ["--minutes", "0"], ["--map", "missing"], ["--port"],
			["--port", "65536"], ["--players", "4", "--players", "5"]]:
		_check(Options.parse(["--dedicated"] + invalid).is_empty(), "reject " + str(invalid))
	var battle := Battle.new()
	root.add_child(battle)
	for i in 8:
		# Deliberately use IDs with the same low bits, beyond float32 precision.
		var id := 2000000001 + i * 8
		battle.join(id, "𐐀".repeat(16), i % 2)
		var player := battle.fighters[id]
		player.spawn(Vector3(i, 0, i), 12, 123)
		player.gun.collect_weapon(5)
		player.gun.water = 19
		player.score = 300 + i
		player.soak = i % 5
		player.aim = Vector2(0.35, -0.02)
		player.gun.submerged = i % 2 == 0
	var data := battle.snapshot()
	var bytes := Snapshot.encode(data)
	_check(bytes.size() <= 1100, "eight players fit in %d bytes before RPC headers" % bytes.size())
	var decoded := Snapshot.decode(bytes)
	_check(decoded == data, "round trip IDs, names, movement, equipment and score")
	var colours := {}
	for p in decoded.values():
		colours[p.colour] = true
	_check(colours.size() == 8, "eight different capsule colours")
	battle.free()
	quit(1 if failures else 0)
