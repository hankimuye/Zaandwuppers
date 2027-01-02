extends RefCounted
## Volumes are local preferences shared by all adventures. A new menu reuses
## the named buses so returning to the title never changes a playing stream.
const Clips := preload("res://player/water_audio.gd")
const EFFECTS := &"Effects"
const MUSIC := &"Music"
const DEFAULT_EFFECTS := 80
const DEFAULT_MUSIC := 65
var effects := DEFAULT_EFFECTS
var music := DEFAULT_MUSIC
var _path: String
var _next_preview := 0


func _init(path := "user://sound.cfg") -> void:
	_path = path


func load_settings() -> Error:
	var config := ConfigFile.new()
	var result := config.load(_path)
	set_effects(_read(config, "effects", DEFAULT_EFFECTS))
	set_music(_read(config, "music", DEFAULT_MUSIC))
	return OK if result == ERR_FILE_NOT_FOUND else result


func save_settings() -> Error:
	var config := ConfigFile.new()
	config.set_value("sound", "effects", effects)
	config.set_value("sound", "music", music)
	return config.save(_path)


static func _read(config: ConfigFile, key: String, fallback: int) -> int:
	var value: Variant = config.get_value("sound", key, fallback)
	if value is int and value >= 0 and value <= 100:
		return value
	return fallback


func set_effects(percent: float) -> void:
	effects = _apply(EFFECTS, percent)


func set_music(percent: float) -> void:
	music = _apply(MUSIC, percent)


static func _apply(bus: StringName, percent: float) -> int:
	var index := AudioServer.get_bus_index(bus)
	if index < 0:
		index = AudioServer.bus_count
		AudioServer.add_bus()
		AudioServer.set_bus_name(index, bus)
		AudioServer.set_bus_send(index, &"Master")
	var amount := roundi(clampf(percent, 0.0, 100.0))
	AudioServer.set_bus_volume_db(index, linear_to_db(maxi(1, amount) / 100.0))
	AudioServer.set_bus_mute(index, amount == 0)
	return amount


func preview(host: Node) -> void:
	var now := Time.get_ticks_msec()
	if effects > 0 and now >= _next_preview:
		_next_preview = now + 110
		_play(host, Clips.DROP)


static func fire(host: Node, slot: int) -> void:
	_play(host, slot)


static func refill(host: Node) -> void:
	_play(host, Clips.FILL)


static func chime(host: Node) -> void:
	_play(host, Clips.CHIME)


static func impact(host: Node) -> void:
	_play(host, Clips.IMPACT)


static func peal(host: Node) -> void:
	_play(host, Clips.PEAL)


static func effects_enabled() -> bool:
	# A direct F6 launch bypasses the menu.
	if AudioServer.get_bus_index(EFFECTS) < 0:
		var settings := new()
		settings.load_settings()
	return not AudioServer.is_bus_mute(AudioServer.get_bus_index(EFFECTS))


static func _play(host: Node, id: int) -> void:
	if effects_enabled():
		local(host, Clips.clip(id))


static func local(host: Node, effect: AudioStream, gain := 0.0, pitch := 1.0) -> void:
	if not effects_enabled() or _silent_driver():
		return
	var player := AudioStreamPlayer.new()
	player.bus = EFFECTS
	player.stream = effect
	player.volume_db = gain
	player.pitch_scale = pitch
	player.finished.connect(player.queue_free)
	host.add_child(player)
	player.play()


static func spatial(host: Node3D, at: Vector3, effect: AudioStream, gain: float, pitch: float,
		reach := 42.0) -> void:
	if not effects_enabled() or _silent_driver():
		return
	var camera := host.get_viewport().get_camera_3d()
	if not camera or camera.global_position.distance_squared_to(at) >= reach * reach:
		return
	var player := AudioStreamPlayer3D.new()
	player.bus = EFFECTS
	player.stream = effect
	player.pitch_scale = pitch
	player.unit_size = reach / 6.0
	player.max_distance = reach
	player.volume_db = gain
	player.max_db = gain
	player.finished.connect(player.queue_free)
	host.add_child(player)
	player.global_position = at
	player.play()


static func _silent_driver() -> bool:
	# Non-realtime headless sessions have no device to drain playback.
	return AudioServer.get_driver_name() == "Dummy" and DisplayServer.get_name() == "headless"
