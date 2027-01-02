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


static func _play(host: Node, id: int) -> void:
	# A direct F6 launch bypasses the menu.
	if AudioServer.get_bus_index(EFFECTS) < 0:
		var settings := new()
		settings.load_settings()
	if AudioServer.is_bus_mute(AudioServer.get_bus_index(EFFECTS)):
		return
	var effect := Clips.clip(id)
	# Non-realtime headless sessions have no device to drain playback.
	if AudioServer.get_driver_name() == "Dummy" and DisplayServer.get_name() == "headless":
		return
	var player := AudioStreamPlayer.new()
	player.bus = EFFECTS
	player.stream = effect
	player.finished.connect(player.queue_free)
	host.add_child(player)
	player.play()
