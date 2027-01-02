extends SceneTree
## Use a unique file and the real session. The headless Dummy driver prepares
## clips without a speaker, so these checks inspect waveforms and mixer state.
const Settings := preload("res://player/sound_settings.gd")
const Clips := preload("res://player/water_audio.gd")
var failures := 0
var checks := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	checks += 1
	failures += int(not ok)
	print("PASS " if ok else "FAIL ", label)


func _run() -> void:
	var path := "user://test-sound-%d-%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
	var sound := Settings.new(path)
	var master := AudioServer.get_bus_volume_db(0)
	_check(sound.load_settings() == OK and sound.effects == 80 and sound.music == 65,
			"first start has independent defaults")
	var buses := AudioServer.bus_count
	var fx := AudioServer.get_bus_index(Settings.EFFECTS)
	var score := AudioServer.get_bus_index(Settings.MUSIC)
	_check(fx > 0 and score > 0 and fx != score, "two separate buses")
	sound.set_effects(0)
	sound.set_music(44)
	_check(AudioServer.is_bus_mute(fx) and not AudioServer.is_bus_mute(score)
			and is_equal_approx(db_to_linear(AudioServer.get_bus_volume_db(score)), 0.44),
			"silence effects and keep the music live")
	sound.preview(root)
	_check(not Clips._cache.has(Clips.DROP), "zero effects gives no preview")
	sound.set_effects(33)
	sound.set_music(0)
	sound.preview(root)
	_check(AudioServer.is_bus_mute(score) and not AudioServer.is_bus_mute(fx)
			and is_equal_approx(db_to_linear(AudioServer.get_bus_volume_db(fx)), 0.33)
			and Clips._cache.has(Clips.DROP), "silence music and hear the slider preview")
	_check(sound.save_settings() == OK, "save options independently of adventures")
	var fresh := Settings.new(path)
	_check(fresh.load_settings() == OK and fresh.music == 0 and fresh.effects == 33
			and AudioServer.bus_count == buses, "reload both levels without adding duplicate buses")
	var config := ConfigFile.new()
	config.set_value("sound", "music", "invalid")
	config.set_value("sound", "effects", 40)
	config.save(path)
	fresh.load_settings()
	_check(fresh.music == Settings.DEFAULT_MUSIC and fresh.effects == 40, "invalid field falls back alone")
	DirAccess.remove_absolute(path)
	sound.set_effects(180)
	_check(AudioServer.get_bus_volume_db(fx) == 0.0 and sound.effects == 100
			and AudioServer.get_bus_volume_db(0) == master, "cap at unity and leave master alone")

	var game := preload("res://main.tscn").instantiate()
	game.play_encounter = false
	root.add_child(game)
	game.set_physics_process(false)
	await physics_frame
	game.pistol.water = 0
	game._sequence += 1
	game._act(&"fire")
	game._sequence += 1
	game._act(&"use")
	_check(not Clips._cache.has(1) and not Clips._cache.has(Clips.FILL),
			"empty trigger and failed refill are quiet")
	game.pistol.water = 1
	game._sequence += 1
	game._act(&"fire")
	_check(Clips._cache.has(1) and game.pistol.water == 0, "paid jet cues the pistol")
	game.player.position = game.station.position + Vector3(0, 0.01, 1.08)
	await physics_frame
	game.eyes.look_at(game.station.position + Vector3.UP * game.station.water_y)
	game._aim = game.eyes.global_basis
	game.pistol.advance(1.0)
	game.pistol.update_dip(0.5, game._aim)
	game._sequence += 1
	game._act(&"use")
	_check(Clips._cache.has(Clips.FILL) and game.pistol.water == game.pistol.capacity,
			"water transfer cues the refill")
	var samples := []
	for id in range(Clips.IMPACT, Clips.Pistol.WEAPONS.size() + 1):
		var wav := Clips.clip(id)
		var data := wav.data
		var peak := 0
		for i in range(0, data.size(), 2):
			peak = maxi(peak, absi(data.decode_s16(i)))
		_check(peak > 1000 and peak < 32767 and wav == Clips.clip(id) and not samples.has(data),
				"distinct reusable waveform %d with headroom" % id)
		samples.append(data)
	_check(is_equal_approx(Clips.clip(Clips.Pistol.RIFLE).get_length(), Clips.Pistol.RIFLE_INTERVAL),
			"pump sound spans one complete reload")
	game.free()
	print("Menu sound ", checks, " checks, ", failures, " failures")
	quit(1 if failures else 0)
