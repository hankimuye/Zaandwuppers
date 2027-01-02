extends SceneTree
## Dedicated settings, network update size and per-player precision.
const Options := preload("res://deathmatch/server_options.gd")
const Snapshot := preload("res://deathmatch/snapshot.gd")
const Battle := preload("res://deathmatch/battle.gd")
const Outfit := preload("res://deathmatch/outfit.gd")
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	failures += int(not ok)
	print("PASS " if ok else "FAIL ", label)


func _run() -> void:
	var defaults := Options.parse(["--dedicated"])
	_check(defaults.port == 24680 and defaults.limit == 4 and defaults.seconds == 300
			and defaults.map == 2 and not defaults.auto_recharge, "defaults")
	var custom := Options.parse(["--dedicated", "--players", "8", "--minutes", "60",
			"--port", "60000", "--map", "breakwater"])
	_check(custom.map == 1 and custom.port == 60000 and custom.limit == 8 and
			custom.seconds == 3600, "dedicated limits")
	for invalid in [["--players", "9"], ["--minutes", "0"], ["--map", "missing"], ["--port"],
			["--port", "65536"], ["--recharge", "off"], ["--recharge"],
			["--recharge", "auto", "--recharge", "on"], ["--players", "4", "--players", "5"]]:
		_check(Options.parse(["--dedicated"] + invalid).is_empty(), "reject " + str(invalid))
	for index in Options.MAPS.size():
		var server := Options.parse(["--dedicated", "--map", Options.MAPS[index].to_lower(),
				"--recharge", "auto" if index % 2 else "on"])
		_check(server.map == index and server.auto_recharge == bool(index % 2), Options.MAPS[index])
	var battle := Battle.new()
	root.add_child(battle)
	_check(Options.parse(["--dedicated", "--map", "de_bult"]).map == 5, "command line hill")
	_check(Options.parse(["--dedicated", "--map", "kotter"]).map == 7, "command line kotter")
	_check(not Outfit.valid(-1) and not Outfit.valid(4095) and not Outfit.valid(1 << 19)
			and not Outfit.valid(10 << 15), "reject invalid outfit codes")
	var choices := {}
	var legacy := 0
	var exact := true
	for code in Outfit.CODE_MASK + 1:
		if not Outfit.valid(code):
			continue
		var copy := Outfit.pack(Outfit.choice(code, Outfit.HAT), Outfit.choice(code, Outfit.SKIN),
				Outfit.choice(code, Outfit.SHIRT), Outfit.choice(code, Outfit.LOWER),
				Outfit.choice(code, Outfit.HAIR), Outfit.choice(code, Outfit.COLOUR))
		exact = exact and copy == code
		choices[copy] = true
		if code < 4096 and Outfit.choice(code, Outfit.LOWER) < 5:
			legacy += 1
			exact = exact and Outfit.choice(code, Outfit.SHIRT) == ((code >> 6) & 7)
	_check(exact and choices.size() == 100800 and legacy == 1600,
			"100800 distinct outfits including every original combination")
	for part in Outfit.OPTIONS.size():
		var origin := Outfit.pack(4, 7, 9, 6, 3, 8)
		var changed := Outfit.cycle(origin, part, 1)
		_check(Outfit.valid(changed) and Outfit.choice(changed, part) == 0
				and Outfit.cycle(changed, part, -1) == origin, "wrap independently %d" % part)
	for tone: Color in Outfit.SKINS:
		_check(tone.r > tone.g and tone.g >= tone.b, "warm skin tone " + tone.to_html(false))
	for i in 8:
		# Deliberately use IDs with the same low bits, beyond float32 precision.
		var id := 2000000001 + i * 8
		if i < 2:
			battle.join(id, "𐐀".repeat(16), i)
		elif i < 4:
			battle.join(id, "𐐀".repeat(16), i % 2, 584 + i % 2)
		else:
			battle.join(id, "𐐀".repeat(16), i % 2, Outfit.pack(4, i, 8 + i%2, 6, 2 + i%2, i+1))
		var player := battle.fighters[id]
		player.spawn(Vector3(i, 0, i), 12, 123)
		player.gun.collect_weapon(5)
		if i >= 4:
			player.gun.collect_weapon(7)
		player.gun.water = 19
		player.score = 300 + i
		player.soak = i % 6
		player.shield = i % 3
		player.double_time = 10.0 - i
		player.air = maxf(0, 12.0 - 2*i)
		player.swimming = i >= 4
		player.underwater = i % 4 >= 2
		player.aim = Vector2(0.35, -0.02)
		player.gun.submerged = i % 2 == 0
	var data := battle.snapshot()
	for id in data:
		data[id].grounded = not data[id].swimming
	# Include the sign bit of the 32-bit packed word in the round trip.
	var shooter := 2000000001 + 4 * 8
	data[shooter].rifle_reload = Battle.Fighter.Gun.RIFLE_INTERVAL
	data[2000000001 + 6 * 8].rifle_reload = 1.0 / 60.0
	var bytes := Snapshot.encode(data)
	_check(bytes.size() <= 1100, "eight players fit in %d bytes before RPC headers" % bytes.size())
	var decoded := Snapshot.decode(bytes)
	_check(decoded[shooter].slot == 7 and decoded[shooter].owned & (1 << 7)
			and decoded[shooter].rifle_reload == Battle.Fighter.Gun.RIFLE_INTERVAL,
			"slot 7 ownership, selected rifle and full reload coexist")
	_check(decoded == data, "round trip IDs, names, outfits, movement, equipment, timers, water flags and score")
	for hero in 2:
		_check(decoded[2000000001 + hero * 8].outfit == Outfit.defaults(hero)
				and decoded[2000000001 + (hero + 2) * 8].outfit == 584 + hero,
				"default and custom outfit for hero %d" % hero)
	var colours := {}
	for p in decoded.values():
		colours[p.colour] = true
	_check(colours.size() == 8, "eight different scoreboard colours")
	battle.free()
	quit(1 if failures else 0)
