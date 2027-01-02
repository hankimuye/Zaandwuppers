extends RefCounted
## Each listener reconstructs a stride from the player's actual ground travel.
const Sound := preload("res://player/sound_settings.gd")
const Footsteps := preload("res://player/footsteps.gd")
const BOOTS := [
	preload("res://player/sfx/boot_1.ogg"), preload("res://player/sfx/boot_2.ogg"),
	preload("res://player/sfx/boot_3.ogg"), preload("res://player/sfx/boot_4.ogg"),
]
const LAND := preload("res://player/sfx/land.ogg")
const SNORE := preload("res://player/sfx/snore.ogg")
var _stride := Footsteps.new()
var _next := 0


func travel(host: Node3D, displacement: Vector3, grounded: bool, swimming: bool,
		crawling: bool, delta: float, remote := false) -> void:
	var distance := Vector2(displacement.x, displacement.z).length()
	var cue := _stride.advance(distance, grounded, swimming, crawling, delta)
	if cue == &"":
		return
	var effect: AudioStream = BOOTS[_next]
	var gain := -12.0
	var pitch := 1.0
	match cue:
		&"land":
			effect = LAND
			gain = -7.0
		&"crawl":
			gain = -19.0
			pitch = 0.83
		&"run":
			gain = -9.0
			pitch = 1.08
	_next = (_next + 1) % BOOTS.size()
	if remote:
		Sound.spatial(host, host.global_position, effect, gain, pitch, 22.0)
	else:
		Sound.local(host, effect, gain, pitch)


static func snore(host: Node) -> void:
	Sound.local(host, SNORE, -5.0)
