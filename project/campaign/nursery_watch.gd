extends "res://campaign/korrel_watch.gd"
## The moving rail and the two paths around the toy hull have authored links.
func _passages(_court: Court) -> void:
	# This encounter uses an explicit graph around the toy hull.
	routes.stairs(Vector3(44, -4, 30), Vector3(44, 0, 40))
	routes.stairs(Vector3(42, -4, -28), Vector3(42, 0, -38))
	routes.connect_walk([Vector3(44, 0, 40), Vector3(39, 0, 38)])
	routes.connect_walk([Vector3(42, 0, -38), Vector3(38, 0, -39)])
	for s in [-1, 1]:
		var front := Vector3(23 * s, 0, 35)
		var rear := Vector3(31 * s, 0, -35)
		var sheet := Vector3(23 * s, 6, 19.1)
		var foot := Vector3(21 * s, 6, 19.1)
		var back := Vector3(31 * s, 6, -19)
		var top := Vector3(21 * s, 12, 3)
		routes.stairs(front, sheet)
		routes.stairs(foot, top)
		routes.stairs(rear, back)
		routes.connect_walk([front, Vector3(29 * s, 0, 38), Vector3(39 * s, 0, 38),
				Vector3(39 * s, 0, 15), Vector3(36 * s, 0, 8), Vector3(35 * s, 0, -18),
				Vector3(39 * s, 0, -32), Vector3(38 * s, 0, -39), rear])
		routes.connect_walk([front, Vector3(21 * s, 0, 38), Vector3(11 * s, 0, 38), Vector3(0, 0, 40)])
		routes.connect_walk([rear, Vector3(21 * s, 0, -36), Vector3(10 * s, 0, -34),
				Vector3(9 * s, 0, -32)])
		routes.connect_walk([Vector3(10 * s, 0, -34), Vector3(9 * s, 0, -44)])
		routes.connect_walk([sheet, foot, Vector3(14 * s, 6, 19), Vector3(14 * s, 6, 4),
				Vector3(11 * s, 6, -12), Vector3(20 * s, 6, -12), Vector3(26 * s, 6, -16), back])
		routes.connect_walk([sheet, Vector3(29 * s, 6, 18), Vector3(27 * s, 6, 10),
				Vector3(26 * s, 6, -11), Vector3(26 * s, 6, -16)])
		routes.connect_walk([top, Vector3(19 * s, 12, 0), Vector3(10 * s, 12, 0)])
		routes.connect_walk([Vector3(19 * s, 12, 0), Vector3(19 * s, 12, -12),
				Vector3(26 * s, 12, -13), Vector3(32 * s, 12, -12), Vector3(32 * s, 12, 1), top])
	routes.crossing(Vector3(-11, 6, -12), Vector3(11, 6, -12))
	# Both sides of the hull offer a route around the toy ship.
	for z in [-32, -44]:
		routes.crossing(Vector3(-9, 0, z), Vector3(9, 0, z))
		routes.connect_walk([Vector3(-9, 0, z), Vector3(0, 0, z), Vector3(9, 0, z)])
	get_node("../Objective/Rail").lowered.connect(_open_rail)


func _open_rail() -> void:
	routes.crossing(Vector3(-10, 12, 0), Vector3(10, 12, 0))
