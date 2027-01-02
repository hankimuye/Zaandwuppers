extends "res://campaign/korrel_watch.gd"
## Landings and all three crossings are registered by the shared watch.
## The following turns keep searches on the gallery, through the tower doors
## and around the clock rather than across the gaps beside the stairs.


func _ready() -> void:
	super()
	get_node("../Objective").sounded.connect(noise.emit.bind(21.0))


func _passages(court: Court) -> void:
	super(court)
	routes.connect_walk([Vector3(-36, 0, 9), Vector3(-36, 0, 24), Vector3(-36, 0, 36),
			Vector3(-23, 0, 36), Vector3(-10, 0, 36), Vector3(-10, 0, 18), Vector3(-10, 0, 11)])
	routes.connect_walk([Vector3(-36, 0, -7), Vector3(-36, 0, -12), Vector3(-22, 0, -12),
			Vector3(-17, 0, -12), Vector3(-17, 0, 2), Vector3(-17, 0, 11), Vector3(-10, 0, 11)])
	routes.connect_walk([Vector3(-10, 0, 18), Vector3(10, 0, 18), Vector3(23, 0, 18),
			Vector3(23, 0, 30), Vector3(31, 0, 30), Vector3(31, 0, 25)])
	routes.connect_walk([Vector3(-10, 6, -5), Vector3(0, 6, -6), Vector3(8, 6, -7),
			Vector3(16, 6, -6), Vector3(16, 6, 1), Vector3(31, 6, 1)])
	routes.connect_walk([Vector3(31, 12, -17), Vector3(24, 12, -19), Vector3(24, 12, -26),
			Vector3(12, 12, -26)])
	routes.connect_walk([Vector3(-5, 12, -26), Vector3(-17, 12, -26),
			Vector3(-17, 12, -12), Vector3(-17, 12, 7), Vector3(-10, 12, 7)])
	routes.connect_walk([Vector3(-10, 18, -11), Vector3(0, 18, -13),
			Vector3(0, 18, -23), Vector3(0, 18, -39), Vector3(6, 18, -39)])
