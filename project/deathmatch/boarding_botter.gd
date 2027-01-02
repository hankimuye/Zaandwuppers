extends RefCounted
## A moored botter with a temporary planked platform over the working well.
## Leave the foredeck and tiller exposed. Two offset brows give swimmers
## separate entrances and keep the power-up out of the direct line of fire.
const Botter := preload("res://deathmatch/moored_botter.gd")
const WATER := -4.65
const DECK := -2.5
const POWER := Vector3(2, DECK, 34)
const WOOD := Color("b97645")
const PAINT := Color("126866")
const EDGE := Color("ffbf30")
const WIDTH := 3.0


func build(level) -> void:
	var boat := Botter.new()
	boat.name = "Botter"
	boat.position = Vector3(5, WATER, 34)
	boat.scale = Vector3.ONE * 2.2
	level.add_child(boat)
	# The harbour version has a solid keel, gunwales and mast. On board
	# the player can also reach the furled sail, steering arm and bowsprit.
	_solid(level, Vector3(-0.15, 0.02, 33.53), Vector3(14.65, 0.84, 0.95))
	_solid(level, Vector3(-6.95, -1.94, 34), Vector3(4.85, 0.45, 0.4))
	_solid(level, Vector3(-8.66, -4.86, 34), Vector3(1.11, 4.2, 0.41))
	_bowsprit(level)
	_solid(level, Vector3(2, DECK-0.18, 34), Vector3(11.6, 0.36, 8.0))
	for i in 20:
		var at := Vector3(2, DECK-0.18, 30.2 + i*0.4)
		level._slat(at, Vector3(11.6, 0.36, 0.394), WOOD.darkened(0.035 * (i%4)))
	for x in [-3.68, 7.68]:
		level._slat(Vector3(x, DECK-0.17, 34), Vector3(0.25, 0.36, 8.02), level.OIL)
	for z in [31.6, 36.4]:
		level._reel(Vector3(2, DECK, z), PAINT)
	level._ring(POWER + Vector3.UP*0.006, 2.06, 0.012, level.OIL)
	level._ring(POWER + Vector3.UP*0.016, 1.94, 0.012, EDGE)
	level._ring(POWER + Vector3.UP*0.026, 1.78, 0.012, PAINT)
	_brow(level, -1, -1)
	_brow(level, 5, 1)


func _solid(level, at: Vector3, size: Vector3) -> void:
	var body := BoxShape3D.new()
	body.size = size
	level._collision(at, body)


func _bowsprit(level) -> void:
	# Match the taper of the exposed spar, walkable right out to its tip.
	# Each station records longitudinal position, height and radius.
	var stations := [Vector3(16, -1.72, 0.22), Vector3(18.5, -0.29, 0.2), Vector3(27.25, 1.53, 0.11)]
	for i in stations.size() - 1:
		var corners := PackedVector3Array()
		for end: Vector3 in [stations[i], stations[i+1]]:
			for dy in [-end.z, end.z]:
				for dz in [-end.z, end.z]:
					corners.append(Vector3(end.x, end.y + dy, dz))
		var spar := ConvexPolygonShape3D.new()
		spar.points = corners
		level._collision(Vector3(0, 0, 34), spar)


func _brow(level, x: float, side: int) -> void:
	# The submerged toe extends below a floating player's feet.
	# A diver can pass underneath the thin board.
	var landing := Vector3(x, DECK, 34 + side*4.65)
	_solid(level, landing + Vector3.DOWN*0.16, Vector3(WIDTH, 0.32, 1.3))
	for i in 4:
		level._slat(landing + Vector3(0, -0.16, (i-1.5)*0.325), Vector3(WIDTH, 0.32, 0.32), WOOD)
	var origin := landing + Vector3.BACK*side*0.65
	var run := Vector3(0, WATER-2.25-DECK, side*6.2)
	var corners := PackedVector3Array()
	for sign_x: int in [-1,1]:
		var edge := Vector3.RIGHT * sign_x * WIDTH/2
		for end in [Vector3.ZERO, run]:
			corners.append(edge + end)
			corners.append(edge + end + Vector3.DOWN*0.22)
		var post := landing + edge
		level._ring(post, 0.25, 1.3, level.OIL)
		level._ring(post + Vector3.UP*0.55, 0.26, 0.16, EDGE)
	var brow := ConvexPolygonShape3D.new()
	brow.points = corners
	level._collision(origin, brow)
	var pitch := atan2(-side * run.y, absf(run.z))
	var tread := run.length()/20
	var up := Vector3.UP.rotated(Vector3.RIGHT, pitch)
	for i in 20:
		var top := origin + run*((i+0.5)/20.0)
		level._slat(top - up*0.09, Vector3(WIDTH, 0.18, tread-0.01), WOOD.darkened(i%2*0.09), 0, pitch)
		for s in [-1,1]:
			level._slat(top + Vector3.RIGHT*s*1.35, Vector3(0.25,0.07,tread), EDGE, 0, pitch)
