extends RefCounted
## A value copy for a new attempt. Never retain the old player or weapon object.
const Pistol := preload("res://player/water_pistol.gd")
const MIN_WATER := 6
const MAX_DROWSINESS := 50.0

var slots: Array[int] = []
var selected: int
var water: int
var pack: int
var shield: int
var drowsiness: float


func _init(gun: Pistol, pearls: int, sleepiness: float) -> void:
	for slot: int in Pistol.WEAPONS:
		if gun.owns(slot):
			slots.append(slot)
	selected = gun.slot
	water = maxi(gun.water, MIN_WATER)
	pack = gun.pack
	shield = pearls
	drowsiness = minf(sleepiness, MAX_DROWSINESS)


func summary() -> String:
	return "Water  %d/%d     Pack  +%d     Shield  %d     Drowsiness  %d%%" % [
			water, Pistol.CAPACITY, pack, shield, floori(drowsiness)]
