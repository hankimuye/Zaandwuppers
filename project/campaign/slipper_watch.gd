extends "res://campaign/korrel_watch.gd"
## Follow the runner along the two benches or around the moon arch. The
## winding cellar and all six stair landings come from the shared court.


func _ready() -> void:
	super()
	# One nearby sentry can investigate the chime, even with sound muted.
	get_node("../Objective").marked.connect(noise.emit.bind(21.0))


func _passages(court: Court) -> void:
	super(court)
	for s: int in [-1, 1]:
		var aisle := 26 * s
		routes.connect_walk([Vector3(aisle, 0, 30), Vector3(aisle, 0, 35),
				Vector3(aisle, 0, 41), Vector3(13 * s, 0, 41), Vector3(0, 0, 41)])
		routes.connect_walk([Vector3(aisle, 6, 14), Vector3(aisle, 6, 1),
				Vector3(aisle, 6, -14), Vector3(aisle, 6, -23), Vector3(aisle, 6, -40),
				Vector3(8 * s, 6, -40)])
		routes.connect_walk([Vector3(8 * s, 6, 1), Vector3(aisle, 6, 1)])
		routes.connect_walk([Vector3(21 * s, 6, -23), Vector3(aisle, 6, -23)])
		# The arch pillars sit between the two stair feet. Step around a
		# pillar instead of trying to cross directly through its base.
		routes.connect_walk([Vector3(5 * s, 0, -23), Vector3(5 * s, 0, -19),
				Vector3(0, 0, -19), Vector3(0, 0, -23)])
		routes.connect_walk([Vector3(5 * s, 0, -19), Vector3(9 * s, 0, -1),
				Vector3(9 * s, 0, 15), Vector3(9 * s, 0, 30), Vector3(18 * s, 0, 34)])
