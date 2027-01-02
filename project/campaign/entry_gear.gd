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
	# Checkpoints store whole twelfths of a tank. Round down before the
	# ordinary half-full floor so changing tanks cannot create extra shots.
	water = maxi(floori(float(gun.water) * Pistol.CAPACITY / gun.capacity), MIN_WATER)
	pack = gun.pack
	shield = pearls
	drowsiness = minf(sleepiness, MAX_DROWSINESS)


func water_for(capacity: int) -> int:
	return floori(float(water) * capacity / Pistol.CAPACITY)


func summary(capacity := Pistol.CAPACITY) -> String:
	return "Water  %d/%d     Pack  +%d     Shield  %d     Drowsiness  %d%%" % [
			water_for(capacity), capacity, pack, shield, floori(drowsiness)]
