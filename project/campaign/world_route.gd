extends RefCounted
## The hall is outside the 20 scored slots. Slot numbers start at 1.
const WORLDS := ["Sand Kingdom", "Underground Labyrinth", "Sunken World", "Kingdom of Dreams"]
const PER_WORLD := 5
const TOTAL := 4 * PER_WORLD

var completed := 0


static func world(slot: int) -> int:
	return ceili(float(slot) / PER_WORLD)


static func code(slot: int) -> String:
	return "%d-%d" % [world(slot), (slot - 1) % PER_WORLD + 1]


func unlocked(number: int) -> bool:
	return number >= 1 and number <= WORLDS.size() and completed >= (number - 1) * PER_WORLD


func selectable(slot: int) -> bool:
	return slot >= 1 and slot <= mini(completed + 1, TOTAL)


func finish(slot: int) -> bool:
	if slot != completed + 1 or slot > TOTAL:
		return false
	completed = slot
	return true
