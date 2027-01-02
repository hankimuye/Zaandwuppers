extends RefCounted
## The encounter owns the listeners. Combat never depends on audibility.
const Guard := preload("res://campaign/sand_guard.gd")
const Sound := preload("res://player/sound_settings.gd")
const THROW := preload("res://player/sfx/throw.ogg")
const WINGS := preload("res://player/sfx/wings.ogg")
const GROWL := preload("res://player/sfx/growl.ogg")
const RUSH := preload("res://player/sfx/rush.ogg")
const CRUMBLE := preload("res://player/sfx/crumble.ogg")
# Attack sound, playback pitch, gain in dB. The same size difference colours
# the wet collapse without making a large monster sound like a slow recording.
const VOICES := {
	"Korrel": [THROW, 1.10, -3.0],
	"Drulepuul": [RUSH, 1.20, -6.0],
	"Druul apien": [THROW, 1.33, -7.0],
	"Mogge": [WINGS, 1.55, -8.0],
	"Kraolesketer": [WINGS, 0.94, -6.0],
	"Zaandwupper": [GROWL, 1.34, -8.0],
	"Zaandkieper": [THROW, 0.87, -5.0],
	"Ouwe logger": [GROWL, 0.86, -7.0],
	"Inkeldekinkeldekoria": [RUSH, 0.80, -6.0],
	"Zaandskipper": [THROW, 0.64, -4.0],
	"Pinnevoegel": [WINGS, 1.25, -7.0],
	"Beddezeiker": [RUSH, 0.94, -6.0],
	"Oorwurm": [RUSH, 1.48, -7.0],
	"Skallebieter": [THROW, 0.73, -6.0],
	"Klaas Vaak": [GROWL, 0.74, -6.0],
}


static func listen(guard: Guard) -> void:
	guard.attack_cue.connect(_attack.bind(guard))
	guard.succumbed.connect(_defeat.bind(guard))


static func _attack(kind: StringName, guard: Guard) -> void:
	var voice: Array = VOICES[guard.species]
	var origin := guard.splash_center()
	match kind:
		&"slam":
			Sound.spatial(guard.sand, guard.sand.global_position, Sound.Clips.clip(Sound.Clips.IMPACT),
					-4.0, 0.82 if guard.species == "Ouwe logger" else 1.05)
		&"fan":
			Sound.spatial(guard, origin, WINGS, -10.0, 0.76)
		_:
			if guard.species == "Zaandskipper":
				Sound.spatial(guard.sand, guard.sand.global_position, voice[0], voice[2], voice[1])
			else:
				Sound.spatial(guard, origin, voice[0], voice[2], voice[1])


static func _defeat(guard: Guard) -> void:
	var pitch: float = VOICES[guard.species][1]
	Sound.spatial(guard, guard.splash_center(), CRUMBLE, -3.0, lerpf(1.0, pitch, 0.65))
