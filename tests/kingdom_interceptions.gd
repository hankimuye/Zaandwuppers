extends "market_interceptions.gd"
## Start just outside each watched lane. Run into view with all guards
## present, then look for an ally moving to cover the opposite end.
const CROSSINGS := {
	"pennant_run": [
		[Vector3(-37, 0, 6), Vector3(-37, 0, -8)],
		[Vector3(38, 9, 36), Vector3(38, 9, 26)],
	],
	"sandglass": [
		[Vector3(-10, 12, -19), Vector3(8, 12, -19)],
		[Vector3(9, 6, -45), Vector3(24, 6, -45)],
	],
}


func _run() -> void:
	for level: String in CROSSINGS:
		for lane in CROSSINGS[level]:
			for mode in 3:
				await _cross(level, mode, lane[0], lane[1])
	quit(1 if failed else 0)
